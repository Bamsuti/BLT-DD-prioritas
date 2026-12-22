import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/permintaan_persetujuan.dart';
import 'package:blt_dd_prioritas/utils/metrik_bisnis.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';
import 'package:blt_dd_prioritas/widgets/lebar_konten.dart';

/// Dashboard Bisnis untuk Admin Desa.
///
/// Halaman ini menjawab empat pertanyaan yang selalu diajukan kepala desa
/// saat rapat:
/// 1. Berapa banyak calon yang sudah tercatat?
/// 2. Berapa persen datanya sudah lengkap dinilai?
/// 3. Seberapa tinggi rata-rata skor prioritasnya?
/// 4. Berapa persen permintaan yang disetujui?
///
/// Angka dihitung oleh [MetrikBisnis], fungsi murni yang bisa diuji tanpa
/// widget. Halaman ini hanya menampilkannya.
class DashboardBisnisPage extends StatelessWidget {
  const DashboardBisnisPage({
    super.key,
    required this.calonStream,
    required this.permintaanStream,
    required this.hasilStream,
  });

  final Stream<List<CalonPenerima>> calonStream;
  final Stream<List<PermintaanPersetujuan>> permintaanStream;
  final Stream<HasilPrioritas?> hasilStream;

  @override
  Widget build(BuildContext context) {
    return LebarKonten(
      child: StreamBuilder<List<CalonPenerima>>(
        stream: calonStream,
        builder: (context, snapCalon) {
          return StreamBuilder<List<PermintaanPersetujuan>>(
            stream: permintaanStream,
            builder: (context, snapPermintaan) {
              return StreamBuilder<HasilPrioritas?>(
                stream: hasilStream,
                builder: (context, snapHasil) {
                  final galat = snapCalon.hasError
                      ? snapCalon.error
                      : (snapPermintaan.hasError
                          ? snapPermintaan.error
                          : (snapHasil.hasError ? snapHasil.error : null));
                  if (galat != null) {
                    return const KeadaanKosong(
                      ikon: Icons.cloud_off_outlined,
                      pesan: 'Data dashboard belum dapat dimuat. '
                          'Periksa koneksi internet lalu coba lagi.',
                    );
                  }
                  final memuat = (snapCalon.connectionState ==
                              ConnectionState.waiting &&
                          !snapCalon.hasData) ||
                      (snapPermintaan.connectionState ==
                              ConnectionState.waiting &&
                          !snapPermintaan.hasData) ||
                      (snapHasil.connectionState == ConnectionState.waiting &&
                          !snapHasil.hasData);
                  if (memuat) return const MemuatData();

                  final metrik = MetrikBisnis.hitung(
                    calon: snapCalon.data ?? const [],
                    permintaan: snapPermintaan.data ?? const [],
                    hasil: snapHasil.data,
                  );
                  return _IsiDashboard(metrik: metrik, hasil: snapHasil.data);
                },
              );
            },
          );
        },
      ),
    );
  }
}

/// Isi dashboard: kartu KPI dan sebaran per dusun.
class _IsiDashboard extends StatelessWidget {
  const _IsiDashboard({required this.metrik, this.hasil});

  final RingkasanMetrik metrik;
  final HasilPrioritas? hasil;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Ringkasan Kinerja Desa',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Empat angka utama beserta sebaran pengajuan di tiap dusun. '
          'Sumber data: Desa Riam Berasap Jaya, Kayong Utara.',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            // Dua kolom saat ruang cukup, satu kolom saat sempit. Lebar
            // ambangnya 560 piksel supaya kartu KPI tidak tergesa.
            final duaKolom = constraints.maxWidth >= 560;
            final kartu = _kartuKpi();
            if (!duaKolom) {
              return Column(
                children: [
                  for (final k in kartu) ...[
                    k,
                    const SizedBox(height: 12),
                  ],
                ],
              );
            }
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final k in kartu) SizedBox(width: (constraints.maxWidth - 12) / 2, child: k),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        SectionCard(
          title: 'Sebaran Calon per Dusun',
          trailing: Text(
            '${metrik.sebaranDusun.length} dusun',
            style: const TextStyle(color: AppColors.muted),
          ),
          child: _SebaranDusun(sebaran: metrik.sebaranDusun),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Rentang Skor Prioritas',
          child: _RentangSkor(metrik: metrik, hasil: hasil),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  /// Empat kartu KPI.
  List<Widget> _kartuKpi() {
    return [
      _KpiCard(
        key: const Key('kpi-total-calon'),
        ikon: Icons.people_alt_outlined,
        label: 'Total Calon Terdaftar',
        nilai: '${metrik.totalCalon}',
        keterangan: 'calon masuk daftar calon',
      ),
      _KpiCard(
        key: const Key('kpi-kelengkapan'),
        ikon: Icons.checklist_rtl,
        label: 'Kelengkapan Data',
        nilai: '${metrik.persentaseKelengkapan.toStringAsFixed(0)}%',
        keterangan: '${metrik.calonLengkap} dari ${metrik.totalCalon} calon '
            'sudah dinilai lengkap',
      ),
      _KpiCard(
        key: const Key('kpi-rata-skor'),
        ikon: Icons.insights_outlined,
        label: 'Rata-rata Skor Prioritas',
        nilai: metrik.rataRataSkor.toStringAsFixed(1),
        keterangan: 'dari snapshot hasil terakhir',
      ),
      _KpiCard(
        key: const Key('kpi-persetujuan'),
        ikon: Icons.how_to_reg_outlined,
        label: 'Tingkat Persetujuan',
        nilai: '${metrik.persentasePersetujuan.toStringAsFixed(0)}%',
        keterangan: '${metrik.permintaanDisetujui} disetujui, '
            '${metrik.permintaanDitolak} ditolak, '
            '${metrik.permintaanMenunggu} menunggu',
      ),
    ];
  }
}

/// Satu kartu KPI.
class _KpiCard extends StatelessWidget {
  const _KpiCard({
    super.key,
    required this.ikon,
    required this.label,
    required this.nilai,
    required this.keterangan,
  });

  final IconData ikon;
  final String label;
  final String nilai;
  final String keterangan;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.maroon.withValues(alpha: .08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(ikon, color: AppColors.maroon, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              nilai,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              keterangan,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tabel sebaran calon per dusun.
class _SebaranDusun extends StatelessWidget {
  const _SebaranDusun({required this.sebaran});

  final List<SebaranDusun> sebaran;

  @override
  Widget build(BuildContext context) {
    if (sebaran.isEmpty) {
      return const KeadaanKosong(
        ikon: Icons.map_outlined,
        pesan: 'Belum ada data calon, sehingga sebaran dusun belum ada.',
      );
    }
    return Column(
      children: [
        for (final s in sebaran)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        s.dusun,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${s.jumlahLengkap}/${s.jumlahCalon} lengkap '
                      '(${s.persentaseLengkap.toStringAsFixed(0)}%)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: s.persentaseLengkap / 100,
                    minHeight: 8,
                    backgroundColor: AppColors.border,
                    color: AppColors.maroon,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Rentang skor tertinggi dan terendah pada snapshot terakhir.
class _RentangSkor extends StatelessWidget {
  const _RentangSkor({required this.metrik, this.hasil});

  final RingkasanMetrik metrik;
  final HasilPrioritas? hasil;

  @override
  Widget build(BuildContext context) {
    if (hasil == null || hasil!.peringkat.isEmpty) {
      return const KeadaanKosong(
        ikon: Icons.leaderboard_outlined,
        pesan: 'Belum ada snapshot hasil, sehingga rentang skor belum '
            'tersedia. Jalankan Proses Prioritas terlebih dahulu.',
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _baris('Periode', hasil!.periode),
        _baris('Jumlah calon', '${hasil!.jumlahCalon}'),
        _baris('Skor tertinggi',
            MetrikBisnis.skorTertinggi(hasil!).toStringAsFixed(1)),
        _baris('Skor terendah',
            MetrikBisnis.skorTerendah(hasil!).toStringAsFixed(1)),
        _baris('Rata-rata', metrik.rataRataSkor.toStringAsFixed(1)),
      ],
    );
  }

  Widget _baris(String label, String nilai) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(
              child: Text(label, style: const TextStyle(color: AppColors.muted)),
            ),
            Text(
              nilai,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      );
}
