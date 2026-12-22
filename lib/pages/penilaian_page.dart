import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/kriteria.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';

/// Halaman penilaian & prioritas.
///
/// Isinya tiga hal: daftar kriteria beserta bobotnya, nilai tiap calon, dan
/// tombol Proses Prioritas. Tombol itu yang mengubah data calon menjadi
/// snapshot peringkat di collection `hasil_prioritas`.
class AssessmentPage extends StatelessWidget {
  const AssessmentPage({
    super.key,
    required this.calonStream,
    required this.sedangProses,
    required this.onAdd,
    required this.onEdit,
    required this.onProses,
    required this.onShowResults,
    required this.onAjukanPersetujuan,
    required this.sedangMengaju,
  });

  final Stream<List<CalonPenerima>> calonStream;
  final bool sedangProses;
  final VoidCallback onAdd;
  final ValueChanged<CalonPenerima> onEdit;
  final VoidCallback onProses;
  final VoidCallback onShowResults;

  /// Mengajukan persetujuan proses untuk satu calon yang nilainya lengkap.
  final ValueChanged<CalonPenerima> onAjukanPersetujuan;

  /// True saat sedang mengirim permintaan persetujuan.
  final bool sedangMengaju;

  @override
  Widget build(BuildContext context) {
    return PanelAliran<List<CalonPenerima>>(
      stream: calonStream,
      builder: (context, data) {
        final daftar = data ?? const <CalonPenerima>[];
        final belumLengkap = daftar.where((c) => !c.lengkap).length;
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Penilaian & prioritas',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Skor dihitung dengan SAW dari tujuh kriteria berbobot. Bobot di '
              'bawah hanya contoh dan bukan ketentuan resmi BLT-DD.',
              style: TextStyle(color: AppColors.muted, height: 1.5),
            ),
            const SizedBox(height: 20),
            SectionCard(
              title: 'Kriteria dan bobot demo',
              child: Column(
                children: [
                  for (final kriteria in criteria)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 34,
                            child: Text(
                              kriteria.code,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.maroon,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  kriteria.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '${kriteria.description} Skala 1–${kriteria.nilaiMaks}.',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${kriteria.weightPercent}%',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.maroon,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const Divider(),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Total bobot',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        '$totalWeightPercent%',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: AppColors.maroon,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionCard(
              title: 'Nilai calon',
              trailing: TextButton.icon(
                key: const Key('add-from-assessment'),
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah'),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (daftar.isEmpty)
                    const Text(
                      'Belum ada calon. Tambahkan data terlebih dahulu.',
                    )
                  else
                    for (final calon in daftar)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _BarisCalon(
                          calon: calon,
                          sedangMengaju: sedangMengaju,
                          onEdit: () => onEdit(calon),
                          onAjukan: () => onAjukanPersetujuan(calon),
                        ),
                      ),
                  const SizedBox(height: 16),
                  if (belumLengkap > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        '$belumLengkap calon masih punya nilai kosong. Proses '
                        'Prioritas akan menolak sampai semuanya terisi.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.warning,
                        ),
                      ),
                    ),
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        key: const Key('proses-prioritas'),
                        onPressed: (daftar.isEmpty || sedangProses)
                            ? null
                            : onProses,
                        icon: sedangProses
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.calculate_outlined),
                        label: Text(
                          sedangProses ? 'Memproses...' : 'Proses Prioritas',
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: onShowResults,
                        icon: const Icon(Icons.leaderboard_outlined),
                        label: const Text('Lihat hasil prioritas'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const InfoBanner(
              text:
                  'Rumus SAW: r = nilai ÷ batas kriteria, lalu V = Σ (bobot × r) '
                  'dan skor akhir = V × 100. Batas C2 adalah 15 karena berupa '
                  'jumlah tanggungan; kriteria lain 5. Urutan ini hanya '
                  'demonstrasi teknis — keputusan nyata tetap lewat verifikasi '
                  'dan musyawarah desa.',
            ),
          ],
        );
      },
    );
  }
}

/// Satu baris daftar calon pada halaman penilaian.
///
/// Baris ini sengaja bukan `ListTile`. pada layar ponsel 390
/// piksel, dua tombol di bagian kanan membuat baris melebihi lebar dan
/// Flutter menampilkan peringatan "Trailing widget consumes the entire tile
/// width". Dengan menaruh tombol pada baris sendiri di bawah nama, isi
/// baris otomatis turun ke bawah saat ruang tidak cukup.
class _BarisCalon extends StatelessWidget {
  const _BarisCalon({
    required this.calon,
    required this.sedangMengaju,
    required this.onEdit,
    required this.onAjukan,
  });

  final CalonPenerima calon;
  final bool sedangMengaju;
  final VoidCallback onEdit;
  final VoidCallback onAjukan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: AppColors.maroon.withValues(alpha: .08),
              foregroundColor: AppColors.maroon,
              child: const Icon(Icons.person_outline),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${calon.idSimulasi} — ${calon.namaLabel}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    calon.lengkap
                        ? calon.dusun
                        : '${calon.dusun} · nilai belum lengkap',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              calon.skorOutOf100.toStringAsFixed(1),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.maroon,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            OutlinedButton(
              onPressed: onEdit,
              child: const Text('Isi nilai'),
            ),
            if (calon.lengkap)
              OutlinedButton.icon(
                key: Key('ajukan-${calon.idSimulasi}'),
                onPressed: sedangMengaju ? null : onAjukan,
                icon: const Icon(Icons.send_outlined, size: 18),
                label: const Text('Ajukan'),
              ),
          ],
        ),
      ],
    );
  }
}
