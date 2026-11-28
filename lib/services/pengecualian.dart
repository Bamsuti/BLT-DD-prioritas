/// Pengecualian yang dilempar lapisan layanan.
///
/// Dipisahkan dari [FirebaseException] supaya halaman dapat menampilkan pesan
/// berbahasa manusia tanpa harus tahu implementasi penyimpanannya.
library;

/// ID simulasi sudah dipakai calon lain.
class DataGandaException implements Exception {
  const DataGandaException(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

/// Proses prioritas tidak dapat dijalankan (data kosong atau belum lengkap).
class ProsesPrioritasException implements Exception {
  const ProsesPrioritasException(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}

/// Operasi ubah atau hapus ditolak oleh aturan bisnis.
class OperasiDitolakException implements Exception {
  const OperasiDitolakException(this.pesan);
  final String pesan;
  @override
  String toString() => pesan;
}
