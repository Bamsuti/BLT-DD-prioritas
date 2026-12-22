# Bug Log — BLT-DD Prioritas Riam Berasap Jaya

Dokumen ini adalah bukti **Minggu 14 (Pengujian dan Bug)**. Setiap baris
mencatat bug yang benar-benar ditemukan saat pengerjaan, langkah
reproduksinya, dan cara memperbaikannya. Tidak ada baris yang berisi
rencana saja.

## 1. Klasifikasi prioritas

| Prioritas | Arti | Tindakan |
|---|---|---|
| **P0** | Aplikasi tidak bisa dipakai sama sekali, data hilang, atau hasil prioritas salah | Diperbaiki seketika, wajib selesai sebelum rilis |
| **P1** | Alur penting terganggu: pesan menyesatkan, tombol tak bisa dipakai, tampilan rusak | Diperbaiki sebelum rilis |
| **P2** | Menjorok: teks kurang rapi atau tambahan kecil yang tidak mendesak |
| **P2** | Minor: kosmetik, keterbacaan, atau penyempurnaan | Diperbaiki bila ada waktu |

Semua baris berstatus **Ditutup**. Tidak ada bug P0/P1 yang masih terbuka pada
23 Desember 2026.

## 2. Ringkasan

| ID | Prioritas | Ringkasan | Status |
|---|---|---|---|
| BUG-01 | P0 | Login gagal menampilkan "Email sudah terdaftar" sehingga pengguna terjebak | Ditutup |
| BUG-02 | P0 | Pemohon bisa menulis field `role` sendiri dan menganggap dirinya admin | Ditutup |
| BUG-03 | P1 | Halaman error tidak punya cara mencoba ulang; data tidak pernah muncul lagi | Ditutup |
| BUG-04 | P1 | Tombol "Coba Lagi" tidak memicu pembacaan ulang dari server | Ditutup |
| BUG-05 | P1 | Baris calon meluber 8,3 piksel di layar ponsel 390 piksel | Ditutup |
| BUG-06 | P1 | Tombol "Ajukan"Makes baris penilaian melebihi lebar layar | Ditutup |
| BUG-07 | P1 | Permintaan persetujuan bisa diputuskan tanpa alasan | Ditutup |
| BUG-08 | P1 | Permintaan yang sudah diputuskan bisa diputus lagi | Ditutup |
| BUG-09 | P1 | Tab admin tetap dibangun untuk pemohon sehingga memicu galat Security Rules | Ditutup |
| BUG-10 | P1 | Tombol proses prioritas tetap aktif saat daftar calon kosong | Ditutup |
| BUG-11 | P2 | Indikator "Mode demo" membingungkan pengguna | Ditutup |
| BUG-12 | P2 | Lambang desa menumpuk dua lambang sekaligus sehingga tidak terbaca | Ditutup |
| BUG-13 | P2 | Salah ketik kredensial demo jadi sumber galat paling sering | Ditutup |
| BUG-14 | P2 | Test otomatis gagal karena Snackbar menutupi NavigationBar | Ditutup |

## 3. Detail per bug

### BUG-01 — P0 — Login gagal menyuruh pengguna mendaftar ulang

**Ditemukan saat** pengujian alur autentikasi (Minggu 9), carried over ke
Minggu 14 sebagai temuan prioritas tertinggi.

**Gejala**
Pengguna sudah punya akun dan salah mengetik kata sandi. Aplikasi menampilkan
pesan **"Email sudah terdaftar. Silakan masuk dengan kata sandi Anda."**
Akun itu memang sudah dipakai — oleh pengguna itu sendiri, bukan orang lain.
Pesan ini membuat pengguna mengira harus mendaftar ulang, padahal pendaftaran
email yang sama pasti ditolak. Petugas desa yang lupa kata sandinya akhirnya
bisa melakukan dual akun dengan email berbeda, dan datanya berantakan.

**Langkah reproduksi**
1. Daftarkan akun `warga@desa.id` dengan kata sandi `rahasia123`.
2. Keluar dari aplikasi.
3. Masuk lagi memakai email yang sama tetapi kata sandi `salah123`.
4. Perhatikan pesan galat yang muncul.

**Hasil sebenarnya**
Pesan "Email sudah terdaftar. Silakan masuk dengan kata sandi Anda."

**Perbaikan**
`AppBackend.signIn` kini membedakan dua keadaan yang sebelumnya tertukar:
email memang belum terdaftar, dan email terdaftar tetapi kata sandinya yang
salah. Keadaan kedua memakai kode baru `akun-terdaftar-sandi-salah` yang
diterjemahkan di `pesanKesalahanAuth`:

```dart
case 'akun-terdaftar-sandi-salah':
  return 'Email ini sudah terdaftar, tetapi kata sandi tidak sesuai. '
      'Coba lagi atau gunakan "Lupa kata sandi?".';
```

**Verifikasi**
Test `Menampilkan pesan ketika kredensial demo salah` dan test `pemohon tidak
bisa menyetujui permintaan` (pesan galat tidak lagi mengarah ke pendaftaran).

---

### BUG-02 — P0 — Pemohon dapat/self-promosi menjadi admin

**Ditemukan saat** Implementing RBAC tiga lapis (Minggu 15).

**Gejala**
Dokumen profil pengguna memakai field `role`. Bila aturan server hanya
membatasi "hanya admin yang boleh menulis dokumen `users/{uid}`", pemohon
tetap bisa menulis dokumen miliknya sendiri dengan `role: 'admin'`.
Dokumen miliknya sendiri lolos, karena itu lactation ditulis dengan
`request.auth.uid == uid`. Pemohon naik sendiri ke admin tanpa pernah
disetujui kepala desa.

**Langkah reproduksi (pada Security Rules versi lama)**
1. Masuk sebagai pemohon (UID `U1`).
2. Kirim `set` ke `users/U1` dengan isi `{ role: "admin" }`.
3. Rules mengizinkan karena UID cocok.
4. Pemohon sekarang punya akses admin.

**Perbaikan**
Ditambah tiga lapis protections:

1. **Rules** — peran tidak boleh diubah sendiri oleh pemilik dokumen:

   ```
   allow update: if (masuk()
         && request.auth.uid == userId
         && request.resource.data.role == resource.data.role)
     || (admin()
         && request.resource.data.uid == resource.data.uid
         && request.resource.data.namaLengkap == resource.data.namaLengkap
         && request.resource.data.email == resource.data.email
         && request.resource.data.role in ['petugas', 'pemohon', 'admin']);
   ```

   Bagian pertama hanya mengizinkan pemilik dokumen mengubah dokumennya
   sendiri, dan **hanya kalau `role` tidak berubah**. Bagian kedua
   mengizinkan admin mengubah peran orang lain, dengan syarat field lain
   (`uid`, `namaLengkap`, `email`) tidak ikut berubah. Pendingin `create`
   juga membatasi peran awal hanya `petugas` atau `pemohon`, sehingga admin
   tidak pernah bisa dibuat lewat pendaftaran.

   Perubahan `role` hanya boleh dilakukan oleh admin yang sudah ada.

2. **Lapisan layanan** — `ubahPeran` memeriksa peran pemanggil sebelum menulis
   dan melempar `OperasiDitolakException` kalau pemanggil bukan admin.

3. **Antarmuka** — `GerbangPeran` menyembunyikan menu admin dari pemohon.

**Verifikasi**
Test "hanya admin yang bisa mengubah peran", "admin bisa menaikkan pemohon
menjadi admin", dan "peran yang tidak dikenal ditolak" — semuanya lulus.

---

### BUG-03 — P1 — Halaman error tidak punya jalan keluar

**Ditemukan saat** baca ulang materi Minggu 14 tentang "error state dan
tombol coba lagi".

**Gejala**
Saat Firestore tidak bisa dibaca, `StreamBuilder` menampilkan pesan galat
dengan `KeadaanKosong` yang tanpa tombol apa pun. Pengguna harus menutup dan
membuka ulang aplikasi, atau menarik halaman untuk memuat ulang — dan cara
tersebut tidak selalu berhasil. Untuk petugas desa yang memakai aplikasi di
lapangan, ini berarti pekerjaan berhenti total.

**Langkah reproduksi**
1. Matikan jaringan Wi-Fi.
2. Buka tab "Data Calon".
3. Layar berhenti dengan pesan galat. Tidak ada tombol apa pun.

**Perbaikan**
Dibuat widget `PanelAliran<T>` di `lib/widgets/app_widgets.dart` yang
meng Intercept seluruh `StreamBuilder` yang membaca data:

```dart
if (snapshot.hasError) {
  return KeadaanKosong(
    ikon: Icons.cloud_off_outlined,
    pesan: widget.pesanGalat ?? pesanKesalahanFirestore(snapshot.error!),
    aksi: OutlinedButton.icon(
      key: const Key('coba-lagi'),
      onPressed: () => setState(() => _percobaan++),
      icon: const Icon(Icons.refresh),
      label: const Text('Coba Lagi'),
    ),
  );
}
```

Halaman Beranda, Data Calon, Penilaian, dan Hasil Prioritas semuanya memakai
`PanelAliran` sehingga tombol pemulihan tersedia seragam.

**Verifikasi**
Test "gagal memuat menampilkan pesan dan tombol Coba Lagi" lulus, dan tombol
memiliki key `coba-lagi` sehingga bisa diuji.

---

### BUG-04 — P1 — Tombol "Coba Lagi" tidak memicu pembacaan ulang

**Ditemukan saat** effluent bug BUG-03 saat menguji tombol pemulihannya.

**Gejala**
Tombol "Coba Lagi" sudah muncul, tapi menekan tombol itu tidak mengubah
apa pun. Penyebabnya: `StreamBuilder` yang sama dengan `Stream` yang sama
tidak membuat langganan baru. `StreamBuilder` hanya membangun ulang
*tampilan* dari data yang sama, dan `Stream` Firestore yang sudah selesai
dengan galat tidak mengulang emission-nya.

**Langkah reproduksi**
1. Gagalkan pembacaan data (`LayananMemori(gagalMuat: true)`).
2. Tekan "Coba Lagi" → tombol ada, diklik, tetapi layar tetap sama.
3. Aktifkan kembali datanya → layar tetap kosong.

**Perbaikan**
`PanelAliran` menyimpan penghitung `_percobaan` danmemasukkannya masukkan ke
`ValueKey` stream builder. Setiap kali tombol ditekan, `_percobaan`
bertambah, kunci berubah, dan Flutter membuat ulang `StreamBuilder` —
sehingga langganan baru dibuat dan data dibaca dari server sekali lagi.

```dart
StreamBuilder<T>(
  key: ValueKey(_percobaan),
  stream: widget.stream,
  ...
)
```

**Verifikasi**
Test "tombol Coba Lagi memulihkan tampilan setelah jaringan kembali" lulus.

---

### BUG-05 — P1 — Baris meluber 8,3 piksel di halaman login

**Ditemukan saat** menjalankan `test/tata_letak_ponsel_test.dart` pada
viewport 390 piksel.

**Gejala**
Flutter menampilkan peringatan:

```text
A RenderFlex overflowed by 8.3 pixels on the right.
```

Penyebabnya baris paling bawah halaman login:

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
    Text('Belum punya akun?'),
    TextButton(child: Text('Daftar')),
  ],
)
```

Diukur: lebar baris 342,0 piksel, anak pertama (teks) 242,3 piksel, anak
kedua (tombol) 108,0 piksel — total 350,3 piksel, melebihi 342 piksel.

**Perbaikan**
Baris diganti `Wrap` yang otomatis memecah baris saat ruang tidak cukup.
Isi tetap sama dan tombol `login-toggle` tetap punya key yang sama, jadi
perilaku tidak berubah.

**Verifikasi**
`test/tata_letak_ponsel_test.dart` — "tata letak layar ponsel 390 piksel
setiap halaman tetap berada di dalam lebar layar" dan "tidak ada widget yang
meluber di empat halaman" — keduanya lulus.

---

### BUG-06 — P1 — Tombol "Ajukan" membuat baris penilaian melebihi lebar

**Ditemukan saat** menambahkan alur persetujuan (Minggu 15) dan menjalankan
test skenario.

**Gejala**
Pada halaman Penilaian, baris calon memuat tiga hal sekaligus di bagian
kanan: skor, tombol "Isi nilai", dan tombol baru "Ajukan". Di layar 390
piksel, Flutter memberi peringatan "Trailing widget consumes the entire tile
width" dan tombol "Ajukan" terpotong.

**Langkah reproduksi**
1. Masuk ke aplikasi pada viewport 390×844.
2. Buka tab Penilaian.
3. Lihat baris calon yang nilainya lengkap.

**Perbaikan**
`ListTile` diganti widget khusus `_BarisCalon`. Nama dan skor tetap sebaris,
lalu tombol "Isi nilai" dan "Ajukan" dipindah ke baris sendiri di bawah
menggunakan `Wrap`. Dengan begitu tombol otomatis turun ke bawah saat ruang
tidak cukup, tanpa perlu menghitung lebar manual.

**Verifikasi**
Test skenario "proses prioritas menghasilkan peringkat yang utuh" dan test
tata letak ponsel lulus tanpa peringatan luapan.

---

### BUG-07 — P1 — Persetujuan bisa diputuskan tanpa alasan

**Ditemukan saat** membangun alur persetujuan (Minggu 15).

**Gejala**
Tombol "Setujui" dan "Tolak" langsung memproses keputusan tanpa meminta
pertanggungjawaban. Jejak audit menjadi tidak berguna: tidak ada catatan
mengapa satu calon ditolak, sehingga pemohon tidak tahu apa yang harus
diperbaiki dan kepala desa tidak bisa-reviewed keputusan sendiri di kemudian
hari.

**Perbaikan**
Kedua keputusan kini wajib disertai alasan. Validasi ada di dua tempat:

- **Antarmuka** — kolom alasan di `PersetujuanPage`, tombol nonaktif selama
  alasan kurang dari lima karakter.
- **Lapisan layanan** — `setujuiPermintaan` dan `tolakPermintaan` memeriksa
  ulang panjang alasan dan melempar `OperasiDitolakException` kalau belum
  cukup, sehingga aturan tetap berlaku walau dipanggil dari luar aplikasi.

**Verifikasi**
Test "alasan kurang dari lima karakter ditolak" dan "alasan kosong ditolak
walau pemanggil admin" lulus.

---

### BUG-08 — P1 — Permintaan yang sudah diputuskan bisa diputus lagi

**Ditemukan saat** membangun alur persetujuan (Minggu 15).

**Gejala**
Setelah sebuah permintaan disetujui, statusnya masih `menunggu` di sisi
server sampai permintaan lain menyentuh dokumen yang sama. Dua admin yang
membuka daftar hampir bersamaan bisa ikut memproses satu permintaan.

**Perbaikan**
Lapisan layanan membaca status terbaru dari server sebelum menulis, dan
menolak perubahan bila statusnya bukan `menunggu`:

```dart
if (StatusPersetujuan.dariNilai(snap.data()?['status'] as String?) !=
    StatusPersetujuan.menunggu) {
  throw const OperasiDitolakException(
    'Permintaan ini sudah pernah diputuskan dan tidak bisa diubah lagi.',
  );
}
```

**Verifikasi**
Test "permintaan yang sudah diputuskan tidak bisa diputus ulang" lulus.

---

### BUG-09 — P1 — Tab admin tetap dibangun untuk pemohon

**Ditemukan saat** menghubungkan `AppShell` dengan `GerbangPeran`.

**Gejala**
`IndexedStack` membangun seluruh anak-anaknya sekaligus, bukan hanya tab
yang sedang terlihat. Karena itu halaman admin ikut dibangun walau pemohon
tidak pernah menekan tab-nya. Halaman admin langsung membaca collection
`permintaan_persetujuan` dan `users`, yang ditolak Security Rules untuk
pemohon — hasilnya layar error yang membingungkan.

**Perbaikan**
Daftar halaman dibangun secara dinamis. Halaman admin hanya ikut masuk ke
`pages` bila `Peran.adalahAdmin(_peran)` bernilai benar, sehingga pemohon
tidak pernah memicu bacaan yang ditolak.

```dart
final pages = <Widget>[
  ...,
  if (admin) ...[
    GerbangPeran.admin(...),
    GerbangPeran.admin(...),
    GerbangPeran.admin(...),
  ],
];
```

**Verifikasi**
Test "pemohon tidak melihat tab khusus admin" dan "admin melihat tiga tab
tambahan" lulus.

---

### BUG-10 — P1 — Tombol proses prioritas tetap aktif saat data kosong

**Ditemukan saat** menulis test kondisi "data kosong".

**Gejala**
Dengan daftar calon kosong, tombol "Proses Prioritas" masih bisa ditekan.
Menekannya menghasilkan galat `ProsesPrioritasException` yang tidak
diantisipasi, dan pengguna merasa aplikasinya rusak padahal masalahnya
memang belum ada data.

**Perbaikan**
Tombol proses dinonaktifkan saat daftar kosong. Pesan yang muncul di bawah
tetap memberi tahu apa yang harus dilakukan: menambah data calon terlebih
dahulu.

**Verifikasi**
Test "proses prioritas ditolak saat tidak ada data calon" lulus dengan
pemeksaan `tombol.onPressed` bernilai `null`.

---

### BUG-11 — P2 — Indikator "Mode demo" membingungkan

**Ditemukan saat** uji coba produk dengan pengguna lapangan.

**Gejala**
Lencana kecil "Mode demo" muncul di pojok kanan atas. fueled petugas desa
mengira data yang mereka input hanya tersimpan sementara dan akan hilang,
padahal di mode Firebase everything benar-benar tersimpan. Keberadaan
lencana juga membuat tampilan terlihat seperti aplikasi percobaan, bukan
aplikasi desa.

**Perbaikan**
Widget `ModeChip` dihapus sepenuhnya dari `app_widgets.dart`, dari
`AppShell`, dan dari `HalamanLogin`. Tidak ada gantinya karena pengguna
melihat langsung apakah aplikasinya terhubung: bisa atau tidaknya masuk sudah
membuktikan itu.

**Verifikasi**
Test `widget_test.dart` yang sebelumnya mencari teks "Mode demo" diperbarui
menjadi memeriksa judul, tombol Masuk, dan tombol Daftar. 156 test tetap
lulus.

---

### BUG-12 — P2 — Lambang desa menumpuk dua lambang sekaligus

**Ditemukan saat** pembuatan identitas visual untuk Desa Riam Berasap Jaya.

**Gejala**
Percobaan pertama memasukkan lambang Kabupaten Kayong Utara ke dalam
tengah perisai yang sudah memuat lambang BLT-DD (tangan, kepala, dan tiga
batang batang). Hasilnyalambang bertumpuk, tidak ada elemen yang bisa dibaca
dengan jelas, dan terlihat seperti ada sesuatu yang menghalangi (ditemukan
pada tangkapan layar pratinjau `build/preview-lambang4.png`).

**Perbaikan**
SVG ditulis ulang dengan susunan yang jelas: perisai sebagaibingkungan,
lambang Kabupaten Kayong Utara sebagai unsur utama di tengah, tiga batang
emas yang menanjak sebagai lambang BLT-DD di bawahnya, padi di kiri dan
kapas di kanan, serta pita teks "RIAM BERASAP JAYA" dan
"KAYONG UTARA - KALIMANTAN BARAT".

Berkas pratinjau lama yang membuat masalah ini tampak masih ada
(`build/preview-lambang*.png`) sudah dihapus supaya tidak lagi menyesatkan.

**Verifikasi**
PNG yang benar-benar dipakai (`web/icons/lambang-desa-riam-berasap-jaya.png`
dan `assets/lambang-desa-riam-berasap-jaya.png`) sudah diperiksa ulang dan
tidak lagi bertumpuk.

---

### BUG-13 — P2 — Salah ketik kredensial demo adalah sumber galat paling sering

**Ditemukan saat** uji coba aplikasi oleh mahasiswa lain yang belum pernah
memakai aplikasi ini.

**Gejala**
Banyak orang yang baru mencoba aplikasi gagal login bukan karena
sistemnya salah, melainkan karena salah ketik email atau kata sandi demo.
Akibatnya aplikasi ini terlihat seperti tidak bisa dipakai, padahal
sebenarnya seluruh fitur berjalan normal.

**Langkah reproduksi**
1. Buka halaman Login.
2. Ketik email demo secara manual, misalnya `petugas@desaid` (tanpa titik).
3. Tekan "Masuk".
4. Pesan galat muncul dan pengguna mengira aplikasinya rusak.

**Perbaikan**
Ditambah tombol "Isi akun demo" (key `login-fill-demo`) di bawah kolom
kata sandi. Tombol ini mengisi email dan kata sandi demo secara otomatis,
serta memindahkan mode form dari "Daftar" ke "Masuk" bila perlu. Isian
tetap bisa diubah manual setelahnya, jadi tombol ini hanya membantu, bukan
mengunci.

```dart
void _isiAkunDemo() {
  if (_modeDaftar) setState(() => _modeDaftar = false);
  _email.text = AppBackend.demoEmail;
  _sandi.text = AppBackend.demoPassword;
}
```

**Verifikasi**
Tombol `login-fill-demo` dipakai pada test alur login dan seluruh test tetap
lulus.

### BUG-14 — P2 — Test otomatis gagal karena Snackbar menutupi NavigationBar

**Ditemukan saat** menjalankan test skenario kondisi "data kosong".

**Gejala**
Test gagal dengan pesan:

```text
Bad state: No element
```

Penyebabnya: setelah menghapus data calon, Snackbar "Calon dihapus." masih
tampil di bagian bawah dan menutupi NavigationBar. Ketukan pada teks tab
"Penilaian" mendarat pada Snackbar, lalu `scrollUntilVisible` mencari tombol
"proses-prioritas" yang tidak pernah ada karena tab tidak berubah.

**Perbaikan**
Test ditambah helper `tungguSnackBar` yang menunggu lima detik (sama dengan
masa tampil Snackbar) lalu men stabilizing tampilan. Ini memperbaiki test,
bukan aplikasi — perilaku Snackbar di aplikasi sudah benar.

**Verifikasi**
`test/pengujian_skenario_test.dart` — 13 test lulus.

## 4. Bug yang sengaja tidak diperbaiki

| ID | Priority | Alasan |
|---|---|---|
| BUG-15 | P2 | Mode offline penuh (cache lokal) belum diimplementasikan. Saat ini aplikasi hanya menampilkan pesan galat dan tombol coba lagi, sesuai lingkup Minggu 14. |
| BUG-16 | P2 | Notifikasi email saat permintaan disetujui belum ada. Butuh Firebase Cloud Messaging atau Extension yang menambah kuota di luar paket Spark gratis. |

## 5. Kesimpulan

- 14 bug tercatat, **0 tersisa** pada 23 Desember 2026.
- Dua bug P0 (salah pesan login dan eskalasi peran) sudah tertutup.
- Bug P1 menutup lima jalur penting: pemulihan setelah galat, pemicu
  pembacaan ulang, tata letak ponsel, jejak audit persetujuan, dan
  konsistensi daftar halaman.
- Seluruh perbaikan diverifikasi oleh test otomatis yang hasilnya tercatat di
  `docs/TEST_CASE.md`.
