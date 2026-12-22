// Unit test fungsi penyaringan dan penghitungan status (Minggu 13).
//
// Fungsi penyaringan ditulis sebagai fungsi murni di lib/utils/filter_calon.dart
// supaya bisa diuji tanpa Firebase dan tanpa membangun widget.
//
// Jalankan: flutter test test/filter_calon_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/utils/filter_calon.dart';

/// Membuat calon uji dengan tujuh kriteria terisi penuh.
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

void main() {
  final daftar = [
    calon(id: 'SIM-001', nama: 'Siti Aminah', dusun: 'Dusun 1'),
    calon(id: 'SIM-002', nama: 'Budi Santoso', dusun: 'Dusun 2'),
    calon(id: 'SIM-003', nama: 'Aisyah Putri', dusun: 'Dusun 3'),
    calon(
      id: 'SIM-004',
      nama: 'Dewi Lestari',
      dusun: 'Dusun 1',
      catatan: 'Perlu accompanied',
      lengkap: false,
    ),
  ];

  group('normalisasiKataKunci', () {
    test('memangkas spasi di awal dan akhir', () {
      expect(normalisasiKataKunci('  sim  '), 'sim');
    });

    test('mengubah huruf besar menjadi kecil', () {
      expect(normalisasiKataKunci('SITI'), 'siti');
    });

    test('menggabungkan spasi berlebih menjadi satu', () {
      expect(normalisasiKataKunci('Dusun   2'), 'dusun 2');
    });

    test('kunci kosong tetap kosong', () {
      expect(normalisasiKataKunci('    '), '');
    });
  });

  group('saringCalon - pencarian kata kunci', () {
    test('mencocokkan nama calon', () {
      final hasil = saringCalon(daftar, kataKunci: 'siti');
      expect(hasil.map((c) => c.idSimulasi), ['SIM-001']);
    });

    test('mencocokkan dusun', () {
      final hasil = saringCalon(daftar, kataKunci: 'dusun 3');
      expect(hasil.map((c) => c.idSimulasi), ['SIM-003']);
    });

    test('mencocokkan catatan', () {
      final hasil = saringCalon(daftar, kataKunci: 'accompanied');
      expect(hasil.map((c) => c.idSimulasi), ['SIM-004']);
    });

    test('mencocokkan ID simulasi', () {
      final hasil = saringCalon(daftar, kataKunci: 'sim-002');
      expect(hasil.map((c) => c.idSimulasi), ['SIM-002']);
    });

    test('huruf besar pada data tidak menghalangi pencocokan', () {
      final hasil = saringCalon(daftar, kataKunci: 'BUDI');
      expect(hasil.map((c) => c.idSimulasi), ['SIM-002']);
    });

    test('huruf kecil pada kunci menemukan data huruf besar', () {
      final hasil = saringCalon(daftar, kataKunci: 'aisyah');
      expect(hasil.map((c) => c.idSimulasi), ['SIM-003']);
    });

    test('spasi berlebih pada kunci diabaikan', () {
      final hasil = saringCalon(daftar, kataKunci: '   dusun   2  ');
      expect(hasil.map((c) => c.idSimulasi), ['SIM-002']);
    });

    test('kunci yang tidak ada menghasilkan daftar kosong', () {
      final hasil = saringCalon(daftar, kataKunci: 'tidak-ada-sama sekali');
      expect(hasil, isEmpty);
    });

    test('kunci kosong mengembalikan seluruh daftar', () {
      final hasil = saringCalon(daftar, kataKunci: '');
      expect(hasil.length, daftar.length);
    });

    test('daftar kosong menghasilkan daftar kosong', () {
      final hasil = saringCalon(const [], kataKunci: 'apa saja');
      expect(hasil, isEmpty);
    });
  });

  group('saringCalon - filter status', () {
    test('status perlu dinilai menangkap calon yang belum lengkap', () {
      final hasil = saringCalon(daftar, status: statusPerlu);
      expect(hasil.map((c) => c.idSimulasi), ['SIM-004']);
    });

    test('status siap diproses menangkap calon yang lengkap', () {
      final hasil = saringCalon(daftar, status: statusSiap);
      expect(hasil.map((c) => c.idSimulasi), ['SIM-001', 'SIM-002', 'SIM-003']);
    });

    test('status sudah jadi prioritas memakai ID hasil', () {
      final hasil = saringCalon(
        daftar,
        status: statusBerhasil,
        idSudahDiproses: const {'SIM-002'},
      );
      expect(hasil.map((c) => c.idSimulasi), ['SIM-002']);
    });

    test('status semua tidak membatasi hasil', () {
      final hasil = saringCalon(daftar, status: statusSemua);
      expect(hasil.length, daftar.length);
    });

    test('kata kunci dan status digabung: harus cocok keduanya', () {
      // SIM-001 cocok kata kunci "siti" dan status siap diproses.
      final cocokKeduanya = saringCalon(
        daftar,
        kataKunci: 'siti',
        status: statusSiap,
      );
      expect(cocokKeduanya.map((c) => c.idSimulasi), ['SIM-001']);

      // SIM-004 cocok kata kunci "siti"? tidak. Jadi hasil kosong walau
      // statusnya cocok.
      final tidakCocok = saringCalon(
        daftar,
        kataKunci: 'siti',
        status: statusPerlu,
      );
      expect(tidakCocok, isEmpty);
    });

    test('gabungan kata kunci dan status boleh menghasilkan kosong', () {
      final hasil = saringCalon(
        daftar,
        kataKunci: 'dewi',
        status: statusSiap,
      );
      expect(hasil, isEmpty);
    });
  });

  group('hitungStatus', () {
    test('menghitung jumlah per status dari daftar lengkap', () {
      final jumlah = hitungStatus(daftar);
      expect(jumlah[statusPerlu], 1);
      expect(jumlah[statusSiap], 3);
      expect(jumlah[statusBerhasil], 0);
      expect(jumlah['total'], 4);
    });

    test('calon yang sudah diproses dipindah ke status berhasil', () {
      final jumlah = hitungStatus(
        daftar,
        idSudahDiproses: const {'SIM-001', 'SIM-002'},
      );
      expect(jumlah[statusBerhasil], 2);
      expect(jumlah[statusSiap], 1);
      expect(jumlah[statusPerlu], 1);
      expect(jumlah['total'], 4);
    });

    test('jumlah tidak berubah saat pencarian dipakai', () {
      // Ini inti dari aturan modul: chip menghitung dari daftar lengkap,
      // bukan dari hasil penyaringan.
      final jumlahLengkap = hitungStatus(daftar);
      final hasilSaring = saringCalon(daftar, kataKunci: 'siti');
      final jumlahSetelahCari = hitungStatus(daftar);
      expect(hasilSaring.length, 1);
      expect(jumlahSetelahCari[statusSiap], jumlahLengkap[statusSiap]);
      expect(jumlahSetelahCari['total'], jumlahLengkap['total']);
    });

    test('daftar kosong menghasilkan jumlah nol', () {
      final jumlah = hitungStatus(const []);
      expect(jumlah[statusPerlu], 0);
      expect(jumlah[statusSiap], 0);
      expect(jumlah[statusBerhasil], 0);
      expect(jumlah['total'], 0);
    });

    test('semua status memiliki kunci di hasil', () {
      final jumlah = hitungStatus(daftar);
      for (final s in statusTersedia) {
        expect(jumlah.containsKey(s), isTrue, reason: s);
      }
    });
  });

  group('filterAktif', () {
    test('true bila ada kata kunci', () {
      expect(filterAktif('siti', statusSemua), isTrue);
    });

    test('true bila ada status terpilih', () {
      expect(filterAktif('', statusSiap), isTrue);
    });

    test('false bila tidak ada filter sama sekali', () {
      expect(filterAktif('', statusSemua), isFalse);
      expect(filterAktif('   ', statusSemua), isFalse);
    });
  });

  group('statusCalon', () {
    test('calon belum lengkap berstatus perlu dinilai', () {
      expect(statusCalon(daftar[3]), statusPerlu);
    });

    test('calon lengkap berstatus siap diproses', () {
      expect(statusCalon(daftar[0]), statusSiap);
    });

    test('calon yang sudah diproses berstatus sudah jadi prioritas', () {
      expect(
        statusCalon(daftar[0], idSudahDiproses: const {'SIM-001'}),
        statusBerhasil,
      );
    });
  });

  // Pengurutan diuji pada grup terpisah agar_FAILURE test lain mudah
  // ditelusuri bila ada yang gagal.
  mainUrutan();
}

/// Unit test pengurutan daftar (Minggu 13).
///
/// Pengurutan juga ditulis sebagai fungsi murni supaya bisa diuji tanpa
/// widget. Yang diperiksa bukan hanya urutan akhirnya, tetapi juga
/// ketekunan urutannya: dua calon dengan skor sama harus selalu keluar
/// dengan urutan yang sama.
void mainUrutan() {
  CalonPenerima denganNilai({
    required String id,
    required String nama,
    required List<int?> nilai,
  }) {
    return CalonPenerima(
      idSimulasi: id,
      namaLabel: nama,
      dusun: 'Dusun 1',
      nilai: nilai,
    );
  }

  final daftar = [
    denganNilai(id: 'SIM-003', nama: 'Citra', nilai: [1, 1, 1, 1, 1, 1, 1]),
    denganNilai(id: 'SIM-001', nama: 'Andi', nilai: [5, 5, 5, 5, 5, 5, 5]),
    denganNilai(id: 'SIM-002', nama: 'Budi', nilai: [3, 3, 3, 3, 3, 3, 3]),
  ];

  test('urutan skor tertinggi placing kandidat terbesar di depan', () {
    final hasil = urutkanDaftarCalon(daftar, UrutanCalon.skorTertinggi);
    expect(hasil.map((c) => c.idSimulasi).toList(),
        ['SIM-001', 'SIM-002', 'SIM-003']);
  });

  test('urutan skor terendah placing kandidat terkecil di depan', () {
    final hasil = urutkanDaftarCalon(daftar, UrutanCalon.skorTerendah);
    expect(hasil.map((c) => c.idSimulasi).toList(),
        ['SIM-003', 'SIM-002', 'SIM-001']);
  });

  test('urutan nama mengabaikan huruf besar-kecil', () {
    final campur = [
      denganNilai(id: 'SIM-002', nama: 'siti', nilai: [3, 3, 3, 3, 3, 3, 3]),
      denganNilai(id: 'SIM-001', nama: 'Andi', nilai: [3, 3, 3, 3, 3, 3, 3]),
    ];
    final hasil = urutkanDaftarCalon(campur, UrutanCalon.nama);
    expect(hasil.map((c) => c.idSimulasi).toList(),
        ['SIM-001', 'SIM-002']);
  });

  test('urutan ID simulasi menaik', () {
    final hasil = urutkanDaftarCalon(daftar, UrutanCalon.idSimulasi);
    expect(hasil.map((c) => c.idSimulasi).toList(),
        ['SIM-001', 'SIM-002', 'SIM-003']);
  });

  test('skor sama dipecah dengan ID simulasi agar urutannya tidak berubah', () {
    final sama = [
      denganNilai(id: 'SIM-009', nama: 'Zeta', nilai: [3, 3, 3, 3, 3, 3, 3]),
      denganNilai(id: 'SIM-004', nama: 'Abel', nilai: [3, 3, 3, 3, 3, 3, 3]),
    ];
    final satu = urutkanDaftarCalon(sama, UrutanCalon.skorTertinggi);
    final dua = urutkanDaftarCalon(sama.reversed.toList(),
        UrutanCalon.skorTertinggi);
    expect(satu.map((c) => c.idSimulasi).toList(), ['SIM-004', 'SIM-009']);
    expect(dua.map((c) => c.idSimulasi).toList(), ['SIM-004', 'SIM-009']);
  });

  test('pengurutan tidak mengubah daftar asal', () {
    final asli = List<CalonPenerima>.of(daftar);
    urutkanDaftarCalon(daftar, UrutanCalon.skorTertinggi);
    expect(daftar.map((c) => c.idSimulasi).toList(),
        asli.map((c) => c.idSimulasi).toList());
  });

  test('daftar kosong tidak menyebabkan galat', () {
    expect(urutkanDaftarCalon(const [], UrutanCalon.skorTertinggi), isEmpty);
  });

  test('label urutan punya teks untuk setiap pilihan', () {
    for (final u in UrutanCalon.values) {
      expect(labelUrutan(u), isNotEmpty);
    }
  });
}
