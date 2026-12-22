import 'dart:async';

import 'package:blt_dd_prioritas/data/data_simulasi.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/katalog_publik.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/models/peran.dart';
import 'package:blt_dd_prioritas/models/permintaan_persetujuan.dart';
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
  LayananMemori({
    List<CalonPenerima>? calonAwal,
    bool gagalMuat = false,
    bool gagalTulis = false,
  })  : _gagalMuat = gagalMuat,
        _gagalTulis = gagalTulis {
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

  /// Simulasi koneksi gagal saat membaca data (Minggu 14).
  bool _gagalMuat;

  /// Simulasi koneksi gagal saat menyimpan data (Minggu 14).
  bool _gagalTulis;

  final Map<String, CalonPenerima> _calon = {};
  final Map<String, Pengguna> _pengguna = {};
  final List<HasilPrioritas> _hasil = [];
  final List<PermintaanPersetujuan> _permintaan = [];
  KatalogPublik? _katalog;
  final List<void Function()> _pendengar = [];
  var _urutanHasil = 0;
  var _urutanPermintaan = 0;

  @override
  Future<void> simpanPenggunaSaatLogin({
    required String uid,
    required String email,
    String? namaLengkap,
    String? peran,
  }) async {
    if (_pengguna.containsKey(uid)) return;
    final nama = (namaLengkap ?? '').trim();
    _pengguna[uid] = Pengguna(
      uid: uid,
      namaLengkap: nama.isNotEmpty ? nama : email.split('@').first,
      email: email,
      role: Peran.normalisasi(peran ?? Peran.pemohon),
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
    _periksaTulisBisa();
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
    _periksaTulisBisa();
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
    _periksaTulisBisa();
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
    _periksaTulisBisa();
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

  // ------------------------------------------------- Persetujuan (Minggu 15)

  @override
  Stream<List<PermintaanPersetujuan>> streamPermintaanPersetujuan() =>
      _pantau(() {
        final daftar = List<PermintaanPersetujuan>.from(_permintaan);
        // Urutan: belum keputusan dulu, lalu terbaru.
        daftar.sort((a, b) {
          final beda = a.sudahDitinjau == b.sudahDitinjau
              ? 0
              : (a.sudahDitinjau ? 1 : -1);
          if (beda != 0) return beda;
          return b.id.compareTo(a.id);
        });
        return daftar;
      });

  @override
  Future<void> kirimPermintaanPersetujuan({
    required CalonPenerima calon,
    required String uid,
    required String namaPengusul,
  }) async {
    _periksaTulisBisa();
    if (!calon.lengkap) {
      throw const OperasiDitolakException(
        'Nilai kriteria belum lengkap, jadi belum bisa mengajukan persetujuan.',
      );
    }
    final sudahAda = _permintaan.any(
      (p) =>
          p.idSimulasi == calon.idSimulasi &&
          p.status == StatusPersetujuan.menunggu,
    );
    if (sudahAda) {
      throw const OperasiDitolakException(
        'Calon ini sudah punya permintaan yang menunggu keputusan admin.',
      );
    }
    _urutanPermintaan += 1;
    _permintaan.add(
      PermintaanPersetujuan(
        id: 'perm-${_urutanPermintaan.toString().padLeft(3, "0")}',
        idSimulasi: calon.idSimulasi,
        namaCalon: calon.namaLabel,
        dusun: calon.dusun,
        pengusul: uid,
        pengusulNama: namaPengusul,
        createdAt: DateTime.now(),
      ),
    );
    _beritahu();
  }

  @override
  Future<void> setujuiPermintaan({
    required String idPermintaan,
    required String alasan,
    required String uid,
    required String nama,
  }) =>
      _tinjauPermintaan(
        idPermintaan: idPermintaan,
        alasan: alasan,
        uid: uid,
        nama: nama,
        status: StatusPersetujuan.disetujui,
      );

  @override
  Future<void> tolakPermintaan({
    required String idPermintaan,
    required String alasan,
    required String uid,
    required String nama,
  }) =>
      _tinjauPermintaan(
        idPermintaan: idPermintaan,
        alasan: alasan,
        uid: uid,
        nama: nama,
        status: StatusPersetujuan.ditolak,
      );

  /// Tulisan bersama untuk setujui dan tolak.
  ///
  /// Tiga pemeriksaan berjalan berurutan: permission, THEN alasan, THEN
  /// status. Urutan ini penting — alasan kosong pada permintaan yang tidak
  /// ada tidak boleh menutupi pesan "tidak ditemukan".
  Future<void> _tinjauPermintaan({
    required String idPermintaan,
    required String alasan,
    required String uid,
    required String nama,
    required StatusPersetujuan status,
  }) async {
    _periksaTulisBisa();
    _pastikanAdmin(uid);
    if (!PermintaanPersetujuan.alasanSah(alasan)) {
      throw const OperasiDitolakException(
        PermintaanPersetujuan.pesanAlasanKosong,
      );
    }
    final index =
        _permintaan.indexWhere((p) => p.id == idPermintaan);
    if (index < 0) {
      throw const OperasiDitolakException(
        'Permintaan tidak ditemukan. Mungkin sudah dihapus.',
      );
    }
    if (_permintaan[index].sudahDitinjau) {
      throw const OperasiDitolakException(
        'Permintaan ini sudah punya keputusan dan tidak bisa diubah lagi.',
      );
    }
    _permintaan[index] = _permintaan[index].copyWith(
      status: status,
      alasan: alasan.trim(),
      ditinjauOleh: uid,
      ditinjauOlehNama: nama,
      ditinjauPada: DateTime.now(),
    );
    _beritahu();
  }

  /// Pemeriksaan peran di lapisan layanan (lapis kedua RBAC).
  ///
  /// Mengadicikan peran dari profil pengguna yang tersimpan, bukan dari
  /// parameter yang dikirim pemanggil. Jadi pemanggil tidak bisa mengklaim
  /// dirinya admin.
  void _pastikanAdmin(String uid) {
    final profil = _pengguna[uid];
    if (!Peran.adalahAdmin(profil?.role)) {
      throw const OperasiDitolakException(
        'Hanya Admin Desa yang boleh menyetujui atau menolak permintaan.',
      );
    }
  }

  // --------------------------------------------------- Peran (Minggu 15)

  @override
  Stream<List<Pengguna>> streamDaftarPengguna() => _pantau(() {
        final daftar = _pengguna.values.toList();
        daftar.sort((a, b) => a.namaLengkap.compareTo(b.namaLengkap));
        return daftar;
      });

  @override
  Future<void> ubahPeranPengguna({
    required String uid,
    required String peran,
    required String uidAdmin,
  }) async {
    _periksaTulisBisa();
    _pastikanAdmin(uidAdmin);
    if (!Peran.semua.contains(peran)) {
      throw const OperasiDitolakException(
        'Peran tidak dikenal. Pilih Pemohon atau Admin Desa.',
      );
    }
    final profil = _pengguna[uid];
    if (profil == null) {
      throw const OperasiDitolakException(
        'Pengguna tidak ditemukan. Minta pengguna masuk sekali lebih dulu '
        'supaya profilnya tercatat.',
      );
    }
    _pengguna[uid] = profil.copyWith(role: Peran.normalisasi(peran));
    _beritahu();
  }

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
        if (kendali.isClosed) return;
        if (_gagalMuat) {
          kendali.addError(const KoneksiGagalException(
            'Tidak dapat terhubung ke server. Periksa koneksi internet.',
          ));
          return;
        }
        kendali.add(baca());
      }

      kabari();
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

  /// Mengatur simulasi koneksi gagal (Minggu 14).
  ///
  /// Cara ini dipakai test untuk menguji kondisi "koneksi gagal" secara
  /// deterministik. Matikan [gagalMuat] lalu tekan tombol "Coba Lagi" pada
  /// layar untuk memastikan pemulihan benar-benar bekerja, bukan hanya
  /// berubah dari galat menjadi galat lain.
  void aturSimulasiGagal({bool? gagalMuat, bool? gagalTulis}) {
    if (gagalMuat != null) _gagalMuat = gagalMuat;
    if (gagalTulis != null) _gagalTulis = gagalTulis;
    _beritahu();
  }

  /// Melempar galat koneksi bila simulasi tulisan gagal aktif.
  void _periksaTulisBisa() {
    if (!_gagalTulis) return;
    throw const KoneksiGagalException(
      'Jaringan bermasalah, data belum tersimpan. Periksa koneksi internet '
      'lalu coba lagi.',
    );
  }
}
