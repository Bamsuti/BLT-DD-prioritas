import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/main.dart';
import 'package:blt_dd_prioritas/services/app_backend.dart';
import 'package:blt_dd_prioritas/utils/tautan_web.dart';

/// Menguji bagian yang menghubungkan aplikasi dengan halaman statis situs.
///
/// Tiga hal diperiksa di sini:
///   1. alamat halaman statis benar (relatif di web, absolut di Android);
///   2. halaman masuk memuat tautan privasi, hapus akun, dan tentang;
///   3. menu aplikasi menyediakan "Tentang aplikasi" dan "Hapus akun", dan
///      pada mode demo=hapus akun dijelaskan, bukan dijalankan.
void main() {
  setUp(AppBackend.resetForTest);

  group('Alamat halaman statis', () {
    test('nama berkas halaman selalu muncul di alamat', () {
      for (final nama in [
        HalamanWeb.tentang,
        HalamanWeb.privasi,
        HalamanWeb.hapusAkun,
      ]) {
        expect(alamatHalaman(nama), contains(nama));
      }
    });

    test('nama berkas halaman harus sama dengan berkas di folder web', () {
      // Kalau salah satu berkas di web/ dihapus atau diganti namanya,
      // tautan di dalam aplikasi ikut rusak. Daftar di bawah adalah acuan.
      expect(HalamanWeb.tentang, 'tentang.html');
      expect(HalamanWeb.privasi, 'kebijakan-privasi.html');
      expect(HalamanWeb.hapusAkun, 'hapus-akun.html');
      expect(HalamanWeb.katalog, 'katalog.html');
    });

    test('alamat situs menunjuk Firebase Hosting milik sendiri', () {
      // Situs harus melekat pada project Firebase pemilik, bukan repository
      // GitHub, supaya tetap hidup walaupun repository ditutup.
      expect(alamatSitus, contains('bltdd-prioritas-6f007.web.app'));
      expect(alamatSitus, startsWith('https://'));
      expect(alamatSitus, isNot(contains('github.io')));
    });
  });

  group('Halaman masuk', () {
    testWidgets('memuat tautan Tentang, Kebijakan Privasi, dan Hapus Akun',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      expect(find.byKey(const Key('link-tentang')), findsOneWidget);
      expect(find.byKey(const Key('link-privasi')), findsOneWidget);
      expect(find.byKey(const Key('link-hapus-akun')), findsOneWidget);
    });

    testWidgets('memuat tautan katalog publik', (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      expect(find.byKey(const Key('link-katalog')), findsOneWidget);
    });
  });

  group('Menu aplikasi', () {
    testWidgets('menyediakan Tentang aplikasi dan Hapus akun',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), AppBackend.demoEmail);
      await tester.enterText(
          find.byKey(const Key('login-password')), AppBackend.demoPassword);
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('app-menu')));
      await tester.pumpAndSettle();

      expect(find.text('Tentang aplikasi'), findsOneWidget);
      expect(find.text('Hapus akun'), findsOneWidget);
    });

    testWidgets('hapus akun pada mode demo dijelaskan, bukan dijalankan',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), AppBackend.demoEmail);
      await tester.enterText(
          find.byKey(const Key('login-password')), AppBackend.demoPassword);
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('app-menu')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('menu-hapus-akun')));
      await tester.pumpAndSettle();

      // Tidak ada dialog konfirmasi yang muncul di mode demo.
      expect(find.byKey(const Key('confirm-delete-account')), findsNothing);
      expect(
        find.textContaining('Mode demo tidak dapat menghapus akun'),
        findsOneWidget,
      );
    });
  });
}
