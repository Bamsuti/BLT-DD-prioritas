// Uji regresi tata letak: seluruh halaman harus muat pada layar ponsel 390 px.
//
// Chrome headless memiliki lebar jendela minimum 512 piksel, sehingga
// tangkapan layar "390 piksel" lewat peramban biasa tidak bisa dipakai
// sebagai bukti. Uji widget di bawah memakai ukuran permukaan yang benar
// (390 piksel logis) dan otomatis gagal bila ada widget yang meluber.

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/main.dart';
import 'package:blt_dd_prioritas/services/app_backend.dart';

/// Label tab pada navigasi bawah (layar sempit).
const _tabSempit = ['Beranda', 'Data Calon', 'Penilaian', 'Hasil'];

Future<void> masukDanBukaSemuaHalaman(WidgetTester tester) async {
  await tester.pumpWidget(const BLTDDApp());
  await tester.enterText(
      find.byKey(const Key('login-email')), AppBackend.demoEmail);
  await tester.enterText(
      find.byKey(const Key('login-password')), AppBackend.demoPassword);
  await tester.tap(find.byKey(const Key('login-submit')));
  await tester.pumpAndSettle();

  for (final tab in _tabSempit) {
    await tester.tap(find.text(tab).last);
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(AppBackend.resetForTest);

  group('Tata letak layar ponsel 390 piksel', () {
    testWidgets('tidak ada widget yang meluber di empat halaman',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await masukDanBukaSemuaHalaman(tester);

      // Kerangka pengujian otomatis gagal bila ada RenderFlex overflow.
      // Error overflow dilaporkan Flutter sebagai galat pengujian.
      // pemeriksaan tambahan di sini.
      expect(tester.takeException(), isNull);
    });

    testWidgets('setiap halaman tetap berada di dalam lebar layar',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await masukDanBukaSemuaHalaman(tester);

      // Cari RenderBox paling kanan di seluruh pohon widget.
      double tepiKananTerjauh = 0;
      void telusuri(Element element) {
        if (element.renderObject is RenderBox) {
          final box = element.renderObject as RenderBox;
          if (box.hasSize && box.attached) {
            final kiri = box.localToGlobal(Offset.zero);
            tepiKananTerjauh = max(tepiKananTerjauh, kiri.dx + box.size.width);
          }
        }
        element.visitChildren(telusuri);
      }

      telusuri(tester.element(find.byType(MaterialApp)));
      expect(tepiKananTerjauh, lessThanOrEqualTo(390.5));
    });
  });
}
