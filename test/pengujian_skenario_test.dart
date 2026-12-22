import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/main.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/services/app_backend.dart';
import 'package:blt_dd_prioritas/services/layanan_memori.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';

/// Skenario pengujian Minggu 14 (Pengujian dan Bug).
///
/// Empat kondisi yang wajib diuji menurut materi minggu 14:
///   1. input benar;
///   2. input salah;
///   3. data kosong;
///   4. koneksi gagal.
///
/// Kasus koneksi dibuat deterministik dengan memakai [LayananMemori] yang
/// punya sakelar simulasi galat. Dengan begitu hasilnya sama di setiap
/// mesin dan di setiap kali test dijalankan, berbeda dengan mencoba
/// memutus jaringan sungguhan.
void main() {
  setUp(AppBackend.resetForTest);

  /// Menyetel ukuran layar ponsel 390 piksel.
  ///
  /// Skenario ini ditulis untuk alur ponsel, jadi tab memakai NavigationBar
  /// (label pendek) dan bukan NavigationRail (label panjang).
  void layarPonsel(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  /// Masuk memakai akun demo petugas.
  Future<void> login(WidgetTester tester) async {
    await tester.pumpWidget(const BLTDDApp());
    await tester.enterText(
        find.byKey(const Key('login-email')), AppBackend.demoEmail);
    await tester.enterText(
        find.byKey(const Key('login-password')), AppBackend.demoPassword);
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pumpAndSettle();
  }

  /// Menunggu Snackbar yang sedang tampil menghilang.
  ///
  /// Snackbar muncul di bagian bawah layar dan menutupi NavigationBar.
  /// Kalau test menekan tab sebelum Snackbar selesai, ketukan mendarat
  /// pada Snackbar dan test gagal dengan pesan "No element".
  Future<void> tungguSnackBar(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  }

  /// Menghapus semua calon sampai daftarnya kosong.
  Future<void> hapusSemuaCalon(WidgetTester tester) async {
    await tester.tap(find.text('Data Calon'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      if (find.text('Belum ada data').evaluate().isNotEmpty) break;
      final tombol = find.byTooltip('Hapus').first;
      await tester.ensureVisible(tombol);
      await tester.pumpAndSettle();
      await tester.tap(tombol);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-delete')));
      await tester.pumpAndSettle();
      await tungguSnackBar(tester);
    }
  }

  group('Kondisi 1 — input benar', () {
    testWidgets('calon yang datanya lengkap bisa disimpan dan tampil',
        (tester) async {
      layarPonsel(tester);
      await login(tester);
      await tester.tap(find.text('Data Calon'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('add-candidate')));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('candidate-code')), 'SIM-000');
      await tester.enterText(
          find.byKey(const Key('candidate-name')), 'Calon Uji Sah');
      await tester.enterText(
          find.byKey(const Key('candidate-dusun')), 'Dusun Uji');
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();

      expect(
        find.text('Calon Calon Uji Sah (SIM-000) tersimpan.'),
        findsOneWidget,
      );
      expect(find.text('Calon Uji Sah'), findsOneWidget);
    });

    testWidgets('proses prioritas menghasilkan peringkat yang utuh',
        (tester) async {
      layarPonsel(tester);
      await login(tester);
      await tester.tap(find.text('Penilaian'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('proses-prioritas')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('proses-prioritas')));
      await tester.pumpAndSettle();

      expect(find.text('Peringkat calon'), findsOneWidget);
      expect(find.textContaining('SIM-001'), findsOneWidget);
    });
  });

  group('Kondisi 2 — input salah', () {
    testWidgets('form menolak data wajib yang kosong', (tester) async {
      layarPonsel(tester);
      await login(tester);
      await tester.tap(find.text('Data Calon'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add-candidate')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();

      expect(find.text('ID simulasi wajib diisi.'), findsOneWidget);
      expect(find.text('Nama label wajib diisi.'), findsOneWidget);
      expect(find.text('Dusun wajib diisi.'), findsOneWidget);
    });

    testWidgets('format ID simulasi yang salah ditolak', (tester) async {
      layarPonsel(tester);
      await login(tester);
      await tester.tap(find.text('Data Calon'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add-candidate')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('candidate-code')), 'BLT-1');
      await tester.enterText(
          find.byKey(const Key('candidate-name')), 'Calon Uji');
      await tester.enterText(
          find.byKey(const Key('candidate-dusun')), 'Dusun Uji');
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();

      expect(find.text('Format ID: SIM-001'), findsOneWidget);
    });

    testWidgets('ID simulasi yang sudah dipakai ditolak', (tester) async {
      layarPonsel(tester);
      await login(tester);
      await tester.tap(find.text('Data Calon'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add-candidate')));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('candidate-code')), 'SIM-001');
      await tester.enterText(
          find.byKey(const Key('candidate-name')), 'Calon Duplikat');
      await tester.enterText(
          find.byKey(const Key('candidate-dusun')), 'Dusun Uji');
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();

      expect(find.text('ID SIM-001 sudah dipakai.'), findsOneWidget);
    });

    testWidgets('login menolak kata sandi yang salah', (tester) async {
      layarPonsel(tester);
      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), AppBackend.demoEmail);
      await tester.enterText(
          find.byKey(const Key('login-password')), 'salah-total');
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('kata sandi tidak sesuai'),
        findsOneWidget,
      );
      expect(AppBackend.hasSession, isFalse);
    });
  });

  group('Kondisi 3 — data kosong', () {
    testWidgets('daftar kosong menjelaskan cara menambah data pertama',
        (tester) async {
      layarPonsel(tester);
      await login(tester);
      await hapusSemuaCalon(tester);

      expect(find.text('Belum ada data'), findsOneWidget);
      expect(
        find.text('Klik "Tambah calon" untuk memasukkan data pertama.'),
        findsOneWidget,
      );
    });

    testWidgets('halaman hasil kosong memberi petunjuk menjalankan proses',
        (tester) async {
      layarPonsel(tester);
      await login(tester);
      await tester.tap(find.text('Hasil'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Belum ada hasil'), findsOneWidget);
      expect(find.textContaining('Proses Prioritas'), findsOneWidget);
    });

    testWidgets('proses prioritas ditolak saat tidak ada data calon',
        (tester) async {
      layarPonsel(tester);
      await login(tester);
      await hapusSemuaCalon(tester);
      await tungguSnackBar(tester);

      await tester.tap(find.text('Penilaian'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('proses-prioritas')),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      // Tombol proses nonaktif saat daftar kosong.
      final tombol = tester.widget<FilledButton>(
        find.byKey(const Key('proses-prioritas')),
      );
      expect(tombol.onPressed, isNull);
    });
  });

  group('Kondisi 4 — koneksi gagal', () {
    testWidgets('gagal memuat menampilkan pesan dan tombol Coba Lagi',
        (tester) async {
      layarPonsel(tester);
      final layanan = LayananMemori(gagalMuat: true);
      await tester.pumpWidget(
        MaterialApp(home: _UjiPanelAliran(layanan: layanan)),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Tidak dapat terhubung ke server'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('coba-lagi')), findsOneWidget);
    });

    testWidgets('tombol Coba Lagi memulihkan tampilan setelah jaringan kembali',
        (tester) async {
      layarPonsel(tester);
      final layanan = LayananMemori(gagalMuat: true);
      await tester.pumpWidget(
        MaterialApp(home: _UjiPanelAliran(layanan: layanan)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('coba-lagi')), findsOneWidget);

      // Jaringan pulih, lalu pengguna menekan tombol pemulihan.
      layanan.aturSimulasiGagal(gagalMuat: false);
      await tester.tap(find.byKey(const Key('coba-lagi')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('coba-lagi')), findsNothing);
      expect(find.text('data siap'), findsOneWidget);
    });

    testWidgets('galat menulis memakai pesan yang menyebut cara mencoba lagi',
        (tester) async {
      layarPonsel(tester);
      final layanan = LayananMemori(calonAwal: [], gagalTulis: true);
      var pesan = '';
      try {
        await layanan.tambahCalonPenerima(
          _calonUji(),
          'uid-1',
        );
      } catch (error) {
        pesan = error.toString();
      }
      expect(pesan, contains('Jaringan bermasalah'));
      expect(pesan, contains('coba lagi'));
      expect(layanan.jumlahCalon, 0);
    });

    testWidgets('gagal menulis lewat antarmuka tidak menyimpan data',
        (tester) async {
      layarPonsel(tester);
      await login(tester);
      (AppBackend.layanan as LayananMemori)
          .aturSimulasiGagal(gagalTulis: true);

      await tester.tap(find.text('Data Calon'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('add-candidate')));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('candidate-code')), 'SIM-000');
      await tester.enterText(
          find.byKey(const Key('candidate-name')), 'Calon Gagal Simpan');
      await tester.enterText(
          find.byKey(const Key('candidate-dusun')), 'Dusun Uji');
      await tester.tap(find.byKey(const Key('candidate-save')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Jaringan bermasalah'), findsOneWidget);
      // Dialog tetap terbuka karena data belum tersimpan.
      expect(find.text('Calon Gagal Simpan'), findsOneWidget);

      // Tutup dialog tanpa menyimpan, lalu pastikan data baru tidak masuk
      // ke daftar calon.
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
      expect(find.text('Calon Gagal Simpan'), findsNothing);
    });
  });
}

/// Calon uji untuk memeriksa jalur penulisan yang gagal.
CalonPenerima _calonUji() => const CalonPenerima(
      idSimulasi: 'SIM-900',
      namaLabel: 'Calon Uji Koneksi',
      dusun: 'Dusun Uji',
      nilai: [3, 3, 3, 3, 3, 3, 3],
    );

/// Halaman uji kecil untuk memeriksa [PanelAliran] tanpa login.
///
/// Memakai widget [PanelAliran] yang sungguhan — bukan tiruan — supaya yang
/// diuji benar-benar perilaku yang dipakai halaman Data Calon, Beranda, dan
/// Hasil Prioritas di aplikasi.
class _UjiPanelAliran extends StatelessWidget {
  const _UjiPanelAliran({required this.layanan});

  final LayananMemori layanan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PanelAliran<List<CalonPenerima>>(
        stream: layanan.streamCalonPenerima(),
        builder: (context, data) {
          // Isinya sengaja sama untuk daftar kosong maupun terisi. Yang
          // diperiksa test adalah hilangnya tombol "Coba Lagi" dan adanya
          // teks ini setelah pemulihan.
          return const Center(child: Text('data siap'));
        },
      ),
    );
  }
}
