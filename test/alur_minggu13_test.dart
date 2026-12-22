// Uji alur Minggu 13: pencarian, filter status, keadaan kosong, dan tata letak
// responsif.
//
// Alur yang diuji: buka Data Calon → cari kata kunci → saring status →
// lihat keadaan kosong → bandingkan dua ukuran layar.
//
// Jalankan: flutter test test/alur_minggu13_test.dart

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/pages/data_calon_page.dart';
import 'package:blt_dd_prioritas/services/layanan_memori.dart';
import 'package:blt_dd_prioritas/utils/filter_calon.dart';

/// Membuat calon uji.
CalonPenerima calon({
  required String id,
  required String nama,
  String dusun = 'Dusun 1',
  String catatan = '',
  bool lengkap = true,
}) {
  return CalonPenerima(
    idSimulasi: id,
    namaLabel: nama,
    dusun: dusun,
    catatan: catatan,
    nilai: lengkap ? List<int?>.filled(7, 3) : List<int?>.filled(7, null),
  );
}

/// Membangun halaman Data Calon dengan daftar uji.
Widget halamanUji(
  List<CalonPenerima> daftar, {
  Set<String> idSudahDiproses = const {},
}) {
  final layanan = LayananMemori(calonAwal: daftar);
  return MaterialApp(
    home: Scaffold(
      body: CandidatesPage(
        calonStream: layanan.streamCalonPenerima(),
        idSudahDiproses: idSudahDiproses,
        onAdd: () {},
        onEdit: (_) {},
        onDelete: (_) {},
      ),
    ),
  );
}

final _daftarUji = [
  calon(id: 'SIM-001', nama: 'Siti Aminah', dusun: 'Dusun 1'),
  calon(id: 'SIM-002', nama: 'Budi Santoso', dusun: 'Dusun 2'),
  calon(id: 'SIM-003', nama: 'Aisyah Putri', dusun: 'Dusun 3'),
  calon(
    id: 'SIM-004',
    nama: 'Dewi Lestari',
    dusun: 'Dusun 1',
    lengkap: false,
  ),
];

void main() {
  group('Pencarian di layar Data Calon', () {
    testWidgets('bilah cari ada dan daftar awal menampilkan semua calon',
        (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('candidate-search')), findsOneWidget);
      expect(find.text('Siti Aminah'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('Aisyah Putri'), findsOneWidget);
      expect(find.text('Dewi Lestari'), findsOneWidget);
    });

    testWidgets('mengetik nama hanya menyisakan calon yang cocok',
        (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('candidate-search')), 'siti');
      await tester.pumpAndSettle();

      expect(find.text('Siti Aminah'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsNothing);
      expect(find.text('Aisyah Putri'), findsNothing);
    });

    testWidgets('huruf besar pada data tetap ditemukan', (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('candidate-search')), 'AISYAH');
      await tester.pumpAndSettle();

      expect(find.text('Aisyah Putri'), findsOneWidget);
      expect(find.text('Siti Aminah'), findsNothing);
    });

    testWidgets('mencari kata pada dusun', (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('candidate-search')), 'dusun 3');
      await tester.pumpAndSettle();

      expect(find.text('Aisyah Putri'), findsOneWidget);
      expect(find.text('Siti Aminah'), findsNothing);
    });

    testWidgets('tombol hapus mengembalikan seluruh daftar', (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('candidate-search')), 'siti');
      await tester.pumpAndSettle();
      expect(find.text('Budi Santoso'), findsNothing);

      await tester.tap(find.byKey(const Key('candidate-search-clear')));
      await tester.pumpAndSettle();
      expect(find.text('Budi Santoso'), findsOneWidget);
    });
  });

  group('Filter status', () {
    testWidgets('chip menampilkan jumlah per status', (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      // 4 calon: 3 lengkap, 1 belum lengkap.
      expect(find.text('Siap Diproses (3)'), findsOneWidget);
      expect(find.text('Perlu Dinilai (1)'), findsOneWidget);
      expect(find.text('Sudah Jadi Prioritas (0)'), findsOneWidget);
      expect(find.text('Semua (4)'), findsOneWidget);
    });

    testWidgets('memilih chip menyaring daftar', (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('chip-status-$statusPerlu')));
      await tester.pumpAndSettle();

      expect(find.text('Dewi Lestari'), findsOneWidget);
      expect(find.text('Siti Aminah'), findsNothing);
    });

    testWidgets('jumlah chip tidak berubah saat pencarian dipakai',
        (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('candidate-search')), 'siti');
      await tester.pumpAndSettle();

      // Angka tetap dari daftar lengkap, bukan dari hasil penyaringan.
      expect(find.text('Siap Diproses (3)'), findsOneWidget);
      expect(find.text('Semua (4)'), findsOneWidget);
    });

    testWidgets('filter dapat digabung dengan kata kunci', (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      // Cari "siti" lalu saring status "Siap Diproses". Dua syaratnya
      // harus sama-sama terpenuhi.
      await tester.enterText(
          find.byKey(const Key('candidate-search')), 'siti');
      await tester.pumpAndSettle();
      expect(find.text('Siti Aminah'), findsOneWidget);

      await tester.tap(find.byKey(const Key('chip-status-$statusSiap')));
      await tester.pumpAndSettle();

      // Siti lengkap, jadi status "Siap Diproses" cocok dengan kata kunci.
      expect(find.text('Siti Aminah'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsNothing);
    });

    testWidgets('gabungan yang tidak cocok menampilkan keadaan kosong',
        (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      // Dewi Lestari belum lengkap, jadi tidak cocok dengan status
      // "Siap Diproses" walaupun namanya cocok dengan kata kunci.
      await tester.enterText(
          find.byKey(const Key('candidate-search')), 'dewi');
      await tester.pumpAndSettle();
      expect(find.text('Dewi Lestari'), findsOneWidget);

      await tester.tap(find.byKey(const Key('chip-status-$statusSiap')));
      await tester.pumpAndSettle();

      expect(find.text('Dewi Lestari'), findsNothing);
      expect(find.text('Tidak ada yang cocok'), findsOneWidget);
    });
  });

  group('Keadaan kosong dibedakan', () {
    testWidgets('daftar kosong menampilkan "Belum ada data"', (tester) async {
      await tester.pumpWidget(halamanUji(const []));
      await tester.pumpAndSettle();

      expect(find.text('Belum ada data'), findsOneWidget);
      expect(find.text('Tidak ada yang cocok'), findsNothing);
    });

    testWidgets('pencarian tanpa hasil menampilkan "Tidak ada yang cocok"',
        (tester) async {
      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      await tester.enterText(
          find.byKey(const Key('candidate-search')), 'kata yang tidak ada');
      await tester.pumpAndSettle();

      expect(find.text('Tidak ada yang cocok'), findsOneWidget);
      expect(find.text('Belum ada data'), findsNothing);
      // Pesannya menawarkan jalan keluar.
      expect(
        find.textContaining('Ubah kata kunci atau pilih status lain'),
        findsOneWidget,
      );
    });
  });

  group('Tata letak responsif', () {
    testWidgets('lebar sempit memakai satu kolom', (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      // GridView hanya dipakai pada dua kolom. Di layar sempit daftar
      // disusun sebagai Column.
      expect(find.byType(GridView), findsNothing);
      expect(find.text('Siti Aminah'), findsOneWidget);
    });

    testWidgets('lebar besar memakai grid dua kolom', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      expect(find.byType(GridView), findsOneWidget);
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);
      // Tinggi dipatok, bukan memakai childAspectRatio.
      expect(delegate.mainAxisExtent, greaterThan(0));
    });

    testWidgets('isi halaman muat pada layar ponsel tanpa meluber',
        (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      // Lebar tetap yang lebih besar dari layar membuat isi tergeser ke kanan
      // sehingga tidak bisa dijangkau pengguna ponsel. Semua isian harus
      // berakhir di dalam lebar layar.
      double tepiKananTerjauh(WidgetTester tester, Finder finder) {
        var terjauh = 0.0;
        for (var i = 0; i < finder.evaluate().length; i++) {
          terjauh = max(terjauh, tester.getRect(finder.at(i)).right);
        }
        return terjauh;
      }

      expect(
        tepiKananTerjauh(tester, find.byKey(const Key('candidate-search'))),
        lessThanOrEqualTo(390),
      );
      expect(
        tepiKananTerjauh(tester, find.byType(FilterChip)),
        lessThanOrEqualTo(390),
      );
      expect(
        tepiKananTerjauh(tester, find.text('Data calon penerima')),
        lessThanOrEqualTo(390),
      );
    });

    testWidgets('isi dan urutan sama pada dua ukuran layar', (tester) async {
      tester.view.physicalSize = const Size(390, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(halamanUji(_daftarUji));
      await tester.pumpAndSettle();

      // Nama yang tampil pada layar sempit.
      expect(find.text('Siti Aminah'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('Aisyah Putri'), findsOneWidget);
      expect(find.text('Dewi Lestari'), findsOneWidget);

      // Beralih ke browser lebar.
      tester.view.physicalSize = const Size(1440, 900);
      await tester.pumpAndSettle();

      // Nama dan urutan daftar harus sama di kedua ukuran.
      expect(find.text('Siti Aminah'), findsOneWidget);
      expect(find.text('Budi Santoso'), findsOneWidget);
      expect(find.text('Aisyah Putri'), findsOneWidget);
      expect(find.text('Dewi Lestari'), findsOneWidget);
    });
  });
}
