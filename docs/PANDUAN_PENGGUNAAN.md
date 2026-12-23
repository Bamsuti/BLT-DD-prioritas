# Panduan Penggunaan BLT-DD Prioritas

Panduan ini ditulis untuk pengguna baru (petugas desa, pengajar, atau pemeriksa) yang
belum pernah memakai aplikasi **BLT-DD Prioritas**. Semua langkah di bawah
berasal dari tampilan aplikasi yang benar-benar dipakai.

> **Bacalah bagian [1. Apa itu aplikasi ini](#1-apa-itu-aplikasi-ini) sampai
> [3. Masuk](#3-masuk) lebih dulu.** Sebagian besar kesalahan pemakaian terjadi
> karena pengguna salah memahami mode aplikasi yang sedang aktif.

---

## Daftar Isi

1. [Apa itu aplikasi ini](#1-apa-itu-aplikasi-ini)
2. [Cara membuka aplikasi](#2-cara-membuka-aplikasi)
3. [Masuk](#3-masuk)
4. [Mengenali tampilan aplikasi](#4-mengenali-tampilan-aplikasi)
5. [Peran pengguna: Pemohon, Petugas, dan Admin](#5-peran-pengguna-pemohon-petugas-dan-admin)
6. [Halaman Beranda](#6-halaman-beranda)
7. [Halaman Data Calon Penerima](#7-halaman-data-calon-penerima)
8. [Halaman Penilaian & Prioritas](#8-halaman-penilaian--prioritas)
9. [Halaman Hasil Prioritas](#9-halaman-hasil-prioritas)
10. [Menu aplikasi, keluar, dan hapus akun](#10-menu-aplikasi-keluar-dan-hapus-akun)
11. [Aturan isian yang wajib dipenuhi](#11-aturan-isian-yang-wajib-dipenuhi)
12. [Pemecahan masalah](#12-pemecahan-masalah)
13. [Pertanyaan yang sering muncul](#13-pertanyaan-yang-sering-muncul)
14. [Kartu bantuan satu halaman](#14-kartu-bantuan-satu-halaman)

---

## 1. Apa itu aplikasi ini

BLT-DD Prioritas adalah prototipe akademik untuk membantu **petugas desa
mengelola data calon penerima Bantuan Langsung Tunai Desa (BLT-DD)** dan
menghitung peringkat prioritas dengan metode **SAW (Simple Additive
Weighting)**.

Aturan yang perlu Anda ingat sejak awal:

| Nama | Arti |
| --- | --- |
| **Data simulasi** | Seluruh nama, dusun, dan nilai di dalam aplikasi adalah data contoh untuk keperluan kuliah. Bukan data warga asli. |
| **Bobot demo** | Bobot tujuh kriteria (C1–C7) adalah contoh untuk keperluan kuliah, **bukan ketentuan resmi** BLT-DD. |
| **Skor bukan keputusan** | Skor yang muncul adalah hasil hitungan demo, **bukan Penetapan penerima bantuan**. |
| **Bukan aplikasi pemerintah** | Aplikasi ini dibuat untuk tugas mata kuliah, bukan layanan resmi desa. |

Karena itu, setiap kali memakai aplikasi ini di forum resmi, sebaiknya
disebutkan bahwa seluruh isinya adalah data simulasi.

---

## 2. Cara membuka aplikasi

### 2.1 Di browser (web)

1. Buka peramban (Chrome, Edge, atau Firefox).
2. Ketik alamat berikut pada kolom alamat:

   ```
   https://bltdd-prioritas-6f007.web.app
   ```

   Alamat cadangan: `https://bltdd-prioritas-6f007.firebaseapp.com`

3. Tunggu layar "Memuat BLT-DD Prioritas" hilang. Biasanya kurang dari 5 detik.
4. Aplikasi langsung terbuka di halaman **Masuk**.

> **Tips:** di ponsel, pilih "Tambahkan ke Layar Utama" pada menu peramban.
> Aplikasi bisa dibuka seperti aplikasi biasa, dengan lambang Desa Riam Berasap Jaya.

### 2.2 Di ponsel Android

1. Buka **Google Play Store**.
2. Cari `BLT-DD Prioritas`, lalu buka listing aplikasinya.
3. Tekan **Pasang**.
4. Setelah terpasang, buka lewat ikon lambang **Desa Riam Berasap Jaya** di layar utama.

> Berkas APK sudah disiapkan di folder `build/app/outputs/flutter-apk/`.
> Untuk langkah rilis lengkap, lihat
> [`docs/PANDUAN_ONLINE_DAN_GOOGLE_PLAY.md`](PANDUAN_ONLINE_DAN_GOOGLE_PLAY.md).

### 2.3 Menjalankan sendiri dari kode (untuk pemeriksa)

```bash
flutter run          # di peramban atau emulator
flutter build web    # hasil ada di build/web
```

---

## 3. Masuk

Halaman **Masuk** punya dua mode yang bisa dipilih:

| Mode | Tapan | Kapan dipakai |
| --- | --- | --- |
| **Mode demo** (bawaan) | Kolom email + kata sandi | Menjelajah semua fitur tanpa akun sungguhan. |
| **Buat akun** | Kolom email + kata sandi + ulangi kata sandi + nama lengkap | Ingin memakai akun sendiri agar data tersimpan di Firebase. |

### 3.1 Cara tercepat: Mode demo

1. Di halaman Masuk, tekan **Isi akun demo**.
   Email dan kata sandi terisi otomatis — tidak perlu diketik, dan tidak
   mungkin salah ketik.
2. Tekan tombol **Masuk**.
3. Anda langsung masuk ke halaman **Beranda**.

> Tombol "Isi akun demo" sengaja disediakan. Salah ketik kredensial adalah
> kesalahan yang paling sering terjadi, terutama di ponsel.

### 3.2 Membuat akun sendiri

1. Tekan teks **Belum punya akun?** di bawah tombol Masuk. Judul berubah
   menjadi **Buat akun**.
2. Isi:
   - **Nama lengkap** — wajib, boleh diganti nanti.
   - **Email** — harus berformat email, contoh `petugas@desa.id`.
   - **Kata sandi** — minimal 6 karakter.
   - **Ulangi kata sandi** — harus sama persis.
3. Tekan **Daftar**.
4. Akun langsung aktif dan Anda masuk ke Beranda.

### 3.3 Masuk dengan email baru

Bila Anda memasukkan email yang belum terdaftar pada mode Masuk, aplikasi
**membuatkan akun itu secara otomatis** dengan kata sandi yang Anda ketik.
Pesan "Akun berhasil dibuat" akan muncul. Ini perilaku yang disengaja.

### 3.4 Lupa kata sandi

1. Tekan **Lupa kata sandi?**.
2. Masukkan email, lalu tekan **Kirim**.
3. (mode demo) Muncul penjelasan bahwa email tidak dapat dikirim karena mode
   demo tidak punya layanan email.
4. (mode Firebase) Firebase mengirim tautan atur ulang ke email tersebut.

> Pesan "Email ini sudah terdaftar, tetapi kata sandi tidak sesuai" artinya
> email-nya **sudah ada** tetapi kata sandinya salah. Jangan membuat akun
> baru — cukup pakai tombol "Isi akun demo" atau tekan "Lupa kata sandi?".

---

## 4. Mengenali tampilan aplikasi

Aplikasi memakai **satu basis kode untuk dua platform**, jadi isinya sama.
Yang berbeda hanya cara berpindah halaman:

| Layar | Desktop / browser lebar (≥ 760 px) | Ponsel / layar sempit (< 760 px) |
| --- | --- | --- |
| Navigasi | **Sidebar kiri** (NavigationRail) | **Bilah bawah** (4 menu) |
| Konten | Lebar maksimum 960 px, diletakkan di tengah | Mengisi seluruh lebar layar |
| Daftar calon | **Dua kolom** (≥ 860 px area konten) | **Satu kolom** |

Empat halaman yang bisa dibuka oleh semua pengguna:

1. **Beranda** — ringkasan data.
2. **Data Calon Penerima** — mengelola data calon.
3. **Penilaian & Prioritas** — mengisi nilai dan menghitung peringkat.
4. **Hasil Prioritas** — melihat snapshot peringkat.

Admin Desa mendapat tiga halaman tambahan (Dashboard Bisnis, Persetujuan,
Kelola Peran). Lihat [bagian 5](#5-peran-pengguna-pemohon-petugas-dan-admin).

Navigasi bisa diubah kapan saja; tidak ada tombol "Simpan halaman".

---

## 5. Peran pengguna: Pemohon, Petugas, dan Admin

Aplikasi memakai tiga peran. Peran Anda menentukan **menu mana yang
tampil** dan **tombol mana yang bisa dipakai**. Peran dibaca otomatis dari
akun Anda, jadi tidak perlu memilih sendiri.

| Peran | Untuk siapa | Menu tambahan |
| --- | --- | --- |
| **Pemohon** | Warga yang punya-potensi ingin mengajukan dirinya atau orang lain | Tidak ada |
| **Petugas** | Petugas desa yang mencatat dan menilai calon | Tidak ada |
| **Admin Desa** | Kepala desa atau orang yang berwenang mengambil keputusan | Dashboard Bisnis, Persetujuan, Kelola Peran |

> **Penting:** menu yang tidak tampil **tidak bisa dibuka**, meskipun Anda
> mengetahui alamatnya. Halaman admin hanya dibangun bila akun Anda berperan
> admin, jadi tidak ada halaman tersembunyi yang bisa dibuka secara manual.

### 5.1 Kalau Anda Pemohon

Anda bisa:

1. Masuk ke tab **Data Calon Penerima**.
2. Menambah data calon (termasuk data diri Anda atau keluarga).
3. Mengisi nilai kriteria di tab **Penilaian & Prioritas**.
4. Menekan tombol **"Ajukan"** pada calon yang nilainya sudah lengkap.
   Permintaan Anda terkirim ke Admin Desa.

Tombol **"Ajukan"** hanya muncul bila ketujuh nilai kriteria sudah terisi.
Kalau ada nilai yang kosong, baris calon bertanda *"nilai belum
lengkap"* dan tombolnya tidak muncul.

### 5.2 Kalau Anda Admin Desa

Anda mendapat **tiga tab tambahan**:

| Tab | Isi | Tindakan |
| --- | --- | --- |
| **Dashboard Bisnis** | Empat KPI: total calon, calon lengkap, rasio lengkap, rata-rata skor. Plus sebaran calon per dusun | Hanya membaca, tidak mengubah data |
| **Persetujuan** | Daftar permintaan dari pemohon yang menunggu keputusan | Setujui atau Tolak, keduanya wajib alasan |
| **Kelola Peran** | Daftar seluruh pengguna dan peran mereka | Naikkan atau turunkan peran |

**Cara menyetujui atau menolak:**

1. Buka tab **Persetujuan**.
2. Cari permintaan yang Anda terima dari pemohon.
3. Tekan **"Setujui"** atau **"Tolak"**.
4. Tuliskan alasan, **minimal 5 karakter**. Contoh: *"Data tanggungan sudah
   lengkap, sesuai hasil verifikasi lapangan."*
5. Tekan tombol simpan.

Alasan yang terlalu pendek tidak diterima dan tombol simpan tetap nonaktif.
Ini disengaja: alasannya menjadi bukti kalau keputusan Anda pernah
dipertanyakan kalah.

### 5.3 Kalau peran salah

Peran hanya bisa diubah oleh Admin Desa, lewat tab **Kelola Peran**. Kalau
Anda merasa peran Anda keliru, hubungi Admin Desa. Admin pun tidak bisa
menaikkan dirinya sendiri — aturan ini diterapkan di tiga lapisan (tampilan,
layanan, dan server), jadi tidak bisa ditembus dari sisi mana pun.

---

## 6. Halaman Beranda

Halaman ini adalah ringkasan cepat. Isinya:

| Bagian | Arti | Tindakan |
| --- | --- | --- |
| **Kartu Data calon** | Jumlah calon + berapa yang nilainya sudah lengkap | Klik → membuka Data Calon |
| **Kartu Kriteria** | Jumlah kriteria (7) dan total bobot (100 %) | Klik → membuka Penilaian |
| **Kartu Hasil prioritas** | Jumlah calon pada snapshot terakhir | Klik → membuka Hasil Prioritas |
| **Ringkasan status calon** | Berapa calon berstatus *Perlu Dinilai*, *Siap Diproses*, *Sudah Jadi Prioritas* | Klik "Lihat daftar" → Data Calon |
| **Prioritas tertinggi** | Tiga calon dengan skor tertinggi | Klik "Lihat semua" → Hasil Prioritas |
| **Pintasan** | Tiga perintah cepat ke halaman utama | Klik salah satunya |

Semua angka di Beranda **dihitung langsung dari data yang sama** dengan
halaman lain, jadi angkanya selalu cocok dengan isi daftar.

---

## 7. Halaman Data Calon Penerima

Halaman ini untuk menambah, mengubah, dan menghapus data calon penerima.

### 7.1 Bilah cari

Kolom **Cari nama, dusun, catatan, atau ID simulasi...** di bawah judul.

- Mengetik langsung menyaring daftar, **tidak perlu menekan Enter**.
- Pencarian tidak membedakan huruf besar/kecil: `siti`, `Siti`, dan `SITI`
  hasilnya sama.
- Tekan ikon **×** di kanan kolom untuk menghapus seluruh kata kunci.
- Kata kunci dicocokkan ke **empat hal**: nama, dusun, catatan, dan ID simulasi.

### 7.2 Chip filter status

Empat chip di bawah bilah cari:

| Chip | Arti |
| --- | --- |
| **Semua** | Semua calon |
| **Perlu Dinilai** | Belum punya nilai lengkap (C1–C7 belum terisi semua) |
| **Siap Diproses** | Nilai sudah lengkap, belum masuk snapshot |
| **Sudah Jadi Prioritas** | Sudah masuk snapshot hasil terakhir |

> **Angka pada chip berasal dari daftar lengkap, bukan dari hasil pencarian.**
> Kalau Anda mengetik "siti", angka chip **tidak** berubah. Ini disengaja agar
> komposisi data asli tetap terlihat.

> **Menekan chip yang sedang aktif berarti membatalkan filter tersebut**
> (kembali ke "Semua").

### 7.3 Mengurutkan daftar

Di bawah chip status ada baris **"Urutkan:"** dengan pilihan:

| Pilihan | Urutan |
| --- | --- |
| **Skor tertinggi** | Calon paling rentan lebih dulu. Ini urutan bawaan. |
| **Skor terendah** | Calon paling tidak rentan lebih dulu |
| **Nama A-Z** | Berdasarkan nama calon |
| **ID simulasi** | Berdasarkan kode SIM-001, SIM-002, dan seterusnya |

Urutan berlaku **setelah** pencarian dan filter. Kalau Anda mengetik
"dusun 2" lalu memilih "Nama A-Z", hasilnya adalah calon-calon dari Dusun 2
yang sudah diurutkan menurut nama.

> **Dua calon dengan skor sama tidak akan bertukar tempat.** Urutan
> keduanya ditentukan oleh ID simulasi, jadi daftar tidak bergeser sendiri
> setiap kali data diperbarui.

### 7.4 Dua keadaan kosong yang berbeda

| Keadaan | Kapan muncul | Apa yang harus dilakukan |
| --- | --- | --- |
| **Belum ada data** | Belum pernah ada calon sama sekali | Tekan **Tambah calon** |
| **Tidak ada yang cocok** | Ada data, tetapi tidak cocok dengan pencarian/filter | Ubah kata kunci, atau pilih chip **Semua** |

### 7.5 Menambah calon

1. Tekan **Tambah calon**.
2. Isi formulir:

   | Kolom di form | Aturan |
   | --- | --- |
   | **ID simulasi** | Wajib, format `SIM-001` (huruf besar, lalu tiga angka) |
   | **Nama/label calon** | Wajib, 3–40 karakter |
   | **Dusun/kelompok simulasi** | Wajib |
   | **Catatan (opsional)** | Opsional, maksimal 200 karakter |
   | **C2 Jumlah tanggungan** | Wajib, diisi **angka** 1–15 orang |
   | **C1, C3, C4, C5, C6, C7** | Wajib, pilih dari **dropdown** skala 1–5 |

   Kolom kriteria diberi tanda bintang dan selalu wajib. Di bawah ketujenam
   ada keterangan: *"Nilai 5 berarti kondisi lebih rentan. Jumlah tanggungan
   diisi angka 1–15, kriteria lain dipilih 1–5."*

3. Tekan **Simpan**.
4. Kandidat yang baru **tidak langsung tersimpan** kalau ada kolom kosong:
   muncul pesan merah di bawah kolom yang bermasalah. Perbaiki kolom itu,
   lalu tekan Simpan lagi.
5. Setelah berhasil, muncul snackbar "Calon … tersimpan." dan kartu baru
   langsung terlihat di daftar.

> **ID simulasi tidak boleh sama.** Kalau ID sudah dipakai, muncul pesan
> "ID simulasi sudah dipakai."

### 7.6 Mengubah calon

1. Tekan ikon **pensil** pada kartu calon.
2. Ubah field yang diperlukan.
3. **ID simulasi terkunci** saat mengubah — warnanya abu-abu dan tidak bisa diedit.
   Ini disengaja: mengubah ID berarti membuat dokumen baru, bukan memperbaiki
   dokumen lama.
4. Tekan **Simpan**. Perubahan langsung terlihat di daftar.

### 7.7 Menghapus calon

1. Tekan ikon **tong sampah** pada kartu calon.
2. Muncul konfirmasi **Hapus data calon?**
3. Tekan **Batal** untuk membatalkan, atau **Hapus** untuk mengonfirmasi.
4. Kartu hilang dari daftar setelah dihapus.

> Menghapus calon **tidak menghapus** snapshot hasil yang sudah tersimpan.
> Hasil adalah bukti proses, bukan turunan tabel calon.

---

## 8. Halaman Penilaian & Prioritas

### 8.1 Membaca bobot

Kartu **Kriteria dan bobot demo** menampilkan tujuh kriteria beserta bobotnya:

| Kode | Kriteria | Bobot | Skala | Arti nilai tinggi |
| --- | --- | --- | --- | --- |
| C1 | Penghasilan keluarga | 20 % | 1–5 | Penghasilan lebih rendah |
| C2 | Jumlah tanggungan | 15 % | 1–15 | Lebih banyak tanggungan |
| C3 | Kondisi dinding | 15 % | 1–5 | Lebih rentan |
| C4 | Kondisi lantai | 15 % | 1–5 | Lebih rentan |
| C5 | Akses air bersih | 10 % | 1–5 | Lebih terbatas |
| C6 | Sumber penerangan | 10 % | 1–5 | Lebih terbatas |
| C7 | Tabungan keluarga | 15 % | 1–5 | Lebih rendah kemampuan menabung |

Semua kriteria bersifat **benefit**: nilai tinggi selalu berarti kondisi lebih
perlu diperhatikan.

### 8.2 Mengisi atau mengubah nilai

1. Tekan **Isi nilai** pada baris calon yang mau dinilai.
2. Formulir yang terbuka sama dengan formulir tambah/ubah. Isi C1–C7.
3. Tekan **Simpan**. Skor sementara di kanan kartu calon ikut berubah.

> Skor yang tampil di kartu calon adalah **skor sementara** dari nilai yang
> tersimpan. Skor resmi ada di halaman Hasil Prioritas setelah Proses
> Prioritas dijalankan.

### 8.3 Menjalankan Proses Prioritas

1. Pastikan semua calon yang mau ikut peringkat sudah punya nilai C1–C7
   lengkap. Kalau ada yang belum lengkap, aplikasi memberi peringatan.
2. Tekan **Proses Prioritas** (tombol di bagian bawah daftar).
3. Tunggu beberapa detik. Tombol berubah menjadi **Memproses...**.
4. Setelah selesai:
   - snackbar **"Hasil prioritas tersimpan sebagai snapshot baru."** muncul;
   - aplikasi **otomatis pindah** ke halaman Hasil Prioritas;
   - status calon berubah menjadi **Sudah Jadi Prioritas**.

> Setiap kali Proses Prioritas dijalankan, **snapshot baru** dibuat. Snapshot
> lama tetap tersimpan sebagai riwayat.

### 8.4 Cara perhitungan (untuk yang ditanya)

```
r = nilai kriteria ÷ batas kriteria
V = Σ (bobot × r)  untuk tujuh kriteria
Skor akhir = V × 100
```

---

## 9. Halaman Hasil Prioritas

Halaman ini menampilkan **snapshot** peringkat terakhir.

| Bagian | Isi |
| --- | --- |
| **Header** | Periode snapshot, jumlah calon, metode (SAW) |
| **Peringkat calon** | Daftar terurut: peringkat, nama, ID simulasi, dusun, skor akhir |
| **Katalog publik** | Tombol **Lihat katalog publik** |
| **Rumus** | Tiga baris ringkasan cara skor dihitung |

> Kalau belum pernah diproses, halaman menampilkan: *"Belum ada hasil. Jalankan
> Proses Prioritas pada halaman Penilaian untuk membuat snapshot pertama."*

Tombol **Lihat katalog publik** membuka halaman katalog di tab/tab baru.
Halaman katalog **dapat dibuka siapa saja tanpa login** — di situlah daftar
peringkat terbaru dipublikasikan.

---

## 10. Menu aplikasi, keluar, dan hapus akun

Bilah kanan atas (desktop) atau ikon tiga titik (ponsel) memuat:

| Menu | Fungsi |
| --- | --- |
| **Tentang aplikasi** | Membuka halaman statis "Tentang" |
| **Hapus akun** | Menghapus akun Anda |

Ikon **Keluar** (panah keluar, paling kanan) mengakhiri sesi. Halaman
kembali ke layar **Masuk** dan data Anda tetap tersimpan di Firebase.

### Menghapus akun

1. Tekan **Menu (⋮) → Hapus akun**.
2. Dialog **Hapus akun?** menjelaskan akibatnya. Tekan **Lanjutkan**
   (atau **Batal** untuk membatalkan).
3. Masukkan **kata sandi akun** sebagai bukti kepemilikan, lalu tekan
   **Hapus akun**.
4. Pesan "Akun Anda sudah dihapus." muncul dan Anda kembali ke layar Masuk.

Profil `users/{uid}` dan akun Authentication Anda dihapus permanen.
Data calon **tidak** ikut terhapus karena isinya bukan data pribadi akun.

> **Pada mode demo, hapus akun tidak tersedia.** Aplikasi akan menjelaskan
> bahwa akun demo hanya hidup selama aplikasi terbuka.

---

## 11. Aturan isian yang wajib dipenuhi

Tabel ini dipakai validator di dalam aplikasi. Mengisi sesuai tabel ini
mencegah semua pesan kesalahan.

| Kolom | Wajib | Format | Nilai yang ditolak |
| --- | --- | --- | --- |
| ID simulasi | Ya | `SIM-` + 3 angka | Kosong, `123`, `sim-001`, `SIM-1` |
| Nama label | Ya | 3–40 karakter | Kosong, kurang dari 3, lebih dari 40 |
| Dusun | Ya | Teks bebas | Kosong |
| Catatan | Tidak | Maksimal 200 karakter | Lebih dari 200 karakter |
| C1, C3–C7 | Ya | Dropdown 1–5 | Belum dipilih |
| C2 (tanggungan) | Ya | Angka bulat 1–15 | Kosong, bukan angka, 0, lebih dari 15 |
| Email (login) | Ya | `nama@domain` | Kosong, tanpa `@`, tanpa titik setelah `@` |
| Kata sandi | Ya | Minimal 6 karakter | Kosong, kurang dari 6 karakter |
| Ulangi kata sandi | Ya (mode daftar) | Sama dengan kata sandi | Tidak sama |

---

## 12. Pemecahan masalah

| Gejala | Penyebab | Solusi |
| --- | --- | --- |
| "Email ini sudah terdaftar, tetapi kata sandi tidak sesuai" | Email sudah ada, kata sandi salah | Tekan **Isi akun demo**, atau **Lupa kata sandi?** |
| "Email sudah terdaftar. Silakan masuk dengan kata sandi Anda." | Mode daftar memakai email yang sudah ada | Pilih mode **Masuk**, bukan **Buat akun** |
| "Format ID: SIM-001" | ID simulasi tidak sesuai pola | Gunakan `SIM-001`, `SIM-002`, … |
| "ID simulasi sudah dipakai." | ID sudah dipakai calon lain | Pakai ID lain |
| "Klik "Tambah calon" untuk memasukkan data pertama." | Belum ada data | Tekan **Tambah calon** |
| "Tidak ada yang cocok dengan pencarian dan filter yang dipilih." | Data ada, tetapi tidak cocok | Hapus kata kunci atau pilih chip **Semua** |
| "Belum ada hasil. Jalankan Proses Prioritas …" | Belum pernah diproses | Buka **Penilaian & Prioritas**, tekan **Proses Prioritas** |
| Halaman kosong / berputar lama | Koneksi internet terputus | Muat ulang halaman; pastikan jaringan aktif |
| Beranda berputar lebih dari 10 detik padahal jaringan aktif | Versi lama (sebelum 24 Desember 2026) memakai stream yang hanya memberi tahu pendengar pertama | Muat ulang halaman dengan `Ctrl+F5` di komputer atau segarkan paksa di ponsel; kalau masih berputar, hapus data situs atau pasang ulang aplikasi |
| "Gagal membaca data dari Cloud Firestore" | Aturan keamanan atau jaringan | Periksa jaringan, lalu muat ulang |
| Tombol di bawah terpotong di ponsel | Halaman perlu digulir | Gulir ke bawah; pada 390 px daftar memakai satu kolom |
| Login gagal padahal email benar | Caps Lock aktif / spasi tersembunyi | Tekan **Isi akun demo** untuk mengisi ulang |

---

## 13. Pertanyaan yang sering muncul

**T: Apakah data saya hilang kalau saya logout?**
Tidak. Semua data calon dan hasil tersimpan di Cloud Firestore, bukan di
peramban atau di ponsel.

**T: Apakah data saya bisa dilihat orang lain?**
Hanya lewat **katalog publik**, yang memang sengaja dipublikasikan. Halaman
kerja petugas tetap privat (dibatasi aturan keamanan).

**T: Saya salah memasukkan nilai. Bisa dihitung ulang?**
Bisa. Buka Penilaian → **Isi nilai** → perbaiki → **Simpan** → tekan
**Proses Prioritas** lagi. Snapshot baru menggantikan yang terakhir.

**T: Kenapa ada dua halaman yang mirip (Data Calon dan Penilaian)?**
Data Calon berfokus pada **kelola data** (tambah/ubah/hapus, cari, filter).
Penilaian berfokus pada **nilai dan perhitungan**. Keduanya memakai sumber
data yang sama.

**T: Apakah bobot dan skala sudah benar-benar resmi?**
Belum. Semuanya masih **demo** dan perlu disahkan pihak berwenang sebelum
dipakai untuk keputusan nyata.

**T: Aplikasi ini bisa dipasang di ponsel saya?**
Bisa, untuk Android. Paket aplikasinya
`io.github.bamsuti.bltddprioritas`. Di iPhone belum disiapkan.

---

## 14. Kartu bantuan satu halaman

Bewa kartu ini saat demo atau presentasi.

```
╔══════════════════════════════════════════════════════════════╗
║  BLT-DD PRIORITAS — PANDUAN SINGKAT                          ║
╠══════════════════════════════════════════════════════════════╣
║  WEB   : https://bltdd-prioritas-6f007.web.app                ║
║  ANDROID: Google Play → "BLT-DD Prioritas"                    ║
║                                                              ║
║  1. Masuk        → "Isi akun demo" → "Masuk"                 ║
║  2. Beranda      → ringkasan data, klik kartu untuk navigasi  ║
║  3. Data Calon   → "Tambah calon" (ID: SIM-001)              ║
║                  → cari di bilah cari, saring dengan chip    ║
║                  → ubah: ikon pensil · hapus: ikon tong sampah║
║  4. Penilaian    → "Isi nilai" C1–C7 → "Proses Prioritas"    ║
║  5. Hasil        → peringkat + tombol "Lihat katalog publik" ║
║                                                              ║
║  NAVIGASI : sidebar kiri (desktop) · bilah bawah (ponsel)     ║
║  KELUAR   : ikon panah kanan atas                              ║
║  MENU     : ikon tiga titik → Tentang · Hapus akun            ║
║                                                              ║
║  PENTING  : data simulasi · bobot demo · skor bukan keputusan ║
╚══════════════════════════════════════════════════════════════╝
```

---

## Lampiran: Berkas pendukung

| Berkas | Isi |
| --- | --- |
| [`docs/PENGUJIAN.md`](PENGUJIAN.md) | Matriks pengujian otomatis dan manual |
| [`docs/ROADMAP.md`](ROADMAP.md) | Riwayat perkembangan per pertemuan |
| [`docs/PANDUAN_ONLINE_DAN_GOOGLE_PLAY.md`](PANDUAN_ONLINE_DAN_GOOGLE_PLAY.md) | Panduan deploy dan rilis |
| [`docs/screenshots/minggu-13/`](screenshots/minggu-13/) | Tangkapan layar pada lebar 390 px dan 1440 px |
| [`web/panduan-penggunaan.html`](../web/panduan-penggunaan.html) | Versi HTML panduan ini untuk dibaca di peramban |

---

*Terakhir diperbarui: Desember 2026 - versi 1.0*
