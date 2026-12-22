import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/data/data_simulasi.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/kriteria.dart';
import 'package:blt_dd_prioritas/models/peran.dart';
import 'package:blt_dd_prioritas/services/layanan_memori.dart';
import 'package:blt_dd_prioritas/services/pengecualian.dart';

/// Calon uji dengan nilai seragam supaya perhitungannya mudah diperiksa.
CalonPenerima contohCalon(String id, {List<int?>? nilai}) => CalonPenerima(
      idSimulasi: id,
      namaLabel: 'Warga Simulasi',
      dusun: 'Dusun A',
      nilai: nilai ?? const [1, 1, 1, 1, 1, 1, 1],
    );

void main() {
  group('Kriteria', () {
    test('ada tujuh kriteria dengan total bobot 100 persen', () {
      expect(criteria, hasLength(7));
      expect(
        criteria.map((k) => k.code).toSet(),
        {'C1', 'C2', 'C3', 'C4', 'C5', 'C6', 'C7'},
      );
      expect(totalWeightPercent, 100);
    });

    test('batas nilai C2 lima belas, kriteria lain lima', () {
      expect(batasNilai('C2'), 15);
      for (final kode in ['C1', 'C3', 'C4', 'C5', 'C6', 'C7']) {
        expect(batasNilai(kode), 5, reason: 'kriteria $kode');
      }
    });

    test('field Firestore memakai huruf kecil c1 sampai c7', () {
      expect(criteria.map((k) => k.field).toList(),
          ['c1', 'c2', 'c3', 'c4', 'c5', 'c6', 'c7']);
    });
  });

  group('Skor SAW', () {
    test('berada di rentang 0 sampai 1 dan skor 100 adalah kali seratus', () {
      for (final calon in daftarCalonAwal()) {
        final skor = calon.skorSaw();
        expect(skor, greaterThanOrEqualTo(0));
        expect(skor, lessThanOrEqualTo(1.000001));
        expect(calon.skorOutOf100, closeTo(skor * 100, 0.0001));
      }
    });

    test('SIM-001 tetap peringkat pertama dengan skor 77,0', () {
      final urut = urutkanCalon(daftarCalonAwal());
      expect(urut.first.idSimulasi, 'SIM-001');
      expect(urut.first.skorOutOf100, closeTo(77.0, 0.001));
    });

    test('urutan selalu menurun dari skor tertinggi', () {
      final urut = urutkanCalon(daftarCalonAwal());
      for (var i = 0; i < urut.length - 1; i++) {
        expect(
          urut[i].skorSaw(),
          greaterThanOrEqualTo(urut[i + 1].skorSaw()),
          reason: 'posisi $i',
        );
      }
    });

    test('skor sama diurutkan memakai kode simulasi', () {
      final urut = urutkanCalon([
        contohCalon('SIM-020'),
        contohCalon('SIM-010'),
      ]);
      expect(urut.map((c) => c.idSimulasi).toList(), ['SIM-010', 'SIM-020']);
    });

    test('nilai C2 tidak membuat skor melewati 100', () {
      final penuh = contohCalon('SIM-777', nilai: const [5, 15, 5, 5, 5, 5, 5]);
      expect(penuh.skorOutOf100, closeTo(100.0, 0.001));
    });
  });

  group('Kontrak dokumen Firestore', () {
    test('toMap memuat c1..c7, dibuatOleh, dan cap waktu', () {
      final map = daftarCalonAwal().first.toMap('uid-1');
      expect(map.keys, containsAll(['idSimulasi', 'namaLabel', 'dusun', 'catatan']));
      for (final k in criteria) {
        expect(map.containsKey(k.field), isTrue, reason: 'field ${k.field}');
      }
      expect(map['dibuatOleh'], 'uid-1');
      expect(map.containsKey('createdAt'), isTrue);
      expect(map.containsKey('updatedAt'), isTrue);
      expect(map.containsKey('c8'), isFalse);
    });

    test('toMapPerubahan tidak menghapus jejak audit', () {
      final map = daftarCalonAwal().first.toMapPerubahan('uid-2');
      expect(map.containsKey('createdAt'), isFalse);
      expect(map.containsKey('dibuatOleh'), isFalse);
      expect(map['diubahOleh'], 'uid-2');
      expect(map.containsKey('updatedAt'), isTrue);
    });

    test('fromMap mengembalikan nilai yang sama', () {
      final asal = daftarCalonAwal().first;
      final pulih = CalonPenerima.fromMap(asal.idSimulasi, asal.toMap('uid-1'));
      expect(pulih.idSimulasi, asal.idSimulasi);
      expect(pulih.namaLabel, asal.namaLabel);
      expect(pulih.nilai, asal.nilai);
      expect(pulih.lengkap, isTrue);
    });

    test('calon dengan nilai kosong dianggap belum lengkap', () {
      final belum = contohCalon('SIM-888', nilai: const [1, 1, null, 1, 1, 1, 1]);
      expect(belum.lengkap, isFalse);
      expect(belum.kriteriaKurang, ['C3']);
    });
  });

  group('LayananMemori', () {
    test('daftar calon diurutkan dari ID simulasi terkecil', () async {
      // Urutan tidak boleh bergantung pada waktu dibuat: resolusi jam
      // berbeda antara Windows dan Linux pernah membuat daftar tampil
      // terbalik di Linux, sementara tetap benar di Windows.
      final layanan = LayananMemori();
      final ids = (await layanan.streamCalonPenerima().first)
          .map((c) => c.idSimulasi)
          .toList();
      expect(ids, [
        'SIM-001',
        'SIM-002',
        'SIM-003',
        'SIM-004',
        'SIM-005',
      ]);

      // Menambah calon baru tidak mengubah urutan yang sudah ada.
      await layanan.tambahCalonPenerima(contohCalon('SIM-000'), 'uid-1');
      final ids2 = (await layanan.streamCalonPenerima().first)
          .map((c) => c.idSimulasi)
          .toList();
      expect(ids2.first, 'SIM-000');
      expect(ids2[1], 'SIM-001');
    });

    test('waktu dibuat data contoh berurutan dan tetap', () async {
      final a = LayananMemori();
      final b = LayananMemori();
      final waktuA = (await a.streamCalonPenerima().first)
          .map((c) => c.createdAt)
          .toList();
      final waktuB = (await b.streamCalonPenerima().first)
          .map((c) => c.createdAt)
          .toList();
      expect(waktuA, waktuB);
      for (var i = 1; i < waktuA.length; i++) {
        expect(waktuA[i]!.isAfter(waktuA[i - 1]!), isTrue);
      }
    });

    test('ID simulasi ganda ditolak', () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.tambahCalonPenerima(contohCalon('SIM-100'), 'uid-1');
      await expectLater(
        layanan.tambahCalonPenerima(contohCalon('SIM-100'), 'uid-1'),
        throwsA(isA<DataGandaException>()),
      );
      expect(layanan.jumlahCalon, 1);
    });

    test('proses prioritas ditolak bila belum ada calon', () async {
      final layanan = LayananMemori(calonAwal: []);
      await expectLater(
        layanan.prosesDanSimpanHasil('uid-1'),
        throwsA(isA<ProsesPrioritasException>()),
      );
      expect(layanan.jumlahHasil, 0);
    });

    test('proses prioritas ditolak bila ada nilai kosong', () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.tambahCalonPenerima(
        contohCalon('SIM-101', nilai: const [1, 1, null, 1, 1, 1, 1]),
        'uid-1',
      );
      await expectLater(
        layanan.prosesDanSimpanHasil('uid-1'),
        throwsA(
          isA<ProsesPrioritasException>().having(
            (e) => e.pesan,
            'pesan',
            contains('SIM-101'),
          ),
        ),
      );
    });

    test('proses prioritas menyimpan snapshot berurutan menurun', () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.tambahCalonPenerima(
        contohCalon('SIM-102', nilai: const [1, 1, 1, 1, 1, 1, 1]),
        'uid-1',
      );
      await layanan.tambahCalonPenerima(
        contohCalon('SIM-103', nilai: const [5, 15, 5, 5, 5, 5, 5]),
        'uid-1',
      );

      await layanan.prosesDanSimpanHasil('uid-1');
      final hasil = await layanan.streamHasilTerbaru().first;

      expect(hasil, isNotNull);
      expect(hasil!.jumlahCalon, 2);
      expect(hasil.peringkat.first.idSimulasi, 'SIM-103');
      expect(hasil.peringkat.first.skorAkhir, closeTo(100.0, 0.001));
      expect(hasil.peringkat.last.peringkat, 2);
      // Denormalisasi: nama dan dusun ikut tersalin ke snapshot.
      expect(hasil.peringkat.first.namaLabel, 'Warga Simulasi');
      expect(hasil.peringkat.first.dusun, 'Dusun A');
    });

    test('proses prioritas menerbitkan katalog publik', () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.tambahCalonPenerima(
        contohCalon('SIM-102', nilai: const [1, 1, 1, 1, 1, 1, 1]),
        'uid-1',
      );
      await layanan.tambahCalonPenerima(
        contohCalon('SIM-103', nilai: const [5, 15, 5, 5, 5, 5, 5]),
        'uid-1',
      );

      // Sebelum ada proses, katalog belum terbit.
      expect(await layanan.streamKatalogTerbaru().first, isNull);

      await layanan.prosesDanSimpanHasil('uid-1');
      final katalog = await layanan.streamKatalogTerbaru().first;

      expect(katalog, isNotNull);
      expect(katalog!.jumlahCalon, 2);
      expect(katalog.metode, 'SAW');
      expect(katalog.peringkat.first.idSimulasi, 'SIM-103');
      expect(katalog.peringkat.first.skorAkhir, closeTo(100.0, 0.001));
      // Katalog membawa periode yang sama dengan snapshot hasil.
      expect(katalog.periode, (await layanan.streamHasilTerbaru().first)!.periode);
    });

    test('proses kedua menambah snapshot, bukan menimpa', () async {
      final layanan = LayananMemori();
      await layanan.prosesDanSimpanHasil('uid-1');
      await layanan.prosesDanSimpanHasil('uid-1');
      expect(layanan.jumlahHasil, 2);
    });

    test('ubah mempertahankan createdAt dan dibuatOleh', () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.tambahCalonPenerima(contohCalon('SIM-104'), 'uid-pembuat');
      final sebelum = (await layanan.streamCalonPenerima().first).first;

      await layanan.ubahCalonPenerima(
        sebelum.copyWith(namaLabel: 'Nama Baru', nilai: const [2, 2, 2, 2, 2, 2, 2]),
        'uid-pembuat',
      );
      final sesudah = (await layanan.streamCalonPenerima().first).first;

      expect(sesudah.namaLabel, 'Nama Baru');
      expect(sesudah.dibuatOleh, 'uid-pembuat');
      expect(sesudah.diubahOleh, 'uid-pembuat');
      expect(sesudah.createdAt, sebelum.createdAt);
    });

    test('ubah data milik petugas lain ditolak', () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.tambahCalonPenerima(contohCalon('SIM-106'), 'uid-pembuat');
      final calon = (await layanan.streamCalonPenerima().first).first;

      await expectLater(
        layanan.ubahCalonPenerima(
          calon.copyWith(namaLabel: 'Diubah Orang Lain'),
          'uid-lain',
        ),
        throwsA(isA<OperasiDitolakException>()),
      );
      final tetap = (await layanan.streamCalonPenerima().first).first;
      expect(tetap.namaLabel, calon.namaLabel);
    });

    test('hapus data milik petugas lain ditolak', () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.tambahCalonPenerima(contohCalon('SIM-107'), 'uid-pembuat');

      await expectLater(
        layanan.hapusCalonPenerima('SIM-107', 'uid-lain'),
        throwsA(isA<OperasiDitolakException>()),
      );
      expect(layanan.jumlahCalon, 1);
    });

    test('data contoh tanpa pemilik boleh dirapikan siapa pun', () async {
      final layanan = LayananMemori();
      final calon = (await layanan.streamCalonPenerima().first).first;
      expect(calon.dibuatOleh, isEmpty);

      await layanan.ubahCalonPenerima(
        calon.copyWith(catatan: 'Dirapikan petugas'),
        'uid-siapa-saja',
      );
      final sesudah = (await layanan.streamCalonPenerima().first).first;
      expect(sesudah.catatan, 'Dirapikan petugas');
    });

    test('hapus menghilangkan calon tetapi snapshot tetap ada', () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.tambahCalonPenerima(contohCalon('SIM-105'), 'uid-1');
      await layanan.prosesDanSimpanHasil('uid-1');

      await layanan.hapusCalonPenerima('SIM-105', 'uid-1');

      expect(layanan.jumlahCalon, 0);
      expect(layanan.jumlahHasil, 1);
      final hasil = await layanan.streamHasilTerbaru().first;
      expect(hasil!.peringkat.single.idSimulasi, 'SIM-105');
    });

    test('hapus data yang tidak ada ditolak dengan pesan jelas', () async {
      final layanan = LayananMemori(calonAwal: []);
      await expectLater(
        layanan.hapusCalonPenerima('SIM-999', 'uid-1'),
        throwsA(isA<OperasiDitolakException>()),
      );
    });

    test('profil pengguna hanya dibuat sekali', () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.simpanPenggunaSaatLogin(
        uid: 'uid-1',
        email: 'petugas@desa.id',
        namaLengkap: 'Nabhan',
      );
      await layanan.simpanPenggunaSaatLogin(
        uid: 'uid-1',
        email: 'petugas@desa.id',
        namaLengkap: 'Nama Lain',
      );
      final pengguna = await layanan.streamPengguna('uid-1').first;
      expect(pengguna!.namaLengkap, 'Nabhan');
      // Peran default adalah pemohon. Nilai lama 'petugas' dinormalisasi
      // menjadi 'pemohon' supaya perbandingan peran konsisten.
      expect(pengguna.role, Peran.pemohon);
    });

    test('peran admin yang sudah ditetapkan tidak ditimpa saat login lagi',
        () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.simpanPenggunaSaatLogin(
        uid: 'uid-admin',
        email: 'admin@desa.id',
        namaLengkap: 'Kepala Desa',
        peran: Peran.admin,
      );
      await layanan.simpanPenggunaSaatLogin(
        uid: 'uid-admin',
        email: 'admin@desa.id',
        namaLengkap: 'Nama Lain',
        peran: Peran.pemohon,
      );
      final pengguna = await layanan.streamPengguna('uid-admin').first;
      expect(pengguna!.role, Peran.admin);
      expect(pengguna.isAdmin, isTrue);
    });

    test('hapus profil pengguna menghapus profil saja, data calon tetap ada',
        () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.simpanPenggunaSaatLogin(
        uid: 'uid-1',
        email: 'petugas@desa.id',
        namaLengkap: 'Nabhan',
      );
      await layanan.tambahCalonPenerima(contohCalon('SIM-110'), 'uid-1');

      await layanan.hapusProfilPengguna('uid-1');

      expect(await layanan.streamPengguna('uid-1').first, isNull);
      expect(layanan.jumlahCalon, 1);
    });

    test('hapus profil pengguna yang tidak ada tidak menyebabkan galat',
        () async {
      final layanan = LayananMemori(calonAwal: []);
      await layanan.hapusProfilPengguna('uid-tidak-ada');
      expect(await layanan.streamPengguna('uid-tidak-ada').first, isNull);
    });

    test('hasil prioritas menyimpan periode berformat tahun-bulan', () async {
      final layanan = LayananMemori();
      await layanan.prosesDanSimpanHasil('uid-1');
      final hasil = await layanan.streamHasilTerbaru().first;
      expect(hasil!.periode, matches(RegExp(r'^\d{4}-\d{2}$')));
      expect(hasil.metode, 'SAW');
      expect(hasil.diprosesOleh, 'uid-1');
    });

    test('snapshot dapat dibaca ulang dari peta dokumen', () {
      final asal = HasilPrioritas.dariCalon(
        idHasil: 'hasil-9',
        calon: daftarCalonAwal(),
        diprosesOleh: 'uid-1',
        waktu: DateTime(2026, 11, 24),
      );
      final pulih = HasilPrioritas.fromMap('hasil-9', asal.toMap());
      expect(pulih.periode, '2026-11');
      expect(pulih.peringkat.length, asal.peringkat.length);
      expect(pulih.peringkat.first.idSimulasi, asal.peringkat.first.idSimulasi);
    });
  });
}
