import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:blt_dd_prioritas/models/kriteria.dart';
import 'package:blt_dd_prioritas/utils/waktu.dart';

/// Satu calon penerima BLT-DD beserta nilai tujuh kriteria.
///
/// Semua identitas bersifat sintetis. [idSimulasi] adalah kode yang terlihat
/// pengguna (SIM-001) sekaligus menjadi Document ID di collection
/// `calon_penerima`, sehingga keunikan ID dijaga langsung oleh Firestore.
class CalonPenerima {
  const CalonPenerima({
    required this.idSimulasi,
    required this.namaLabel,
    required this.dusun,
    this.catatan = '',
    required this.nilai,
    this.dibuatOleh = '',
    this.diubahOleh = '',
    this.createdAt,
    this.updatedAt,
  });

  final String idSimulasi;
  final String namaLabel;
  final String dusun;
  final String catatan;

  /// Indeks 0..6 mewakili C1..C7. Boleh berisi null bila belum diisi.
  final List<int?> nilai;

  final String dibuatOleh;
  final String diubahOleh;

  /// Null selama waktu server belum turun (dokumen baru dari cache lokal).
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Seluruh kriteria sudah terisi dan berada pada rentang yang sah.
  bool get lengkap {
    if (nilai.length != criteria.length) return false;
    for (var i = 0; i < criteria.length; i++) {
      final n = nilai[i];
      if (n == null || n < 1 || n > criteria[i].nilaiMaks) return false;
    }
    return true;
  }

  /// Kode kriteria yang belum lengkap, dipakai untuk pesan galat.
  List<String> get kriteriaKurang {
    final hasil = <String>[];
    for (var i = 0; i < criteria.length; i++) {
      final n = i < nilai.length ? nilai[i] : null;
      if (n == null || n < 1 || n > criteria[i].nilaiMaks) {
        hasil.add(criteria[i].code);
      }
    }
    return hasil;
  }

  /// Skor preferensi SAW (0–1).
  ///
  /// r_ij = x_ij / nilai maksimum kriteria ke-j, lalu
  /// V_i = Σ (w_j × r_ij). Pembagi mengikuti batas tiap kriteria karena C2
  /// memakai skala 1–15 sedangkan kriteria lain 1–5; tanpa pembagi berbeda,
  /// nilai C2 akan melampaui 1 dan skor akhir melewati 100.
  double skorSaw() {
    var total = 0.0;
    for (var i = 0; i < criteria.length; i++) {
      final n = i < nilai.length ? (nilai[i] ?? 0) : 0;
      if (n <= 0) continue;
      total += (n / criteria[i].nilaiMaks) * criteria[i].weightPercent / 100;
    }
    return total;
  }

  /// Skor pada rentang 0–100 agar mudah dibaca pada halaman hasil.
  double get skorOutOf100 => skorSaw() * 100;

  /// Dokumen untuk operasi Create. `createdAt` diisi waktu server.
  Map<String, dynamic> toMap(String uid) => {
        'idSimulasi': idSimulasi,
        'namaLabel': namaLabel,
        'dusun': dusun,
        'catatan': catatan,
        for (var i = 0; i < criteria.length; i++)
          criteria[i].field: i < nilai.length ? nilai[i] : null,
        'dibuatOleh': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  /// Dokumen untuk operasi Update.
  ///
  /// Sengaja tidak menyertakan `createdAt` dan `dibuatOleh` agar jejak audit
  /// tidak hilang saat nilai diperbaiki pada Minggu 11. Dipakai bersama
  /// `doc(id).update()` sehingga field lain tetap utuh.
  Map<String, dynamic> toMapPerubahan(String uid) => {
        'namaLabel': namaLabel,
        'dusun': dusun,
        'catatan': catatan,
        for (var i = 0; i < criteria.length; i++)
          criteria[i].field: i < nilai.length ? nilai[i] : null,
        'diubahOleh': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  factory CalonPenerima.fromMap(String id, Map<String, dynamic> m) {
    final hasil = <int?>[];
    for (final k in criteria) {
      final raw = m[k.field];
      hasil.add(raw is num ? raw.toInt() : int.tryParse('${raw ?? ''}'));
    }
    return CalonPenerima(
      idSimulasi: (m['idSimulasi'] as String?)?.isNotEmpty == true
          ? m['idSimulasi'] as String
          : id,
      namaLabel: m['namaLabel'] as String? ?? '',
      dusun: m['dusun'] as String? ?? '',
      catatan: m['catatan'] as String? ?? '',
      nilai: hasil,
      dibuatOleh: m['dibuatOleh'] as String? ?? '',
      diubahOleh: m['diubahOleh'] as String? ?? '',
      createdAt: keTanggal(m['createdAt']),
      updatedAt: keTanggal(m['updatedAt']),
    );
  }

  /// Peta field c1..c7 saja, dipakai test kontrak dan tampilan ringkas.
  Map<String, int?> get nilaiPerKode => {
        for (var i = 0; i < criteria.length; i++)
          criteria[i].code: i < nilai.length ? nilai[i] : null,
      };

  CalonPenerima copyWith({
    String? idSimulasi,
    String? namaLabel,
    String? dusun,
    String? catatan,
    List<int?>? nilai,
    String? dibuatOleh,
    String? diubahOleh,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CalonPenerima(
      idSimulasi: idSimulasi ?? this.idSimulasi,
      namaLabel: namaLabel ?? this.namaLabel,
      dusun: dusun ?? this.dusun,
      catatan: catatan ?? this.catatan,
      nilai: nilai ?? this.nilai,
      dibuatOleh: dibuatOleh ?? this.dibuatOleh,
      diubahOleh: diubahOleh ?? this.diubahOleh,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'CalonPenerima($idSimulasi, $namaLabel)';
}

/// Mengurutkan calon dari skor SAW tertinggi ke terendah.
/// Kode simulasi dipakai sebagai penentu urutan yang deterministik.
List<CalonPenerima> urutkanCalon(List<CalonPenerima> calon) {
  final hasil = List<CalonPenerima>.from(calon);
  hasil.sort((a, b) {
    final beda = b.skorSaw().compareTo(a.skorSaw());
    if (beda != 0) return beda;
    return a.idSimulasi.compareTo(b.idSimulasi);
  });
  return hasil;
}
