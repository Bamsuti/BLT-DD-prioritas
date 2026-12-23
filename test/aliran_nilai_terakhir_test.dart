import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/utils/aliran_nilai_terakhir.dart';

/// Uji untuk [denganNilaiTerakhir].
///
/// Latar belakang: `Query.snapshots()` dari Cloud Firestore menghasilkan
/// broadcast stream yang hanya memberi tahu pendengar **pertama** ketika
/// snapshot dikirim. Panel yang dibangun belakangan — seperti panel hasil
/// terbaru di halaman Beranda — tidak pernah menerima snapshot itu dan
/// selamanya berputar di indikator memuat.
///
/// Fungsi ini harus menutup celah tersebut tanpa mengubah sumber datanya.
void main() {
  /// Membuat tiruan `snapshots()` Firestore: broadcast stream yang hanya
  /// memberi tahu pendengar pertama saat event dikirim.
  Stream<int> tiruanSnapshots({int nilaiAwal = 1}) {
    late StreamController<int> kontrol;
    kontrol = StreamController<int>.broadcast(
      onListen: () => kontrol.add(nilaiAwal),
    );
    return kontrol.stream;
  }

  group('denganNilaiTerakhir', () {
    test('pendengar pertama tetap menerima nilai dari sumber', () async {
      final hasil = <int>[];
      final stream = denganNilaiTerakhir(tiruanSnapshots(nilaiAwal: 7));

      final langganan = stream.listen(hasil.add);
      await pumpEventQueue();

      expect(hasil, [7]);
      await langganan.cancel();
    });

    test('pendengar yang datang belakangan langsung menerima nilai terakhir',
        () async {
      final hasilAwal = <int>[];
      final hasilAkhir = <int>[];
      final stream = denganNilaiTerakhir(tiruanSnapshots(nilaiAwal: 42));

      final langgananAwal = stream.listen(hasilAwal.add);
      await pumpEventQueue();
      expect(hasilAwal, [42]);

      // Pendengar baru muncul jauh setelah snapshot pertama dikirim.
      final langgananAkhir = stream.listen(hasilAkhir.add);
      await pumpEventQueue();

      // Inilah inti perbaikannya: tanpa pengulangan nilai terakhir, daftar
      // ini kosong dan panel tetap menampilkan spinner.
      expect(hasilAkhir, [42]);

      await langgananAwal.cancel();
      await langgananAkhir.cancel();
    });

    test('nilai baru diteruskan ke semua pendengar', () async {
      final kontrol = StreamController<int>.broadcast();
      final hasilA = <int>[];
      final hasilB = <int>[];
      final stream = denganNilaiTerakhir(kontrol.stream);

      final langgananA = stream.listen(hasilA.add);
      final langgananB = stream.listen(hasilB.add);
      await pumpEventQueue();

      kontrol.add(5);
      await pumpEventQueue();

      expect(hasilA, [5]);
      expect(hasilB, [5]);

      await langgananA.cancel();
      await langgananB.cancel();
      await kontrol.close();
    });

    test('pendengar baru menerima nilai terakhir lalu nilai berikutnya',
        () async {
      final kontrol = StreamController<int>.broadcast();
      final stream = denganNilaiTerakhir(kontrol.stream);

      final langgananAwal = stream.listen((_) {});
      await pumpEventQueue();

      kontrol.add(9);
      await pumpEventQueue();

      final hasilBaru = <int>[];
      final langgananBaru = stream.listen(hasilBaru.add);
      await pumpEventQueue();

      expect(hasilBaru, [9]);

      kontrol.add(11);
      await pumpEventQueue();
      expect(hasilBaru, [9, 11]);

      await langgananAwal.cancel();
      await langgananBaru.cancel();
      await kontrol.close();
    });

    test('nilai null tetap dianggap sebagai nilai yang sudah diterima',
        () async {
      final kontrol = StreamController<int?>.broadcast();
      final stream = denganNilaiTerakhir(kontrol.stream);

      final langgananAwal = stream.listen((_) {});
      await pumpEventQueue();

      kontrol.add(null);
      await pumpEventQueue();

      // Tanpa penanda "sudah ada nilai", null akan disalahartikan sebagai
      // "belum ada data" dan pendengar baru akan menunggu tanpa ujung.
      final hasilBaru = <int?>[];
      final langgananBaru = stream.listen(hasilBaru.add);
      await pumpEventQueue();

      expect(hasilBaru, <int?>[null]);

      await langgananAwal.cancel();
      await langgananBaru.cancel();
      await kontrol.close();
    });

    test('galat diteruskan ke pendengar', () async {
      final kontrol = StreamController<int>.broadcast();
      final galat = <Object>[];
      final stream = denganNilaiTerakhir(kontrol.stream);

      final langganan = stream.listen((_) {}, onError: galat.add);
      await pumpEventQueue();

      kontrol.addError(StateError('jaringan putus'));
      await pumpEventQueue();

      expect(galat.length, 1);
      expect(galat.first, isA<StateError>());

      await langganan.cancel();
      await kontrol.close();
    });

    test('watch sumber ditutup setelah pendengar terakhir pergi', () async {
      var fonteDitutup = false;
      late StreamController<int> kontrol;
      kontrol = StreamController<int>.broadcast(
        onCancel: () => fonteDitutup = true,
      );
      final stream = denganNilaiTerakhir(kontrol.stream);

      final langganan = stream.listen((_) {});
      await pumpEventQueue();
      await langganan.cancel();
      await pumpEventQueue();

      // Watch Firestore tidak boleh menggantung selamanya setelah tidak ada
      // lagi yang membacanya.
      expect(fonteDitutup, isTrue);
      await kontrol.close();
    });

    test('stream yang sudah selesai langsung menutup pendengar baru',
        () async {
      final kontrol = StreamController<int>();
      final stream = denganNilaiTerakhir(kontrol.stream);

      final selesai = Completer<void>();
      final langganan = stream.listen((_) {}, onDone: selesai.complete);
      await pumpEventQueue();

      await kontrol.close();
      await selesai.future;

      bool ditutup = false;
      final langgananKedua = stream.listen((_) {}, onDone: () => ditutup = true);
      await pumpEventQueue();

      expect(ditutup, isTrue);
      await langgananKedua.cancel();
      await langganan.cancel();
    });
  });
}
