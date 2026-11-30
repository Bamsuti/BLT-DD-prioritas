import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';

/// Katalog publik hasil prioritas untuk satu periode.
///
/// Ini adalah "etalase" sistem: salinan hasil yang sudah dirangkum dan boleh
/// dibaca siapa saja tanpa harus masuk — seperti halaman daftar produk pada
/// marketplace. Data kerja (`calon_penerima`) dan snapshot internal
/// (`hasil_prioritas`) tetap privat untuk petugas.
///
/// Katalog diterbitkan otomatis setiap kali petugas menjalankan Proses
/// Prioritas. Karena satu periode hanya punya satu katalog, menjalankan
/// proses lagi pada periode yang sama akan memperbarui isinya.
class KatalogPublik {
  const KatalogPublik({
    required this.periode,
    required this.metode,
    required this.jumlahCalon,
    required this.peringkat,
    this.diperbaruiPada,
  });

  final String periode;
  final String metode;
  final int jumlahCalon;
  final List<ItemPeringkat> peringkat;
  final DateTime? diperbaruiPada;

  ItemPeringkat? get teratas => peringkat.isEmpty ? null : peringkat.first;

  Map<String, dynamic> toMap() => {
        'periode': periode,
        'metode': metode,
        'jumlahCalon': jumlahCalon,
        'peringkat': [for (final p in peringkat) p.toMap()],
        'diperbaruiPada': FieldValue.serverTimestamp(),
      };

  factory KatalogPublik.fromMap(Map<String, dynamic> m) {
    final mentah = (m['peringkat'] as List<dynamic>?) ?? const [];
    return KatalogPublik(
      periode: m['periode'] as String? ?? '',
      metode: m['metode'] as String? ?? 'SAW',
      jumlahCalon: (m['jumlahCalon'] as num?)?.toInt() ?? 0,
      peringkat: [
        for (final e in mentah)
          if (e is Map) ItemPeringkat.fromMap(Map<String, dynamic>.from(e)),
      ],
      diperbaruiPada: _keTanggal(m['diperbaruiPada']),
    );
  }

  /// Menyusun katalog dari snapshot hasil yang baru diproses.
  factory KatalogPublik.dariHasil(HasilPrioritas hasil) => KatalogPublik(
        periode: hasil.periode,
        metode: hasil.metode,
        jumlahCalon: hasil.jumlahCalon,
        peringkat: hasil.peringkat,
        diperbaruiPada: hasil.createdAt,
      );

  static DateTime? _keTanggal(Object? nilai) {
    if (nilai is Timestamp) return nilai.toDate();
    if (nilai is DateTime) return nilai;
    return null;
  }
}
