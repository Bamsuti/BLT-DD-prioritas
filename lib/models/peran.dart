/// Peran pengguna dalam sistem BLT-DD Prioritas.
///
/// Minggu 15 menambah pemisahan kewenangan: ada dua peran berbeda dengan
/// hak akses berbeda. Nilai lama (`petugas`) tetap dipakai sebagai nilai
/// yang tersimpan di Firestore, sedangkan `pemohon` menjadi nama tampilan
/// untuk peran yang sama. Dua nama itu sengaja dianggap setara supaya data
/// lama tidak rusak setelah upgrade.
class Peran {
  const Peran._();

  /// Petugas desa yang mengumpulkan dan melengkapi data calon, lalu
  /// mengajukan proses ke admin. Nilai ini sama dengan [petugas].
  static const pemohon = 'pemohon';

  /// Nilai lama untuk peran pengusul. Dipertahankan agar dokumen `users`
  /// yang sudah tersimpan tetap dikenali.
  static const petugas = 'petugas';

  /// Kepala desa atau admin yang menyetujui permintaan, mengubah peran
  /// pengguna, dan menerbitkan hasil akhir.
  static const admin = 'admin';

  /// Nama yang ditampilkan ke pengguna untuk setiap peran.
  static const label = {
    pemohon: 'Pemohon',
    petugas: 'Pemohon',
    admin: 'Admin Desa',
  };

  /// Peran yang boleh masuk ke menu administrasi.
  static const adminSaja = {admin};

  /// Peran yang bekerja pada data yang menjadi miliknya.
  static const pemohonSaja = {pemohon, petugas};

  /// Semua peran yang dikenali sistem.
  static const semua = {pemohon, petugas, admin};

  /// True bila [role] adalah admin desa.
  static bool adalahAdmin(String? role) => role == admin;

  /// True bila [role] adalah pemohon, baik ditulis `pemohon` maupun
  /// `petugas`.
  static bool adalahPemohon(String? role) =>
      role == pemohon || role == petugas;

  /// True bila [role] termasuk dalam [peranDiperbolehkan].
  ///
  /// Peran `petugas` dan `pemohon` dianggap satu peran yang sama, sehingga
  /// daftar yang menyebut salah satu dari keduanya sudah cukup.
  static bool boleh(String? role, Set<String> peranDiperbolehkan) {
    if (role == null) return false;
    if (peranDiperbolehkan.contains(role)) return true;
    if (adalahPemohon(role)) {
      return peranDiperbolehkan.contains(pemohon) ||
          peranDiperbolehkan.contains(petugas);
    }
    return false;
  }

  /// Nama peran untuk ditampilkan. Nilai tak dikenal memakai teks umum
  /// supaya tidak pernah menampilkan `null` di layar.
  static String namaTampil(String? role) => label[role] ?? 'Pengguna';

  /// Normalisasi nilai role dari Firestore.
  ///
  /// Dokumen lama memakai `petugas`; sistem menormalkannya ke `pemohon`
  /// supaya perbandingan peran di seluruh aplikasi konsisten.
  static String normalisasi(String? role) {
    if (role == admin) return admin;
    return pemohon;
  }
}
