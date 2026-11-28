/// Tujuh kriteria penilaian calon penerima BLT-DD beserta bobot SAW.
///
/// Bobot di bawah adalah konfigurasi demo yang dipakai sejak Minggu 7 dan
/// belum divalidasi oleh pihak berwenang. Aplikasi hanya menyimpan nilai
/// mentah C1–C7; perhitungan dilakukan di sisi klien agar rumusnya mudah
/// diperiksa dan diuji.
library;

class Criterion {
  const Criterion({
    required this.code,
    required this.name,
    required this.weightPercent,
    required this.description,
    this.nilaiMaks = 5,
    this.pakaiDropdown = true,
  });

  /// Kode field di Firestore: C1 sampai C7 (disimpan sebagai c1..c7).
  final String code;
  final String name;
  final int weightPercent;
  final String description;

  /// Nilai terbesar yang sah. C1, C3–C7 memakai skala ordinal 1–5,
  /// sedangkan C2 adalah jumlah tanggungan sehingga mencapai 15.
  final int nilaiMaks;

  /// C2 diisi sebagai angka bebas; kriteria lain dipilih dari dropdown.
  final bool pakaiDropdown;

  /// Nama field pada dokumen Firestore, mis. C3 -> c3.
  String get field => code.toLowerCase();
}

const criteria = <Criterion>[
  Criterion(
    code: 'C1',
    name: 'Penghasilan keluarga',
    weightPercent: 20,
    description: 'Nilai tinggi berarti penghasilan keluarga relatif lebih rendah.',
  ),
  Criterion(
    code: 'C2',
    name: 'Jumlah tanggungan',
    weightPercent: 15,
    description: 'Banyaknya anggota keluarga yang ditanggung (1–15 orang).',
    nilaiMaks: 15,
    pakaiDropdown: false,
  ),
  Criterion(
    code: 'C3',
    name: 'Kondisi dinding',
    weightPercent: 15,
    description: 'Nilai tinggi berarti kondisi dinding lebih rentan.',
  ),
  Criterion(
    code: 'C4',
    name: 'Kondisi lantai',
    weightPercent: 15,
    description: 'Nilai tinggi berarti kondisi lantai lebih rentan.',
  ),
  Criterion(
    code: 'C5',
    name: 'Akses air bersih',
    weightPercent: 10,
    description: 'Nilai tinggi berarti akses air bersih lebih terbatas.',
  ),
  Criterion(
    code: 'C6',
    name: 'Sumber penerangan',
    weightPercent: 10,
    description: 'Nilai tinggi berarti sumber penerangan lebih terbatas.',
  ),
  Criterion(
    code: 'C7',
    name: 'Tabungan keluarga',
    weightPercent: 15,
    description: 'Nilai tinggi berarti kemampuan menyimpan uang lebih rendah.',
  ),
];

/// Total bobot demo. Harus 100% agar skor mudah dibaca.
int get totalWeightPercent =>
    criteria.fold<int>(0, (total, criterion) => total + criterion.weightPercent);

/// Skala terbesar untuk kriteria ordinal (semua kecuali C2).
const int maxCriterionScore = 5;

/// Mencari definisi kriteria berdasarkan kodenya, mis. 'C4'.
Criterion kriteriaUntuk(String code) =>
    criteria.firstWhere((item) => item.code == code, orElse: () => criteria.first);

/// Batas atas nilai untuk sebuah kode kriteria.
int batasNilai(String code) => kriteriaUntuk(code).nilaiMaks;

/// Label tingkat kerentanan untuk skala 1–5.
String labelTingkat(int nilai) {
  switch (nilai) {
    case 1:
      return 'Sangat rendah';
    case 2:
      return 'Rendah';
    case 3:
      return 'Sedang';
    case 4:
      return 'Tinggi';
    default:
      return 'Sangat tinggi';
  }
}
