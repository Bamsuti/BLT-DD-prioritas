import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/models/peran.dart';
import 'package:blt_dd_prioritas/services/layanan_data.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';
import 'package:blt_dd_prioritas/widgets/lebar_konten.dart';

/// Halaman Kelola Peran untuk Admin Desa.
///
/// Admin dapat menaikkan atau menurunkan peran pengguna. Setiap perubahan
/// menulis kolom `role` pada dokumen `users/{uid}`.
///
/// Pengaman ada di tiga lapis. Halaman ini menolak perubahan bila pemanggil
/// bukan admin (lapis satu, lewat [GerbangPeran] di kerangka aplikasi),
/// lapisan layanan memeriksa ulang peran pemanggil (lapis dua), dan
/// `firestore.rules` menolak tulisan `role` dari selain admin (lapis tiga).
/// Lapis ketiga yang paling penting: tanpa itu, siapa pun yang bisa
/// menulis langsung ke Firestore bisa mengangkat dirinya sendiri menjadi
/// admin.
class KelolaPeranPage extends StatefulWidget {
  const KelolaPeranPage({
    super.key,
    required this.penggunaStream,
    required this.layanan,
    required this.uidAdmin,
  });

  final Stream<List<Pengguna>> penggunaStream;
  final LayananData layanan;
  final String uidAdmin;

  @override
  State<KelolaPeranPage> createState() => _KelolaPeranPageState();
}

class _KelolaPeranPageState extends State<KelolaPeranPage> {
  bool _memproses = false;

  Future<void> _ubahPeran(Pengguna pengguna, String peranBaru) async {
    if (pengguna.uid == widget.uidAdmin) {
      _pesan('Peran akun Anda sendiri tidak bisa diubah dari halaman ini.');
      return;
    }
    setState(() => _memproses = true);
    try {
      await widget.layanan.ubahPeranPengguna(
        uid: pengguna.uid,
        peran: peranBaru,
        uidAdmin: widget.uidAdmin,
      );
      if (!mounted) return;
      _pesan(
        '${pengguna.namaLengkap} kini berperan sebagai '
        '${Peran.namaTampil(peranBaru)}.',
      );
    } catch (error) {
      if (!mounted) return;
      _pesan(pesanKesalahanFirestore(error));
    } finally {
      if (mounted) setState(() => _memproses = false);
    }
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
      child: StreamBuilder<List<Pengguna>>(
        stream: widget.penggunaStream,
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
          final daftar = snapshot.data ?? const <Pengguna>[];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Kelola Peran Pengguna',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Naikkan petugas menjadi Admin Desa bila diberi tanggung '
                'jawab breathless persetujuan, atau turunkan kembali bila '
                'tanggung jawabnya berakhir.',
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              if (daftar.isEmpty)
                const KeadaanKosong(
                  ikon: Icons.group_outlined,
                  pesan: 'Belum ada pengguna yang tercatat. Pengguna muncul '
                      'setelah masuk pertama kali.',
                )
              else
                for (final p in daftar)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _KartuPengguna(
                      pengguna: p,
                      memproses: _memproses,
                      adalahDiriSendiri: p.uid == widget.uidAdmin,
                      onJadikanAdmin: () => _ubahPeran(p, Peran.admin),
                      onJadikanPemohon: () => _ubahPeran(p, Peran.pemohon),
                    ),
                  ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

/// Kartu satu pengguna beserta aksi ubah perannya.
class _KartuPengguna extends StatelessWidget {
  const _KartuPengguna({
    required this.pengguna,
    required this.memproses,
    required this.adalahDiriSendiri,
    required this.onJadikanAdmin,
    required this.onJadikanPemohon,
  });

  final Pengguna pengguna;
  final bool memproses;
  final bool adalahDiriSendiri;
  final VoidCallback onJadikanAdmin;
  final VoidCallback onJadikanPemohon;

  @override
  Widget build(BuildContext context) {
    final sudahAdmin = pengguna.isAdmin;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor:
                  sudahAdmin ? AppColors.maroon : const Color(0xFFE2E8F0),
              foregroundColor: sudahAdmin ? Colors.white : AppColors.ink,
              child: Text(
                pengguna.namaPanggilan.characters.first.toUpperCase(),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pengguna.namaLengkap.isEmpty
                        ? pengguna.email
                        : pengguna.namaLengkap,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${pengguna.email} · ${pengguna.namaPeran}',
                    style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (adalahDiriSendiri)
              const Chip(label: Text('Anda'))
            else if (sudahAdmin)
              OutlinedButton(
                key: Key('turunkan-${pengguna.uid}'),
                onPressed: memproses ? null : onJadikanPemohon,
                child: const Text('Jadikan Pemohon'),
              )
            else
              FilledButton(
                key: Key('naikkan-${pengguna.uid}'),
                onPressed: memproses ? null : onJadikanAdmin,
                child: const Text('Jadikan Admin'),
              ),
          ],
        ),
      ),
    );
  }
}
