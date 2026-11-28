import 'package:cloud_firestore/cloud_firestore.dart';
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
    this.role = 'petugas',
    this.createdAt,
  });

  final String uid;
  final String namaLengkap;
  final String email;

  /// `petugas` atau `admin`. Role `admin` hanya diatur lewat Console.
  final String role;
  final DateTime? createdAt;

  bool get isAdmin => role == 'admin';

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

  factory Pengguna.fromMap(String id, Map<String, dynamic> m) => Pengguna(
        uid: (m['uid'] as String?)?.isNotEmpty == true
            ? m['uid'] as String
            : id,
        namaLengkap: m['namaLengkap'] as String? ?? '',
        email: m['email'] as String? ?? '',
        role: m['role'] as String? ?? 'petugas',
        createdAt: keTanggal(m['createdAt']),
      );
}
