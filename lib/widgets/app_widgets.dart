import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';

/// Kartu ringkasan yang dipakai di Beranda.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.maroon.withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: AppColors.maroon),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(label, style: const TextStyle(color: AppColors.muted)),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      caption,
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu bagian dengan judul, dipakai untuk mengelompokkan konten.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

/// Peringatan informasi bernuansa oranye.
class InfoBanner extends StatelessWidget {
  const InfoBanner({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.warningText, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

/// Keadaan kosong atau galat yang konsisten di semua halaman.
///
/// Tiga keadaan StreamBuilder selalu ditangani: memuat, galat, dan kosong.
/// Widget ini melayani dua yang terakhir agar pesannya tidak ditulis ulang.
class KeadaanKosong extends StatelessWidget {
  const KeadaanKosong({
    super.key,
    required this.ikon,
    required this.pesan,
    this.aksi,
  });

  final IconData ikon;
  final String pesan;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ikon, size: 44, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, height: 1.5),
            ),
            if (aksi != null) ...[
              const SizedBox(height: 16),
              aksi!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Indikator memuat yang dipakai seluruh halaman berbasis stream.
class MemuatData extends StatelessWidget {
  const MemuatData({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: CircularProgressIndicator(),
      ),
    );
  }
}

/// Tile peringkat calon penerima.
///
/// Dipakai dua tempat: daftar calon (skor dihitung langsung) dan hasil
/// prioritas (skor dibaca dari snapshot). Karena itu datanya diterima sebagai
/// nilai jadi, bukan objek model tertentu.
class CalonRankTile extends StatelessWidget {
  const CalonRankTile({
    super.key,
    required this.rank,
    required this.nama,
    required this.kode,
    required this.dusun,
    this.skor,
    this.trailing,
  });

  final int rank;
  final String nama;
  final String kode;
  final String dusun;
  final double? skor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 5),
      leading: CircleAvatar(
        backgroundColor:
            rank == 1 ? AppColors.maroon : const Color(0xFFE2E8F0),
        foregroundColor: rank == 1 ? Colors.white : AppColors.ink,
        child: Text('$rank', style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      title: Text(nama, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('$kode · $dusun'),
      trailing: trailing ??
          (skor == null
              ? null
              : Text(
                  skor!.toStringAsFixed(1),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.maroon,
                  ),
                )),
    );
  }
}

/// Panel yang membaca satu stream dan menyediakan pemulihan saat gagal.
///
/// Pola ini dipakai di semua halaman yang bergantung pada Firestore:
///
/// 1. `ValueKey(_percobaan)` memaksa `StreamBuilder` membuka langganan baru
///    setiap kali [_percobaan] bertambah. Tanpa kunci itu, stream yang sudah
///    berstatus galat akan terus mengembalikan keadaan galat yang sama
///    walau jaringan sudah pulih.
/// 2. Saat galat, pengguna mendapat tombol "Coba Lagi" alih-alih layar
///    kosong. Layar kosong membuat pengguna mengira datanya hilang.
///
/// Abstraksi ini lahir dari hasil audit Minggu 14: tiga halaman berbeda
/// menulis ulang pola yang sama, dan salah satunya lupa memasang tombol
/// pemulihan.
class PanelAliran<T> extends StatefulWidget {
  const PanelAliran({
    super.key,
    required this.stream,
    required this.builder,
    this.pesanGalat,
  });

  final Stream<T> stream;

  /// Membangun isi saat data sudah diterima.
  ///
  /// Data boleh null karena beberapa stream memang bernilai kosong sebagai
  /// keadaan normal, bukan sebagai galat.
  final Widget Function(BuildContext context, T? data) builder;

  /// Pesan khusus saat galat. Bila kosong, pesan umum dari
  /// [pesanKesalahanFirestore] yang dipakai.
  final String? pesanGalat;

  @override
  State<PanelAliran<T>> createState() => _PanelAliranState<T>();
}

class _PanelAliranState<T> extends State<PanelAliran<T>> {
  /// Nomor percobaan pemuatan. Setiap kali tombol "Coba Lagi" ditekan,
  /// angka ini bertambah dan `StreamBuilder` membuka langganan baru.
  int _percobaan = 0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      key: ValueKey(_percobaan),
      stream: widget.stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return KeadaanKosong(
            ikon: Icons.cloud_off_outlined,
            pesan: widget.pesanGalat ?? pesanKesalahanFirestore(snapshot.error!),
            aksi: OutlinedButton.icon(
              key: const Key('coba-lagi'),
              onPressed: () => setState(() => _percobaan++),
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const MemuatData();
        }
        return widget.builder(context, snapshot.data);
      },
    );
  }
}
