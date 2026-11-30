import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Alamat dasar situs BLT-DD Prioritas yang sudah terbit di Firebase Hosting.
///
/// Hosternya adalah project Firebase milik sendiri (`bltdd-prioritas-6f007`),
/// sehingga alamatnya melekat pada akun Gmail pemilik dan tidak bergantung
/// pada repository GitHub. Dipakai pada Android, yang tidak bisa membuka
/// tautan relatif seperti di peramban.
const String alamatSitus = 'https://bltdd-prioritas-6f007.web.app';

/// Nama berkas halaman statis yang menyertai aplikasi.
class HalamanWeb {
  static const tentang = 'tentang.html';
  static const privasi = 'kebijakan-privasi.html';
  static const hapusAkun = 'hapus-akun.html';
  static const katalog = 'katalog.html';
}

/// Membangun alamat lengkap satu halaman statis.
///
/// Di peramban dipakai tautan relatif supaya ikut benar pada halaman mana pun
/// di dalam situs. Di Android dipakai alamat absolut karena tidak ada konteks
/// URL yang bisa di relativity.
String alamatHalaman(String namaBerkas) {
  if (kIsWeb) {
    return Uri.base.resolve(namaBerkas).toString();
  }
  return '$alamatSitus/$namaBerkas';
}

/// Membuka satu halaman statis di tab/jendela baru.
///
/// Mengembalikan pesan bila peramban menolak membuka tautan. Kegagalan ini
/// tidak boleh menggagalkan aksi pengguna lain, jadi pesan dikembalikan
/// kepada pemanggil alih-alih dilempar.
Future<String?> bukaHalamanWeb(String namaBerkas) async {
  final alamat = alamatHalaman(namaBerkas);
  try {
    final berhasil = await launchUrl(
      Uri.parse(alamat),
      mode: LaunchMode.externalApplication,
    );
    if (berhasil) return null;
    return 'Tidak dapat membuka $alamat. Silakan salin tautan ke peramban.';
  } catch (_) {
    return 'Tidak dapat membuka $alamat. Periksa koneksi internet.';
  }
}
