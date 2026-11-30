import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/katalog_publik.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';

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

  /// Menutup semua langganan. Dipanggil saat keluar atau pada tearDown test.
  Future<void> dispose();
}
