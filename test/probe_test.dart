import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/main.dart';
import 'package:blt_dd_prioritas/services/app_backend.dart';

void main() {
  testWidgets('probe isi pohon widget Data Calon', (tester) async {
    debugPrint('PROBE platform=${defaultTargetPlatform.name}');
    debugPrint('PROBE os=${Platform.operatingSystem}');

    await tester.pumpWidget(const BLTDDApp());
    await tester.enterText(
        find.byKey(const Key('login-email')), AppBackend.demoEmail);
    await tester.enterText(
        find.byKey(const Key('login-password')), AppBackend.demoPassword);
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Data Calon Penerima'));
    await tester.pumpAndSettle();

    debugPrint('PROBE ukuran surface=${tester.view.physicalSize} '
        'dpr=${tester.view.devicePixelRatio}');

    final texts = tester.widgetList<Text>(find.byType(Text)).toList();
    debugPrint('PROBE jumlahText=${texts.length}');
    for (final t in texts) {
      debugPrint('PROBE TEXT >>${t.data}<<');
    }

    debugPrint('PROBE tooltipHapus=${find.byTooltip('Hapus').evaluate().length}');
    debugPrint('PROBE tooltipUbah=${find.byTooltip('Ubah').evaluate().length}');
    debugPrint('PROBE containingSIM001='
        '${find.textContaining('SIM-001').evaluate().length}');
    debugPrint('PROBE text77_0=${find.text('77.0').evaluate().length}');

    // Isi sebenarnya dari ListView: berapa item yang benar-benar dibangun.
    final listView = tester.widget<ListView>(find.byType(ListView).first);
    debugPrint('PROBE listViewChildrenDelegate='
        '${listView.childrenDelegate.runtimeType}');
    debugPrint('PROBE semanticChildCount='
        '${listView.semanticChildCount}');
  });
}
