import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/main.dart';
import 'package:blt_dd_prioritas/services/app_backend.dart';

/// Masuk memakai akun demo yang selalu tersedia di mode memori.
Future<void> loginAsDemo(WidgetTester tester) async {
  await tester.pumpWidget(const BLTDDApp());
  await tester.enterText(
      find.byKey(const Key('login-email')), AppBackend.demoEmail);
  await tester.enterText(
      find.byKey(const Key('login-password')), AppBackend.demoPassword);
  await tester.tap(find.byKey(const Key('login-submit')));
  await tester.pumpAndSettle();
}

/// Berpindah ke tab Data Calon Penerima.
Future<void> bukaDataCalon(WidgetTester tester) async {
  await tester.tap(find.text('Data Calon Penerima'));
  await tester.pumpAndSettle();
}

/// Membuka dialog tambah calon.
Future<void> bukaFormTambah(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('add-candidate')));
  await tester.pumpAndSettle();
}

/// Menggulir halaman sampai [target] benar-benar dibuat oleh ListView.
///
/// ListView hanya membangun baris yang terlihat, jadi tombol di bagian bawah
/// halaman belum ada di pohon widget sebelum digulir.
Future<void> gulirKe(WidgetTester tester, Finder target) async {
  await tester.scrollUntilVisible(
    target,
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(AppBackend.resetForTest);

  group('Login', () {
    testWidgets('menampilkan judul, tombol masuk, dan chip mode demo',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      expect(find.text('BLT-DD Prioritas'), findsOneWidget);
      expect(find.text('Masuk'), findsOneWidget);
      expect(find.text('Mode demo'), findsOneWidget);
    });

    testWidgets('menolak email dan kata sandi kosong', (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Email wajib diisi.'), findsOneWidget);
      expect(find.text('Kata sandi wajib diisi.'), findsOneWidget);
    });

    testWidgets('menolak format email tidak valid', (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(find.byKey(const Key('login-email')), 'bukan-email');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'password123');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Masukkan format email yang valid.'), findsOneWidget);
    });

    testWidgets('menolak kata sandi kurang dari enam karakter', (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), 'petugas@desa.id');
      await tester.enterText(find.byKey(const Key('login-password')), '123');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Kata sandi minimal 6 karakter.'), findsOneWidget);
    });

    testWidgets('membuat akun otomatis saat masuk dengan email baru',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), 'petugas-otomatis@desa.id');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'sandi123');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Halo,'), findsOneWidget);
      expect(AppBackend.hasSession, isTrue);
    });

    testWidgets('menolak kata sandi salah untuk akun demo', (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), AppBackend.demoEmail);
      await tester.enterText(find.byKey(const Key('login-password')), 'salah123');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Email atau kata sandi tidak sesuai.'), findsOneWidget);
      expect(AppBackend.hasSession, isFalse);
    });

    testWidgets('lupa kata sandi membuka dialog dan menjelaskan mode demo',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), 'petugas@desa.id');
      await tester.tap(find.byKey(const Key('login-forgot')));
      await tester.pumpAndSettle();
      expect(find.text('Atur ulang kata sandi'), findsOneWidget);

      await tester.enterText(
          find.byKey(const Key('reset-email')), 'petugas@desa.id');
      await tester.tap(find.byKey(const Key('reset-submit')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Mode demo tidak dapat mengirim email'),
        findsOneWidget,
      );
    });

    testWidgets('login demo berhasil membuka Beranda dengan sapaan',
        (tester) async {
      await loginAsDemo(tester);
      expect(find.textContaining('Halo,'), findsOneWidget);
      expect(find.text('Data calon'), findsOneWidget);
      expect(find.text('Kriteria'), findsOneWidget);
    });

    testWidgets('keluar mengakhiri sesi dan kembali ke Login', (tester) async {
      await loginAsDemo(tester);
      await tester.tap(find.byTooltip('Keluar'));
      await tester.pumpAndSettle();
      expect(find.text('Masuk'), findsOneWidget);
      expect(AppBackend.hasSession, isFalse);
    });

    testWidgets('mode daftar meminta nama lengkap', (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.ensureVisible(find.byKey(const Key('login-toggle')));
      await tester.tap(find.byKey(const Key('login-toggle')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('login-nama')), findsOneWidget);
      await tester.enterText(
          find.byKey(const Key('login-email')), 'petugas-baru@desa.id');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'sandi123');
      await tester.enterText(
          find.byKey(const Key('login-confirm')), 'sandi123');
      await tester.ensureVisible(find.byKey(const Key('login-submit')));
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Nama lengkap wajib diisi.'), findsOneWidget);
      expect(AppBackend.hasSession, isFalse);
    });

    testWidgets('mode daftar menolak ulangi kata sandi yang tidak sama',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.ensureVisible(find.byKey(const Key('login-toggle')));
      await tester.tap(find.byKey(const Key('login-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Daftar'), findsOneWidget);

      await tester.enterText(
          find.byKey(const Key('login-nama')), 'Petugas Baru');
      await tester.enterText(
          find.byKey(const Key('login-email')), 'petugas-baru@desa.id');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'sandi123');
      await tester.enterText(
          find.byKey(const Key('login-confirm')), 'sandi456');
      await tester.ensureVisible(find.byKey(const Key('login-submit')));
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Ulangi kata sandi tidak sama.'), findsOneWidget);
      expect(AppBackend.hasSession, isFalse);
    });

    testWidgets('daftar akun baru memakai nama lengkap pada sapaan',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.ensureVisible(find.byKey(const Key('login-toggle')));
      await tester.tap(find.byKey(const Key('login-toggle')));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('login-nama')), 'Nabhan Miqdad');
      await tester.enterText(
          find.byKey(const Key('login-email')), 'petugas-baru@desa.id');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'sandi123');
      await tester.enterText(
          find.byKey(const Key('login-confirm')), 'sandi123');
      await tester.ensureVisible(find.byKey(const Key('login-submit')));
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Halo, Nabhan'), findsOneWidget);
      expect(AppBackend.hasSession, isTrue);
    });

    testWidgets('daftar dengan email yang sudah dipakai ditolak',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.ensureVisible(find.byKey(const Key('login-toggle')));
      await tester.tap(find.byKey(const Key('login-toggle')));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('login-nama')), 'Petugas Baru');
      await tester.enterText(
          find.byKey(const Key('login-email')), AppBackend.demoEmail);
      await tester.enterText(
          find.byKey(const Key('login-password')), 'password123');
      await tester.enterText(
          find.byKey(const Key('login-confirm')), 'password123');
      await tester.ensureVisible(find.byKey(const Key('login-submit')));
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Email sudah terdaftar. Silakan masuk.'), findsOneWidget);
      expect(AppBackend.hasSession, isFalse);
    });

    testWidgets('akun hasil pendaftaran dapat dipakai masuk kembali',
        (tester) async {
      await tester.pumpWidget(const BLTDDApp());
      await tester.ensureVisible(find.byKey(const Key('login-toggle')));
      await tester.tap(find.byKey(const Key('login-toggle')));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('login-nama')), 'Petugas Baru');
      await tester.enterText(
          find.byKey(const Key('login-email')), 'petugas-baru@desa.id');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'sandi123');
      await tester.enterText(
          find.byKey(const Key('login-confirm')), 'sandi123');
      await tester.ensureVisible(find.byKey(const Key('login-submit')));
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Keluar'));
      await tester.pumpAndSettle();
      expect(AppBackend.hasSession, isFalse);

      // SnackBar pendaftaran masih tampil dan menutupi tombol masuk;
      // majukan waktu uji sampai SnackBar hilang.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('login-email')), 'petugas-baru@desa.id');
      await tester.enterText(
          find.byKey(const Key('login-password')), 'sandi123');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Halo,'), findsOneWidget);
    });
  });

  group('Navigasi', () {
    testWidgets('NavigationRail tampil pada layar lebar dan berpindah halaman',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await loginAsDemo(tester);
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.text('Penilaian & Prioritas'));
      await tester.pumpAndSettle();
      expect(find.text('Kriteria dan bobot demo'), findsOneWidget);

      await tester.tap(find.text('Hasil Prioritas'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Belum ada hasil'),
        findsOneWidget,
      );
    });

    testWidgets('NavigationBar tampil pada layar sempit', (tester) async {
      tester.view.physicalSize = const Size(420, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await loginAsDemo(tester);
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      await tester.tap(find.text('Data Calon'));
      await tester.pumpAndSettle();
      expect(find.text('Data calon penerima'), findsOneWidget);
    });
  });

  group('Data calon', () {
    testWidgets('form menolak data wajib yang kosong', (tester) async {
      await loginAsDemo(tester);
      await bukaDataCalon(tester);
      await bukaFormTambah(tester);

      expect(find.text('Tambah calon penerima'), findsOneWidget);
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();
      expect(find.text('ID simulasi wajib diisi.'), findsOneWidget);
      expect(find.text('Nama label wajib diisi.'), findsOneWidget);
      expect(find.text('Dusun wajib diisi.'), findsOneWidget);
    });

    testWidgets('form menolak format ID simulasi yang salah', (tester) async {
      await loginAsDemo(tester);
      await bukaDataCalon(tester);
      await bukaFormTambah(tester);

      await tester.enterText(find.byKey(const Key('candidate-code')), 'SIM-1');
      await tester.enterText(
          find.byKey(const Key('candidate-name')), 'Calon Uji');
      await tester.enterText(
          find.byKey(const Key('candidate-dusun')), 'Dusun Uji');
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();
      expect(find.text('Format ID: SIM-001'), findsOneWidget);
    });

    testWidgets('form menolak ID simulasi duplikat lewat layanan',
        (tester) async {
      await loginAsDemo(tester);
      await bukaDataCalon(tester);
      await bukaFormTambah(tester);

      await tester.enterText(find.byKey(const Key('candidate-code')), 'SIM-001');
      await tester.enterText(
          find.byKey(const Key('candidate-name')), 'Calon Duplikat');
      await tester.enterText(
          find.byKey(const Key('candidate-dusun')), 'Dusun Uji');
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();
      expect(find.text('ID SIM-001 sudah dipakai.'), findsOneWidget);
    });

    testWidgets('tambah lalu ubah calon tercermin pada daftar', (tester) async {
      await loginAsDemo(tester);
      await bukaDataCalon(tester);
      await bukaFormTambah(tester);

      // Daftar diurutkan dari ID simulasi terkecil, jadi SIM-000 dipakai agar
      // baris baru langsung terlihat di atas tanpa perlu menggulir.
      await tester.enterText(find.byKey(const Key('candidate-code')), 'SIM-000');
      await tester.enterText(
          find.byKey(const Key('candidate-name')), 'Calon Simulasi F');
      await tester.enterText(
          find.byKey(const Key('candidate-dusun')), 'Dusun Contoh 4');
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();

      expect(
        find.text('Calon Calon Simulasi F (SIM-000) tersimpan.'),
        findsOneWidget,
      );
      expect(find.text('Calon Simulasi F'), findsOneWidget);

      await tester.tap(find.byTooltip('Ubah').first);
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('candidate-name')), 'Calon Simulasi A Revisi');
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();

      expect(find.text('Calon Simulasi A Revisi'), findsOneWidget);
    });

    testWidgets('ID simulasi terkunci saat mengubah data', (tester) async {
      await loginAsDemo(tester);
      await bukaDataCalon(tester);
      await tester.tap(find.byTooltip('Ubah').first);
      await tester.pumpAndSettle();

      final field = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const Key('candidate-code')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.readOnly, isTrue);
    });

    testWidgets('hapus dapat dibatalkan lalu dikonfirmasi', (tester) async {
      await loginAsDemo(tester);
      await bukaDataCalon(tester);

      await tester.tap(find.byTooltip('Hapus').first);
      await tester.pumpAndSettle();
      expect(find.text('Hapus data calon?'), findsOneWidget);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.textContaining('SIM-001'), findsOneWidget);

      await tester.tap(find.byTooltip('Hapus').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-delete')));
      await tester.pumpAndSettle();
      expect(find.textContaining('SIM-001'), findsNothing);

      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byTooltip('Hapus').first);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('confirm-delete')));
        await tester.pumpAndSettle();
      }
      expect(find.text('Belum ada data'), findsOneWidget);
      expect(
        find.text('Klik "Tambah calon" untuk memasukkan data pertama.'),
        findsOneWidget,
      );
    });

    testWidgets('nilai kriteria yang diubah memengaruhi skor', (tester) async {
      await loginAsDemo(tester);
      await bukaDataCalon(tester);
      expect(find.text('77.0'), findsOneWidget);

      await tester.tap(find.byTooltip('Ubah').first);
      await tester.pumpAndSettle();
      final c1 = find.byKey(const Key('candidate-score-C1'));
      await tester.ensureVisible(c1);
      await tester.pumpAndSettle();
      await tester.tap(c1);
      await tester.pumpAndSettle();
      await tester.tap(find.text('1 – Sangat rendah').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();

      expect(find.text('61.0'), findsOneWidget);
    });
  });

  group('Proses prioritas', () {
    testWidgets('tombol proses menyimpan snapshot dan membuka hasil',
        (tester) async {
      await loginAsDemo(tester);
      await tester.tap(find.text('Penilaian & Prioritas'));
      await tester.pumpAndSettle();

      await gulirKe(tester, find.byKey(const Key('proses-prioritas')));
      await tester.tap(find.byKey(const Key('proses-prioritas')));
      await tester.pumpAndSettle();

      expect(
        find.text('Hasil prioritas tersimpan sebagai snapshot baru.'),
        findsOneWidget,
      );
      expect(find.text('Peringkat calon'), findsOneWidget);
      expect(find.textContaining('SIM-001'), findsOneWidget);
      expect(find.text('77.0'), findsOneWidget);
    });

    testWidgets('hasil kosong menjelaskan cara membuat snapshot',
        (tester) async {
      await loginAsDemo(tester);
      await tester.tap(find.text('Hasil Prioritas'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Belum ada hasil'), findsOneWidget);
      expect(find.textContaining('Proses Prioritas'), findsOneWidget);
    });
  });

  group('Mode dokumentasi', () {
    testWidgets('halaman 6 membuka form dengan pesan validasi', (tester) async {
      await tester.pumpWidget(const BLTDDApp(screenshotPage: 6));
      await tester.pumpAndSettle();
      expect(find.text('Tambah calon penerima'), findsOneWidget);
      expect(find.text('ID simulasi wajib diisi.'), findsOneWidget);
    });
  });
}
