import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:blt_dd_prioritas/utils/waktu.dart';

/// Status lifecycle satu permintaan persetujuan.
enum StatusPersetujuan {
  /// Diajukan pemohon, belum ditinjau admin.
  menunggu,

  /// Disetujui admin; alasannya tetap disimpan sebagai jejak audit.
  disetujui,

  /// Ditolak admin; alasan wajib diisi.
  ditolak;

  /// Nilai yang disimpan di Firestore.
  String get nilai => name;

  /// Mengubah nilai Firestore menjadi enum; nilai tak dikenal dianggap
  /// [menunggu] supaya permintaan tidak hilang dari daftar.
  static StatusPersetujuan dariNilai(String? nilai) {
    for (final s in StatusPersetujuan.values) {
      if (s.nilai == nilai) return s;
    }
    return StatusPersetujuan.menunggu;
  }
}

/// Satu permintaan agar admin menyetujui penerbitan hasil prioritas.
///
/// Alur bisnisnya: pemohon melengkapi data calon lalu mengajukan proses.
/// Admin meninjau, lalu menyetujui (hasil boleh diterbitkan) atau menolak
/// (alasan wajib dicatat agar pemohon tahu apa yang harus diperbaiki).
///
/// Setiap keputusan wajib membawa alasan. Aturan itu ditegakkan di tiga
/// lapis: validasi antarmuka, pemeriksaan peran di lapisan layanan, dan
/// `firestore.rules` yang menolak tulisan dari selain admin.
class PermintaanPersetujuan {
  const PermintaanPersetujuan({
    required this.id,
    required this.idSimulasi,
    required this.namaCalon,
    required this.dusun,
    required this.pengusul,
    required this.pengusulNama,
    this.status = StatusPersetujuan.menunggu,
    this.alasan = '',
    this.ditinjauOleh = '',
    this.ditinjauOlehNama = '',
    this.createdAt,
    this.ditinjauPada,
  });

  final String id;

  /// Kode calon yang diminta untuk diproses, mis. `SIM-001`.
  final String idSimulasi;
  final String namaCalon;
  final String dusun;

  /// UID pemohon yang mengajukan.
  final String pengusul;

  /// Nama pemohon, disimpan ulang supaya daftar mudah dibaca tanpa perlu
  /// membuka dokumen pengguna satu per satu.
  final String pengusulNama;

  final StatusPersetujuan status;

  /// Alasan keputusan admin. Wajib diisi minimal 5 karakter saat menyetujui
  /// maupun menolak.
  final String alasan;

  /// UID admin yang meninjau permintaan.
  final String ditinjauOleh;

  /// Nama admin yang meninjau.
  final String ditinjauOlehNama;

  final DateTime? createdAt;
  final DateTime? ditinjauPada;

  bool get sudahDitinjau => status != StatusPersetujuan.menunggu;

  /// Panjang minimum alasan yang sah.
  static const panjangMinimumAlasan = 5;

  /// Alasan dianggap sah bila minimal [panjangMinimumAlasan] karakter dan
  /// bukan hanya spasi.
  static bool alasanSah(String? alasan) =>
      (alasan ?? '').trim().length >= panjangMinimumAlasan;

  /// Pesan galat yang dipakai antarmuka dan lapisan layanan.
  static const pesanAlasanKosong =
      'Alasan wajib diisi minimal 5 karakter agar keputusan dapat ditelusuri.';

  Map<String, dynamic> toMap() => {
        'idSimulasi': idSimulasi,
        'namaCalon': namaCalon,
        'dusun': dusun,
        'pengusul': pengusul,
        'pengusulNama': pengusulNama,
        'status': status.nilai,
        'alasan': alasan,
        'ditinjauOleh': ditinjauOleh,
        'ditinjauOlehNama': ditinjauOlehNama,
        'createdAt': FieldValue.serverTimestamp(),
        'ditinjauPada': ditinjauPada,
      };

  /// Dokumen untuk operasi update keputusan admin.
  Map<String, dynamic> toMapKeputusan({
    required StatusPersetujuan status,
    required String alasan,
    required String uid,
    required String nama,
  }) =>
      {
        'status': status.nilai,
        'alasan': alasan.trim(),
        'ditinjauOleh': uid,
        'ditinjauOlehNama': nama,
        'ditinjauPada': FieldValue.serverTimestamp(),
      };

  factory PermintaanPersetujuan.fromMap(String id, Map<String, dynamic> m) =>
      PermintaanPersetujuan(
        id: id,
        idSimulasi: m['idSimulasi'] as String? ?? '',
        namaCalon: m['namaCalon'] as String? ?? '',
        dusun: m['dusun'] as String? ?? '',
        pengusul: m['pengusul'] as String? ?? '',
        pengusulNama: m['pengusulNama'] as String? ?? '',
        status: StatusPersetujuan.dariNilai(m['status'] as String?),
        alasan: m['alasan'] as String? ?? '',
        ditinjauOleh: m['ditinjauOleh'] as String? ?? '',
        ditinjauOlehNama: m['ditinjauOlehNama'] as String? ?? '',
        createdAt: keTanggal(m['createdAt']),
        ditinjauPada: keTanggal(m['ditinjauPada']),
      );

  PermintaanPersetujuan copyWith({
    String? id,
    String? idSimulasi,
    String? namaCalon,
    String? dusun,
    String? pengusul,
    String? pengusulNama,
    StatusPersetujuan? status,
    String? alasan,
    String? ditinjauOleh,
    String? ditinjauOlehNama,
    DateTime? createdAt,
    DateTime? ditinjauPada,
  }) {
    return PermintaanPersetujuan(
      id: id ?? this.id,
      idSimulasi: idSimulasi ?? this.idSimulasi,
      namaCalon: namaCalon ?? this.namaCalon,
      dusun: dusun ?? this.dusun,
      pengusul: pengusul ?? this.pengusul,
      pengusulNama: pengusulNama ?? this.pengusulNama,
      status: status ?? this.status,
      alasan: alasan ?? this.alasan,
      ditinjauOleh: ditinjauOleh ?? this.ditinjauOleh,
      ditinjauOlehNama: ditinjauOlehNama ?? this.ditinjauOlehNama,
      createdAt: createdAt ?? this.createdAt,
      ditinjauPada: ditinjauPada ?? this.ditinjauPada,
    );
  }
}
