import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/permintaan_persetujuan.dart';
import 'package:blt_dd_prioritas/services/layanan_data.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';
import 'package:blt_dd_prioritas/widgets/lebar_konten.dart';

/// Halaman Persetujuan untuk Admin Desa.
///
/// Alur kerja: pemohon mengajukan calon yang siap diproses, admin
/// meninjau lalu memilih Setujui atau Tolak. Kedua keputusan wajib disertai
/// alasan minimal lima karakter supaya jejaknya dapat ditelusuri dan pemohon
/// tahu apa yang perlu diperbaiki.
class PersetujuanPage extends StatefulWidget {
  const PersetujuanPage({
    super.key,
    required this.permintaanStream,
    required this.layanan,
    required this.uid,
    required this.nama,
  });

  final Stream<List<PermintaanPersetujuan>> permintaanStream;
  final LayananData layanan;
  final String uid;
  final String nama;

  @override
  State<PersetujuanPage> createState() => _PersetujuanPageState();
}

class _PersetujuanPageState extends State<PersetujuanPage> {
  /// Filter status yang sedang aktif. Kosong berarti "semua".
  StatusPersetujuan? _filter;

  bool _memproses = false;

  Future<void> _tinjau(
    PermintaanPersetujuan permintaan,
    StatusPersetujuan keputusan,
  ) async {
    final alasan = await _mintaAlasan(permintaan, keputusan);
    if (alasan == null || !mounted) return;

    setState(() => _memproses = true);
    try {
      if (keputusan == StatusPersetujuan.disetujui) {
        await widget.layanan.setujuiPermintaan(
          idPermintaan: permintaan.id,
          alasan: alasan,
          uid: widget.uid,
          nama: widget.nama,
        );
      } else {
        await widget.layanan.tolakPermintaan(
          idPermintaan: permintaan.id,
          alasan: alasan,
          uid: widget.uid,
          nama: widget.nama,
        );
      }
      if (!mounted) return;
      _pesan(
        keputusan == StatusPersetujuan.disetujui
            ? 'Permintaan ${permintaan.idSimulasi} disetujui.'
            : 'Permintaan ${permintaan.idSimulasi} ditolak.',
      );
    } catch (error) {
      if (!mounted) return;
      _pesan(pesanKesalahanFirestore(error));
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
  }

  /// Dialog peminta alasan keputusan.
  ///
  /// Mengembalikan null bila dibatalkan. Tombol simpan tidak aktif selama
  /// alasan belum mencapai lima karakter, jadi kesalahan dicegah sejak awal.
  Future<String?> _mintaAlasan(
    PermintaanPersetujuan permintaan,
    StatusPersetujuan keputusan,
  ) {
    final controller = TextEditingController();
    final form = GlobalKey<FormState>();
    final setujui = keputusan == StatusPersetujuan.disetujui;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(setujui ? 'Setujui permintaan' : 'Tolak permintaan'),
          content: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${permintaan.namaCalon} (${permintaan.idSimulasi}) dari '
                  'Dusun ${permintaan.dusun}, diajukan oleh '
                  '${permintaan.pengusulNama}.',
                ),
                const SizedBox(height: 14),
                TextFormField(
                  key: const Key('alasan-field'),
                  controller: controller,
                  autofocus: true,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Alasan keputusan',
                    hintText: 'Tuliskan minimal 5 karakter, mis. '
                        'Data sudah sesuai dan dapat diproses.',
                  ),
                  validator: (value) =>
                      PermintaanPersetujuan.alasanSah(value)
                          ? null
                          : PermintaanPersetujuan.pesanAlasanKosong,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              key: const Key('konfirmasi-keputusan'),
              style: setujui
                  ? null
                  : FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: () {
                if (!(form.currentState?.validate() ?? false)) return;
                Navigator.of(dialogContext).pop(controller.text.trim());
              },
              child: Text(setujui ? 'Setujui' : 'Tolak'),
            ),
          ],
        ),
      ),
    );
  }

  void _pesan(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return LebarKonten(
      child: StreamBuilder<List<PermintaanPersetujuan>>(
        stream: widget.permintaanStream,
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
          final semua = snapshot.data ?? const <PermintaanPersetujuan>[];
          final daftar = _filter == null
              ? semua
              : semua.where((p) => p.status == _filter).toList();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Persetujuan Pengajuan',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Tinjau pengajuan calon dari pemohon. Setiap keputusan wajib '
                'disertai alasan agar dapat ditelusuri.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chipFilter(null, 'Semua', semua.length),
                  for (final s in StatusPersetujuan.values)
                    _chipFilter(
                      s,
                      _labelStatus(s),
                      semua.where((p) => p.status == s).length,
                    ),
                ],
              ),
              const SizedBox(height: 18),
              if (daftar.isEmpty)
                const KeadaanKosong(
                  ikon: Icons.inbox_outlined,
                  pesan: 'Belum ada permintaan pada filter ini.',
                )
              else
                for (final p in daftar)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _KartuPermintaan(
                      permintaan: p,
                      memproses: _memproses,
                      onSetujui: () => _tinjau(
                        p,
                        StatusPersetujuan.disetujui,
                      ),
                      onTolak: () => _tinjau(p, StatusPersetujuan.ditolak),
                    ),
                  ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }

  Widget _chipFilter(StatusPersetujuan? status, String label, int jumlah) {
    final aktif = _filter == status;
    return ChoiceChip(
      key: Key('filter-${status?.nilai ?? 'semua'}'),
      label: Text('$label ($jumlah)'),
      selected: aktif,
      onSelected: (_) => setState(() => _filter = status),
    );
  }

  String _labelStatus(StatusPersetujuan status) {
    switch (status) {
      case StatusPersetujuan.menunggu:
        return 'Menunggu';
      case StatusPersetujuan.disetujui:
        return 'Disetujui';
      case StatusPersetujuan.ditolak:
        return 'Ditolak';
    }
  }
}

/// Kartu satu permintaan persetujuan.
class _KartuPermintaan extends StatelessWidget {
  const _KartuPermintaan({
    required this.permintaan,
    required this.memproses,
    required this.onSetujui,
    required this.onTolak,
  });

  final PermintaanPersetujuan permintaan;
  final bool memproses;
  final VoidCallback onSetujui;
  final VoidCallback onTolak;

  @override
  Widget build(BuildContext context) {
    final menunggu = permintaan.status == StatusPersetujuan.menunggu;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        permintaan.namaCalon,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${permintaan.idSimulasi} · Dusun ${permintaan.dusun}',
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                _LencanaStatus(status: permintaan.status),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Diajukan oleh ${permintaan.pengusulNama}',
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
            if (permintaan.sudahDitinjau) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.pageBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  'Alasan (${permintaan.ditinjauOlehNama}): ${permintaan.alasan}',
                  style: const TextStyle(fontSize: 13, height: 1.4),
                ),
              ),
            ],
            if (menunggu) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: Key('tolak-${permintaan.id}'),
                      onPressed: memproses ? null : onTolak,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                      ),
                      icon: const Icon(Icons.close),
                      label: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: Key('setujui-${permintaan.id}'),
                      onPressed: memproses ? null : onSetujui,
                      icon: const Icon(Icons.check),
                      label: const Text('Setujui'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lencana kecil yang menandai status permintaan.
class _LencanaStatus extends StatelessWidget {
  const _LencanaStatus({required this.status});

  final StatusPersetujuan status;

  @override
  Widget build(BuildContext context) {
    late final Color warna;
    late final String teks;
    switch (status) {
      case StatusPersetujuan.menunggu:
        warna = AppColors.warning;
        teks = 'Menunggu';
      case StatusPersetujuan.disetujui:
        warna = AppColors.success;
        teks = 'Disetujui';
      case StatusPersetujuan.ditolak:
        warna = AppColors.error;
        teks = 'Ditolak';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: warna.withValues(alpha: .35)),
      ),
      child: Text(
        teks,
        style: TextStyle(
          color: warna,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}
