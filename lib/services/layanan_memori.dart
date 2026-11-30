import 'dart:async';

import 'package:blt_dd_prioritas/data/data_simulasi.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/katalog_publik.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/services/layanan_data.dart';
import 'package:blt_dd_prioritas/services/pengecualian.dart';

/// Implementasi [LayananData] yang menyimpan semuanya di memori.
///
/// Dipakai untuk dua hal: mode demo ketika konfigurasi Firebase belum diisi,
/// dan widget test agar tidak pernah menyentuh `FirebaseFirestore.instance`.
/// Perilakunya sengaja dibuat sama dengan `LayananFirestore` — termasuk
/// penolakan ID ganda dan penolakan proses prioritas saat data kosong —
/// supaya test benar-benar menguji aturan bisnis, bukan implementasinya.
class LayananMemori implements LayananData {
  LayananMemori({List<CalonPenerima>? calonAwal}) {
    // Waktu dibuat dibuat berurutan dan tetap, bukan `DateTime.now()`.
    // Resolusi jam berbeda antar sistem operasi (Windows ~milidetik, Linux
    // ~mikrodetik) membuat `DateTime.now()` untuk beberapa baris bisa saja
    // sama persis atau berbeda. Kalau urutan daftar bergantung pada waktu
    // itu, isi daftar di layar bisa berbeda antara mesin devs dan CI.
    final dasar = DateTime(2026, 11, 1);
    var urutan = 0;
    for (final c in calonAwal ?? daftarCalonAwal()) {
      _calon[c.idSimulasi] =
          c.copyWith(createdAt: dasar.add(Duration(seconds: urutan)));
      urutan++;
    }
  }

  final Map<String, CalonPenerima> _calon = {};
  final Map<String, Pengguna> _pengguna = {};
  final List<HasilPrioritas> _hasil = [];
  KatalogPublik? _katalog;
  final List<void Function()> _pendengar = [];
  var _urutanHasil = 0;

  @override
  Future<void> simpanPenggunaSaatLogin({
    required String uid,
    required String email,
    String? namaLengkap,
  }) async {
    if (_pengguna.containsKey(uid)) return;
    final nama = (namaLengkap ?? '').trim();
    _pengguna[uid] = Pengguna(
      uid: uid,
      namaLengkap: nama.isNotEmpty ? nama : email.split('@').first,
      email: email,
      role: 'petugas',
      createdAt: DateTime.now(),
    );
    _beritahu();
  }

  @override
  Future<void> hapusProfilPengguna(String uid) async {
    _pengguna.remove(uid);
    _beritahu();
  }

  @override
  Future<void> isiCalonAwalJikaKosong(String uid) async {
    if (_calon.isNotEmpty) return;
    for (final c in daftarCalonAwal()) {
      _calon[c.idSimulasi] = c.copyWith(
        dibuatOleh: uid,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    }
    _beritahu();
  }

  @override
  Future<void> tambahCalonPenerima(CalonPenerima calon, String uid) async {
    if (_calon.containsKey(calon.idSimulasi)) {
      throw DataGandaException('ID ${calon.idSimulasi} sudah dipakai.');
    }
    _calon[calon.idSimulasi] = calon.copyWith(
      dibuatOleh: uid,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _beritahu();
  }

  @override
  Future<void> ubahCalonPenerima(CalonPenerima calon, String uid) async {
    final lama = _calon[calon.idSimulasi];
    if (lama == null) {
      throw const OperasiDitolakException(
        'Data calon tidak ditemukan. Mungkin sudah dihapus petugas lain.',
      );
    }
    _pastikanBolehMengubah(lama, uid, 'diubah');
    // createdAt dan dibuatOleh sengaja dipertahankan, seperti update() pada
    // Firestore yang hanya menyentuh field yang disebut.
    _calon[calon.idSimulasi] = calon.copyWith(
      dibuatOleh: lama.dibuatOleh,
      diubahOleh: uid,
      createdAt: lama.createdAt,
      updatedAt: DateTime.now(),
    );
    _beritahu();
  }

  @override
  Future<void> hapusCalonPenerima(String idSimulasi, String uid) async {
    final lama = _calon[idSimulasi];
    if (lama == null) {
      throw const OperasiDitolakException(
        'Data calon tidak ditemukan. Mungkin sudah dihapus petugas lain.',
      );
    }
    _pastikanBolehMengubah(lama, uid, 'dihapus');
    _calon.remove(idSimulasi);
    // Snapshot hasil tidak ikut dihapus: hasil adalah bukti proses pada
    // saat tertentu, bukan turunan langsung tabel calon.
    _beritahu();
  }

  /// Aturan kepemilikan yang sama dengan `LayananFirestore`.
  ///
  /// Dokumen tanpa pemilik (data contoh bawaan) boleh dirapikan siapa pun,
  /// sedangkan data yang jelas diinput petugas lain tidak.
  void _pastikanBolehMengubah(
    CalonPenerima lama,
    String uid,
    String aksi,
  ) {
    final pemilik = lama.dibuatOleh;
    if (pemilik.isEmpty || pemilik == uid) return;
    throw OperasiDitolakException(
      'Data ini diinput petugas lain, jadi tidak bisa $aksi oleh Anda. '
      'Hubungi admin bila memang perlu diubah.',
    );
  }

  @override
  Future<void> prosesDanSimpanHasil(String uid) async {
    if (_calon.isEmpty) {
      throw const ProsesPrioritasException('Belum ada data calon penerima.');
    }
    final daftar = _calon.values.toList();
    final bermasalah = [
      for (final c in daftar)
        if (!c.lengkap) '${c.idSimulasi} (${c.kriteriaKurang.join(', ')})',
    ];
    if (bermasalah.isNotEmpty) {
      throw ProsesPrioritasException(
        'Nilai kriteria belum lengkap: ${bermasalah.join('; ')}',
      );
    }
    _urutanHasil += 1;
    final hasil = HasilPrioritas.dariCalon(
      idHasil: 'hasil-$_urutanHasil',
      calon: daftar,
      diprosesOleh: uid,
      waktu: DateTime.now(),
    );
    _hasil.add(hasil);
    // Katalog publik terbit setiap kali proses Prioritas selesai, sama
    // seperti pada mode Firebase.
    _katalog = KatalogPublik.dariHasil(hasil);
    _beritahu();
  }

  @override
  Stream<Pengguna?> streamPengguna(String uid) =>
      _pantau(() => _pengguna[uid]);

  @override
  Stream<List<CalonPenerima>> streamCalonPenerima() => _pantau(() {
        final daftar = _calon.values.toList();
        // Urutan daftar ditentukan oleh ID simulasi, bukan waktu. Dengan begitu
        // isi layar sama persis antara mode demo dan mode Firebase, dan tidak
        // berubah hanya karena satu baris punya waktu dibuat yang berbeda.
        daftar.sort((a, b) => a.idSimulasi.compareTo(b.idSimulasi));
        return daftar;
      });

  @override
  Stream<HasilPrioritas?> streamHasilTerbaru() =>
      _pantau(() => _hasil.isEmpty ? null : _hasil.last);

  @override
  Stream<KatalogPublik?> streamKatalogTerbaru() => _pantau(() => _katalog);

  @override
  Future<void> dispose() async {
    // Cukup lepaskan semua pendengar. Setelah ini tidak ada lagi yang
    // dikabari, dan stream yang masih terbuka akan diam sampai widget-nya
    // sendiri dibuang oleh Flutter.
    _pendengar.clear();
  }

  /// Stream yang langsung mengirim keadaan sekarang, lalu setiap perubahan.
  ///
  /// Dibuat broadcast karena satu stream dipakai beberapa widget sekaligus
  /// (Beranda, Data Calon, dan Penilaian membaca daftar calon yang sama).
  ///
  /// Catatan penting dari pengalaman: `StreamController.broadcast()` hanya
  /// memanggil `onListen` untuk pelanggan pertama. Akibatnya halaman kedua dan
  /// ketiga tidak pernah menerima nilai awal, dan selamanya berputar di
  /// indikator loading. `Stream.multi` memberi kesempatan yang sama kepada
  /// setiap pelanggan, jadi semuanya langsung dapat data terkini.
  Stream<T> _pantau<T>(T Function() baca) {
    return Stream<T>.multi((kendali) {
      void kabari() {
        if (!kendali.isClosed) kendali.add(baca());
      }

      kendali.add(baca());
      _pendengar.add(kabari);
      kendali.onCancel = () => _pendengar.remove(kabari);
    }, isBroadcast: true);
  }

  void _beritahu() {
    for (final kabari in List<void Function()>.from(_pendengar)) {
      kabari();
    }
  }

  /// Hanya untuk test: jumlah dokumen calon dan hasil saat ini.
  int get jumlahCalon => _calon.length;
  int get jumlahHasil => _hasil.length;
}
