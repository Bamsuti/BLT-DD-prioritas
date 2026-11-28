import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/pages/beranda_page.dart';
import 'package:blt_dd_prioritas/pages/data_calon_page.dart';
import 'package:blt_dd_prioritas/pages/hasil_prioritas_page.dart';
import 'package:blt_dd_prioritas/pages/penilaian_page.dart';
import 'package:blt_dd_prioritas/services/app_backend.dart';
import 'package:blt_dd_prioritas/services/layanan_data.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';
import 'package:blt_dd_prioritas/utils/tautan_web.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';

/// Kerangka aplikasi setelah login.
///
/// Di sinilah tiga stream Firestore dibuat — sekali saja, lalu dibagikan ke
/// keempat halaman. Alasannya praktis: kalau stream dibuat di dalam build(),
/// setiap kali layar digambar ulang langganan baru terbentuk, tampilan
/// berkedip, dan kuota baca Firestore (50.000 per hari) cepat habis.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    this.initialIndex = 0,
    this.openCandidateDialog = false,
    this.validateFormOnOpen = false,
    this.layanan,
    this.uid,
  });

  final int initialIndex;
  final bool openCandidateDialog;
  final bool validateFormOnOpen;

  /// Boleh diisi pada test supaya halaman tidak bergantung pada [AppBackend].
  final LayananData? layanan;
  final String? uid;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _selected = widget.initialIndex.clamp(0, 3);
  late final LayananData _layanan = widget.layanan ?? AppBackend.layanan;
  late final String _uid = widget.uid ?? AppBackend.uid ?? '';

  late final Stream<Pengguna?> _penggunaStream = _layanan.streamPengguna(_uid);
  late final Stream<List<CalonPenerima>> _calonStream =
      _layanan.streamCalonPenerima();
  late final Stream<HasilPrioritas?> _hasilStream =
      _layanan.streamHasilTerbaru();

  bool _sedangProses = false;

  static const _titles = [
    'Beranda',
    'Data Calon Penerima',
    'Penilaian & Prioritas',
    'Hasil Prioritas',
  ];

  static const _icons = [
    Icons.dashboard_outlined,
    Icons.people_alt_outlined,
    Icons.fact_check_outlined,
    Icons.leaderboard_outlined,
  ];

  static const _shortLabels = ['Beranda', 'Data Calon', 'Penilaian', 'Hasil'];

  @override
  void initState() {
    super.initState();
    _siapkanDataAwal();
    if (widget.openCandidateDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _bukaForm());
    }
  }

  /// Mengisi lima calon simulasi sekali bila collection masih kosong.
  ///
  /// Dibungkus try/catch dengan sengaja: seed hanya kenyamanan demo. Kalau
  /// jaringan sedang bermasalah, halaman tetap terbuka dan petugas melihat
  /// pesan yang jelas, bukan layar putih.
  Future<void> _siapkanDataAwal() async {
    if (_uid.isEmpty) return;
    try {
      await _layanan.isiCalonAwalJikaKosong(_uid);
    } catch (error) {
      if (!mounted) return;
      _pesan(pesanKesalahanFirestore(error));
    }
  }

  Future<void> _bukaForm({CalonPenerima? existing}) async {
    final tersimpan = await showDialog<CalonPenerima>(
      context: context,
      builder: (_) => DialogCalon(
        layanan: _layanan,
        uid: _uid,
        existing: existing,
        validateOnOpen: widget.validateFormOnOpen && existing == null,
      ),
    );
    if (!mounted || tersimpan == null) return;
    _pesan(
      existing == null
          ? 'Calon ${tersimpan.namaLabel} (${tersimpan.idSimulasi}) tersimpan.'
          : 'Calon ${tersimpan.namaLabel} (${tersimpan.idSimulasi}) diperbarui.',
    );
  }

  /// Hapus selalu lewat dialog konfirmasi.
  ///
  /// Nilai kembalian showDialog yang menentukan: true berarti lanjut, false
  /// atau null berarti tidak ada yang berubah. Snapshot hasil sengaja tidak
  /// ikut dihapus — hasil adalah bukti proses, bukan turunan tabel calon.
  Future<void> _hapus(CalonPenerima calon) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus data calon?'),
        content: Text(
          '${calon.namaLabel} (${calon.idSimulasi}) di ${calon.dusun} akan '
          'dihapus permanen. Hasil prioritas yang sudah tersimpan tidak ikut '
          'berubah karena sifatnya snapshot.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('confirm-delete'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await _layanan.hapusCalonPenerima(calon.idSimulasi, _uid);
      if (!mounted) return;
      _pesan('Calon ${calon.namaLabel} dihapus.');
    } catch (error) {
      if (!mounted) return;
      _pesan(pesanKesalahanFirestore(error));
    }
  }

  /// Menjalankan SAW lalu menyimpan hasilnya sebagai snapshot baru.
  Future<void> _prosesPrioritas() async {
    if (_sedangProses) return;
    setState(() => _sedangProses = true);
    try {
      await _layanan.prosesDanSimpanHasil(_uid);
      if (!mounted) return;
      _pesan('Hasil prioritas tersimpan sebagai snapshot baru.');
      setState(() => _selected = 3);
    } catch (error) {
      if (!mounted) return;
      _pesan(pesanKesalahanFirestore(error));
    } finally {
      if (mounted) setState(() => _sedangProses = false);
    }
  }

  Future<void> _logout() async {
    try {
      await AppBackend.signOut();
    } catch (_) {
      // Sesi lokal tetap diakhiri walau pemanggilan Firebase gagal.
    }
    // Halaman berganti sendiri karena mengikuti status login.
  }

  /// Membuka halaman statis "Tentang" dari menu aplikasi.
  Future<void> _bukaTentang() async {
    final pesan = await bukaHalamanWeb(HalamanWeb.tentang);
    if (pesan == null || !mounted) return;
    _pesan(pesan);
  }

  /// Menghapus akun pengguna beserta profilnya.
  ///
  /// Dua lapis konfirmasi. Lapis pertama menjelaskan akibatnya; lapis kedua
  /// meminta kata sandi sebagai bukti kepemilikan akun. Firebase memerlukan
  /// autentikasi ulang sebelum mengizinkan penghapusan akun.
  Future<void> _hapusAkun() async {
    if (!AppBackend.firebaseReady) {
      _pesan(
        'Mode demo tidak dapat menghapus akun. Akun demo hanya hidup selama '
        'aplikasi terbuka dan hilang otomatis saat aplikasi dimuat ulang.',
      );
      return;
    }

    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus akun?'),
        content: const Text(
          'Akun masuk dan profil petugas Anda akan dihapus permanen dari '
          'Firebase. Data simulasi calon dan snapshot hasil prioritas tetap '
          'tersimpan karena isinya bukan data pribadi akun.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('confirm-delete-account'),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;

    final sandi = await _mintaKataSandi();
    if (sandi == null || !mounted) return;

    try {
      await AppBackend.hapusAkun(
        email: AppBackend.email ?? '',
        password: sandi,
      );
      if (!mounted) return;
      _pesan('Akun Anda sudah dihapus.');
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      _pesan(pesanKesalahanAuth(error.code));
    } catch (error) {
      if (!mounted) return;
      _pesan(pesanKesalahanFirestore(error));
    }
  }

  /// Dialog peminta kata sandi. Mengembalikan null bila dibatalkan.
  Future<String?> _mintaKataSandi() {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Masukkan kata sandi'),
        content: TextField(
          key: const Key('delete-account-password'),
          controller: controller,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Kata sandi akun',
            helperText:
                'Kata sandi dipakai untuk memastikan Anda pemilik akun ini.',
          ),
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: const Key('delete-account-submit'),
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Hapus akun'),
          ),
        ],
      ),
    );
  }

  void _pesan(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardPage(
        penggunaStream: _penggunaStream,
        calonStream: _calonStream,
        hasilStream: _hasilStream,
        onNavigate: (index) => setState(() => _selected = index),
      ),
      CandidatesPage(
        calonStream: _calonStream,
        onAdd: () => _bukaForm(),
        onEdit: (calon) => _bukaForm(existing: calon),
        onDelete: _hapus,
      ),
      AssessmentPage(
        calonStream: _calonStream,
        sedangProses: _sedangProses,
        onAdd: () => _bukaForm(),
        onEdit: (calon) => _bukaForm(existing: calon),
        onProses: _prosesPrioritas,
        onShowResults: () => setState(() => _selected = 3),
      ),
      ResultsPage(hasilStream: _hasilStream),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_selected],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          ModeChip(firebaseReady: AppBackend.firebaseReady),
          PopupMenuButton<String>(
            key: const Key('app-menu'),
            tooltip: 'Menu',
            icon: const Icon(Icons.more_vert),
            onSelected: (pilihan) {
              switch (pilihan) {
                case 'tentang':
                  _bukaTentang();
                case 'hapus-akun':
                  _hapusAkun();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                key: Key('menu-tentang'),
                value: 'tentang',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.info_outline),
                  title: Text('Tentang aplikasi'),
                ),
              ),
              PopupMenuItem<String>(
                key: Key('menu-hapus-akun'),
                value: 'hapus-akun',
                child: ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.person_remove_outlined),
                  title: Text('Hapus akun'),
                ),
              ),
            ],
          ),
          IconButton(
            tooltip: 'Keluar',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          if (wide) {
            return Row(
              children: [
                NavigationRail(
                  selectedIndex: _selected,
                  onDestinationSelected: (index) =>
                      setState(() => _selected = index),
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: Colors.white,
                  indicatorColor: const Color(0xFFF6E4E8),
                  destinations: [
                    for (var index = 0; index < _titles.length; index++)
                      NavigationRailDestination(
                        icon: Icon(_icons[index]),
                        label: Text(_titles[index]),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1, color: AppColors.border),
                Expanded(child: IndexedStack(index: _selected, children: pages)),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: IndexedStack(index: _selected, children: pages)),
              NavigationBar(
                selectedIndex: _selected,
                onDestinationSelected: (index) =>
                    setState(() => _selected = index),
                destinations: [
                  for (var index = 0; index < _titles.length; index++)
                    NavigationDestination(
                      icon: Icon(_icons[index]),
                      label: _shortLabels[index],
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
