import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/katalog_publik.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/models/permintaan_persetujuan.dart';

/// Kontrak akses data BLT-DD Prioritas.
///
/// Halaman hanya bergantung pada antarmuka ini, bukan pada
/// `FirebaseFirestore.instance`. Dengan pemisahan ini widget test berjalan
/// cepat memakai [LayananMemori], sedangkan aplikasi nyata memakai
/// `LayananFirestore` — keduanya wajib berperilaku sama.
abstract class LayananData {
  /// Membuat dokumen `users/{uid}` sekali saja. Pemanggilan berikutnya
  /// tidak menimpa role yang mungkin sudah diubah admin.
  Future<void> simpanPenggunaSaatLogin({
    required String uid,
    required String email,
    String? namaLengkap,
    String? peran,
  });

  /// Mengisi lima calon simulasi (SIM-001..SIM-005) bila collection kosong.
  Future<void> isiCalonAwalJikaKosong(String uid);

  /// Menghapus profil petugas pada collection `users`.
  ///
  /// Dipakai ketika pengguna memilih "Hapus akun". Hanya profil yang
  /// dihapus; data calon dan snapshot hasil sengaja dibiarkan karena isinya
  /// bukan data pribadi akun tersebut.
  Future<void> hapusProfilPengguna(String uid);

  /// Create: menulis satu calon. Melempar [DataGandaException] bila
  /// [CalonPenerima.idSimulasi] sudah dipakai.
  Future<void> tambahCalonPenerima(CalonPenerima calon, String uid);

  /// Update: hanya field yang berubah plus `updatedAt` dan `diubahOleh`.
  /// `createdAt` dan `dibuatOleh` tidak boleh hilang.
  Future<void> ubahCalonPenerima(CalonPenerima calon, String uid);

  /// Delete: menghapus satu calon. Snapshot hasil lama sengaja dibiarkan.
  Future<void> hapusCalonPenerima(String idSimulasi, String uid);

  /// Menghitung SAW dari seluruh calon lalu menyimpannya sebagai satu
  /// dokumen baru di `hasil_prioritas`.
  Future<void> prosesDanSimpanHasil(String uid);

  Stream<Pengguna?> streamPengguna(String uid);

  Stream<List<CalonPenerima>> streamCalonPenerima();

  /// Snapshot terbaru; `null` bila belum pernah ada proses prioritas.
  Stream<HasilPrioritas?> streamHasilTerbaru();

  /// Katalog publik terbaru; `null` bila belum ada katalog yang terbit.
  ///
  /// Katalog adalah bagian yang boleh dibaca tanpa masuk, jadi halaman
  /// katalog publik memakai data yang sama dengan halaman Hasil Prioritas.
  Stream<KatalogPublik?> streamKatalogTerbaru();

  // ------------------------------------------------- Persetujuan (Minggu 15)

  /// Daftar seluruh permintaan persetujuan, terbaru lebih dulu.
  ///
  /// Pemohon memakai alur ini untuk memantau status pengajuannya, sedangkan
  /// admin memakainya untuk meninjau.
  Stream<List<PermintaanPersetujuan>> streamPermintaanPersetujuan();

  /// Mengirim satu permintaan agar admin menyetujui calon agar diproses.
  ///
  /// Hanya pemohon (atau admin) yang boleh mengirim. Melempar
  /// [OperasiDitolakException] bila pemohon sudah punya permintaan aktif
  /// untuk calon yang sama, supaya tidak ada pengajuan ganda.
  Future<void> kirimPermintaanPersetujuan({
    required CalonPenerima calon,
    required String uid,
    required String namaPengusul,
  });

  /// Menyetujui satu permintaan.
  ///
  /// Wajib admin. [alasan] minimal lima karakter. Melempar
  /// [OperasiDitolakException] bila pemanggil bukan admin atau alasan kosong.
  Future<void> setujuiPermintaan({
    required String idPermintaan,
    required String alasan,
    required String uid,
    required String nama,
  });

  /// Menolak satu permintaan.
  ///
  /// Sama seperti [setujuiPermintaan], wajib admin dan alasan minimal lima
  /// karakter.
  Future<void> tolakPermintaan({
    required String idPermintaan,
    required String alasan,
    required String uid,
    required String nama,
  });

  // --------------------------------------------------- Peran (Minggu 15)

  /// Daftar seluruh pengguna beserta perannya.
  ///
  /// Hanya admin yang boleh mengubah peran. Daftar ini juga dipakai admin
  /// untuk menaikkan pengguna menjadi admin desa.
  Stream<List<Pengguna>> streamDaftarPengguna();

  /// Mengubah peran seorang pengguna.
  ///
  /// Wajib admin. Melempar [OperasiDitolakException] bila pemanggil bukan
  /// admin atau nilai peran tidak dikenal.
  Future<void> ubahPeranPengguna({
    required String uid,
    required String peran,
    required String uidAdmin,
  });

  /// Menutup semua langganan. Dipanggil saat keluar atau pada tearDown test.
  Future<void> dispose();
}
