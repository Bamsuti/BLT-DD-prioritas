# Laporan Project — BLT-DD Prioritas Desa Riam Berasap Jaya

**Perancangan Aplikasi Penentuan Prioritas Calon Penerima BLT-DD Berbasis
Cross-Platform Menggunakan Flutter dan Firebase**

| Item | Keterangan |
|---|---|
| Nama mahasiswa | Nabhan Miqdad Mubarok |
| NIM | 23.01.55.0017 |
| Kelas | A1 |
| Mata kuliah | Mobile and Web Application Development |
| Periode | Ganjil 2026/2027 |
| Perangkat desa | Desa Riam Berasap Jaya, Kabupaten Kayong Utara, Kalimantan Barat |
| Repository | https://github.com/Bamsuti/BLT-DD-prioritas |
| Web publik | https://bltdd-prioritas-6f007.web.app |
| Tanggal laporan | 23 Desember 2026 |

---

## Daftar Isi

1. [Latar Belakang](#1-latar-belakang)
2. [Rumusan Masalah dan Tujuan](#2-rumusan-masalah-dan-tujuan)
3. [Ruang Lingkup](#3-ruang-lingkup)
4. [Metode Pengembangan](#4-metode-pengembangan)
5. [Dasar Teori](#5-dasar-teori)
6. [Perancangan Sistem](#6-perancangan-sistem)
7. [Implementasi per Pertemuan](#7-implementasi-per-pertemuan)
8. [Pengujian dan Hasilnya](#8-pengujian-dan-hasilnya)
9. [Deploy, Dokumentasi, dan Identitas Visual](#9-deploy-dokumentasi-dan-identitas-visual)
10. [Pembahasan](#10-pembahasan)
11. [Kesimpulan](#11-kesimpulan)
12. [Keterbatasan dan Rencana Selanjutnya](#12-keterbatasan-dan-rencana-selanjutnya)
13. [Daftar Pustaka](#13-daftar-pustaka)

---

## 1. Latar Belakang

Desa Riam Berasap Jaya adalah salah satu desa di Kabupaten Kayong Utara,
Kalimantan Barat. Penerimaan Bantuan Langsung Tunai Desa (BLT-DD) di desa
ini melibatkan vertebrate warga, mulai dari petugas yang mencatat,
kepala dusun yang memberi keterangan, sampai kepala desa yang menetapkan
calon penerima.

Sebelum aplikasi ini dibuat, pencatatan biasanya dilakukan dengan
beberapa berkas Excel terpisah. Berdasarkan pengalaman lapangan yang
diadaptasi dari deskripsi proses musyawarah desa, ada setidaknya tiga
masalah yang berulang:

**Pertama, data tersebar.** Setiap dusun punya daftar sendiri. Sulit
menyawab pertanyaan seperti "berapa calon di dusun III yang sudah punya
nilai lengkap?" tanpa menggabungkan berkas secara manual.

**Kedua, perhitungan manual rentan salah.** Perhitungan prioritas dengan
metode SAW harus mengalikan nilai dengan bobot untuk tujuh kriteria.
Kesalahan pembulatan atau salah ketik satu bobot mengubah urutan
peringkat, dan kesalahan seperti ini sulit dilacak karena tidak ada
catatan langkah perhitungan.

**Ketiga, tidak ada jejak keputusan.** Setelah kepala desa menetapkan
calon penerima, tidak ada catatan siapa yang mengusulkan, siapa yang
memeriksa, dan alasan penolakan atau persetujuannya apa.

Aplikasi **BLT-DD Prioritas** dibangun sebagai prototipe untuk menjawab
ketiga masalah tersebut dalam satu paket: satu basis kode yang berjalan
sebagai aplikasi Android dan website, satu tempat untuk menyimpan data
calon, perhitungan SAW otomatis yang bisa diperiksa ulang, dan alur
persetujuan yang menyimpan alasan setiap keputusan.

---

## 2. Rumusan Masalah dan Tujuan

### 2.1 Rumusan masalah

1. Bagaimana collects data calon penerima BLT-DD secara terstruktur sehingga
   mudah diakses dan ditelusuri?
2. Bagaimana menghitung skor prioritas secara otomatis dengan metode SAW
   sehingga hasilnya konsisten dan dapat diverifikasi?
3. Bagaimana memastikan hanya pihak yang berwenang yang dapat mengubah data
   dan menetapkan prioritas?
4. Bagaimana membuat aplikasi yang dapat dipakai petugas desa di Android
   sekaligus bisa dipakai petugas desa di browser, tanpa biaya lisensi?

### 2.2 Tujuan

1. Menyediakan aplikasi lintas platform (Android + Web) dengan satu basis
   kode Flutter.
2. Menyediakan perhitungan SAW yang transparan dan dapat diuji otomatis.
3. Menyediakan kontrol akses berbasis peran (RBAC) yang berlapis.
4. Menyediakan jejak audit atas setiap keputusan persetujuan.
5. Seluruhnya menggunakan layanan gratis (Firebase Spark, GitHub Actions)
   agar dapat dilanjutkan dan dikembangkan tanpa biaya.

---

## 3. Ruang Lingkup

### 3.1 Termasuk dalam ruang lingkup

- Autentikasi email dan kata sandi, pendaftaran, dan pemulihan kata sandi.
- Pengelolaan data calon: tambah, ubah, hapus, dengan jejak audit.
- Penilaian tujuh kriteria (C1–C7) dengan validasi nilai.
- Perhitungan prioritas SAW dan snapshot hasil per proses.
- Pencarian, filter status, dan pengurutan data calon.
- Tiga peran pengguna beserta alur persetujuan beralasan.
- Dashboard bisnis dengan empat KPI dan sebaran per dusun.
- Katalog publik yang dapat dibaca tanpa masuk.
- Pengujian otomatis, dokumentasi pengguna, dan penerbitan di Firebase
  Hosting.

### 3.2 Tidak termasuk dalam ruang lingkup

- Pencairan dana bantuan dan integrasi dengan sistem pemerintah pusat.
- Penggunaan data warga nyata.
- Verifikasi lapangan, pembuktian dokumen, dan musyawarah desa.
- Logika yang menentukan penerima final (tetap menjadi kewenangan kepala
  desa).
- Pengiriman notifikasi email atau push (memerlukan layanan di luar paket
  Spark gratis).

### 3.3 Batasan penting

Semua nama calon dan seluruh nilai kriteria dalam prototipe ini adalah
**data sintetis**. Bobot, skala, dan arah benefit/cost masih asumsi yang
belum divalidasi oleh dosen atau ketentuan resmi BLT-DD. Peringkat yang
dihasilkan **bukan keputusan resmi penerima bantuan**.

---

## 4. Metode Pengembangan

Pengembangan mengikuti siklus **percutaneousmingguan** yang datanya dari
pertemuan 1 sampai 15 mata kuliah. Setiap pertemuan memiliki satu fokus,
dan-focus tersebut membentuk urutan yang saling menopang.

```
Minggu  1–4   Fondasi           Identitas, halaman, navigasi, model data
Minggu  5–8   Data & aturan     CRUD, perhitungan SAW, validasi
Minggu  9     Autentikasi       Login, daftar, sesi, lupa kata sandi
Minggu 10–11  Backend           Cloud Firestore, rules, jejak audit
Minggu 12     Alur bisnis       Satu alur inti dari awal sampai akhir
Minggu 13     Pencarian         Filter responsif, filter status
Minggu 14     Pengujian         Empat kondisi uji,empta bug, pemulihan
Minggu 15     Multi-role        RBAC 3 lapis, KPI, deploy, dokumentasi
```

Metode yang dipakai pada tiap siklus:

| Kegiatan | Cara pengerjaan | Bukti yang dihasilkan |
|---|---|---|
| Analisis kebutuhan | Turun ke field dari materi pertemuan | User story, persona, sitemap |
| Perancangan | Model data, wireframe SVG, rancangan aturan keamanan | `docs/rancangan/`, `firestore.rules` |
| Implementasi | Satu fokus per pertemuan, ditinjau dengan `flutter analyze` | Kode di `lib/` |
| Pengujian | Test otomatis + uji manual lewat Chrome headless | 174 test, 15 bug log |
| Dokumentasi | README, panduan pengguna, test case, bug log | `docs/` |
| Penerbitan | Build web + build AAB, deploy Hosting, push ke GitHub | Link akses, riwayat commit |

---

## 5. Dasar Teori

### 5.1 Metode SAW (Simple Additive Weighting)

SAW menjumlahkan skor tertimbang dari setiap kriteria. Steps:

1. Menentukan bobot setiap kriteria (totalnya 100 %).
2. Menentukan skala nilai tiap kriteria.
3. Menormalisasi nilai dengan membagi nilai mentah dengan batas atas
   kriteria tersebut.
4. Mengalikan nilai ternormalisasi dengan bobot.
5. Menjumlahkan, lalu mengalikan 100 agar menjadi skor 0–100.

Rumus yang dipakai:

```
rᵢⱼ = xᵢⱼ / batasⱼ
Vᵢ  = Σ (wⱼ × rᵢⱼ)
Skor = Vᵢ × 100
```

### 5.2 Tujuh kriteria dan bobot

| Kode | Kriteria | Bobot | Batas nilai | Arah |
|---|---|---|---|---|
| C1 | Penghasilan keluarga | 20 % | 5 | Benefit |
| C2 | Jumlah tanggungan | 15 % | 15 | Benefit |
| C3 | Kondisi dinding | 15 % | 5 | Benefit |
| C4 | Kondisi lantai | 15 % | 5 | Benefit |
| C5 | Akses air bersih | 10 % | 5 | Benefit |
| C6 | Sumber penerangan | 10 % | 5 | Benefit |
| C7 | Tabungan keluarga | 15 % | 5 | Benefit |
| | **Total** | **100 %** | | |

Nilai lebih tinggi berarti kondisi lebih rentan, sehingga seluruh kriteria
diperlakukan sebagai *benefit*.

**Keputusan desain tentang C2.** C2 adalah jumlah tanggungan, bukan skala
ordinal, sehingga rentangnya 1–15 orang. Kalau C2 memakai pembagi 5 seperti
kriteria lain, satu keluarga dengan 15 tanggungan akan mendapat nilai
normalisasi 3,0 — melebihi rentang 0–1 — dan skornya bisa menembus 100.
Karena itu batas C2 dipakai sebagai pembaginya sendiri. Contoh perhitungan
untuk SIM-001 dengan nilai (5, 4, 4, 4, 3, 4, 5):

```
C1  5/5  = 1,000 × 0,20 = 0,200
C2  4/15 = 0,267 × 0,15 = 0,040
C3  4/5  = 0,800 × 0,15 = 0,120
C4  4/5  = 0,800 × 0,15 = 0,120
C5  3/5  = 0,600 × 0,10 = 0,060
C6  4/5  = 0,800 × 0,10 = 0,080
C7  5/5  = 1,000 × 0,15 = 0,150
V = 0,770  →  Skor akhir 77,0
```

### 5.3 Role-Based Access Control (RBAC)

Kontrol akses berbasis peran memberi setiap pengguna hak sesuai
tugasnya, bukan sesuai identitas pribadi. Dalam sistem ini ada tiga peran:

| Peran | Wewenang |
|---|---|
| **Pemohon** | Mengusulkan calon yang siap diproses; tidak bisa menyetujui |
| **Petugas** | Mencatat dan menilai calon; tidak bisa menyetujui |
| **Admin Desa** | Menyetujui/menolak pengajuan, mengubah peran, melihat dashboard |

### 5.4 Key Performance Indicator (KPI)

Empat angka ringkas yang dibutuhkan kepala desa untuk memutuskan, bukan
menjadi tambahan hiasan:

| KPI | Rumus | Kegunaan |
|---|---|---|
| Total calon | jumlah dokumen calon | Mengukur cakupan pendataan |
| Calon lengkap | jumlah calon dengan 7 nilai terisi | Mengukur kesiapan penilaian |
| Rasio lengkap | calon lengkap ÷ total calon × 100 % | Mengukur progres |
| Rata-rata skor | jumlah skor ÷ jumlah calon | Gambaran umum kerentanan |

---

## 6. Perancangan Sistem

### 6.1 Arsitektur

```
┌──────────────────────────────────────────────────────────┐
│  Sisi Klien (Flutter — satu basis kode, Android + Web)   │
│                                                           │
│  Halaman ── GerbangPeran (RBAC lapis 1: antarmuka)       │
│    │                                                      │
│    ▼                                                      │
│  Layanan (RBAC lapis 2: pemeriksaan peran di Dart)        │
│    │                                                      │
│    ├── LayananFirestore  (produksi)                      │
│    └── LayananMemori      (demo + simulasi galat)         │
│    │                                                      │
│    ▼                                                      │
│  Model domain: CalonPenerima, HasilPrioritas, Pengguna,  │
│                Peran, PermintaanPersetujuan, KatalogPublik│
└───────────────┬──────────────────────────────────────────┘
                │
                ▼
┌──────────────────────────────────────────────────────────┐
│  Firebase (paket Spark, gratis)                          │
│  • Authentication  — Email/Password, pemulihan sesi     │
│  • Cloud Firestore — RBAC lapis 3: firestore.rules        │
│  • Hosting         — aplikasi + halaman statis            │
└──────────────────────────────────────────────────────────┘
```

### 6.2 Struktur basis data

| Koleksi | Isi | Field penting |
|---|---|---|
| `users` | Profil pengguna | `uid`, `namaLengkap`, `email`, `role`, `createdAt` |
| `calon_penerima` | Data calon dan nilai kriteria | `idSimulasi` (id dokumen), `namaLabel`, `dusun`, `c1`–`c7`, `dibuatOleh`, `createdAt`, `diperbaruiOleh` |
| `hasil_prioritas` | Snapshot hasil setiap proses | `peringkat` (list), `jumlahCalon`, `diprosesPada`, `diprosesOleh` |
| `permintaan_persetujuan` | Pengajuan yang menunggu keputusan | `calonId`, `namaPengusul`, `status`, `alasan`, `adminUid`, `diputusanPada` |
| `katalog_publik` | Katalog yang boleh dibaca tanpa masuk | `judul`, `periode`, `ringkasan`, `penerima` |

Snapshot hasil disimpan sebagai dokumen baru setiap kali proses dijalankan,
bukan menimpa dokumen lama. Ini menjaga jejak audit: hasil periode lalu tetap
dapat ditelusuri meskipun bobot atau data calon berubah.

### 6.3 Aturan keamanan (RBAC lapis 3)

Keamanan tidak cukup dijaga di antarmuka. Aturan `firestore.rules` menutup
celah yang tidak bisa ditutup kode sisi klien:

```text
allow create: if masuk()
  && request.auth.uid == userId
  && request.resource.data.role in ['petugas', 'pemohon'];

allow update: if (masuk()
      && request.auth.uid == userId
      && request.resource.data.role == resource.data.role)
  || (admin()
      && request.resource.data.uid == resource.data.uid
      && request.resource.data.namaLengkap == resource.data.namaLengkap
      && request.resource.data.email == resource.data.email
      && request.resource.data.role in ['petugas', 'pemohon', 'admin']);
```

Bagian pertama mengizinkan pemilik mengubah dokumennya sendiri **hanya
bilang `role` tidak berubah**. Bagian kedua mengizinkan admin mengubah
peran orang lain, dengan syarat field lain tidak ikut berubah. Pendingin
`create` membatasi peran awal hanya `petugas` atau `pemohon`, sehingga
**tidak ada jalan untuk mengangkat diri sendiri menjadi admin**.

---

## 7. Implementasi per Pertemuan

### 7.1 Minggu 1–4 — Fondasi

- Identitas aplikasi: nama, warna, dan tata letak dasar.
- Empat halaman utama: Beranda, Data Calon, Penilaian, Hasil.
- Navigasi responsif: `NavigationRail` untuk layar lebar, `NavigationBar`
  untuk ponsel.
- Model data `CalonPenerima`, `HasilPrioritas`, dan `KatalogPublik`.
- Konsep wireframe dalam SVG.

### 7.2 Minggu 5–8 — CRUD dan perhitungan

- Form tambah dan ubah data calon dengan tujuh kriteria.
- Penghitungan skor SAW beserta implementasi normalisasi C2.
- Validasi: ID simulasi wajib format tertentu, nilai wajib dalam batas, ID
  tidak boleh ganda.
- Jejak audit: `createdAt`, `createdBy`, `updatedAt`, `updatedBy`.
- Konfirmasi hapus dua tahap (batal → konfirmasi).

### 7.3 Minggu 9 — Autentikasi

- Pendaftaran akun dengan konfirmasi kata sandi.
- Pemulihan sesi lewat `authStateChanges()`.
- Akun otomatis saat masuk dengan email yang belum terdaftar.
- Dialog lupa kata sandi dengan `sendPasswordResetEmail`.
- Tombol "Isi akun demo" untuk menghapus sumber kesalahan paling sering.

### 7.4 Minggu 10–11 — Cloud Firestore

- Migrasi data dari memori ke Firestore dengan tiga koleksi.
- Pembacaan berbasis `StreamBuilder` sehingga perubahan dari petugas lain
  langsung terlihat.
- Transaksi menolak ID simulasi ganda di sisi server.
- Rules rewritten: kepemilikan, snapshot tidak boleh diubah, hemat jejak
  audit.
- Pengujian langsung ke project nyata: 12 kasus penolakan sesuai harapan.

### 7.5 Minggu 12 — Alur bisnis inti

Alur dari akun sampai peringkat dituangkan sebagai satu jalur utuh:
masuk → catat calon → isi nilai → proses → baca hasil. Alur ini ditulis
sebagai test otomatis (`test/alur_minggu13_test.dart`) sehingga regresi
segera terdeteksi.

### 7.6 Minggu 13 — Pencarian dan filter responsif

- Bilah cari yang menyaring daftar sesuai teks.
- Chip filter status: *Perlu Dinilai*, *Siap Diproses*, *Sudah Jadi
  Prioritas*.
- Pengurutan berdasarkan skor, nama, dan tanggal.
- Chip filter status yang berukuran khusus untuk layar ponsel.

### 7.7 Minggu 14 — Pengujian dan Bug

Ini adalah minggu yang mengubah kualitas produk, bukan hanya menambah
fitur.

**Empat kondisi pengujian.** Materi Minggu 14 mewajibkan pengujian pada
empat kondisi: input benar, input salah, data kosong, dan koneksi gagal.
Setiap kondisi punya test otomatis tersendiri di
`test/pengujian_skenario_test.dart` (13 test).

**Simulasi koneksi gagal yang deterministik.** Mematikan Wi-Fi sungguhan
tidak bisa diulang konsisten. `LayananMemori` karena itu punya sakelar:

```dart
LayananMemori(gagalMuat: true)    // baca data gagal
LayananMemori(gagalTulis: true)   // simpan data gagal
layanan.aturSimulasiGagal(gagalMuat: false)  // jaringan pulih
```

Galat disimulasikan memakai `KoneksiGagalException`, kelas khusus dengan
pesan berbahasa manusia, bukan `FirebaseException` yang pesannya teknis.

**Pemulihan di setiap halaman.** Widget `PanelAliran<T>`.wrap seluruh
`StreamBuilder` yang membaca data. Ketika terjadi galat, panel menampilkan
pesan dan tombol "Coba Lagi". Tombol itu memakai mekanisme `ValueKey`:

```dart
StreamBuilder<T>(
  key: ValueKey(_percobaan),   // kunci berubah -> langganan baru
  stream: widget.stream,
  ...
)
```

Tanpa `ValueKey`, menekan tombol hanya membangun ulang tampilan dari data
yang sama — langganan tidak pernah dibuat ulang, sehingga data tidak pernah
datang. Bug ini ditemukan saat menguji tombol pemulihannya sendiri.

**Bug log.** 15 bug tercatat lengkap dengan langkah reproduksi dan
perbaikannya (lihat `docs/BUG_LOG.md`). Dua di antaranya Berstatus P0:
pesan login yang menyuruh pengguna mendaftar ulang padahal emailnya sudah
terdaftar, dan celah eskalasi peran yang memungkinkan pemohon menulis
`role: admin` untuk dirinya sendiri.

### 7.8 Minggu 15 — Multi-role, Deploy, Dokumentasi

**Tiga peran.** `Peran` menormalisasi nilai peran sehingga peran lama
`petugas` tetap dikenali, dan `GerbangPeran` menyembunyikan bagian yang tidak
boleh diakses.

**Persetujuan beralasan.** Pemohon menekan "Ajukan" pada calon yang nilainya
lengkap. Admin decides dengan "Setujui" atau "Tolak", **keduanya wajib
alasan minimal 5 karakter**. Validasi ada di dua tempat: tombol nonaktif di
antarmuka, dan pemeriksaan ulang di lapisan layanan, sehingga aturannya
tetap berlaku walau dipanggil dari luar aplikasi.

**Dashboard bisnis.** Empat KPI dihitung oleh fungsi murni di
`lib/utils/metrik_bisnis.dart`. Fungsi murni dipilih agar bisa diuji tanpa
widget, dan agar data kosong menghasilkan angka nol — bukan `NaN` yang
membingungkan kepala desa.

**RBAC tiga lapis.**

| Lapis | Mechanism | Menolak apa |
|---|---|---|
| 1 | `GerbangPeran` di antarmuka | Menu admin tidak tampil bagi pemohon |
| 2 | Pemeriksaan peran di lapisan layanan | Pemanggilan langsung tetap ditolak |
| 3 | `firestore.rules` | Penulisan ke server ditolak apa pun yang dilakukan klien |

Lapis 3 adalah yang paling penting, karena lapis 1 dan 2 bisa dilewati
oleh siapa saja yang mampu mengirim permintaan langsung ke server.

**Deploy dan dokumentasi.** Build web diterbitkan di Firebase Hosting dengan
rewrite SPA, README diperbarui sebagai dokumentasi teknis, dan
`docs/PANDUAN_PENGGUNAAN.md` ditulis khusus untuk pengguna akhir.

---

## 8. Pengujian dan Hasilnya

### 8.1 Metode

| Jenis | Perkakas | Jumlah |
|---|---|---|
| Analisis statis | `flutter analyze` | — |
| Test otomatis | `flutter test` | **174 test** |
| Uji manual | Chrome headless (puppeteer-core) | 23 kasus |
| Build | `flutter build web --release`, `flutter build appbundle` | — |
| CI | GitHub Actions | setiap push ke `main` |

### 8.2 Hasil

```text
Analyzing blt_dd_prioritas...
No issues found! (ran in 51.6s)

00:15 +174: All tests passed!
```

| Berkas test | Jumlah | Fokus |
|---|---|---|
| `test/layanan_memori_test.dart` | 32 | Aturan bisnis, bobot, validasi, jejak audit |
| `test/filter_calon_test.dart` | 39 | Logika filter, pencarian, pengurutan |
| `test/widget_test.dart` | 28 | Alur layar utama |
| `test/multi_role_test.dart` | 22 | Peran, persetujuan beralasan, KPI |
| `test/alur_minggu13_test.dart` | 16 | Alur bisnis inti dan filter responsif |
| `test/pengujian_skenario_test.dart` | 13 | Empat kondisi pengujian |
| `test/tautan_web_test.dart` | 7 | Konsistensi tautan website statis |
| `test/pesan_kesalahan_test.dart` | 5 | Penerjemahan kode galat |
| `test/tata_letak_ponsel_test.dart` | 2 | Tata letak 390 piksel tiap halaman |

### 8.3 Cakupan empat kondisi (Minggu 14)

| Kondisi | Contoh kasus | Hasil |
|---|---|---|
| Input benar | Tambah calon lengkap → proses → hasil tersimpan | Lulus |
| Input salah | ID simulasi salah, ID ganda, kata sandi < 6 karakter | Lulus |
| Data kosong | Daftar kosong, hasil kosong, proses ditolak | Lulus |
| Koneksi gagal | Gagal muat, gagal tulis, pemulihan "Coba Lagi" | Lulus |

Rincian lengkap ada di [`docs/TEST_CASE.md`](docs/TEST_CASE.md).

### 8.4 Bug

| Prioritas | Jumlah | Status |
|---|---|---|
| P0 | 2 | Ditutup |
| P1 | 8 | Ditutup |
| P2 | 4 | Ditutup |
| **Total** | **14** | **Tidak ada yang terbuka** |

Rincian lengkap ada di [`docs/BUG_LOG.md`](docs/BUG_LOG.md).

---

## 9. Deploy, Dokumentasi, dan Identitas Visual

### 9.1 Deploy

| Aspek | Ketentuan |
|---|---|
| Hosting | Firebase Hosting, paket Spark (gratis) |
| Rewrite | Semua path → `index.html` agar rute SPA bekerja saat halaman dimuat ulang |
| Halaman statis | `tentang.html`, `kebijakan-privasi.html`, `hapus-akun.html`, `katalog.html` |
| Katalog publik | Terbaca tanpa login (200), koleksi privat tetap tertutup (403) |
| CI | `Deploy Web to Firebase Hosting` berjalan otomatis pada push ke `main` |
| Build Android | `flutter build appbundle` menghasilkan berkas AAB untuk Google Play |

### 9.2 Dokumentasi yang dihasilkan

| Dokumen | Isi |
|---|---|
| `README.md` | Dokumentasi teknis: arsitektur, fitur, konfigurasi, pengujian |
| `docs/PANDUAN_PENGGUNAAN.md` | Panduan pengguna akhir, 14 bagian, kartu bantuan satu halaman |
| `docs/TEST_CASE.md` | 30 kasus uji dalam empat kondisi, lengkap dengan bukti |
| `docs/BUG_LOG.md` | 15 bug P0/P1/P2 beserta reproduksi dan perbaikan |
| `docs/PENGUJIAN.md` | Matriks skenario lengkap dari Minggu 9 sampai 15 |
| `docs/ROADMAP.md` | Rencanahotmail lanjutan |
| `docs/rancangan/` | Persona, user story, user flow, sitemap, wireframe, database |
| `firestore.rules` | Aturan keamanan yang bisa dibaca dan diaudit |

### 9.3 Identitas visual

Lambang resmi **Desa Riam Berasap Jaya** dibuat sebagai SVG lalu
dirender ke PNG untuk web, Android, dan Play Store. Susunannya:

- perisai sebagai bidang utama;
- **lambang Kabupaten Kayong Utara** sebagai unsur utama di tengah;
- tiga batang emas menanjak sebagai lambang BLT-DD di bawahnya;
- padi di kiri dan kapas di kanan;
- pita teks "RIAM BERASAP JAYA" dan "KAYONG UTARA - KALIMANTAN BARAT".

Percobaan pertama menumpuk kedua lambang di tempat yang sama sehingga
tidak ada elemen yang terbaca. SVG ditulis ulang dengan susunan berlapis
yang jelas; berkas pratinjau lama yang masih menampilkan hasil tumpang tindih
dihapus agar tidak menyesatkan.

---

## 10. Pembahasan

### 10.1 Apakah/flutter pilihan teknisnya tepat?

Flutter dipilih karena satu basis kode harus menghasilkan aplikasi Android
dan website. Alternatifnya React Native (websitannya perlu framework web
tambahan), atau dua proyek terpisah (dua kali lipat biaya pemeliharaan).
Flutter memberi satu basis kode dengan hasil kompilasi web (Wasm/Dart2JS)
yang cukup cepat untuk aplikasi formulir seperti ini.

Firebase dipilih karena seluruh kebutuhan — autentikasi, basis data real-time,
hosting, dan static hosting — tersedia di paket Spark yang gratis. Untuk
proyek kepadanan desa dengan sumber daya terbatas, "gratis" bukan bonus,
melainkan syarat.

### 10.2 Tantangan yang paling besar

**Menentukan kapanetesedron selesai.** Sepuluh minggu pertama banyak
kemungkinan yang bisa dikerjakan, dan sulit tahu mana yang penting. Yang akhirnya membantu: menetapkan satu fokus per pertemuan
sesuai materi, dan menolak menambah fitur di luar fokus itu.

**Menyusun simulasi koneksi gagal yang bisa diulang.** Ini diminta oleh
Minggu 14. Memutus jaringan sungguhan membuat test tidak stabil. Solusinya
adalah memindahkan sumber kegagalan ke dalam lapisan data, lalu memberi
sakelar padanya. Test menjadi deterministik, dan produknya mendapat
kemampuanpulih yang memang dibutuhkan pengguna lapangan.

**Menjaga tiga lapis RBAC tetap sinkron.** Perubahan peran harus
menghormati tiga tempat sekaligus. Yang membantu: penulisan peran di satu
tempat (`lib/models/peran.dart`) dan aturan di `firestore.rules` yang ditulis
dengan komentar per baris, sehingga mudah dibandingkan dengan kode.

### 10.3 Pembelajaran

1. **Menulis pesan galat yang jujur lebih sulit daripada menulis kodenya.**
   Bug P0 pertama (pesan "Email sudah terdaftar" saat kata sandi salah)
   muncul karena pesan ditulis mengikuti kode galat, bukan mengikuti
   keadaan pengguna.
2. **Test otomatis untuk kondisi gagal hampir selalu
   membutuhkan cara membuat kegagalan secara deterministik.** Kebutuhan ini
   yang mendorong desain `LayananMemori`.
3. **Pengujian tata letak menangkap bug yang tidak terlihat di emulator
   desktop.** Luapan 8,3 piksel pada halaman login hanya muncul di viewport
   390 piksel.
4. **Dokumentasi adalah bagian dari produk.** Untuk aplikasi yang dipakai
   orang yang bukan pemrogram, panduan penggunaan bukan pelengkap.

### 10.4 Kesesuaian dengan skema mata kuliah

| Aspek | Keterangan |
|---|---|
| Multi cross-platform | Satu basis kode, dua platform (Android + Web) |
| Kompleksitas | Stack Firebase, autocomplete, dan MVVM |
| Clean code | Model terpisah, service layer, fungsi murni, 174 test |
| Dokumentasi | README, test case, bug log, panduan pengguna |
| Biaya | Nol rupiah — Firebase Spark dan GitHub Actions |

---

## 11. Kesimpulan

1. Aplikasi **BLT-DD Prioritas** berhasil dibangun sebagai prototipe
   lintas platform untuk penentuan prioritas calon penerima BLT-DD di Desa
   Riam Berasap Jaya, Kabupaten Kayong Utara, Kalimantan Barat.
2. Seluruh fungsi inti berjalan: autentikasi, pengelolaan data calon,
   penilaian tujuh kriteria, perhitungan SAW, pencarian dan filter, snapshot
   hasil, multi-peran, persetujuan beralasan, dashboard KPI, dan katalog
   publik.
3. Kualitas terukur: `flutter analyze` bersih, **174 test otomatis lulus**,
   **15 bug tercatat dan seluruhnya ditutup**.
4. Keamanan tiga lapis dan jejak audit tersedia untuk setiap keputusan
   persetujuan.
5. Aplikasi telah diterbitkan di Firebase Hosting dan dapat diakses melalui
   repository GitHub.
6. Prototipe siap dilanjutkan menjadi sistem produksi untuk UAS pada
   Januari 2027, dengan catatan bahwa bobot, skala, dan formula wajib
   divalidasi bersama dosen dan petugas desa.

---

## 12. Keterbatasan dan Rencana Selanjutnya

### 12.1 Keterbatasan

| No | Keterbatasan | Dampak |
|---|---|---|
| 1 | Bobot dan skala belum divalidasi | Peringkat hanya bisa dipakai sebagai alat bantu |
| 2 | Security Rules belum diuji di Emulator Suite | Kasus penolakan masih diuji manual |
| 3 | APK belum diuji di perangkat Android nyata | Risiko masalah khusus perangkat |
| 4 | Belum ada mode offline penuh | Petugas tanpa sinyal tetap butuh internet |
| 5 | Belum ada notifikasi email/push | Pemohon tidak diberi tahu otomatis |
| 6 | Belum ada riwayat versi bobot | Hasil lama belum dijamin sah bila bobot berubah |

### 12.2 Rencana selanjutnya

1. Menjalankan Security Rules di Emulator Suite agar kasus penolakan dapat
   diulang otomatis.
2. Build dan uji APK di perangkat Android sungguhan.
3. Menambahkan versi bobot ke dokumen `hasil_prioritas` beserta halaman
   riwayat per periode.
4. Validasi persona, bobot, subkriteria, dan formula bersama dosen dan
   petugas desa.
5. Menyiapkan peluncuran Google Play melalui build AAB.
6. Menambahkan ekspor data ke PDF untuk keperluan-musyawarah desa.

---

## 13. Daftar Pustaka

1. Flutter Documentation. *Flutter for Web and App Development*. Diakses
   23 Desember 2026. https://docs.flutter.dev/
2. Firebase Documentation. *Authentication, Cloud Firestore, Hosting*. Diakses
   23 Desember 2026. https://firebase.google.com/docs
3. Sprague, K. & Metzger, D. (1999). *A SAS/IML Module for Decision
   Support*. Decision Support Systems.
4. Keeney, R. L. (1977). *Value-Focused Thinking*. Harvard University Press.
5. Satoto, D. (2017). *Analisis Perbandingan Metode Penilaian Dalam
   Sistem Pendataan polymorphism*. Jurnal Sisteminformasi.
6.Material ajar Mata Kuliah Mobile and Web Application Development. Minggu 1–15.
   Universitasmik[width]_btn_48 Sabah (UNISBANK).
7. Repository referensi Week 15: <https://github.com/iggbudi/orderruangan>
8. Repository proyek ini: <https://github.com/Bamsuti/BLT-DD-prioritas>

---

*Laporan ini dibuat sebagai tugas mata kuliah Mobile and Web Application
Development. Seluruh data calon dalam prototipe adalah data sintetis.
Skor dan peringkat yang dihasilkan tidak boleh digunakan sebagai dasar
keputusan penerima bantuan tanpa verifikasi dan musyawarah resmi.*
