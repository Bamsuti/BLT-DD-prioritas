import 'dart:async';

/// Mengubah stream menjadi stream yang **mengulang nilai terakhir** kepada
/// setiap pendengar baru.
///
/// ## Masalah yang diselesaikan
///
/// `Query.snapshots()` dari Cloud Firestore menghasilkan *broadcast stream*
/// yang dikendalikan `StreamController.broadcast()`. Pengendali itu hanya
/// memanggil `onListen` untuk **pendengar pertama**. Akibatnya:
///
/// 1. Snapshot pertama yang masuk hanya diterima pendengar yang sudah
///    terdaftar saat snapshot itu dikirim.
/// 2. Pendengar yang datang belakangan — misalnya panel yang baru dibangun
///    setelah panel luar selesai memuat — **tidak pernah menerima snapshot
///    itu**.
/// 3. Karena data Firestore yang dibaca tidak berubah terus-menerus, tidak
///    ada snapshot lanjutan yang mengoreksi keadaan. Widget pun stayed di
///    indikator memuat selamanya.
///
/// Pola ini nyata terjadi di halaman Beranda: halaman tersebut bersusun
/// tiga panel (profil → daftar calon → hasil terbaru). Panel di dalam
/// baru dibangun setelah panel luar selesai, sehingga panel hasil terbaru
/// selalu terlambat satu giliran dan tidak pernah berisi data.
///
/// ## Cara kerja
///
/// Fungsi ini:
///
/// - menyimpan nilai terakhir yang masuk dari [sumber];
/// - tidak menggunakan `StreamController.broadcast()`, melainkan
///   `Stream.multi()`, sehingga **setiap** pendengar punya jalurnya sendiri;
/// - ketika ada pendengar baru, nilai terakhir langsung dikirimkan ke
///   pendengar itu, tanpa menunggu perubahan data berikutnya;
/// - meneruskan galat dan penutupan stream apa adanya.
///
/// Pendengar yang belum pernah menerima nilai apa pun tetap menunggu
/// snapshot pertama dari Firestore — itu memang perilaku yang benar.
Stream<T> denganNilaiTerakhir<T>(Stream<T> sumber) {
  T? terakhir;
  var adaNilai = false;
  var selesai = false;
  StreamSubscription<T>? langganan;
  final pendengar = <MultiStreamController<T>>{};

  void kabari(void Function(MultiStreamController<T> kendali) aksi) {
    for (final kendali in List<MultiStreamController<T>>.from(pendengar)) {
      if (kendali.isClosed) continue;
      aksi(kendali);
    }
  }

  void mulai() {
    langganan ??= sumber.listen(
      (nilai) {
        terakhir = nilai;
        adaNilai = true;
        kabari((k) => k.add(nilai));
      },
      onError: (Object error, StackTrace stackTrace) {
        kabari((k) => k.addError(error, stackTrace));
      },
      onDone: () {
        selesai = true;
        kabari((k) => k.close());
        pendengar.clear();
      },
    );
  }

  return Stream<T>.multi((kendali) {
    if (selesai) {
      kendali.close();
      return;
    }
    mulai();
    pendengar.add(kendali);
    // Pendengar baru langsung menerima nilai terakhir yang sudah diketahui,
    // supaya tidak menunggu perubahan data berikutnya yang belum tentu ada.
    if (adaNilai) {
      kendali.add(terakhir as T);
    }
    kendali.onCancel = () {
      pendengar.remove(kendali);
      // Watch Firestore ditutup hanya setelah tidak ada pendengar sama sekali.
      if (pendengar.isEmpty) {
        langganan?.cancel();
        langganan = null;
      }
    };
  }, isBroadcast: true);
}
