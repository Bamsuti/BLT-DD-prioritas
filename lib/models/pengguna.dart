import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:blt_dd_prioritas/models/peran.dart';
import 'package:blt_dd_prioritas/utils/waktu.dart';

/// Profil petugas pada collection `users`.
///
/// Document ID selalu sama dengan UID Firebase Authentication, sehingga
/// Security Rules cukup membandingkan `request.auth.uid` dengan ID dokumen.
/// Hanya profil ini yang bersifat pribadi; data calon dan hasil prioritas
/// dibagi antar petugas.
class Pengguna {
  const Pengguna({
    required this.uid,
    required this.namaLengkap,
    required this.email,
    this.role = Peran.pemohon,
    this.createdAt,
  });

  final String uid;
  final String namaLengkap;
  final String email;

  /// Peran pengguna: `pemohon` atau `admin`.
  ///
  /// Nilai lama `petugas` dinormalisasi menjadi `pemohon` saat dibaca, jadi
  /// dokumen yang dibuat sebelum Minggu 15 tetap dikenali.
  final String role;
  final DateTime? createdAt;

  bool get isAdmin => Peran.adalahAdmin(role);

  /// Nama peran untuk ditampilkan di layar.
  String get namaPeran => Peran.namaTampil(role);

  /// Nama pendek untuk sapaan Beranda.
  String get namaPanggilan {
    final nama = namaLengkap.trim();
    if (nama.isEmpty) return email.split('@').first;
    return nama.split(' ').first;
  }

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'namaLengkap': namaLengkap,
        'email': email,
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
      };

  /// Dokumen untuk memperbarui peran saja.
  ///
  /// Dipakai admin lewat halaman "Kelola Peran". Field lain tidak ikut
  /// supaya data profil tidak berubah tanpa sengaja.
  Map<String, dynamic> toMapPeran() => {'role': role};

  factory Pengguna.fromMap(String id, Map<String, dynamic> m) => Pengguna(
        uid: (m['uid'] as String?)?.isNotEmpty == true
            ? m['uid'] as String
            : id,
        namaLengkap: m['namaLengkap'] as String? ?? '',
        email: m['email'] as String? ?? '',
        role: Peran.normalisasi(m['role'] as String?),
        createdAt: keTanggal(m['createdAt']),
      );

  Pengguna copyWith({
    String? uid,
    String? namaLengkap,
    String? email,
    String? role,
    DateTime? createdAt,
  }) {
    return Pengguna(
      uid: uid ?? this.uid,
      namaLengkap: namaLengkap ?? this.namaLengkap,
      email: email ?? this.email,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
