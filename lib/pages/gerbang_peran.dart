import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/models/peran.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';

/// Gerbang akses berbasis peran (lapis pertama RBAC).
///
/// Isi di dalam [anak] hanya dibangun bila pengguna yang sedang masuk punya
/// peran yang termasuk [peranDiperboleh]. Bila tidak, layar menampilkan
/// penjelasan bahwa bagian itu terbatas.
///
/// Kenapa gerbang ini perlu ada di samping pemeriksaan di server? Karena
/// pemeriksaan di server bekerja terlalu lambat untuk memberi umpan balik
/// langsung. Menu "Persetujuan" yang terus terlihat membuat pemohon mengira
/// tombolnya bisa dipakai, lalu kecewa saat ditekan. Menyingkapkan bagian
/// yang memang tidak boleh diakses memberi kejelasan sejak awal.
///
/// Gerbang ini bukan satu-satunya pertahanan. Lapis kedua ada di lapisan
/// layanan ([LayananData]) dan lapis ketiga ada di `firestore.rules`.
class GerbangPeran extends StatelessWidget {
  const GerbangPeran({
    super.key,
    required this.peranDiperbolehkan,
    required this.penggunaStream,
    required this.anak,
    this.pesanTolak,
  });

  /// Peran yang boleh melihat isi [anak].
  final Set<String> peranDiperbolehkan;

  /// Stream profil pengguna yang sedang masuk.
  final Stream<Pengguna?> penggunaStream;

  /// Isi halaman yang dilindungi.
  final Widget anak;

  /// Pesan yang tampil saat akses ditolak.
  final String? pesanTolak;

  /// Gerbang yang hanya boleh dibuka Admin Desa.
  factory GerbangPeran.admin({
    Key? key,
    required Stream<Pengguna?> penggunaStream,
    required Widget anak,
    String? pesanTolak,
  }) {
    return GerbangPeran(
      key: key,
      peranDiperbolehkan: Peran.adminSaja,
      penggunaStream: penggunaStream,
      anak: anak,
      pesanTolak: pesanTolak,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PanelAliran<Pengguna?>(
      stream: penggunaStream,
      builder: (context, pengguna) {
        final boleh = pengguna != null &&
            Peran.boleh(pengguna.role, peranDiperbolehkan);
        if (!boleh) {
          return KeadaanKosong(
            ikon: Icons.lock_outline,
            pesan: pesanTolak ??
                'Bagian ini khusus untuk Admin Desa. Akun Anda terdaftar '
                    'sebagai ${Peran.namaTampil(pengguna?.role)}. Hubungi '
                    'Admin Desa bila memang perlu perubahan.',
          );
        }
        return anak;
      },
    );
  }
}
