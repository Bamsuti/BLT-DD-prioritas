import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/kriteria.dart';
import 'package:blt_dd_prioritas/services/layanan_data.dart';
import 'package:blt_dd_prioritas/utils/filter_calon.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';
import 'package:blt_dd_prioritas/utils/validasi_calon.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';
import 'package:blt_dd_prioritas/widgets/lebar_konten.dart';

/// Lebar minimum sebelum daftar berubah menjadi dua kolom.
///
/// Angka 860 dipilih karena kartu memuat nama, dusun, skor, dan dua tombol
/// aksi. Di bawah angka itu, dua kolom membuat tombol terpotong.
const double _lebarDuaKolom = 860;

/// Tinggi tetap tiap kartu pada tata letak dua kolom.
///
/// Tinggi dipatok, bukan memakai `childAspectRatio`. Rasio membuat tinggi
/// kartu ikut berubah mengikuti lebar, sehingga teks yang panjang membuat
/// kartu meluber.
const double _tinggiKartu = 132;

/// Halaman pengelolaan data calon penerima.
///
/// Daftar dibaca lewat StreamBuilder dari collection `calon_penerima`, jadi
/// begitu petugas lain menyimpan data, isi layar ini ikut berubah tanpa perlu
/// ditekan refresh.
///
/// Minggu 13 menambah pencarian dan filter status. Penyaringan berjalan di
/// Dart atas data yang sudah diterima, bukan sebagai query Firestore, karena
/// daftar satu petugas masih kecil sehingga tidak perlu indeks gabungan.
class CandidatesPage extends StatefulWidget {
  const CandidatesPage({
    super.key,
    required this.calonStream,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    this.idSudahDiproses = const {},
  });

  final Stream<List<CalonPenerima>> calonStream;
  final VoidCallback onAdd;
  final ValueChanged<CalonPenerima> onEdit;
  final ValueChanged<CalonPenerima> onDelete;

  /// ID simulasi calon yang sudah masuk snapshot hasil prioritas terakhir.
  /// Dipakai untuk menghitung status "Sudah Jadi Prioritas".
  final Set<String> idSudahDiproses;

  @override
  State<CandidatesPage> createState() => _CandidatesPageState();
}

class _CandidatesPageState extends State<CandidatesPage> {
  final _pencarian = TextEditingController();
  String _kataKunci = '';
  String _status = statusSemua;

  /// Cara pengurutan daftar yang dipilih pengguna.
  UrutanCalon _urutan = UrutanCalon.skorTertinggi;

  @override
  void dispose() {
    _pencarian.dispose();
    super.dispose();
  }

  void _setKataKunci(String value) {
    if (value == _kataKunci) return;
    setState(() => _kataKunci = value);
  }

  void _setStatus(String value) {
    if (value == _status) return;
    setState(() => _status = value);
  }

  void _setUrutan(UrutanCalon value) {
    if (value == _urutan) return;
    setState(() => _urutan = value);
  }

  @override
  Widget build(BuildContext context) {
    return PanelAliran<List<CalonPenerima>>(
      stream: widget.calonStream,
      builder: (context, data) {
        final semua = data ?? const <CalonPenerima>[];
        final hasil = saringCalon(
          semua,
          kataKunci: _kataKunci,
          status: _status,
          idSudahDiproses: widget.idSudahDiproses,
        );
        final jumlah = hitungStatus(
          semua,
          idSudahDiproses: widget.idSudahDiproses,
        );
        // Urutan diterapkan setelah penyaringan, bukan sebelum. Jadi
        // pengguna selalu melihat daftar terurut apa pun filter yang
        // sedang dipakai.
        final terurut = urutkanDaftarCalon(hasil, _urutan);

        return LebarKonten(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  // Lebar tetap 420 piksel akan memaksa halaman melebar pada
                  // ponsel 390 piksel sehingga isinya tergeser keluar layar.
                  // Di layar sempit judul dan tombol ditumpuk, di layar lebar
                  // keduanya berdampingan.
                  final sempit = constraints.maxWidth < 560;
                  const judul = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Data calon penerima',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Tambah, ubah, atau hapus data simulasi calon penerima '
                        'beserta nilai tujuh kriteria.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ],
                  );
                  final tombol = FilledButton.icon(
                    key: const Key('add-candidate'),
                    onPressed: widget.onAdd,
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah calon'),
                  );
                  if (sempit) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        judul,
                        const SizedBox(height: 14),
                        tombol,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      const Expanded(child: judul),
                      const SizedBox(width: 16),
                      tombol,
                    ],
                  );
                },
              ),
              const SizedBox(height: 18),
              _BilahPencarian(
                controller: _pencarian,
                onChanged: _setKataKunci,
              ),
              const SizedBox(height: 12),
              _ChipStatus(
                jumlah: jumlah,
                statusTerpilih: _status,
                onPilih: _setStatus,
              ),
              const SizedBox(height: 12),
              _KontrolUrutan(
                urutan: _urutan,
                onUbah: _setUrutan,
              ),
              const SizedBox(height: 16),
              if (semua.isEmpty)
                const SectionCard(
                  title: 'Belum ada data',
                  child:
                      Text('Klik "Tambah calon" untuk memasukkan data pertama.'),
                )
              else if (hasil.isEmpty)
                SectionCard(
                  title: 'Tidak ada yang cocok',
                  child: Text(
                    filterAktif(_kataKunci, _status)
                        ? 'Tidak ada calon yang cocok dengan pencarian dan filter '
                            'yang dipilih. Ubah kata kunci atau pilih status lain.'
                        : 'Belum ada data calon.',
                  ),
                )
              else
                _DaftarCalon(
                  daftar: terurut,
                  onEdit: widget.onEdit,
                  onDelete: widget.onDelete,
                ),
              const SizedBox(height: 10),
              const InfoBanner(
                text:
                    'Nilai C1–C7 disimpan apa adanya ke Firestore. Angka di kanan '
                    'adalah skor sementara dari nilai yang tersimpan; angka resmi '
                    'ada di halaman Hasil Prioritas setelah proses Prioritas '
                    'dijalankan.',
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bilah cari untuk memfilter daftar calon.
///
/// Kata kunci langsung men-filter daftar setiap kali diketik, supaya
/// pengguna tidak perlu menekan tombol apa pun.
class _BilahPencarian extends StatelessWidget {
  const _BilahPencarian({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: const Key('candidate-search'),
      controller: controller,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: 'Cari nama, dusun, catatan, atau ID simulasi...',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          key: const Key('candidate-search-clear'),
          tooltip: 'Hapus pencarian',
          onPressed: () {
            controller.clear();
            onChanged('');
          },
          icon: const Icon(Icons.clear),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}

/// Chip filter status beserta jumlahnya.
///
/// Jumlah pada chip berasal dari daftar lengkap, bukan dari hasil
/// penyaringan. Kalau ikut menyaring, angka pada chip ikut berubah setiap
/// kali pengguna mengetik sehingga komposisi data aslinya tidak terlihat.
class _ChipStatus extends StatelessWidget {
  const _ChipStatus({
    required this.jumlah,
    required this.statusTerpilih,
    required this.onPilih,
  });

  final Map<String, int> jumlah;
  final String statusTerpilih;
  final ValueChanged<String> onPilih;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilterChip(
          key: const Key('chip-status-semua'),
          label: Text('$statusSemua (${jumlah['total'] ?? 0})'),
          selected: statusTerpilih == statusSemua,
          onSelected: (_) => onPilih(statusSemua),
        ),
        for (final s in statusTersedia)
          FilterChip(
            key: Key('chip-status-$s'),
            label: Text('$s (${jumlah[s] ?? 0})'),            selected: statusTerpilih == s,
            onSelected: (terpilih) => onPilih(terpilih ? s : statusSemua),
          ),
      ],
    );
  }
}

/// Daftar calon dengan dua tata letak: satu kolom pada layar sempit dan
/// dua kolom pada browser lebar.
///
/// Satu pohon widget, dua tata letak.
class _DaftarCalon extends StatelessWidget {
  const _DaftarCalon({
    required this.daftar,
    required this.onEdit,
    required this.onDelete,
  });

  final List<CalonPenerima> daftar;
  final ValueChanged<CalonPenerima> onEdit;
  final ValueChanged<CalonPenerima> onDelete;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _lebarDuaKolom) {
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: _tinggiKartu,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: daftar.length,
            itemBuilder: (context, i) => _kartu(daftar[i]),
          );
        }
        return Column(
          children: [
            for (final calon in daftar)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _kartu(calon),
              ),
          ],
        );
      },
    );
  }

  Widget _kartu(CalonPenerima calon) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.maroon.withValues(alpha: .08),
          foregroundColor: AppColors.maroon,
          child: const Icon(Icons.person_outline),
        ),
        title: Text(
          calon.namaLabel,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${calon.idSimulasi} · ${calon.dusun}'
          '${calon.catatan.isEmpty ? '' : ' · ${calon.catatan}'}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: calon.catatan.isNotEmpty,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              calon.skorOutOf100.toStringAsFixed(1),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.maroon,
              ),
            ),
            IconButton(
              tooltip: 'Ubah',
              onPressed: () => onEdit(calon),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Hapus',
              onPressed: () => onDelete(calon),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialog tambah/ubah calon penerima sekaligus formulir tujuh kriteria.
///
/// Satu dialog dipakai dua mode. Saat [existing] kosong dialog bekerja sebagai
/// mode tambah dan ID simulasi boleh diisi. Saat [existing] diisi, ID dikunci:
/// Document ID Firestore tidak boleh berubah — mengubahnya berarti membuat
/// dokumen baru, bukan memperbaiki yang lama.
class DialogCalon extends StatefulWidget {
  const DialogCalon({
    super.key,
    required this.layanan,
    required this.uid,
    this.existing,
    this.validateOnOpen = false,
  });

  final LayananData layanan;
  final String uid;
  final CalonPenerima? existing;

  /// Dipakai mode dokumentasi untuk memicu validasi saat dialog dibuka.
  final bool validateOnOpen;

  @override
  State<DialogCalon> createState() => _DialogCalonState();
}

class _DialogCalonState extends State<DialogCalon> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _id;
  late final TextEditingController _nama;
  late final TextEditingController _dusun;
  late final TextEditingController _catatan;
  late final TextEditingController _tanggungan;
  late final Map<String, int> _nilai;
  bool _saving = false;

  bool get _modeUbah => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.existing;
    _id = TextEditingController(text: awal?.idSimulasi ?? '');
    _nama = TextEditingController(text: awal?.namaLabel ?? '');
    _dusun = TextEditingController(text: awal?.dusun ?? '');
    _catatan = TextEditingController(text: awal?.catatan ?? '');
    _nilai = {
      for (var i = 0; i < criteria.length; i++)
        criteria[i].code:
            (awal != null && i < awal.nilai.length ? awal.nilai[i] : null) ?? 3,
    };
    _tanggungan = TextEditingController(text: '${_nilai['C2'] ?? 3}');
    if (widget.validateOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _form.currentState?.validate();
      });
    }
  }

  @override
  void dispose() {
    _id.dispose();
    _nama.dispose();
    _dusun.dispose();
    _catatan.dispose();
    _tanggungan.dispose();
    super.dispose();
  }

  /// Menyusun objek model dari isian form.
  CalonPenerima _bacaForm() {
    final nilai = [
      for (final k in criteria)
        k.code == 'C2'
            ? int.tryParse(_tanggungan.text.trim()) ?? 0
            : _nilai[k.code] ?? 0,
    ];
    return CalonPenerima(
      idSimulasi: _id.text.trim().toUpperCase(),
      namaLabel: _nama.text.trim(),
      dusun: _dusun.text.trim(),
      catatan: _catatan.text.trim(),
      nilai: nilai,
      dibuatOleh: widget.existing?.dibuatOleh ?? '',
      createdAt: widget.existing?.createdAt,
    );
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    final calon = _bacaForm();
    try {
      if (_modeUbah) {
        await widget.layanan.ubahCalonPenerima(calon, widget.uid);
      } else {
        await widget.layanan.tambahCalonPenerima(calon, widget.uid);
      }
      if (mounted) Navigator.of(context).pop(calon);
    } catch (error) {
      _pesan(pesanKesalahanFirestore(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _pesan(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_modeUbah ? 'Ubah calon penerima' : 'Tambah calon penerima'),
      content: SizedBox(
        width: 560,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('candidate-code'),
                  controller: _id,
                  readOnly: _modeUbah,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: 'ID simulasi *',
                    helperText: _modeUbah
                        ? 'ID dikunci karena menjadi kunci dokumen di Firestore.'
                        : 'Contoh: SIM-006. Bukan NIK atau identitas warga.',
                  ),
                  validator: validasiIdSimulasi,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('candidate-name'),
                  controller: _nama,
                  decoration:
                      const InputDecoration(labelText: 'Nama/label calon *'),
                  validator: validasiNamaLabel,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('candidate-dusun'),
                  controller: _dusun,
                  decoration: const InputDecoration(
                      labelText: 'Dusun/kelompok simulasi *'),
                  validator: validasiDusun,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('candidate-notes'),
                  controller: _catatan,
                  maxLength: 200,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Catatan (opsional)'),
                  validator: validasiCatatan,
                ),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Penilaian 7 kriteria',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 4),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Nilai 5 berarti kondisi lebih rentan. Jumlah tanggungan '
                    'diisi angka 1–15, kriteria lain dipilih 1–5.',
                    style: TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ),
                const SizedBox(height: 10),
                ...criteria.map(_kolomKriteria),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const Key('candidate-cancel'),
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('candidate-save'),
          onPressed: _saving ? null : _simpan,
          child: Text(
            _saving
                ? 'Menyimpan...'
                : (_modeUbah ? 'Simpan perubahan' : 'Simpan'),
          ),
        ),
      ],
    );
  }

  /// C2 diisi angka karena berupa jumlah orang; sisanya dropdown 1–5.
  Widget _kolomKriteria(Criterion kriteria) {
    if (!kriteria.pakaiDropdown) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          key: const Key('candidate-tanggungan'),
          controller: _tanggungan,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: '${kriteria.code} ${kriteria.name}',
            helperText: kriteria.description,
            helperMaxLines: 2,
          ),
          validator: validasiTanggungan,
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: DropdownButtonFormField<int>(
        key: Key('candidate-score-${kriteria.code}'),
        initialValue: _nilai[kriteria.code],
        isExpanded: true,
        decoration: InputDecoration(
          labelText: '${kriteria.code} ${kriteria.name}',
          helperText: kriteria.description,
          helperMaxLines: 2,
        ),
        items: [
          for (var value = 1; value <= kriteria.nilaiMaks; value++)
            DropdownMenuItem(
              value: value,
              child: Text('$value – ${labelTingkat(value)}'),
            ),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() => _nilai[kriteria.code] = value);
          }
        },
        validator: (value) => validasiNilaiPilihan(kriteria.code, value),
      ),
    );
  }
}

/// Kontrol pengurutan daftar calon.
///
/// Dipakai `DropdownButton` supaya memakai ruang paling sedikit pada
/// layar ponsel 390 piksel. Nilai yang dipilih disimpan di state halaman,
/// bukan di dalam widget, supaya daftar ikut tersusun ulang.
class _KontrolUrutan extends StatelessWidget {
  const _KontrolUrutan({
    required this.urutan,
    required this.onUbah,
  });

  final UrutanCalon urutan;
  final ValueChanged<UrutanCalon> onUbah;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.sort_outlined, size: 20, color: AppColors.maroon),
        const SizedBox(width: 8),
        const Text(
          'Urutkan:',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: DropdownButton<UrutanCalon>(
              key: const Key('urutan-daftar'),
              value: urutan,
              isExpanded: true,
              underline: const SizedBox.shrink(),
              borderRadius: BorderRadius.circular(10),
              items: [
                for (final u in UrutanCalon.values)
                  DropdownMenuItem<UrutanCalon>(
                    value: u,
                    child: Text(labelUrutan(u)),
                  ),
              ],
              onChanged: (nilai) {
                if (nilai != null) onUbah(nilai);
              },
            ),
          ),
        ),
      ],
    );
  }
}
