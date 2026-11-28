import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/kriteria.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';

/// Halaman beranda: sapaan petugas, ringkasan data, dan prioritas tertinggi.
///
/// Tiga sumber data dibaca dari stream yang sama dengan halaman lain:
/// profil (untuk sapaan), daftar calon, dan snapshot hasil terbaru.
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
    return StreamBuilder<Pengguna?>(
      stream: penggunaStream,
      builder: (context, snapPengguna) {
        return StreamBuilder<List<CalonPenerima>>(
          stream: calonStream,
          builder: (context, snapCalon) {
            return StreamBuilder<HasilPrioritas?>(
              stream: hasilStream,
              builder: (context, snapHasil) {
                final galat = snapPengguna.error ?? snapCalon.error ?? snapHasil.error;
                if (galat != null) {
                  return KeadaanKosong(
                    ikon: Icons.cloud_off_outlined,
                    pesan: pesanKesalahanFirestore(galat),
                  );
                }
                if (snapCalon.connectionState == ConnectionState.waiting &&
                    !snapCalon.hasData) {
                  return const MemuatData();
                }
                return _isi(
                  context,
                  pengguna: snapPengguna.data,
                  calon: snapCalon.data ?? const [],
                  hasil: snapHasil.data,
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

    return ListView(
      padding: const EdgeInsets.all(24),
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
          'Ringkasan pengelolaan calon penerima. Semua angka di bawah dibaca '
          'langsung dari Cloud Firestore, jadi ikut berubah saat petugas lain '
          'menambah data.',
          style: TextStyle(color: AppColors.muted, height: 1.5),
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
        const SizedBox(height: 24),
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
    );
  }
}
