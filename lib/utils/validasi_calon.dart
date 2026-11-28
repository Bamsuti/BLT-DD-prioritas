/// Validator form calon penerima.
///
/// Aturan diturunkan dari tabel validasi Minggu 7 dan kriteria penerimaan
/// Minggu 2. Setiap pesan menyebut kolom dan tindakannya, bukan sekadar
/// "Error", supaya petugas tahu apa yang harus diperbaiki.
library;

import 'package:blt_dd_prioritas/models/kriteria.dart';

final _polaId = RegExp(r'^SIM-\d{3}$');

String? validasiIdSimulasi(String? nilai) {
  final id = nilai?.trim() ?? '';
  if (id.isEmpty) return 'ID simulasi wajib diisi.';
  if (!_polaId.hasMatch(id)) return 'Format ID: SIM-001';
  return null;
}

String? validasiNamaLabel(String? nilai) {
  final nama = nilai?.trim() ?? '';
  if (nama.isEmpty) return 'Nama label wajib diisi.';
  if (nama.length < 3) return 'Nama label minimal 3 karakter.';
  if (nama.length > 40) return 'Nama label maksimal 40 karakter.';
  return null;
}

String? validasiDusun(String? nilai) {
  final dusun = nilai?.trim() ?? '';
  if (dusun.isEmpty) return 'Dusun wajib diisi.';
  return null;
}

String? validasiCatatan(String? nilai) {
  final catatan = nilai?.trim() ?? '';
  if (catatan.length > 200) return 'Catatan maksimal 200 karakter.';
  return null;
}

/// Validator untuk kriteria yang dipilih dari dropdown (C1, C3–C7).
String? validasiNilaiPilihan(String code, int? nilai) {
  final kriteria = kriteriaUntuk(code);
  if (nilai == null) return 'Pilih ${kriteria.name.toLowerCase()}.';
  if (nilai < 1 || nilai > kriteria.nilaiMaks) {
    return 'Nilai ${kriteria.name.toLowerCase()} antara 1 dan ${kriteria.nilaiMaks}.';
  }
  return null;
}

/// Validator untuk C2 (jumlah tanggungan) yang diisi sebagai angka.
String? validasiTanggungan(String? nilai) {
  final teks = nilai?.trim() ?? '';
  if (teks.isEmpty) return 'Jumlah tanggungan wajib diisi.';
  final angka = int.tryParse(teks);
  if (angka == null) return 'Jumlah tanggungan harus berupa angka.';
  if (angka < 1) return 'Jumlah tanggungan minimal 1.';
  if (angka > batasNilai('C2')) return 'Jumlah tanggungan maksimal 15.';
  return null;
}
