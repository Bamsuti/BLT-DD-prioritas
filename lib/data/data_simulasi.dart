import 'package:blt_dd_prioritas/models/calon_penerima.dart';

/// Lima data calon penerima simulasi untuk auto-seed dan mode demo.
///
/// Semua identitas sintetis: bukan NIK, bukan nama warga sebenarnya. Nilai
/// C1–C7 diambil dari data simulasi Minggu 6–7 agar hasil perhitungan tetap
/// dapat dibandingkan dengan laporan minggu sebelumnya.
List<CalonPenerima> daftarCalonAwal() {
  return const [
    CalonPenerima(
      idSimulasi: 'SIM-001',
      namaLabel: 'Calon Simulasi A',
      dusun: 'Dusun Contoh 1',
      catatan: 'Data fiktif untuk demonstrasi.',
      nilai: [5, 4, 4, 4, 3, 4, 5],
    ),
    CalonPenerima(
      idSimulasi: 'SIM-002',
      namaLabel: 'Calon Simulasi B',
      dusun: 'Dusun Contoh 2',
      catatan: 'Data fiktif untuk demonstrasi.',
      nilai: [3, 3, 2, 3, 3, 2, 3],
    ),
    CalonPenerima(
      idSimulasi: 'SIM-003',
      namaLabel: 'Calon Simulasi C',
      dusun: 'Dusun Contoh 1',
      catatan: 'Data fiktif untuk demonstrasi.',
      nilai: [4, 5, 3, 4, 4, 3, 4],
    ),
    CalonPenerima(
      idSimulasi: 'SIM-004',
      namaLabel: 'Calon Simulasi D',
      dusun: 'Dusun Contoh 3',
      catatan: 'Data fiktif untuk demonstrasi.',
      nilai: [2, 2, 2, 2, 2, 2, 2],
    ),
    CalonPenerima(
      idSimulasi: 'SIM-005',
      namaLabel: 'Calon Simulasi E',
      dusun: 'Dusun Contoh 2',
      catatan: 'Data fiktif untuk demonstrasi.',
      nilai: [4, 4, 5, 4, 3, 4, 4],
    ),
  ];
}
