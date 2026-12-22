import 'package:blt_dd_prioritas/models/calon_penerima.dart';

/// Status Filters untuk data calon penerima (Minggu 13).
///
/// Modul Minggu 13 memakai contoh reservasi dengan status Menunggu, Disetujui,
/// dan Ditolak. Pada aplikasi BLT-DD Prioritas, status yang relevan bagi
/// petugas adalah tahap pekerjaan terhadap sebuah calon:
///
/// * [statusPerlu] — nilai tujuh kriteria belum lengkap, perlu dinilai.
/// * [statusSiap] — ketujuh kriteria sudah lengkap, siap diproses.
/// * [statusBerhasil] — sudah termasuk dalam snapshot hasil prioritas terakhir.
///
/// Ketiga status dihitung dari satu daftar calon, tidak dari langganan
/// terpisah. Dengan begitu angka pada chip dan ringkasan Beranda selalu
/// konsisten dengan isi daftar yang sedang dibaca pengguna.
const String statusSemua = 'Semua';

const String statusPerlu = 'Perlu Dinilai';
const String statusSiap = 'Siap Diproses';
const String statusBerhasil = 'Sudah Jadi Prioritas';

/// Urutan status untuk tampilan chip dan ringkasan.
const List<String> statusTersedia = [
  statusPerlu,
  statusSiap,
  statusBerhasil,
];

/// Menyihkan spasi berlebih dan menyeragamkan huruf besar-kecil.
///
/// Tanpa ini, mengetik "  sim  " tidak akan menemukan "Sim-001" dan huruf
/// besar pada nama calon tidak akan cocok dengan kata kunci huruf kecil.
String normalisasiKataKunci(String teks) {
  return teks.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
}

/// Status yang dimiliki satu calon pada kondisi tertentu.
///
/// [idSudahDiproses] berisi ID simulasi calon yang sudah masuk snapshot
/// hasil prioritas terakhir.
String statusCalon(
  CalonPenerima calon, {
  Set<String> idSudahDiproses = const {},
}) {
  if (idSudahDiproses.contains(calon.idSimulasi)) return statusBerhasil;
  return calon.lengkap ? statusSiap : statusPerlu;
}

/// Mencocokkan satu calon dengan kata kunci.
///
/// Pencarian dipakai pada empat field: nama/label calon, dusun, catatan, dan
/// ID simulasi. Empat field dipilih karena itulah yang paling sering dicari
/// petugas saat mencari: "SIM-001" untuk menemukan satu dokumen tertentu, atau
/// "Dusun 3" untuk memeriksa satu kelompok sekaligus.
bool cocokKataKunci(CalonPenerima calon, String kunci) {
  if (kunci.isEmpty) return true;
  final fields = [
    calon.namaLabel,
    calon.dusun,
    calon.catatan,
    calon.idSimulasi,
  ];
  for (final f in fields) {
    if (normalisasiKataKunci(f).contains(kunci)) return true;
  }
  return false;
}

/// Menyaring daftar calon berdasarkan kata kunci dan status.
///
/// Fungsi murni: ia tidak menyentuh widget maupun jaringan, sehingga bisa
/// diuji tanpa Firebase dan bisa dipakai ulang di halaman lain.
///
/// Penyaringan dilakukan di Dart, bukan sebagai query Firestore. Alasannya:
/// data yang dimuat satu petugas masih kecil, jadi menyaring di memori
/// instan dan tidak menghabiskan kuota baca.
///
/// Kata kunci dan status digabung: satu calon hanya ditampilkan bila
/// cocok pada keduanya. Bila [status] adalah [statusSemua], status tidak
/// membatasi hasil.
List<CalonPenerima> saringCalon(
  List<CalonPenerima> daftar, {
  String kataKunci = '',
  String status = statusSemua,
  Set<String> idSudahDiproses = const {},
}) {
  final kunci = normalisasiKataKunci(kataKunci);
  final pakaiStatus = status != statusSemua && status.isNotEmpty;
  return daftar.where((calon) {
    if (pakaiStatus &&
        statusCalon(calon, idSudahDiproses: idSudahDiproses) != status) {
      return false;
    }
    return cocokKataKunci(calon, kunci);
  }).toList();
}

/// Menghitung jumlah calon per status.
///
/// Penting: jumlah dihitung dari **daftar lengkap**, bukan dari hasil
/// penyaringan. Kalau chip ikut menyaring, angka pada chip ikut berubah
/// setiap kali pengguna mengetik — sehingga pengguna tidak bisa melihat
/// komposisi data aslinya.
Map<String, int> hitungStatus(
  List<CalonPenerima> daftar, {
  Set<String> idSudahDiproses = const {},
}) {
  final hasil = <String, int>{
    for (final s in statusTersedia) s: 0,
  };
  for (final calon in daftar) {
    final s = statusCalon(calon, idSudahDiproses: idSudahDiproses);
    hasil[s] = (hasil[s] ?? 0) + 1;
  }
  hasil['total'] = daftar.length;
  return hasil;
}

/// Kumpulan ID simulasi yang sudah masuk snapshot hasil prioritas terakhir.
///
/// Disimpan sebagai himpunan supaya pengecekan status hanya butuh satu
/// operasi per calon, bukan pemindaian seluruh peringkat.
Set<String> idTersusunDalamHasil(Iterable<String> idSimulasi) {
  return idSimulasi.toSet();
}

/// Apakah pengguna sedang memakai pencarian atau filter.
///
/// Dipakai untuk membedakan dua keadaan kosong yang berbeda artinya:
/// "belum ada data" dan "data ada tapi tidak cocok". Tanpa pemeriksa ini
/// pengguna mengira datanya hilang padahal ada tetapi tidak(termasuk) cocok.
bool filterAktif(String kataKunci, String status) {
  return kataKunci.trim().isNotEmpty ||
      (status.isNotEmpty && status != statusSemua);
}
