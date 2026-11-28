/// Pembacaan nilai waktu dari dokumen Firestore.
library;

/// Mengubah nilai field waktu menjadi [DateTime] dengan aman.
///
/// Firestore memberi [Timestamp] saat data dibaca dari server, tapi ada tiga
/// kemungkinan lain yang harus diterima: null (dokumen baru yang cap waktunya
/// belum turun), [DateTime] (hasil konversi manual atau data uji), dan
/// [FieldValue] (peta yang belum pernah dikirim ke server). Mengembalikan
/// null untuk semua yang tidak dikenali jauh lebih aman daripada melempar
/// galat di tengah pembacaan daftar.
DateTime? keTanggal(Object? nilai) {
  if (nilai == null) return null;
  if (nilai is DateTime) return nilai;
  try {
    // Timestamp punya toDate(); dicek lewat dynamic agar model tidak perlu
    // mengimpor cloud_firestore hanya untuk satu konversi.
    final dinamis = nilai as dynamic;
    final hasil = dinamis.toDate();
    if (hasil is DateTime) return hasil;
  } catch (_) {
    // Bukan Timestamp; jatuh ke null di bawah.
  }
  return null;
}
