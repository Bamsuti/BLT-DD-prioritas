/// Penerjemah kode kesalahan teknis menjadi kalimat yang berguna bagi petugas.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:blt_dd_prioritas/services/pengecualian.dart';

/// Pesan untuk kegagalan autentikasi Firebase (Minggu 9, dipakai ulang).
String pesanKesalahanAuth(String code) {
  switch (code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Email atau kata sandi tidak sesuai.';
    // Ditembakkan AppBackend.signIn ketika email sudah terdaftar tetapi
    // kata sandinya yang keliru. Pesan eksplisit ini jauh lebih membantu
    // daripada "Email sudah terdaftar. Silakan masuk." karena pengguna
    // sudah berada di halaman masuk dan tidak bisa mendaftar ulang.
    case 'akun-terdaftar-sandi-salah':
      return 'Email ini sudah terdaftar, tetapi kata sandi tidak sesuai. '
          'Coba lagi atau gunakan "Lupa kata sandi?".';
    case 'invalid-email':
      return 'Format email tidak valid.';
    case 'email-already-in-use':
      return 'Email sudah terdaftar. Silakan masuk dengan kata sandi Anda.';
    case 'weak-password':
      return 'Kata sandi terlalu lemah, minimal 6 karakter.';
    case 'user-disabled':
      return 'Akun ini dinonaktifkan. Hubungi admin.';
    case 'too-many-requests':
      return 'Terlalu banyak percobaan. Coba lagi nanti.';
    case 'network-request-failed':
      return 'Jaringan bermasalah. Periksa koneksi internet.';
    case 'unauthorized-domain':
      return 'Domain ini belum diizinkan pada Firebase Authentication.';
    case 'operation-not-allowed':
      return 'Metode Email/Password belum diaktifkan di Firebase.';
    case 'invalid-api-key':
    case 'api-key-not-valid':
      return 'Konfigurasi Firebase tidak valid. Periksa API key.';
    case 'web-storage-unsupported':
      return 'Browser memblokir penyimpanan sesi. Aktifkan penyimpanan situs.';
    default:
      return 'Proses autentikasi gagal. Periksa akun dan konfigurasi Firebase.';
  }
}

/// Pesan untuk kegagalan Firestore, termasuk pengecualian aturan bisnis.
String pesanKesalahanFirestore(Object e) {
  if (e is DataGandaException) return e.pesan;
  if (e is ProsesPrioritasException) return e.pesan;
  if (e is OperasiDitolakException) return e.pesan;
  if (e is KoneksiGagalException) return e.pesan;
  if (e is FirebaseException) {
    switch (e.code) {
      case 'permission-denied':
        return 'Akses ditolak. Pastikan Anda sudah masuk dan Security Rules '
            'sudah dipublikasikan.';
      case 'unavailable':
        return 'Tidak dapat terhubung ke Firestore. Periksa koneksi internet.';
      case 'failed-precondition':
        return 'Query memerlukan indeks atau database belum siap. Periksa Console.';
      case 'aborted':
        return 'Terjadi bentrok penulisan bersamaan. Ulangi sekali lagi.';
      case 'not-found':
        return 'Data tidak ditemukan. Mungkin sudah dihapus petugas lain.';
      default:
        return 'Kesalahan Firestore (${e.code}). Silakan coba lagi.';
    }
  }
  return 'Terjadi kesalahan. Silakan coba lagi.';
}
