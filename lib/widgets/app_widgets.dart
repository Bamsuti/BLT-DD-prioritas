import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';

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

/// Chip penanda mode data (demo atau Firebase).
class ModeChip extends StatelessWidget {
  const ModeChip({super.key, required this.firebaseReady});

  final bool firebaseReady;

  /// Penanda mode hanya ditampilkan pada build pengembangan.
  ///
  /// Build rilis (web di Firebase Hosting dan Android untuk Play Store)
  /// menyembunyikannya supaya tampilan aplikasi bersih dan layak dipublikasikan.
  /// Dokumentasi dan tangkapan layar tetap bisa memunculkannya lewat
  /// `--dart-define=TAMPILKAN_PENANDA_MODE=true`.
  static bool get tampilkan =>
      kDebugMode ||
      const bool.fromEnvironment('TAMPILKAN_PENANDA_MODE') ||
      const bool.fromEnvironment('SCREENSHOT_MODE');

  @override
  Widget build(BuildContext context) {
    if (!tampilkan) return const SizedBox.shrink();

    return Tooltip(
      message: firebaseReady
          ? 'Aplikasi terhubung ke Firebase Authentication dan Cloud Firestore'
          : 'Mode demo: data disimpan di memori dan hilang saat aplikasi dimuat ulang',
      child: Chip(
        visualDensity: VisualDensity.compact,
        avatar: Icon(
          firebaseReady ? Icons.cloud_done_outlined : Icons.science_outlined,
          size: 16,
          color: firebaseReady ? AppColors.success : AppColors.warning,
        ),
        label: Text(
          firebaseReady ? 'Firebase' : 'Mode demo',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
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
