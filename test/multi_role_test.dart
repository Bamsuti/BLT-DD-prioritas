import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/main.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/peran.dart';
import 'package:blt_dd_prioritas/models/permintaan_persetujuan.dart';
import 'package:blt_dd_prioritas/services/app_backend.dart';
import 'package:blt_dd_prioritas/services/layanan_memori.dart';
import 'package:blt_dd_prioritas/services/pengecualian.dart';
import 'package:blt_dd_prioritas/utils/metrik_bisnis.dart';

/// Pengujian multi-role (Minggu 15).
///
/// Cakupannya tiga lapis RBAC:
///   1. antarmuka — pemohon tidak melihat menu admin;
///   2. lapisan layanan — pemohon tidak bisa menyetujui permintaan;
///   3. server — diperiksa lewat isi `firestore.rules` (dokumen).
///
/// Lapis kedua diuji paling dalam karena itulah lapisan yang menahan
/// pemanggil yang mengirim permintaan langsung ke layanan, bukan lewat
/// tombol di layar.
void main() {
  setUp(AppBackend.resetForTest);

  /// Calon uji yang nilainya lengkap.
  CalonPenerima calonLengkap({String id = 'SIM-900'}) => CalonPenerima(
        idSimulasi: id,
        namaLabel: 'Calon Uji Persetujuan',
        dusun: 'Dusun Uji',
        nilai: const [3, 3, 3, 3, 3, 3, 3],
      );

  /// Membuat layanan memori dengan satu admin dan satu pemohon.
  Future<LayananMemori> layananSiap() async {
    final layanan = LayananMemori(calonAwal: []);
    await layanan.simpanPenggunaSaatLogin(
      uid: 'uid-admin',
      email: 'admin@desa.id',
      namaLengkap: 'Kepala Desa',
      peran: Peran.admin,
    );
    await layanan.simpanPenggunaSaatLogin(
      uid: 'uid-pemohon',
      email: 'petugas@desa.id',
      namaLengkap: 'Petugas Desa',
      peran: Peran.pemohon,
    );
    return layanan;
  }

  group('Peran', () {
    test('admin dikenali dari nilai admin', () {
      expect(Peran.adalahAdmin('admin'), isTrue);
      expect(Peran.adalahAdmin('pemohon'), isFalse);
      expect(Peran.adalahAdmin(null), isFalse);
    });

    test('nilai lama petugas diperlakukan sama dengan pemohon', () {
      expect(Peran.adalahPemohon('petugas'), isTrue);
      expect(Peran.adalahPemohon('pemohon'), isTrue);
      expect(Peran.boleh('petugas', Peran.adminSaja), isFalse);
      expect(Peran.boleh('petugas', Peran.pemohonSaja), isTrue);
      expect(Peran.boleh('admin', Peran.adminSaja), isTrue);
    });

    test('nilai role dari Firestore dinormalisasi', () {
      expect(Peran.normalisasi('petugas'), Peran.pemohon);
      expect(Peran.normalisasi('admin'), Peran.admin);
      expect(Peran.normalisasi(null), Peran.pemohon);
    });

    test('nama peran yang ditampilkan ramah untuk pengguna', () {
      expect(Peran.namaTampil('admin'), 'Admin Desa');
      expect(Peran.namaTampil('pemohon'), 'Pemohon');
      expect(Peran.namaTampil('aneh'), 'Pengguna');
    });
  });

  group('Alasan keputusan', () {
    test('alasan kurang dari lima karakter ditolak', () {
      expect(PermintaanPersetujuan.alasanSah('oke'), isFalse);
      expect(PermintaanPersetujuan.alasanSah('    '), isFalse);
      expect(PermintaanPersetujuan.alasanSah(null), isFalse);
      expect(PermintaanPersetujuan.alasanSah('sudah sesuai'), isTrue);
      expect(PermintaanPersetujuan.alasanSah('  ok  '), isFalse);
    });
  });

  group('Lapis layanan — persetujuan', () {
    test('pemohon tidak bisa menyetujui permintaan', () async {
      final layanan = await layananSiap();
      await layanan.kirimPermintaanPersetujuan(
        calon: calonLengkap(),
        uid: 'uid-pemohon',
        namaPengusul: 'Petugas Desa',
      );

      var ditolak = false;
      try {
        await layanan.setujuiPermintaan(
          idPermintaan: 'perm-001',
          alasan: 'Data sudah sesuai',
          uid: 'uid-pemohon',
          nama: 'Petugas Desa',
        );
      } on OperasiDitolakException catch (e) {
        ditolak = true;
        expect(e.pesan, contains('Admin Desa'));
      }
      expect(ditolak, isTrue);
    });

    test('pemohon tidak bisa menolak permintaan', () async {
      final layanan = await layananSiap();
      await layanan.kirimPermintaanPersetujuan(
        calon: calonLengkap(),
        uid: 'uid-pemohon',
        namaPengusul: 'Petugas Desa',
      );

      expect(
        () => layanan.tolakPermintaan(
          idPermintaan: 'perm-001',
          alasan: 'Data kurang lengkap',
          uid: 'uid-pemohon',
          nama: 'Petugas Desa',
        ),
        throwsA(isA<OperasiDitolakException>()),
      );
    });

    test('alasan kosong ditolak walau pemanggil admin', () async {
      final layanan = await layananSiap();
      await layanan.kirimPermintaanPersetujuan(
        calon: calonLengkap(),
        uid: 'uid-pemohon',
        namaPengusul: 'Petugas Desa',
      );

      expect(
        () => layanan.setujuiPermintaan(
          idPermintaan: 'perm-001',
          alasan: '  ',
          uid: 'uid-admin',
          nama: 'Kepala Desa',
        ),
        throwsA(isA<OperasiDitolakException>()),
      );
    });

    test('admin bisa menyetujui dengan alasan yang sah', () async {
      final layanan = await layananSiap();
      await layanan.kirimPermintaanPersetujuan(
        calon: calonLengkap(),
        uid: 'uid-pemohon',
        namaPengusul: 'Petugas Desa',
      );

      await layanan.setujuiPermintaan(
        idPermintaan: 'perm-001',
        alasan: 'Data sudah sesuai dan dapat diproses',
        uid: 'uid-admin',
        nama: 'Kepala Desa',
      );

      final daftar = await layanan.streamPermintaanPersetujuan().first;
      expect(daftar.length, 1);
      expect(daftar.first.status, StatusPersetujuan.disetujui);
      expect(daftar.first.alasan, 'Data sudah sesuai dan dapat diproses');
      expect(daftar.first.ditinjauOlehNama, 'Kepala Desa');
    });

    test('permintaan yang sudah diputuskan tidak bisa diputus ulang',
        () async {
      final layanan = await layananSiap();
      await layanan.kirimPermintaanPersetujuan(
        calon: calonLengkap(),
        uid: 'uid-pemohon',
        namaPengusul: 'Petugas Desa',
      );
      await layanan.setujuiPermintaan(
        idPermintaan: 'perm-001',
        alasan: 'Data sudah sesuai dan dapat diproses',
        uid: 'uid-admin',
        nama: 'Kepala Desa',
      );

      expect(
        () => layanan.tolakPermintaan(
          idPermintaan: 'perm-001',
          alasan: 'Berubah pikiran',
          uid: 'uid-admin',
          nama: 'Kepala Desa',
        ),
        throwsA(isA<OperasiDitolakException>()),
      );
    });

    test('calon yang belum dinilai lengkap tidak bisa diajukan', () async {
      final layanan = await layananSiap();
      const calonBelumLengkap = CalonPenerima(
        idSimulasi: 'SIM-901',
        namaLabel: 'Belum Lengkap',
        dusun: 'Dusun Uji',
        nilai: [3, 3, 3, null, 3, 3, 3],
      );

      expect(
        () => layanan.kirimPermintaanPersetujuan(
          calon: calonBelumLengkap,
          uid: 'uid-pemohon',
          namaPengusul: 'Petugas Desa',
        ),
        throwsA(isA<OperasiDitolakException>()),
      );
    });

    test('permintaan ganda untuk calon yang sama ditolak', () async {
      final layanan = await layananSiap();
      await layanan.kirimPermintaanPersetujuan(
        calon: calonLengkap(),
        uid: 'uid-pemohon',
        namaPengusul: 'Petugas Desa',
      );

      expect(
        () => layanan.kirimPermintaanPersetujuan(
          calon: calonLengkap(),
          uid: 'uid-pemohon',
          namaPengusul: 'Petugas Desa',
        ),
        throwsA(isA<OperasiDitolakException>()),
      );
    });
  });

  group('Lapis layanan — management peran', () {
    test('hanya admin yang bisa mengubah peran', () async {
      final layanan = await layananSiap();

      expect(
        () => layanan.ubahPeranPengguna(
          uid: 'uid-pemohon',
          peran: Peran.admin,
          uidAdmin: 'uid-pemohon',
        ),
        throwsA(isA<OperasiDitolakException>()),
      );
    });

    test('admin bisa menaikkan pemohon menjadi admin', () async {
      final layanan = await layananSiap();
      await layanan.ubahPeranPengguna(
        uid: 'uid-pemohon',
        peran: Peran.admin,
        uidAdmin: 'uid-admin',
      );

      final pengguna =
          await layanan.streamPengguna('uid-pemohon').first;
      expect(pengguna!.role, Peran.admin);
      expect(pengguna.isAdmin, isTrue);
    });

    test('peran yang tidak dikenal ditolak', () async {
      final layanan = await layananSiap();
      expect(
        () => layanan.ubahPeranPengguna(
          uid: 'uid-pemohon',
          peran: 'ketua-desa',
          uidAdmin: 'uid-admin',
        ),
        throwsA(isA<OperasiDitolakException>()),
      );
    });
  });

  group('Metrik bisnis', () {
    test('KPI menghitung empat angka utama dengan benar', () {
      final daftarCalon = <CalonPenerima>[
        calonLengkap(id: 'SIM-001'),
        calonLengkap(id: 'SIM-002'),
        const CalonPenerima(
          idSimulasi: 'SIM-003',
          namaLabel: 'Belum Lengkap',
          dusun: 'Dusun B',
          nilai: [3, 3, 3, null, 3, 3, 3],
        ),
      ];
      final permintaan = <PermintaanPersetujuan>[
        const PermintaanPersetujuan(
          id: 'p1',
          idSimulasi: 'SIM-001',
          namaCalon: 'A',
          dusun: 'Dusun A',
          pengusul: 'u1',
          pengusulNama: 'Petugas',
          status: StatusPersetujuan.disetujui,
        ),
        const PermintaanPersetujuan(
          id: 'p2',
          idSimulasi: 'SIM-002',
          namaCalon: 'B',
          dusun: 'Dusun A',
          pengusul: 'u1',
          pengusulNama: 'Petugas',
          status: StatusPersetujuan.ditolak,
        ),
        const PermintaanPersetujuan(
          id: 'p3',
          idSimulasi: 'SIM-003',
          namaCalon: 'C',
          dusun: 'Dusun B',
          pengusul: 'u1',
          pengusulNama: 'Petugas',
        ),
      ];

      final metrik = MetrikBisnis.hitung(
        calon: daftarCalon,
        permintaan: permintaan,
      );

      expect(metrik.totalCalon, 3);
      expect(metrik.calonLengkap, 2);
      expect(metrik.persentaseKelengkapan, closeTo(66.67, 0.01));
      expect(metrik.totalPermintaan, 3);
      expect(metrik.permintaanDisetujui, 1);
      expect(metrik.permintaanDitolak, 1);
      expect(metrik.permintaanMenunggu, 1);
      // Permintaan yang masih menunggu tidak dihitung sebagai penolakan.
      expect(metrik.persentasePersetujuan, 50);
      expect(metrik.belumAdaKeputusan, isFalse);
    });

    test('KPI pada data kosong tidak menghasilkan NaN', () {
      final metrik = MetrikBisnis.hitung(calon: const [], permintaan: const []);
      expect(metrik.totalCalon, 0);
      expect(metrik.persentaseKelengkapan, 0);
      expect(metrik.rataRataSkor, 0);
      expect(metrik.persentasePersetujuan, 0);
      expect(metrik.belumAdaKeputusan, isTrue);
      expect(metrik.sebaranDusun, isEmpty);
    });

    test('sebaran dusun dihitung per dusun dan diurutkan', () {
      final sebaran = MetrikBisnis.sebaranPerDusun([
        calonLengkap(id: 'SIM-001'),
        const CalonPenerima(
          idSimulasi: 'SIM-002',
          namaLabel: 'B',
          dusun: 'Dusun B',
          nilai: [3, 3, 3, null, 3, 3, 3],
        ),
        const CalonPenerima(
          idSimulasi: 'SIM-003',
          namaLabel: 'C',
          dusun: 'Dusun B',
          nilai: [3, 3, 3, 3, 3, 3, 3],
        ),
      ]);

      expect(sebaran.length, 2);
      expect(sebaran.first.dusun, 'Dusun B');
      expect(sebaran.first.jumlahCalon, 2);
      expect(sebaran.first.jumlahLengkap, 1);
      expect(sebaran.first.persentaseLengkap, 50);
      expect(sebaran.last.dusun, 'Dusun Uji');
      expect(sebaran.last.jumlahCalon, 1);
      expect(sebaran.last.jumlahLengkap, 1);
    });

    test('dusun kosong diletakkan pada label Tanpa dusun', () {
      final sebaran = MetrikBisnis.sebaranPerDusun([
        const CalonPenerima(
          idSimulasi: 'SIM-001',
          namaLabel: 'A',
          dusun: '',
          nilai: [3, 3, 3, 3, 3, 3, 3],
        ),
      ]);
      expect(sebaran.single.dusun, 'Tanpa dusun');
    });
  });

  group('Lapis antarmuka', () {
    testWidgets('pemohon tidak melihat tab khusus admin', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), AppBackend.demoEmail);
      await tester.enterText(
          find.byKey(const Key('login-password')), AppBackend.demoPassword);
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard Bisnis'), findsNothing);
      expect(find.text('Persetujuan Pengajuan'), findsNothing);
      expect(find.text('Kelola Peran Pengguna'), findsNothing);
      // Empat tab dasar tetap ada.
      expect(find.text('Data Calon'), findsOneWidget);
    });

    testWidgets('admin melihat tiga tab tambahan', (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), AppBackend.adminDemoEmail);
      await tester.enterText(
          find.byKey(const Key('login-password')), AppBackend.adminDemoPassword);
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Dashboard Bisnis'), findsOneWidget);
      expect(find.text('Persetujuan Pengajuan'), findsOneWidget);
      expect(find.text('Kelola Peran Pengguna'), findsOneWidget);
    });

    testWidgets('halaman persetujuan menolak alasan yang terlalu pendek',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const BLTDDApp());
      await tester.enterText(
          find.byKey(const Key('login-email')), AppBackend.adminDemoEmail);
      await tester.enterText(
          find.byKey(const Key('login-password')), AppBackend.adminDemoPassword);
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();

      // Pemohon (=admin demo) mengajukan permintaan lebih dulu.
      await tester.tap(find.text('Penilaian & Prioritas'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('ajukan-SIM-001')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ajukan-SIM-001')));
      await tester.pumpAndSettle();

      // Buka halaman persetujuan.
      await tester.tap(find.text('Persetujuan Pengajuan'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('setujui-perm-001')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('setujui-perm-001')));
      await tester.pumpAndSettle();

      // Alasan kosong ditolak.
      await tester.tap(find.byKey(const Key('konfirmasi-keputusan')));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Alasan wajib diisi minimal 5 karakter'),
        findsOneWidget,
      );

      // Alasan yang cukup panjang diterima.
      await tester.enterText(
          find.byKey(const Key('alasan-field')),
          'Data sudah sesuai dan dapat diproses',
      );
      await tester.tap(find.byKey(const Key('konfirmasi-keputusan')));
      await tester.pumpAndSettle();
      expect(find.textContaining('disetujui'), findsWidgets);
    });
  });
}
