import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/kriteria.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/utils/filter_calon.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';
import 'package:blt_dd_prioritas/widgets/lebar_konten.dart';

/// Halaman beranda: sapaan petugas, ringkasan data, dan prioritas tertinggi.
///
/// Tiga sumber data dibaca dari stream yang sama dengan halaman lain:
/// profil (untuk sapaan), daftar calon, dan snapshot hasil terbaru.
///
/// Minggu 13 menambahkan ringkasan jumlah per status. Angka itu dihitung
/// dari daftar calon yang sama, bukan dari langganan tambahan, sehingga
/// angka ringkasan selalu cocok dengan isi daftar pada halaman Data Calon.
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.penggunaStream,
    required this.calonStream,
    required this.hasilStream,
    required this.onNavigate,
  });

  final Stream<Pengguna?> penggunaStream;
  final Stream<List<CalonPenerima>> calonStream;
  final Stream<HasilPrioritas?> hasilStream;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    return PanelAliran<Pengguna?>(
      stream: penggunaStream,
      builder: (context, pengguna) {
        return PanelAliran<List<CalonPenerima>>(
          stream: calonStream,
          builder: (context, calon) {
            return PanelAliran<HasilPrioritas?>(
              stream: hasilStream,
              builder: (context, hasil) {
                return _isi(
                  context,
                  pengguna: pengguna,
                  calon: calon ?? const [],
                  hasil: hasil,
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _isi(
    BuildContext context, {
    required Pengguna? pengguna,
    required List<CalonPenerima> calon,
    required HasilPrioritas? hasil,
  }) {
    final sapaan = pengguna?.namaPanggilan;
    final lengkap = calon.where((c) => c.lengkap).length;
    final idDiproses = idTersusunDalamHasil(
      hasil?.peringkat.map((item) => item.idSimulasi) ?? const <String>[],
    );
    final jumlah = hitungStatus(calon, idSudahDiproses: idDiproses);

    return LebarKonten(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/lambang-desa-riam-berasap-jaya.png',
                width: 88,
                height: 88,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sapaan == null || sapaan.isEmpty
                          ? 'Ringkasan pengelolaan calon penerima'
                          : 'Halo, $sapaan',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Ringkasan pengelolaan calon penerima. Semua angka di '
                      'bawah dibaca langsung dari Cloud Firestore, jadi ikut '
                      'berubah saat petugas lain menambah data.',
                      style: TextStyle(color: AppColors.muted, height: 1.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 720;
              final cardWidth =
                  wide ? (constraints.maxWidth - 28) / 3 : constraints.maxWidth;
              final cards = [
                SummaryCard(
                  icon: Icons.people_alt_outlined,
                  label: 'Data calon',
                  value: '${calon.length}',
                  caption: lengkap == calon.length
                      ? 'Semua nilai sudah lengkap'
                      : '$lengkap lengkap, ${calon.length - lengkap} belum',
                  onTap: () => onNavigate(1),
                ),
                SummaryCard(
                  icon: Icons.fact_check_outlined,
                  label: 'Kriteria',
                  value: '${criteria.length}',
                  caption: 'Total bobot $totalWeightPercent%',
                  onTap: () => onNavigate(2),
                ),
                SummaryCard(
                  icon: Icons.leaderboard_outlined,
                  label: 'Hasil prioritas',
                  value: hasil == null ? '—' : '${hasil.jumlahCalon}',
                  caption: hasil == null
                      ? 'Belum pernah diproses'
                      : 'Snapshot periode ${hasil.periode}',
                  onTap: () => onNavigate(3),
                ),
              ];
              return Wrap(
                spacing: 14,
                runSpacing: 14,
                children: [
                  for (final card in cards)
                    SizedBox(width: cardWidth, child: card),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Ringkasan status calon',
            trailing: TextButton(
              onPressed: () => onNavigate(1),
              child: const Text('Lihat daftar'),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total ${jumlah['total'] ?? 0} calon. Angka dihitung dari '
                  'daftar calon yang sama dengan halaman Data Calon, sehingga '
                  'selalu cocok dengan isi daftar.',
                  style: const TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: [
                    _kartuStatus(
                      label: statusPerlu,
                      nilai: jumlah[statusPerlu] ?? 0,
                      ikon: Icons.pending_outlined,
                    ),
                    _kartuStatus(
                      label: statusSiap,
                      nilai: jumlah[statusSiap] ?? 0,
                      ikon: Icons.task_alt_outlined,
                    ),
                    _kartuStatus(
                      label: statusBerhasil,
                      nilai: jumlah[statusBerhasil] ?? 0,
                      ikon: Icons.verified_outlined,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Prioritas tertinggi',
            trailing: TextButton(
              onPressed: () => onNavigate(3),
              child: const Text('Lihat semua'),
            ),
            child: hasil == null || hasil.peringkat.isEmpty
                ? const Text(
                    'Belum ada hasil. Buka halaman Penilaian lalu tekan '
                    'Proses Prioritas untuk membuat snapshot pertama.',
                  )
                : Column(
                    children: [
                      for (final item in hasil.peringkat.take(3))
                        CalonRankTile(
                          rank: item.peringkat,
                          nama: item.namaLabel,
                          kode: item.idSimulasi,
                          dusun: item.dusun,
                          skor: item.skorAkhir,
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 16),
          const SectionCard(
            title: 'Pintasan',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('• Data Calon: tambah, ubah, dan hapus data simulasi.'),
                SizedBox(height: 6),
                Text('• Penilaian: isi nilai tujuh kriteria lalu jalankan Proses Prioritas.'),
                SizedBox(height: 6),
                Text('• Hasil Prioritas: baca snapshot peringkat terakhir.'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const InfoBanner(
            text:
                'Data ini hanya simulasi. Skor dan bobot perlu disepakati serta '
                'divalidasi oleh pihak berwenang sebelum dipakai untuk keputusan '
                'nyata.',
          ),
        ],
      ),
    );
  }

  /// Kartu kecil untuk satu angka ringkasan status.
  Widget _kartuStatus({
    required String label,
    required int nilai,
    required IconData ikon,
  }) {
    return Container(
      width: 210,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(ikon, color: AppColors.maroon, size: 22),
          const SizedBox(width: 10),
          // Expanded dipakai agar label yang panjang membungkus ke baris
          // berikutnya, bukan meluber keluar kartu.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$nilai',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                Text(
                  label,
                  softWrap: true,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
