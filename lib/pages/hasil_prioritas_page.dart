import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';
import 'package:blt_dd_prioritas/utils/tautan_web.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';

/// Halaman hasil prioritas.
///
/// Yang dibaca adalah **snapshot** terakhir di `hasil_prioritas`, bukan hasil
/// hitung ulang dari data calon. Ini disengaja: peringkat yang sudah pernah
/// dilaporkan tidak boleh berubah diam-diam ketika nilai calon diperbaiki
/// belakangan. Untuk memperbarui, petugas menekan Proses Prioritas lagi dan
/// snapshot lama tetap tersimpan sebagai riwayat.
class ResultsPage extends StatelessWidget {
  const ResultsPage({super.key, required this.hasilStream});

  final Stream<HasilPrioritas?> hasilStream;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<HasilPrioritas?>(
      stream: hasilStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return KeadaanKosong(
            ikon: Icons.cloud_off_outlined,
            pesan: pesanKesalahanFirestore(snapshot.error!),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const MemuatData();
        }
        final hasil = snapshot.data;
        if (hasil == null) {
          return const KeadaanKosong(
            ikon: Icons.leaderboard_outlined,
            pesan: 'Belum ada hasil. Jalankan Proses Prioritas pada halaman '
                'Penilaian untuk membuat snapshot pertama.',
          );
        }
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Hasil prioritas',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Snapshot periode ${hasil.periode} · ${hasil.jumlahCalon} calon · '
              'metode ${hasil.metode}',
              style: const TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            SectionCard(
              title: 'Peringkat calon',
              child: Column(
                children: [
                  for (final item in hasil.peringkat)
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
            SectionCard(
              title: 'Katalog publik',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hasil periode ini ikut diterbitkan ke katalog publik, '
                    'yaitu halaman yang bisa dibuka siapa saja tanpa masuk. '
                    'Data kerja petugas tetap privat.',
                    style: TextStyle(color: AppColors.muted, height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    key: const Key('buka-katalog-publik'),
                    onPressed: () async {
                      final pesan = await bukaHalamanWeb(HalamanWeb.katalog);
                      if (pesan != null && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(pesan)),
                        );
                      }
                    },
                    icon: const Icon(Icons.public_outlined),
                    label: const Text('Lihat katalog publik'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const SectionCard(
              title: 'Cara skor dihitung',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('r = nilai kriteria ÷ batas kriteria'),
                  SizedBox(height: 4),
                  Text('V = Σ (bobot × r) untuk tujuh kriteria'),
                  SizedBox(height: 4),
                  Text('Skor akhir = V × 100'),
                  SizedBox(height: 10),
                  Text(
                    'Batas kriteria adalah 5, kecuali C2 (jumlah tanggungan) '
                    'yang batasnya 15. Tanpa pembagi berbeda, nilai C2 akan '
                    'melampaui 1 dan skor akhir bisa melewati 100.',
                    style: TextStyle(
                      color: AppColors.muted,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const InfoBanner(
              text:
                  'Hasil ini bukan keputusan penetapan penerima. Skor tidak '
                  'menggantikan verifikasi lapangan maupun musyawarah desa.',
            ),
          ],
        );
      },
    );
  }
}
