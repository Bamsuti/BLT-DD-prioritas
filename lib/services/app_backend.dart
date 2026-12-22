import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'package:blt_dd_prioritas/config/firebase_config.dart';
import 'package:blt_dd_prioritas/models/peran.dart';
import 'package:blt_dd_prioritas/services/layanan_data.dart';
import 'package:blt_dd_prioritas/services/layanan_firestore.dart';
import 'package:blt_dd_prioritas/services/layanan_memori.dart';
import 'package:blt_dd_prioritas/services/pengecualian.dart';

/// Titik tunggal pemilihan mode penyimpanan.
///
/// Satu-satunya tempat di aplikasi yang tahu apakah data disimpan di Firebase
/// atau di memori. Halaman tidak pernah memanggil `FirebaseFirestore.instance`
/// langsung; mereka memakai [layanan] yang bertipe [LayananData]. Pola ini
/// membuat widget test berjalan tanpa Firebase sama sekali.
class AppBackend {
  AppBackend._();

  /// Akun demo yang dipakai test dan mode tanpa konfigurasi Firebase.
  static const demoEmail = 'petugas@desa.id';
  static const demoPassword = 'demo123';

  /// Akun demo admin desa.
  ///
  /// Dipakai untuk menunjukkan alur persetujuan tanpa harus menyiapkan
  /// akun Firebase. Password-nya sengaja sederhana karena akun ini hanya
  /// hidup di memori perangkat.
  static const adminDemoEmail = 'admin@desa.id';
  static const adminDemoPassword = 'admin123';

  static bool _firebaseReady = false;
  static LayananData _layanan = LayananMemori();

  static final Map<String, String> _akunDemo = {
    demoEmail: demoPassword,
    adminDemoEmail: adminDemoPassword,
  };

  static final _sesi = StreamController<bool>.broadcast();
  static String? _uid;
  static String? _email;

  /// True bila Firebase terkonfigurasi dan berhasil diinisialisasi.
  static bool get firebaseReady => _firebaseReady;

  /// Implementasi penyimpanan yang sedang aktif.
  static LayananData get layanan => _layanan;

  static Stream<bool> sessionChanges() => _sesi.stream;

  static bool get hasSession => _uid != null;

  /// UID pengguna aktif; null saat belum masuk.
  static String? get uid => _uid;

  static String? get emailAktif => _email;

  /// Menyiapkan Firebase bila konfigurasi tersedia, lalu memilih layanan.
  ///
  /// Tanpa konfigurasi (mis. `flutter test` atau `flutter run` tanpa
  /// `--dart-define`), aplikasi tetap jalan memakai [LayananMemori].
  static Future<void> initialize() async {
    if (FirebaseConfig.isConfigured) {
      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(options: FirebaseConfig.options);
        }
        _firebaseReady = true;
      } catch (error) {
        _firebaseReady = false;
        debugPrint('Firebase gagal disiapkan, memakai mode demo: $error');
      }
    } else {
      _firebaseReady = false;
    }
    _layanan = _firebaseReady ? LayananFirestore() : LayananMemori();

    // Memulihkan sesi yang masih tersimpan di browser. Tanpa langkah ini,
    // menekan F5 membuat pengguna terlempar kembali ke halaman Login padahal
    // Firebase masih mengingat akunnya.
    if (!_firebaseReady) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    _pasangSesi(user.uid, user.email ?? '');
    try {
      await _layanan.simpanPenggunaSaatLogin(
        uid: user.uid,
        email: user.email ?? '',
      );
    } catch (error) {
      // Profil gagal disegarkan bukan alasan menahan pengguna di Login.
      debugPrint('Profil tidak dapat disegarkan saat memulihkan sesi: $error');
    }
  }

  /// Masuk dengan email dan kata sandi.
  ///
  /// Mengembalikan `true` bila akun belum ada sehingga dibuat otomatis —
  /// perilaku ini dipertahankan dari Minggu 9 agar demo di kelas tidak
  /// terhambat oleh proses pendaftaran.
  static Future<bool> signIn(String email, String password) async {
    final surel = email.trim();
    if (_firebaseReady) {
      var akunBaru = false;
      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: surel,
          password: password,
        );
      } on FirebaseAuthException catch (error) {
        if (error.code == 'user-not-found' ||
            error.code == 'invalid-credential') {
          // Firebase memakai "email enumeration protection": kode
          // 'invalid-credential' dipakai untuk dua keadaan berbeda, yaitu
          // email belum terdaftar dan kata sandi salah. Keduanya sengaja
          // disamarkan supaya orang tidak bisa menebak email yang terdaftar.
          //
          // Karena itu email yang diketik tidak bisa diperiksa langsung.
          // Satu-satunya cara membedakan keduanya adalah mencoba membuat
          // akun: bila berhasil, berarti email memang belum terdaftar.
          try {
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
              email: surel,
              password: password,
            );
            akunBaru = true;
          } on FirebaseAuthException catch (buatGagal) {
            if (buatGagal.code == 'email-already-in-use') {
              // Akunnya sudah ada. Jadi penyebab sebenarnya adalah kata
              // sandi yang salah, bukan email yang belum terdaftar.
              // Tanpa penanganan ini pengguna melihat pesan "Email sudah
              // terdaftar. Silakan masuk." padahal mereka sudah berada di
              // halaman masuk dan tidak bisa membuat akun baru pun.
              throw FirebaseAuthException(
                code: 'akun-terdaftar-sandi-salah',
                message: 'Email ini sudah terdaftar tetapi kata sandi tidak '
                    'sesuai.',
              );
            }
            rethrow;
          }
        } else {
          rethrow;
        }
      }
      final user = FirebaseAuth.instance.currentUser!;
      await _layanan.simpanPenggunaSaatLogin(
        uid: user.uid,
        email: surel,
        peran: _peranAwal(surel),
      );
      _pasangSesi(user.uid, surel);
      return akunBaru;
    }

    // Mode demo: akun disimpan di memori selama aplikasi hidup.
    final tersimpan = _akunDemo[surel];
    if (tersimpan == null) {
      _akunDemo[surel] = password;
      _pasangSesi(_uidDemo(surel), surel);
      await _layanan.simpanPenggunaSaatLogin(
        uid: _uidDemo(surel),
        email: surel,
        peran: _peranAwal(surel),
      );
      return true;
    }
    if (tersimpan != password) {
      // Kode yang sama dipakai mode Firebase supaya pesan yang tampil
      // konsisten: akun sudah ada, tetapi kata sandi yang diketik keliru.
      throw FirebaseAuthException(
        code: 'akun-terdaftar-sandi-salah',
        message: 'Email ini sudah terdaftar tetapi kata sandi tidak sesuai.',
      );
    }
    _pasangSesi(_uidDemo(surel), surel);
    await _layanan.simpanPenggunaSaatLogin(
      uid: _uidDemo(surel),
      email: surel,
      peran: _peranAwal(surel),
    );
    return false;
  }

  /// Mendaftarkan akun baru beserta profil petugasnya.
  static Future<void> register(
    String email,
    String password, {
    String? namaLengkap,
  }) async {
    final surel = email.trim();
    final nama = (namaLengkap ?? '').trim();
    if (_firebaseReady) {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: surel,
        password: password,
      );
      await _layanan.simpanPenggunaSaatLogin(
        uid: cred.user!.uid,
        email: surel,
        namaLengkap: nama.isEmpty ? null : nama,
        peran: _peranAwal(surel),
      );
      _pasangSesi(cred.user!.uid, surel);
      return;
    }

    if (_akunDemo.containsKey(surel)) {
      throw FirebaseAuthException(
        code: 'email-already-in-use',
        message: 'Email sudah terdaftar.',
      );
    }
    _akunDemo[surel] = password;
    _pasangSesi(_uidDemo(surel), surel);
    await _layanan.simpanPenggunaSaatLogin(
      uid: _uidDemo(surel),
      email: surel,
      namaLengkap: nama.isEmpty ? null : nama,
      peran: _peranAwal(surel),
    );
  }

  static Future<void> signOut() async {
    if (_firebaseReady) {
      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {
        // Sesi lokal tetap diakhiri walau pemanggilan Firebase gagal.
      }
    }
    _uid = null;
    _email = null;
    _sesi.add(false);
  }

  /// Menghapus akun pengguna beserta profilnya.
  ///
  /// Urutannya penting. Firebase meminta autentikasi ulang bila sesi sudah
  /// cukup lama, jadi kata sandi diverifikasi lebih dulu. Baru setelah itu
  /// profil di `users/{uid}` dihapus dan akun Authentication dihapus. Bila
  /// salah satu langkah gagal, akun tetap utuh — lebih baik akunnya ada
  /// daripada separuh terhapus.
  ///
  /// Data calon dan snapshot hasil sengaja tidak ikut terhapus: isinya bukan
  /// data pribadi akun, dan snapshot hasil adalah bukti proses pada periode
  /// tertentu.
  static Future<void> hapusAkun({
    required String email,
    required String password,
  }) async {
    if (!_firebaseReady) {
      throw const OperasiDitolakException(
        'Mode demo tidak dapat menghapus akun. Akun demo hanya hidup selama '
        'aplikasi terbuka dan hilang otomatis saat aplikasi dimuat ulang.',
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw const OperasiDitolakException(
        'Pengguna belum masuk. Silakan masuk kembali sebelum menghapus akun.',
      );
    }

    // 1. Autentikasi ulang: membuktikan bahwa yang menekan tombol adalah
    //    pemilik akun, bukan sekadar orang yang memakai perangkat terbuka.
    final kredensial = EmailAuthProvider.credential(
      email: email.trim(),
      password: password,
    );
    await user.reauthenticateWithCredential(kredensial);

    // 2. Hapus profil di Firestore.
    await _layanan.hapusProfilPengguna(user.uid);

    // 3. Hapus akun di Firebase Authentication.
    await user.delete();

    _uid = null;
    _email = null;
    _sesi.add(false);
  }

  /// Mengembalikan seluruh keadaan ke awal. Dipakai `setUp` pada test.
  @visibleForTesting
  static void resetForTest() {
    _uid = null;
    _email = null;
    _akunDemo
      ..clear()
      ..[demoEmail] = demoPassword
      ..[adminDemoEmail] = adminDemoPassword;
    _layanan = LayananMemori();
  }

  /// Email akun yang sedang masuk. Kosong bila belum ada sesi.
  ///
  /// Dipakai halaman "Hapus akun" untuk memastikan akun yang dihapus adalah
  /// akun yang sedang dipakai.
  static String? get email => _email;

  static void _pasangSesi(String uid, String email) {
    _uid = uid;
    _email = email;
    _sesi.add(true);
  }

  /// Peran awal untuk akun yang baru dibuat.
  ///
  /// Hanya akun demo admin yang langsung mendapat peran admin. Akun lain
  /// mulai sebagai pemohon dan harus dinaikkan admin lewat halaman
  /// "Kelola Peran". Di mode Firebase, dokumen yang sudah ada tidak pernah
  /// ditimpa, jadi admin yang sudah ditetapkan lewat Console tetap admin.
  static String _peranAwal(String email) =>
      email.trim().toLowerCase() == adminDemoEmail ? Peran.admin : Peran.pemohon;

  static String _uidDemo(String email) =>
      'demo-${email.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '-')}';
}
