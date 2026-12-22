import 'package:flutter/material.dart';

/// Membatasi lebar isi halaman agar tetap terbaca di browser lebar.
///
/// Pertemuan pada browser 1920 px membuat isi halaman melebar sampai tepi
/// kanan. Baris teks yang terlalu panjang sulit dibaca karena mata harus
/// berjalan jauh dari kiri ke kanan. Widget ini membungkus isi di dalam
/// [ConstrainedBox] dengan lebar maksimum, lalu memusatkannya.
///
/// Dipakai bersama di beberapa halaman supaya hasilnya sama: satu widget
/// untuk semua halaman, bukan setiap halaman menulis batas lebar sendiri.
///
/// ```dart
/// return LebarKonten(
///   child: ListView(...),
/// );
/// ```
class LebarKonten extends StatelessWidget {
  const LebarKonten({
    super.key,
    required this.child,
    this.lebarMaks = 960,
  });

  final Widget child;

  /// Lebar maksimum isi dalam piksel.
  ///
  /// Nilai 960 terasa nyaman dibaca di browser dan tetap dipakai pada ponsel
  /// tanpa efek apa pun karena lebar ponsel jauh lebih kecil daripada batas
  /// tersebut. Nilainya juga harus cukup lebar agar isi di dalam
  /// [ConstrainedBox] tetap melewati ambang dua kolom (860 piksel) setelah
  /// padding halaman dipotong.
  final double lebarMaks;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: lebarMaks),
        child: child,
      ),
    );
  }
}
