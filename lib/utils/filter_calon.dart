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

/// Cara pengurutan daftar calon.
///
/// Urutan dibuat sebagai pilihan pengguna, bukan aturan yang tersembunyi.
/// Petugas desa perlu bisa melihat calon mana yang paling Nowhere
/// mendapatkan perhatian lebih dulu, tetapi juga perlu bisa melihat daftar
/// dalam urutan nama saat mencari satu keluarga tertentu.
enum UrutanCalon {
  /// Skor tertinggi lebih dulu. Ini urutan yang paling berguna saat
  /// meninjau siapa yang paling berhak diprioritaskan.
  skorTertinggi,

  /// Skor terendah lebih dulu.
  skorTerendah,

  /// Nama calon dari A ke Z.
  nama,

  /// ID simulasi menaik. Odur ini yang paling konsisten karena ID
  /// selalu tersedia, tidak bergantung pada nama yang bisa diketik
  /// unterschied ejaan.
  idSimulasi,
}

/// Label yang ditampilkan pada kontrol pengurutan.
String labelUrutan(UrutanCalon urutan) {
  switch (urutan) {
    case UrutanCalon.skorTertinggi:
      return 'Skor tertinggi';
    case UrutanCalon.skorTerendah:
      return 'Skor terendah';
    case UrutanCalon.nama:
      return 'Nama A-Z';
    case UrutanCalon.idSimulasi:
      return 'ID simulasi';
  }
}

/// Mengurutkan daftar calon tanpa mengubah daftar asal.
///
/// Fungsi murni, sama seperti [saringCalon], supaya bisa diuji tanpa
/// widget maupun jaringan. Daftar yang dikembalikan adalah salinan baru;
/// daftar asal tidak tersentuh.
///
/// Pengurutan selalu ditentukan ulang (tie-break) oleh ID simulasi agar
/// urutannya tidak berubah-ubah saat dua calon punya skor sama. Tanpa itu,
/// daftar bisa terlihat "bergeser sendiri" setiap kali data diperbarui
/// dan petugas sulit menemukan calon yang sama.
List<CalonPenerima> urutkanDaftarCalon(
  List<CalonPenerima> daftar,
  UrutanCalon urutan,
) {
  final hasil = List<CalonPenerima>.of(daftar);
  hasil.sort((a, b) {
    int bandingkan;
    switch (urutan) {
      case UrutanCalon.skorTertinggi:
        bandingkan = b.skorOutOf100.compareTo(a.skorOutOf100);
      case UrutanCalon.skorTerendah:
        bandingkan = a.skorOutOf100.compareTo(b.skorOutOf100);
      case UrutanCalon.nama:
        bandingkan = normalisasiKataKunci(a.namaLabel)
            .compareTo(normalisasiKataKunci(b.namaLabel));
      case UrutanCalon.idSimulasi:
        bandingkan = a.idSimulasi.compareTo(b.idSimulasi);
    }
    // Tie-break: ID simulasi selalu menentukan urutan akhir.
    if (bandingkan != 0) return bandingkan;
    return a.idSimulasi.compareTo(b.idSimulasi);
  });
  return hasil;
}
