import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/hasil_prioritas.dart';
import 'package:blt_dd_prioritas/models/pengguna.dart';
import 'package:blt_dd_prioritas/models/peran.dart';
import 'package:blt_dd_prioritas/models/permintaan_persetujuan.dart';
import 'package:blt_dd_prioritas/pages/beranda_page.dart';
import 'package:blt_dd_prioritas/pages/dashboard_bisnis_page.dart';
import 'package:blt_dd_prioritas/pages/data_calon_page.dart';
import 'package:blt_dd_prioritas/pages/gerbang_peran.dart';
import 'package:blt_dd_prioritas/pages/hasil_prioritas_page.dart';
import 'package:blt_dd_prioritas/pages/kelola_peran_page.dart';
import 'package:blt_dd_prioritas/pages/persetujuan_page.dart';
import 'package:blt_dd_prioritas/pages/penilaian_page.dart';
import 'package:blt_dd_prioritas/services/app_backend.dart';
import 'package:blt_dd_prioritas/services/layanan_data.dart';
import 'package:blt_dd_prioritas/utils/filter_calon.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';
import 'package:blt_dd_prioritas/utils/tautan_web.dart';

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

  /// Stream permintaan persetujuan. Hanya dibuat bila admin, sehingga
  /// pemohon tidak pernah memicu bacaan ke collection `permintaan_persetujuan`.
  late final Stream<List<PermintaanPersetujuan>> _permintaanStream =
      _layanan.streamPermintaanPersetujuan();

  /// Stream daftar pengguna. Sama seperti di atas, hanya dibuat bila admin.
  late final Stream<List<Pengguna>> _daftarPenggunaStream =
      _layanan.streamDaftarPengguna();

  /// ID calon yang sudah masuk snapshot hasil terakhir.
  ///
  /// Dipakai untuk menghitung status "Sudah Jadi Prioritas" pada halaman
  /// Data Calon. Nilainya diambil dari stream hasil yang sama, sehingga tidak
  /// ada langganan tambahan untuk data yang sebenarnya sudah ada di tangan.
  Set<String> _idSudahDiproses = const {};
  StreamSubscription<HasilPrioritas?>? _langgananHasil;
  StreamSubscription<Pengguna?>? _langgananPengguna;

  bool _sedangProses = false;

  /// True saat sedang mengirim permintaan persetujuan ke admin.
  bool _sedangMengaju = false;

  /// Peran pengguna yang sedang masuk. Null selama profil belum termuat.
  String? _peran;

  /// Nama lengkap pengguna untuk jejak audit pada permintaan persetujuan.
  String _namaPengguna = '';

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

  /// Judul halaman khusus Admin Desa (Minggu 15).
  static const _titlesAdmin = [
    'Dashboard Bisnis',
    'Persetujuan Pengajuan',
    'Kelola Peran Pengguna',
  ];

  static const _iconsAdmin = [
    Icons.insights_outlined,
    Icons.how_to_reg_outlined,
    Icons.manage_accounts_outlined,
  ];

  static const _shortLabelsAdmin = ['Bisnis', 'Persetujuan', 'Peran'];

  @override
  void initState() {
    super.initState();
    _siapkanDataAwal();
    _langgananPengguna = _penggunaStream.listen((pengguna) {
      if (!mounted) return;
      final peranBaru = pengguna?.role;
      final namaBaru = pengguna?.namaLengkap ?? '';
      if (peranBaru == _peran && namaBaru == _namaPengguna) return;
      setState(() {
        _peran = peranBaru;
        _namaPengguna = namaBaru;
      });
    });
    _langgananHasil = _hasilStream.listen((hasil) {
      final baru = idTersusunDalamHasil(
        hasil?.peringkat.map((item) => item.idSimulasi) ?? const <String>[],
      );
      if (!mounted || baru.length == _idSudahDiproses.length) return;
      setState(() => _idSudahDiproses = baru);
    });
    if (widget.openCandidateDialog) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _bukaForm());
    }
  }

  @override
  void dispose() {
    _langgananHasil?.cancel();
    _langgananPengguna?.cancel();
    super.dispose();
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

  /// Mengirim permintaan persetujuan untuk satu calon ke Admin Desa.
  ///
  /// Pemohon yang menekan tombol "Ajukan" pada halaman Penilaian. Galat dari
  /// lapisan layanan ditampilkan apa adanya, misalnya saat calon sudah punya
  /// permintaan yang masih menunggu.
  Future<void> _ajukanPersetujuan(CalonPenerima calon) async {
    if (_sedangMengaju) return;
    setState(() => _sedangMengaju = true);
    try {
      await _layanan.kirimPermintaanPersetujuan(
        calon: calon,
        uid: _uid,
        namaPengusul: _namaPengguna.isEmpty ? 'Pemohon' : _namaPengguna,
      );
      if (!mounted) return;
      _pesan(
        'Permintaan ${calon.idSimulasi} sudah dikirim ke Admin Desa untuk '
        'ditinjau.',
      );
    } catch (error) {
      if (!mounted) return;
      _pesan(pesanKesalahanFirestore(error));
    } finally {
      if (mounted) setState(() => _sedangMengaju = false);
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
    final admin = Peran.adalahAdmin(_peran);
    final titles = [..._titles, if (admin) ..._titlesAdmin];
    final icons = [..._icons, if (admin) ..._iconsAdmin];
    final shortLabels = [..._shortLabels, if (admin) ..._shortLabelsAdmin];

    final pages = <Widget>[
      DashboardPage(
        penggunaStream: _penggunaStream,
        calonStream: _calonStream,
        hasilStream: _hasilStream,
        onNavigate: (index) => setState(() => _selected = index),
      ),
      CandidatesPage(
        calonStream: _calonStream,
        idSudahDiproses: _idSudahDiproses,
        onAdd: () => _bukaForm(),
        onEdit: (calon) => _bukaForm(existing: calon),
        onDelete: _hapus,
      ),
      AssessmentPage(
        calonStream: _calonStream,
        sedangProses: _sedangProses,
        sedangMengaju: _sedangMengaju,
        onAdd: () => _bukaForm(),
        onEdit: (calon) => _bukaForm(existing: calon),
        onProses: _prosesPrioritas,
        onShowResults: () => setState(() => _selected = 3),
        onAjukanPersetujuan: _ajukanPersetujuan,
      ),
      ResultsPage(hasilStream: _hasilStream),
      // Tiga halaman di bawah hanya dibangun bila pengguna adalah admin.
      // IndexedStack membangun seluruh anaknya sekaligus, jadi halaman admin
      // yang ikut dibangun untuk pemohon akan memicu bacaan yang ditolak
      // Security Rules dan membuat layar menampilkan galat.
      if (admin) ...[
        GerbangPeran.admin(
          penggunaStream: _penggunaStream,
          anak: DashboardBisnisPage(
            calonStream: _calonStream,
            permintaanStream: _permintaanStream,
            hasilStream: _hasilStream,
          ),
        ),
        GerbangPeran.admin(
          penggunaStream: _penggunaStream,
          anak: PersetujuanPage(
            permintaanStream: _permintaanStream,
            layanan: _layanan,
            uid: _uid,
            nama: _namaPengguna.isEmpty ? 'Admin Desa' : _namaPengguna,
          ),
        ),
        GerbangPeran.admin(
          penggunaStream: _penggunaStream,
          anak: KelolaPeranPage(
            penggunaStream: _daftarPenggunaStream,
            layanan: _layanan,
            uidAdmin: _uid,
          ),
        ),
      ],
    ];

    // Rujukan halaman yang aktif dibatasi agar tidak keluar dari daftar
    // ketika peran berubah (admin yang turun jadi pemohon).
    final selected = _selected.clamp(0, pages.length - 1);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          titles[_selected.clamp(0, titles.length - 1)],
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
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
                  selectedIndex: selected,
                  onDestinationSelected: (index) =>
                      setState(() => _selected = index),
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: Colors.white,
                  indicatorColor: const Color(0xFFF6E4E8),
                  destinations: [
                    for (var index = 0; index < titles.length; index++)
                      NavigationRailDestination(
                        icon: Icon(icons[index]),
                        label: Text(titles[index]),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1, color: AppColors.border),
                Expanded(child: IndexedStack(index: selected, children: pages)),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: IndexedStack(index: selected, children: pages)),
              NavigationBar(
                selectedIndex: selected,
                onDestinationSelected: (index) =>
                    setState(() => _selected = index),
                destinations: [
                  for (var index = 0; index < titles.length; index++)
                    NavigationDestination(
                      icon: Icon(icons[index]),
                      label: shortLabels[index],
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
