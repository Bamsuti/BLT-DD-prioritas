import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/permintaan_persetujuan.dart';

/// Sebaran jumlah calon per dusun.
///
/// Dipakai Dashboard Bisnis untuk melihat bagaimana sebaran pengajuan
/// penerima bantuan di tiap dusun Desa Riam Berasap Jaya.
class SebaranDusun {
  const SebaranDusun({
    required this.dusun,
    required this.jumlahCalon,
    required this.jumlahLengkap,
  });

  final String dusun;
  final int jumlahCalon;
  final int jumlahLengkap;

  /// Persentase calon di dusun ini yang sudah lengkap dinilai.
  double get persentaseLengkap =>
      jumlahCalon == 0 ? 0 : (jumlahLengkap / jumlahCalon) * 100;
}

/// Empat angka utama (KPI) beserta turunannya untuk Dashboard Bisnis.
///
/// KPI yang dipakai, mengikuti kebutuhan kepala desa saat pertemuan:
/// 1. Total Calon Terdaftar — berapa banyak calon yang tercatat.
/// 2. Kelengkapan Data — berapa persen calon yang sudah dinilai lengkap.
/// 3. Rata-rata Skor Prioritas — titik tengah kualitas data yang masuk.
/// 4. Tingkat Persetujuan — berapa persen permintaan yang disetujui admin.
///
/// Semua perhitungan berada di fungsi murni tanpa widget maupun jaringan,
/// sehingga bisa diuji terpisah dan hasilnya identik di mode demo maupun
/// mode Firebase.
class RingkasanMetrik {
  const RingkasanMetrik({
    required this.totalCalon,
    required this.calonLengkap,
    required this.persentaseKelengkapan,
    required this.rataRataSkor,
    required this.totalPermintaan,
    required this.permintaanDisetujui,
    required this.permintaanDitolak,
    required this.permintaanMenunggu,
    required this.persentasePersetujuan,
    required this.sebaranDusun,
  });

  /// Jumlah seluruh calon yang tercatat.
  final int totalCalon;

  /// Berapa calon yang sudah punya nilai lengkap pada 7 kriteria.
  final int calonLengkap;

  /// Persentase kelengkapan data, 0–100.
  final double persentaseKelengkapan;

  /// Rata-rata skor prioritas dari snapshot terakhir; 0 bila belum ada.
  final double rataRataSkor;

  /// Jumlah seluruh permintaan persetujuan.
  final int totalPermintaan;

  /// Permintaan yang sudah disetujui.
  final int permintaanDisetujui;

  /// Permintaan yang sudah ditolak.
  final int permintaanDitolak;

  /// Permintaan yang masih menunggu keputusan.
  final int permintaanMenunggu;

  /// Persentase permintaan disetujui dari permintaan yang sudah ditinjau.
  ///
  /// Yang ditolak dan disetujui sama-sama dihitung. Permintaan yang masih
  /// menunggu tidak ikut, karena keputusan belum dibuat dan tidak boleh
  /// dianggap sebagai penolakan.
  final double persentasePersetujuan;

  /// Sebaran calon per dusun, urut dari dusun terpopuler.
  final List<SebaranDusun> sebaranDusun;

  /// Benar bila belum ada satu pun permintaan yang ditinjau.
  bool get belumAdaKeputusan => permintaanDisetujui == 0 &&
      permintaanDitolak == 0;

  /// Jumlah permintaan yang sudah ditinjau.
  int get permintaanDitinjau => permintaanDisetujui + permintaanDitolak;
}

/// Kumpulan fungsi perhitungan metrik bisnis.
///
/// Semua fungsi di sini murni: input dan output jelas, tidak ada jam sistem,
/// tidak ada acak, dan tidak membaca jaringan. Karena itu hasil KPI di
/// Dashboard Bisnis bisa dibandingkan langsung dengan nilai yang diharapkan
/// test.
class MetrikBisnis {
  const MetrikBisnis._();

  /// Menghitung seluruh KPI dalam satu kali.
  ///
  /// Parameter [calon] berisi daftar calon, [permintaan] berisi riwayat
  /// persetujuan, dan [hasil] berisi snapshot hasil terakhir (boleh null
  /// bila belum pernah diproses).
  static RingkasanMetrik hitung({
    required List<CalonPenerima> calon,
    required List<PermintaanPersetujuan> permintaan,
    HasilPrioritas? hasil,
  }) {
    final totalCalon = calon.length;
    final calonLengkap = calon.where((c) => c.lengkap).length;
    final persentaseKelengkapan = totalCalon == 0
        ? 0.0
        : (calonLengkap / totalCalon) * 100;

    final disetujui = permintaan
        .where((p) => p.status == StatusPersetujuan.disetujui)
        .length;
    final ditolak = permintaan
        .where((p) => p.status == StatusPersetujuan.ditolak)
        .length;
    final menunggu = permintaan
        .where((p) => p.status == StatusPersetujuan.menunggu)
        .length;
    final ditinjau = disetujui + ditolak;
    final persentasePersetujuan =
        ditinjau == 0 ? 0.0 : (disetujui / ditinjau) * 100;

    return RingkasanMetrik(
      totalCalon: totalCalon,
      calonLengkap: calonLengkap,
      persentaseKelengkapan: persentaseKelengkapan,
      rataRataSkor: rataRataSkor(hasil),
      totalPermintaan: permintaan.length,
      permintaanDisetujui: disetujui,
      permintaanDitolak: ditolak,
      permintaanMenunggu: menunggu,
      persentasePersetujuan: persentasePersetujuan,
      sebaranDusun: sebaranPerDusun(calon),
    );
  }

  /// Rata-rata skor dari snapshot hasil terakhir.
  ///
  /// Mengembalikan 0 bila snapshot belum ada. Peringkat kosong juga
  /// menghasilkan 0, bukan NaN, supaya kartu KPI tidak menampilkan angka
  /// aneh.
  static double rataRataSkor(HasilPrioritas? hasil) {
    if (hasil == null || hasil.peringkat.isEmpty) return 0;
    var total = 0.0;
    for (final p in hasil.peringkat) {
      total += p.skorAkhir;
    }
    return total / hasil.peringkat.length;
  }

  /// Menghitung sebaran calon per dusun.
  ///
  /// Dusun kosong diletakkan pada label "Tanpa dusun" supaya datanya tidak
  /// hilang. Urutan: jumlah calon menurun, lalu nama dusun menaik agar
  /// hasilnya sama di setiap perangkat.
  static List<SebaranDusun> sebaranPerDusun(List<CalonPenerima> calon) {
    final penghitung = <String, List<int>>{};
    for (final c in calon) {
      final kunci = c.dusun.trim().isEmpty ? 'Tanpa dusun' : c.dusun.trim();
      final nilai = penghitung.putIfAbsent(kunci, () => [0, 0]);
      nilai[0] += 1;
      if (c.lengkap) nilai[1] += 1;
    }
    final hasil = [
      for (final entry in penghitung.entries)
        SebaranDusun(
          dusun: entry.key,
          jumlahCalon: entry.value[0],
          jumlahLengkap: entry.value[1],
        ),
    ];
    hasil.sort((a, b) {
      final beda = b.jumlahCalon.compareTo(a.jumlahCalon);
      if (beda != 0) return beda;
      return a.dusun.compareTo(b.dusun);
    });
    return hasil;
  }

  /// Skor tertinggi pada snapshot terakhir; 0 bila belum ada.
  static double skorTertinggi(HasilPrioritas? hasil) {
    if (hasil == null || hasil.peringkat.isEmpty) return 0;
    var tertinggi = hasil.peringkat.first.skorAkhir;
    for (final p in hasil.peringkat) {
      if (p.skorAkhir > tertinggi) tertinggi = p.skorAkhir;
    }
    return tertinggi;
  }

  /// Skor terendah pada snapshot terakhir; 0 bila belum ada.
  ///
  /// Skor terendah penting bagi kepala desa karena menunjukkan caliber
  /// calon paling lemah yang tetap lolos ambang prioritas.
  static double skorTerendah(HasilPrioritas? hasil) {
    if (hasil == null || hasil.peringkat.isEmpty) return 0;
    var terendah = hasil.peringkat.first.skorAkhir;
    for (final p in hasil.peringkat) {
      if (p.skorAkhir < terendah) terendah = p.skorAkhir;
    }
    return terendah;
  }
}
