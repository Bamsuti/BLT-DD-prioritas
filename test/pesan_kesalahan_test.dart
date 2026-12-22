// Uji terjemahan pesan kesalahan autentikasi.
//
// Fokus utama: kode 'akun-terdaftar-sandi-salah'. Kode ini muncul ketika
// email sudah terdaftar tetapi kata sandinya keliru. Sebelumnya pengguna
// melihat "Email sudah terdaftar. Silakan masuk." yang menyesatkan karena
// mereka sudah berada di halaman masuk dan tidak bisa mendaftar ulang.
//
// Jalankan: flutter test test/pesan_kesalahan_test.dart

import 'package:flutter_test/flutter_test.dart';

import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';

void main() {
  group('pesanKesalahanAuth', () {
    test('kode akun terdaftar sandi salah menyebut kata sandi', () {
      final pesan = pesanKesalahanAuth('akun-terdaftar-sandi-salah');
      expect(pesan, contains('sudah terdaftar'));
      expect(pesan, contains('kata sandi tidak sesuai'));
      // Harus menawarkan jalan keluar, bukan sekadar menolak.
      expect(pesan.toLowerCase(), contains('lupa kata sandi'));
    });

    test('kode email sudah dipakai tidak menyuruh mendaftar ulang', () {
      final pesan = pesanKesalahanAuth('email-already-in-use');
      expect(pesan, contains('sudah terdaftar'));
      expect(pesan.toLowerCase(), contains('masuk dengan kata sandi'));
    });

    test('kode invalid credential memakai pesan umum', () {
      expect(
        pesanKesalahanAuth('invalid-credential'),
        'Email atau kata sandi tidak sesuai.',
      );
    });

    test('kode tak dikenal memakai pesan bawaan', () {
      expect(
        pesanKesalahanAuth('kode-yang-tidak-dikenal'),
        'Proses autentikasi gagal. Periksa akun dan konfigurasi Firebase.',
      );
    });

    test('pesan tidak pernah kosong', () {
      const kode = [
        'invalid-credential',
        'wrong-password',
        'user-not-found',
        'akun-terdaftar-sandi-salah',
        'invalid-email',
        'email-already-in-use',
        'weak-password',
        'user-disabled',
        'too-many-requests',
        'network-request-failed',
        'unauthorized-domain',
        'operation-not-allowed',
        'invalid-api-key',
        'api-key-not-valid',
        'web-storage-unsupported',
      ];
      for (final k in kode) {
        expect(pesanKesalahanAuth(k), isNotEmpty, reason: 'kode $k');
      }
    });
  });
}
