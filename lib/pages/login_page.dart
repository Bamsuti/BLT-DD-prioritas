import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/services/app_backend.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';
import 'package:blt_dd_prioritas/utils/tautan_web.dart';

/// Warna kartu krem khas halaman masuk.
const Color _kartuKrem = Color(0xFFF7ECDD);

/// Pesan khusus aliran atur ulang; email belum terdaftar lebih berguna
/// diberitahukan langsung daripada disembunyikan.
String _pesanReset(String code) {
  if (code == 'user-not-found') return 'Email ini belum terdaftar.';
  return pesanKesalahanAuth(code);
}

/// Dekorasi kolom isian putih tanpa garis tepi.
InputDecoration _dekorasiLogin(String label) {
  const radius = BorderRadius.all(Radius.circular(14));
  return InputDecoration(
    labelText: label,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    border: const OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    ),
    enabledBorder: const OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide.none,
    ),
    focusedBorder: const OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: AppColors.maroon, width: 1.6),
    ),
  );
}

/// Halaman masuk dan daftar akun petugas.
///
/// Satu halaman melayani dua mode; [_modeDaftar] menentukan judul, kolom nama
/// lengkap, kolom ulangi kata sandi, serta aksi tombol. Mode Daftar meminta
/// nama lengkap karena dokumen `users/{uid}` perlu `namaLengkap` untuk sapaan
/// Beranda (Minggu 10).
///
/// Penggantian halaman setelah berhasil masuk ditangani pemeriksaan status
/// login pada [AppBackend.sessionChanges], bukan Navigator.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _modeDaftar = false;
  bool _showPassword = false;
  bool _loading = false;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (_modeDaftar) {
        await AppBackend.register(
          _email.text,
          _password.text,
          namaLengkap: _nama.text,
        );
        _showMessage('Akun berhasil dibuat. Selamat datang di BLT-DD Prioritas.');
      } else {
        final akunBaru = await AppBackend.signIn(_email.text, _password.text);
        if (akunBaru) {
          _showMessage(
            'Email belum terdaftar, jadi akun dibuat otomatis. Gunakan kata '
            'sandi yang sama saat masuk berikutnya.',
          );
        }
      }
      // Halaman berganti otomatis mengikuti status login.
    } on FirebaseAuthException catch (error) {
      _showMessage(pesanKesalahanAuth(error.code));
    } catch (_) {
      _showMessage(
        _modeDaftar
            ? 'Pendaftaran gagal. Periksa koneksi dan konfigurasi Firebase.'
            : 'Login gagal. Periksa koneksi dan konfigurasi Firebase.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggleMode() {
    setState(() {
      _modeDaftar = !_modeDaftar;
      _confirmPassword.clear();
      _loading = false;
    });
  }

  /// Mengisi kolom email dan kata sandi dengan akun demo bawaan.
  ///
  /// Tombol ini menghapus sumber kesalahan paling umum saat memakai aplikasi:
  /// salah ketik kredensial demo. Isian tetap bisa diubah manual setelahnya.
  void _isiAkunDemo() {
    if (_modeDaftar) setState(() => _modeDaftar = false);
    _email.text = AppBackend.demoEmail;
    _password.text = AppBackend.demoPassword;
    setState(() {});
  }

  /// Dialog atur ulang kata sandi. Firebase mengirim tautan ke email;
  /// mode demo tidak memiliki layanan email sehingga dijelaskan apa adanya.
  Future<void> _showResetDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _DialogResetSandi(
        onMessage: _showMessage,
        initialEmail: _email.text,
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF43131B), AppColors.maroonDark, AppColors.maroon],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/logo-aplikasi.png',
                          width: 56,
                          height: 56,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Text(
                          'BLT-DD Prioritas',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  Text(
                    _modeDaftar ? 'Buat akun' : 'Login',
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _modeDaftar
                        ? 'Buat akun petugas baru untuk mengelola dan menilai '
                            'calon penerima bantuan desa.'
                        : 'Prototipe pengelolaan dan penilaian calon penerima '
                            'bantuan desa.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .75),
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      color: _kartuKrem,
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .18),
                          blurRadius: 24,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_modeDaftar) ...[
                            TextFormField(
                              key: const Key('login-nama'),
                              controller: _nama,
                              textInputAction: TextInputAction.next,
                              textCapitalization: TextCapitalization.words,
                              decoration:
                                  _dekorasiLogin('Nama lengkap petugas'),
                              validator: (value) {
                                final nama = (value ?? '').trim();
                                if (nama.isEmpty) {
                                  return 'Nama lengkap wajib diisi.';
                                }
                                if (nama.length < 3) {
                                  return 'Nama lengkap minimal 3 karakter.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 14),
                          ],
                          TextFormField(
                            key: const Key('login-email'),
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: _dekorasiLogin('Email petugas'),
                            validator: (value) {
                              final email = (value ?? '').trim();
                              if (email.isEmpty) return 'Email wajib diisi.';
                              if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
                                  .hasMatch(email)) {
                                return 'Masukkan format email yang valid.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            key: const Key('login-password'),
                            controller: _password,
                            obscureText: !_showPassword,
                            textInputAction: _modeDaftar
                                ? TextInputAction.next
                                : TextInputAction.done,
                            decoration: _dekorasiLogin('Kata sandi').copyWith(
                              suffixIcon: IconButton(
                                tooltip: _showPassword
                                    ? 'Sembunyikan kata sandi'
                                    : 'Tampilkan kata sandi',
                                onPressed: () => setState(
                                    () => _showPassword = !_showPassword),
                                icon: Icon(
                                  _showPassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                            validator: (value) {
                              final password = value ?? '';
                              if (password.isEmpty) {
                                return 'Kata sandi wajib diisi.';
                              }
                              if (password.length < 6) {
                                return 'Kata sandi minimal 6 karakter.';
                              }
                              return null;
                            },
                            onFieldSubmitted: (_) {
                              if (!_modeDaftar) _submit();
                            },
                          ),
                          if (_modeDaftar) ...[
                            const SizedBox(height: 14),
                            TextFormField(
                              key: const Key('login-confirm'),
                              controller: _confirmPassword,
                              obscureText: !_showPassword,
                              textInputAction: TextInputAction.done,
                              decoration: _dekorasiLogin('Ulangi kata sandi'),
                              validator: (value) {
                                if ((value ?? '').isEmpty) {
                                  return 'Ulangi kata sandi wajib diisi.';
                                }
                                if (value != _password.text) {
                                  return 'Ulangi kata sandi tidak sama.';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _submit(),
                            ),
                          ] else
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                TextButton.icon(
                                  key: const Key('login-fill-demo'),
                                  onPressed: _loading ? null : _isiAkunDemo,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.maroon,
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 8),
                                  ),
                                  icon: const Icon(Icons.auto_awesome, size: 18),
                                  label: const Text('Isi akun demo'),
                                ),
                                TextButton(
                                  key: const Key('login-forgot'),
                                  onPressed: _loading ? null : _showResetDialog,
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.maroon,
                                    padding:
                                        const EdgeInsets.symmetric(horizontal: 8),
                                  ),
                                  child: const Text('Lupa kata sandi?'),
                                ),
                              ],
                            ),
                          const SizedBox(height: 16),
                          FilledButton(
                            key: const Key('login-submit'),
                            onPressed: _loading ? null : _submit,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: _loading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(_modeDaftar ? 'Daftar' : 'Masuk'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  // Wrap, bukan Row: pada layar sempit 390 piksel teks
                  // "Belum punya akun?" dan tombol "Daftar" Digabung
                  // melebihi lebar, sehingga Row meluber. Wrap memindahkan
                  // tombol ke baris berikutnya saat ruang tidak cukup.
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      Text(
                        _modeDaftar ? 'Sudah punya akun?' : 'Belum punya akun?',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: .85),
                        ),
                      ),
                      TextButton(
                        key: const Key('login-toggle'),
                        onPressed: _loading ? null : _toggleMode,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          textStyle:
                              const TextStyle(fontWeight: FontWeight.w700),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: Text(_modeDaftar ? 'Masuk' : 'Daftar'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _FooterTautanWeb(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Baris tautan ke halaman statis yang menyertai aplikasi.
///
/// Halaman statis ini ikut ter-build bersama aplikasi, jadi tautannya
/// selalu tersedia — baik di peramban (tautan relatif) maupun di Android
/// (alamat situs absolut).
class _FooterTautanWeb extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        TextButton(
          key: const Key('link-katalog'),
          onPressed: () => _buka(context, HalamanWeb.katalog),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Katalog Publik', style: TextStyle(fontSize: 12.5)),
        ),
        TextButton(
          key: const Key('link-tentang'),
          onPressed: () => _buka(context, HalamanWeb.tentang),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Tentang', style: TextStyle(fontSize: 12.5)),
        ),
        TextButton(
          key: const Key('link-privasi'),
          onPressed: () => _buka(context, HalamanWeb.privasi),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text(
            'Kebijakan Privasi',
            style: TextStyle(fontSize: 12.5),
          ),
        ),
        TextButton(
          key: const Key('link-hapus-akun'),
          onPressed: () => _buka(context, HalamanWeb.hapusAkun),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            minimumSize: const Size(0, 32),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Hapus Akun', style: TextStyle(fontSize: 12.5)),
        ),
      ],
    );
  }

  /// Membuka halaman statis dan menampilkan pesan bila peramban menolak.
  Future<void> _buka(BuildContext context, String namaBerkas) async {
    final pesan = await bukaHalamanWeb(namaBerkas);
    if (pesan == null || !context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }
}

/// Dialog atur ulang kata sandi.
///
/// Memiliki state sendiri agar controller email dibuang saat dialog
/// benar-benar terlepas dari pohon widget, bukan saat animasi keluar
/// masih berjalan.
class _DialogResetSandi extends StatefulWidget {
  const _DialogResetSandi({required this.onMessage, this.initialEmail = ''});

  final void Function(String message) onMessage;
  final String initialEmail;

  @override
  State<_DialogResetSandi> createState() => _DialogResetSandiState();
}

class _DialogResetSandiState extends State<_DialogResetSandi> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _mengirim = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _kirim() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _mengirim = true);
    final email = _email.text.trim();
    try {
      if (AppBackend.firebaseReady) {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
        if (!mounted) return;
        Navigator.of(context).pop();
        widget.onMessage(
          'Tautan atur ulang kata sandi telah dikirim ke $email. Periksa '
          'kotak masuk atau folder spam.',
        );
      } else {
        Navigator.of(context).pop();
        widget.onMessage(
          'Belum terhubung ke Firebase, jadi tautan atur ulang kata sandi '
          'tidak dapat dikirim. Akun saat ini hanya tersimpan sementara di '
          'memori. Tautan otomatis aktif setelah aplikasi terhubung ke '
          'Firebase.',
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _mengirim = false);
      widget.onMessage(_pesanReset(error.code));
    } catch (_) {
      if (mounted) setState(() => _mengirim = false);
      widget.onMessage('Pengiriman tautan gagal. Periksa koneksi internet.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Atur ulang kata sandi'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan email akun. Tautan pengaturan ulang kata sandi akan '
              'dikirim ke email tersebut.',
              style: TextStyle(height: 1.4),
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('reset-email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              decoration: _dekorasiLogin('Email petugas'),
              validator: (value) {
                final email = (value ?? '').trim();
                if (email.isEmpty) return 'Email wajib diisi.';
                if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
                  return 'Masukkan format email yang valid.';
                }
                return null;
              },
              onFieldSubmitted: (_) => _kirim(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _mengirim ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('reset-submit'),
          onPressed: _mengirim ? null : _kirim,
          child: _mengirim
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Kirim'),
        ),
      ],
    );
  }
}
