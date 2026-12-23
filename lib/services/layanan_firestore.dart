import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:blt_dd_prioritas/data/data_simulasi.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/katalog_publik.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/models/peran.dart';
import 'package:blt_dd_prioritas/models/permintaan_persetujuan.dart';
import 'package:blt_dd_prioritas/services/layanan_data.dart';
import 'package:blt_dd_prioritas/services/pengecualian.dart';
import 'package:blt_dd_prioritas/utils/aliran_nilai_terakhir.dart';

/// Implementasi [LayananData] di atas Cloud Firestore.
///
/// Empat collection dipakai: `users`, `calon_penerima`, `hasil_prioritas`, dan
/// `katalog_publik`. Dua yang pertama hanya untuk petugas, `hasil_prioritas`
/// adalah bukti internal, sedangkan `katalog_publik` boleh dibaca siapa saja
/// karena isinya memang dirancang untuk bagiarkan.
///
/// Semua query sengaja memakai paling banyak satu `orderBy` tanpa `where`
/// agar tidak menuntut composite index; pengurutan sisanya dilakukan di Dart.
class LayananFirestore implements LayananData {
  LayananFirestore({FirebaseFirestore? db})
      : _db = db ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _calon =>
      _db.collection('calon_penerima');
  CollectionReference<Map<String, dynamic>> get _hasil =>
      _db.collection('hasil_prioritas');
  CollectionReference<Map<String, dynamic>> get _katalog =>
      _db.collection('katalog_publik');
  CollectionReference<Map<String, dynamic>> get _permintaan =>
      _db.collection('permintaan_persetujuan');

  // ---------------------------------------------------------------- users
  @override
  Future<void> simpanPenggunaSaatLogin({
    required String uid,
    required String email,
    String? namaLengkap,
    String? peran,
  }) async {
    final ref = _users.doc(uid);
    final snap = await ref.get();
    if (snap.exists) return; // profil dibuat sekali; role admin tidak ditimpa
    final nama = (namaLengkap ?? '').trim();
    await ref.set({
      'uid': uid,
      'namaLengkap': nama.isNotEmpty ? nama : email.split('@').first,
      'email': email,
      // Peran admin tidak pernah diminta lewat form pendaftaran. Admin yang
      // sudah ada di Firestore tetap admin karena baris di atas keluar
      // lebih dulu bila dokumen sudah ada.
      'role': Peran.normalisasi(peran ?? Peran.pemohon),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Stream<Pengguna?> streamPengguna(String uid) {
    return denganNilaiTerakhir(_users.doc(uid).snapshots().map(
          (d) => d.exists ? Pengguna.fromMap(d.id, d.data()!) : null,
        ));
  }

  @override
  Future<void> hapusProfilPengguna(String uid) async {
    final ref = _users.doc(uid);
    final snap = await ref.get();
    if (!snap.exists) return;
    await ref.delete();
  }

  // ------------------------------------------------------- calon_penerima
  @override
  Future<void> isiCalonAwalJikaKosong(String uid) async {
    final cek = await _calon.limit(1).get();
    if (cek.docs.isNotEmpty) return;
    // Dokumen memakai ID tetap SIM-001..SIM-005 sehingga seed bersifat
    // idempoten: dua tab yang terbuka bersamaan menimpa, bukan menggandakan.
    final batch = _db.batch();
    for (final c in daftarCalonAwal()) {
      batch.set(_calon.doc(c.idSimulasi), c.toMap(uid));
    }
    await batch.commit();
  }

  @override
  Future<void> tambahCalonPenerima(CalonPenerima calon, String uid) async {
    final ref = _calon.doc(calon.idSimulasi);
    var ganda = false;
    // Transaksi, bukan "baca lalu tulis": bila dua petugas menyimpan ID yang
    // sama hampir bersamaan, hanya satu yang berhasil.
    await _db.runTransaction((tx) async {
      final ada = await tx.get(ref);
      ganda = ada.exists;
      if (!ganda) tx.set(ref, calon.toMap(uid));
    });
    if (ganda) {
      throw DataGandaException('ID ${calon.idSimulasi} sudah dipakai.');
    }
  }

  @override
  Future<void> ubahCalonPenerima(CalonPenerima calon, String uid) async {
    final ref = _calon.doc(calon.idSimulasi);
    final snap = await ref.get();
    if (!snap.exists) {
      throw const OperasiDitolakException(
        'Data calon tidak ditemukan. Mungkin sudah dihapus petugas lain.',
      );
    }
    await _pastikanBolehMengubah(snap.data() ?? const {}, uid, 'diubah');
    // update(), bukan set(): field yang tidak disebut (createdAt, dibuatOleh)
    // tetap utuh. set() tanpa merge akan menghapus jejak audit itu.
    await ref.update(calon.toMapPerubahan(uid));
  }

  @override
  Future<void> hapusCalonPenerima(String idSimulasi, String uid) async {
    final ref = _calon.doc(idSimulasi);
    final snap = await ref.get();
    if (!snap.exists) {
      throw const OperasiDitolakException(
        'Data calon tidak ditemukan. Mungkin sudah dihapus petugas lain.',
      );
    }
    await _pastikanBolehMengubah(snap.data() ?? const {}, uid, 'dihapus');
    await ref.delete();
    // Snapshot di hasil_prioritas sengaja tidak disentuh: hasil adalah bukti
    // proses pada periode tertentu, bukan tampilan langsung tabel calon.
  }

  /// Aturan kepemilikan untuk ubah dan hapus: penginput asli atau admin.
  ///
  /// Aturan ini ditulis di dua tempat dengan tugas berbeda. Di sini supaya
  /// petugas menerima kalimat yang jelas, dan di `firestore.rules` supaya
  /// data tetap aman walau permintaannya dikirim langsung tanpa lewat
  /// aplikasi. Dokumen lama yang belum punya `dibuatOleh` (sisa sebelum
  /// minggu 11) boleh dirapikan siapa pun — kalau tidak, data itu tidak akan
  /// pernah bisa diperbaiki.
  Future<void> _pastikanBolehMengubah(
    Map<String, dynamic> data,
    String uid,
    String aksi,
  ) async {
    final pemilik = data['dibuatOleh'];
    if (pemilik == null || pemilik == '' || pemilik == uid) return;
    final profil = await _users.doc(uid).get();
    if (profil.data()?['role'] == 'admin') return;
    throw OperasiDitolakException(
      'Data ini diinput petugas lain, jadi tidak bisa $aksi oleh Anda. '
      'Hubungi admin bila memang perlu diubah.',
    );
  }

  @override
  Stream<List<CalonPenerima>> streamCalonPenerima() {
    return denganNilaiTerakhir(_calon.snapshots().map((snap) {
      final daftar = [
        for (final d in snap.docs) CalonPenerima.fromMap(d.id, d.data()),
      ];
      // Urutan ditentukan di sisi Dart, bukan lewat orderBy Firestore, supaya
      // tidak perlu indeks gabungan. Aturannya sama dengan `LayananMemori`:
      // daftar diurutkan dari ID simulasi terkecil, sehingga tampilan mode
      // demo dan mode Firebase identik.
      daftar.sort((a, b) => a.idSimulasi.compareTo(b.idSimulasi));
      return daftar;
    }));
  }

  // ------------------------------------------------------ hasil_prioritas
  @override
  Future<void> prosesDanSimpanHasil(String uid) async {
    final snap = await _calon.get();
    if (snap.docs.isEmpty) {
      throw const ProsesPrioritasException('Belum ada data calon penerima.');
    }
    final daftar = [
      for (final d in snap.docs) CalonPenerima.fromMap(d.id, d.data()),
    ];
    final bermasalah = [
      for (final c in daftar)
        if (!c.lengkap) '${c.idSimulasi} (${c.kriteriaKurang.join(', ')})',
    ];
    if (bermasalah.isNotEmpty) {
      throw ProsesPrioritasException(
        'Nilai kriteria belum lengkap: ${bermasalah.join('; ')}',
      );
    }

    final ref = _hasil.doc();
    final hasil = HasilPrioritas.dariCalon(
      idHasil: ref.id,
      calon: daftar,
      diprosesOleh: uid,
      waktu: DateTime.now(),
    );
    // Satu proses = satu dokumen = satu penulisan, sehingga peringkat tidak
    // pernah tersimpan setengah.
    await ref.set(hasil.toMap());

    // Katalog publik diterbitkan setelah snapshot selesai, supaya etalase
    // publik tidak pernah menampilkan hasil yang belum utuh. Satu periode
    // hanya punya satu katalog, jadi proses berikutnya memperbarui isinya.
    await _katalog.doc(hasil.periode).set(KatalogPublik.dariHasil(hasil).toMap());
  }

  @override
  Stream<HasilPrioritas?> streamHasilTerbaru() {
    return denganNilaiTerakhir(_hasil
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty
            ? null
            : HasilPrioritas.fromMap(snap.docs.first.id, snap.docs.first.data())));
  }

  @override
  Stream<KatalogPublik?> streamKatalogTerbaru() {
    return denganNilaiTerakhir(_katalog
        .orderBy('diperbaruiPada', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) => snap.docs.isEmpty
            ? null
            : KatalogPublik.fromMap(snap.docs.first.data())));
  }

  // ------------------------------------------------- Persetujuan (Minggu 15)

  @override
  Stream<List<PermintaanPersetujuan>> streamPermintaanPersetujuan() {
    return denganNilaiTerakhir(_permintaan.snapshots().map((snap) {
      final daftar = [
        for (final d in snap.docs)
          PermintaanPersetujuan.fromMap(d.id, d.data()),
      ];
      // Urutan ditentukan di sisi Dart supaya tidak menuntut composite index.
      daftar.sort((a, b) {
        final beda = a.sudahDitinjau == b.sudahDitinjau
            ? 0
            : (a.sudahDitinjau ? 1 : -1);
        if (beda != 0) return beda;
        return b.id.compareTo(a.id);
      });
      return daftar;
    }));
  }

  @override
  Future<void> kirimPermintaanPersetujuan({
    required CalonPenerima calon,
    required String uid,
    required String namaPengusul,
  }) async {
    if (!calon.lengkap) {
      throw const OperasiDitolakException(
        'Nilai kriteria belum lengkap, jadi belum bisa mengajukan persetujuan.',
      );
    }
    // Cegah pengajuan ganda: cari permintaan aktif untuk calon yang sama.
    final aktif = await _permintaan
        .where('idSimulasi', isEqualTo: calon.idSimulasi)
        .limit(5)
        .get();
    final sudahAda = aktif.docs.any((d) =>
        d.data()['status'] == StatusPersetujuan.menunggu.nilai);
    if (sudahAda) {
      throw const OperasiDitolakException(
        'Calon ini sudah punya permintaan yang menunggu keputusan admin.',
      );
    }
    final ref = _permintaan.doc();
    await ref.set(
      PermintaanPersetujuan(
        id: ref.id,
        idSimulasi: calon.idSimulasi,
        namaCalon: calon.namaLabel,
        dusun: calon.dusun,
        pengusul: uid,
        pengusulNama: namaPengusul,
      ).toMap(),
    );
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
  /// Permission diperiksa lebih dulu supaya pemohon biasa tidak bisa
  /// menyetujui lewat permintaan tiruan, lalu alasan, lalu status permintaan.
  Future<void> _tinjauPermintaan({
    required String idPermintaan,
    required String alasan,
    required String uid,
    required String nama,
    required StatusPersetujuan status,
  }) async {
    await _pastikanAdmin(uid);
    if (!PermintaanPersetujuan.alasanSah(alasan)) {
      throw const OperasiDitolakException(
        PermintaanPersetujuan.pesanAlasanKosong,
      );
    }
    final ref = _permintaan.doc(idPermintaan);
    final snap = await ref.get();
    if (!snap.exists) {
      throw const OperasiDitolakException(
        'Permintaan tidak ditemukan. Mungkin sudah dihapus.',
      );
    }
    if (StatusPersetujuan.dariNilai(snap.data()?['status'] as String?) !=
        StatusPersetujuan.menunggu) {
      throw const OperasiDitolakException(
        'Permintaan ini sudah punya keputusan dan tidak bisa diubah lagi.',
      );
    }
    await ref.update(
      PermintaanPersetujuan(
        id: idPermintaan,
        idSimulasi: snap.data()?['idSimulasi'] as String? ?? '',
        namaCalon: snap.data()?['namaCalon'] as String? ?? '',
        dusun: snap.data()?['dusun'] as String? ?? '',
        pengusul: snap.data()?['pengusul'] as String? ?? '',
        pengusulNama: snap.data()?['pengusulNama'] as String? ?? '',
      ).toMapKeputusan(
        status: status,
        alasan: alasan,
        uid: uid,
        nama: nama,
      ),
    );
  }

  /// Pemeriksaan peran di lapisan layanan (lapis kedua RBAC).
  ///
  /// Peran dibaca dari dokumen `users/{uid}` di server, bukan dari parameter
  /// kiriman. Jadi pemanggil tidak bisa mengklaim dirinya admin.
  Future<void> _pastikanAdmin(String uid) async {
    final profil = await _users.doc(uid).get();
    if (!Peran.adalahAdmin(profil.data()?['role'] as String?)) {
      throw const OperasiDitolakException(
        'Hanya Admin Desa yang boleh menyetujui atau menolak permintaan.',
      );
    }
  }

  // --------------------------------------------------- Peran (Minggu 15)

  @override
  Stream<List<Pengguna>> streamDaftarPengguna() {
    return denganNilaiTerakhir(_users.snapshots().map((snap) {
      final daftar = [
        for (final d in snap.docs) Pengguna.fromMap(d.id, d.data()),
      ];
      daftar.sort((a, b) => a.namaLengkap.compareTo(b.namaLengkap));
      return daftar;
    }));
  }

  @override
  Future<void> ubahPeranPengguna({
    required String uid,
    required String peran,
    required String uidAdmin,
  }) async {
    await _pastikanAdmin(uidAdmin);
    if (!Peran.semua.contains(peran)) {
      throw const OperasiDitolakException(
        'Peran tidak dikenal. Pilih Pemohon atau Admin Desa.',
      );
    }
    final ref = _users.doc(uid);
    final snap = await ref.get();
    if (!snap.exists) {
      throw const OperasiDitolakException(
        'Pengguna tidak ditemukan. Minta pengguna masuk sekali lebih dulu '
        'supaya profilnya tercatat.',
      );
    }
    // Hanya field `role` yang ditulis. Security Rules menolak permintaan
    // yang mencoba mengubah role selain admin, jadi lapisan ini dan
    // lapisan server memakai aturan yang sama.
    await ref.update({'role': Peran.normalisasi(peran)});
  }

  @override
  Future<void> dispose() async {
    // Firestore tidak memegang langganan di sisi klien ini; stream ditutup
    // ketika widget pembacanya dilepas. Tidak ada yang perlu dibersihkan.
  }
}
