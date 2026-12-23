import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/pages/beranda_page.dart';
import 'package:blt_dd_prioritas/utils/aliran_nilai_terakhir.dart';

/// Uji regresi untuk halaman Beranda yang macet di indikator memuat.
///
/// Bentuk halaman Beranda bersusun tiga panel: profil → daftar calon →
/// hasil terbaru. Panel di dalam **baru dibangun setelah panel luar selesai
/// memuat**, sehingga panel hasil terbaru terdaftar sebagai pendengar yang
/// belakangan pada stream Firestore.
///
/// `AppShell` sendiri sudah berlangganan stream hasil lebih dulu, lewat
/// `_langgananHasil`, untuk menghitung ID calon yang sudah diproses. Jadi
/// snapshot pertama Firestore hanya sampai ke pelanggan paling awal, dan
/// panel hasil terbaru di dalam halaman tidak pernah menerimanya.
///
/// Stream Firestore hanya memberi tahu pendengar pertama saat snapshot
/// dikirim. Tanpa pengulangan nilai terakhir, halaman Beranda tidak pernah
/// selesai memuat.
void main() {
  /// Tiruan `Query.snapshots()` Firestore: broadcast stream yang memberi
  /// tahu **pendengar pertama** saja saat event dikirim.
  Stream<T> tiruanSnapshots<T>(T nilai) {
    late StreamController<T> kontrol;
    kontrol = StreamController<T>.broadcast(
      onListen: () => kontrol.add(nilai),
    );
    return kontrol.stream;
  }

  final pengguna = Pengguna(
    uid: 'uid-1',
    namaLengkap: 'Petugas Desa',
    email: 'petugas@desa.id',
    role: 'pemohon',
    createdAt: DateTime(2026, 11, 1),
  );

  /// Membangun halaman Beranda dengan tiga stream.
  ///
  /// Parameter [bungkus] menentukan apakah stream memakai pengulangan nilai
  /// terakhir seperti yang dipakai `LayananFirestore`.
  Future<void> bangunBeranda(
    WidgetTester tester, {
    required bool bungkus,
  }) async {
    final streamPengguna = bungkus
        ? denganNilaiTerakhir(tiruanSnapshots<Pengguna?>(pengguna))
        : tiruanSnapshots<Pengguna?>(pengguna);
    final streamCalon = bungkus
        ? denganNilaiTerakhir(tiruanSnapshots<List<CalonPenerima>>(
            const <CalonPenerima>[],
          ))
        : tiruanSnapshots<List<CalonPenerima>>(const <CalonPenerima>[]);
    final streamHasil = bungkus
        ? denganNilaiTerakhir(tiruanSnapshots<HasilPrioritas?>(null))
        : tiruanSnapshots<HasilPrioritas?>(null);

    // Meniru `AppShell`: stream hasil berlangganan lebih dulu, sebelum
    // halaman apa pun dibangun.
    final langgananAwal = streamHasil.listen((_) {});

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DashboardPage(
            penggunaStream: streamPengguna,
            calonStream: streamCalon,
            hasilStream: streamHasil,
            onNavigate: (_) {},
          ),
        ),
      ),
    );
    addTearDown(langgananAwal.cancel);
  }

  testWidgets('beranda selesai memuat saat stream dibungkus pengulangan nilai',
      (tester) async {
    await bangunBeranda(tester, bungkus: true);

    // Beri waktu semua panel untuk selesai memuat.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    // Beranda harus menampilkan isi, bukan spinner.
    expect(find.textContaining('Halo, Petugas'), findsOneWidget);
    expect(find.text('Ringkasan status calon'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('tanpa pengulangan nilai, panel dalam tidak pernah menerima data',
      (tester) async {
    await bangunBeranda(tester, bungkus: false);

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 50));

    // Inilah gejala yang dilaporkan pengguna: halaman tetap berputar.
    expect(find.textContaining('Halo, Petugas'), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsWidgets);
  });
}
