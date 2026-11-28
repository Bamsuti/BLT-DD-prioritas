import 'package:flutter/material.dart';

import 'package:blt_dd_prioritas/core/theme.dart';
import 'package:blt_dd_prioritas/models/calon_penerima.dart';
import 'package:blt_dd_prioritas/models/kriteria.dart';
import 'package:blt_dd_prioritas/services/layanan_data.dart';
import 'package:blt_dd_prioritas/utils/pesan_kesalahan.dart';
import 'package:blt_dd_prioritas/utils/validasi_calon.dart';
import 'package:blt_dd_prioritas/widgets/app_widgets.dart';

/// Halaman pengelolaan data calon penerima.
///
/// Daftar dibaca lewat StreamBuilder dari collection `calon_penerima`, jadi
/// begitu petugas lain menyimpan data, isi layar ini ikut berubah tanpa perlu
/// ditekan refresh.
class CandidatesPage extends StatelessWidget {
  const CandidatesPage({
    super.key,
    required this.calonStream,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });

  final Stream<List<CalonPenerima>> calonStream;
  final VoidCallback onAdd;
  final ValueChanged<CalonPenerima> onEdit;
  final ValueChanged<CalonPenerima> onDelete;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CalonPenerima>>(
      stream: calonStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return KeadaanKosong(
            ikon: Icons.cloud_off_outlined,
            pesan: pesanKesalahanFirestore(snapshot.error!),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const MemuatData();
        }
        final daftar = snapshot.data ?? const <CalonPenerima>[];
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 12,
              children: [
                const SizedBox(
                  width: 420,
                  child: Column(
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
                  ),
                ),
                FilledButton.icon(
                  key: const Key('add-candidate'),
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah calon'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (daftar.isEmpty)
              const SectionCard(
                title: 'Belum ada data',
                child:
                    Text('Klik "Tambah calon" untuk memasukkan data pertama.'),
              )
            else
              ...daftar.map(
                (calon) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.maroon.withValues(alpha: .08),
                      foregroundColor: AppColors.maroon,
                      child: const Icon(Icons.person_outline),
                    ),
                    title: Text(
                      calon.namaLabel,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      '${calon.idSimulasi} · ${calon.dusun}'
                      '${calon.catatan.isEmpty ? '' : ' · ${calon.catatan}'}',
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
                ),
              ),
            const SizedBox(height: 10),
            const InfoBanner(
              text:
                  'Nilai C1–C7 disimpan apa adanya ke Firestore. Angka di kanan '
                  'adalah skor sementara dari nilai yang tersimpan; angka resmi '
                  'ada di halaman Hasil Prioritas setelah Proses Prioritas '
                  'dijalankan.',
            ),
          ],
        );
      },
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
