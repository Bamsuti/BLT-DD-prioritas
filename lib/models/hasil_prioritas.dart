import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/kriteria.dart';
import 'package:blt_dd_prioritas/utils/waktu.dart';

/// Satu baris peringkat di dalam snapshot hasil.
///
/// `namaLabel` dan `dusun` sengaja disalin dari `calon_penerima`
/// (denormalisasi) supaya halaman Hasil Prioritas tidak perlu membaca ulang
/// dokumen calon satu per satu.
class ItemPeringkat {
  const ItemPeringkat({
    required this.peringkat,
    required this.idSimulasi,
    required this.namaLabel,
    required this.dusun,
    required this.skorAkhir,
  });

  final int peringkat;
  final String idSimulasi;
  final String namaLabel;
  final String dusun;
  final double skorAkhir;

  Map<String, dynamic> toMap() => {
        'peringkat': peringkat,
        'idSimulasi': idSimulasi,
        'namaLabel': namaLabel,
        'dusun': dusun,
        'skorAkhir': double.parse(skorAkhir.toStringAsFixed(4)),
      };

  factory ItemPeringkat.fromMap(Map<String, dynamic> m) => ItemPeringkat(
        peringkat: (m['peringkat'] as num?)?.toInt() ?? 0,
        idSimulasi: m['idSimulasi'] as String? ?? '',
        namaLabel: m['namaLabel'] as String? ?? '',
        dusun: m['dusun'] as String? ?? '',
        skorAkhir: (m['skorAkhir'] as num?)?.toDouble() ?? 0,
      );
}

/// Satu dokumen snapshot di collection `hasil_prioritas`.
///
/// Satu kali Proses Prioritas menghasilkan satu dokumen. Karena hasilnya
/// snapshot, mengubah nilai calon pada Minggu 11 tidak mengubah hasil lama;
/// petugas menjalankan proses lagi untuk membuat snapshot baru.
class HasilPrioritas {
  const HasilPrioritas({
    required this.idHasil,
    required this.periode,
    required this.jumlahCalon,
    required this.peringkat,
    this.metode = 'SAW',
    this.diprosesOleh = '',
    this.createdAt,
  });

  final String idHasil;

  /// Periode proses, mis. `2026-11`. Memakai jam perangkat saat diproses.
  final String periode;
  final int jumlahCalon;
  final List<ItemPeringkat> peringkat;
  final String metode;
  final String diprosesOleh;
  final DateTime? createdAt;

  ItemPeringkat? get teratas => peringkat.isEmpty ? null : peringkat.first;

  Map<String, dynamic> toMap() => {
        'idHasil': idHasil,
        'periode': periode,
        'metode': metode,
        'jumlahCalon': jumlahCalon,
        'peringkat': [for (final p in peringkat) p.toMap()],
        'diprosesOleh': diprosesOleh,
        'createdAt': FieldValue.serverTimestamp(),
      };

  factory HasilPrioritas.fromMap(String id, Map<String, dynamic> m) {
    final mentah = (m['peringkat'] as List<dynamic>?) ?? const [];
    return HasilPrioritas(
      idHasil: (m['idHasil'] as String?)?.isNotEmpty == true
          ? m['idHasil'] as String
          : id,
      periode: m['periode'] as String? ?? '',
      metode: m['metode'] as String? ?? 'SAW',
      jumlahCalon: (m['jumlahCalon'] as num?)?.toInt() ?? 0,
      peringkat: [
        for (final e in mentah)
          if (e is Map) ItemPeringkat.fromMap(Map<String, dynamic>.from(e)),
      ],
      diprosesOleh: m['diprosesOleh'] as String? ?? '',
      createdAt: keTanggal(m['createdAt']),
    );
  }

  /// Menyusun snapshot dari daftar calon yang sudah lengkap.
  ///
  /// Dilempar ke model agar LayananFirestore dan LayananMemori memakai
  /// perhitungan yang sama — tidak ada dua rumus yang bisa berbeda hasil.
  factory HasilPrioritas.dariCalon({
    required String idHasil,
    required List<CalonPenerima> calon,
    required String diprosesOleh,
    required DateTime waktu,
  }) {
    final urut = urutkanCalon(calon);
    return HasilPrioritas(
      idHasil: idHasil,
      periode: '${waktu.year}-${waktu.month.toString().padLeft(2, '0')}',
      metode: 'SAW',
      jumlahCalon: urut.length,
      diprosesOleh: diprosesOleh,
      peringkat: [
        for (var i = 0; i < urut.length; i++)
          ItemPeringkat(
            peringkat: i + 1,
            idSimulasi: urut[i].idSimulasi,
            namaLabel: urut[i].namaLabel,
            dusun: urut[i].dusun,
            skorAkhir: urut[i].skorOutOf100,
          ),
      ],
    );
  }
}

/// Ringkasan teks kriteria yang dipakai pada snapshot, untuk dokumentasi.
String ringkasanMetode() =>
    'SAW — ${criteria.length} kriteria, total bobot $totalWeightPercent%';
