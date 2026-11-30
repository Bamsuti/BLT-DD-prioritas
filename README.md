# BLT-DD Prioritas — Flutter Cross-Platform

Prototipe akademik untuk mencatat data simulasi calon penerima BLT-DD, menilai tujuh kriteria kerentanan, lalu meninjau urutan prioritas. Satu basis kode Flutter dijalankan sebagai aplikasi Web dan Android.

> **Status jujur:** aplikasi berjalan dalam **mode demo** (data di memori) dan sudah diuji otomatis dengan `flutter analyze` + `flutter test`. Sejak minggu 9, halaman masuk dilengkapi **pendaftaran akun** dan perpindahan halaman mengikuti status login (`authStateChanges()`). Setelah itu halaman masuk/daftar **ditata ulang** (gradasi merah marun dan kartu krem), **akun dibuat otomatis** ketika pengguna masuk dengan email yang belum terdaftar, dan tautan **Lupa kata sandi** berfungsi. Project Firebase `bltdd-prioritas-6f007` (paket Spark gratis) sudah dibuat dan Authentication Email/Password aktif. Sejak minggu 10 dan 11, seluruh data calon, nilai kriteria, dan hasil prioritas **dipindahkan ke Cloud Firestore** dengan tiga koleksi (`users`, `calon_penerima`, `hasil_prioritas`), dibaca lewat `StreamBuilder` sehingga perubahan dari petugas lain langsung terlihat, dan dilindungi aturan kepemilikan. Cloud Firestore sudah **aktif dan diuji nyata**: database `(default)` dibuat di lokasi Jakarta, aturan keamanan diterbitkan lewat CLI, aplikasi menulis lima dokumen calon dan satu snapshot hasil, dan keduanya tetap ada setelah halaman dimuat ulang. Aturan diuji 12 kasus langsung ke Firestore (semuanya sesuai harapan). Yang belum: rules belum dijalankan di Emulator Suite, Hosting belum di-deploy, dan sebagian tangkapan layar Console belum diambil. APK debug berhasil dibangun melalui GitHub Actions, tetapi belum dijalankan di perangkat/emulator. Semua nama calon dan nilai adalah data sintetis; skor bukan keputusan resmi penerima bantuan.

**Akses web:** https://bltdd-prioritas-6f007.web.app — diterbitkan melalui **Firebase Hosting** di project `bltdd-prioritas-6f007` (paket Spark gratis). Build publik memakai **Firebase Authentication + Cloud Firestore** sungguhan: masuk dengan akun terdaftar (mis. `petugas.desa.b@bltdd-prioritas.test`), dan email yang belum terdaftar otomatis dibuatkan akun. Data calon, nilai kriteria, dan hasil prioritas dibaca langsung dari Firestore sehingga tetap ada antarsesi dan berbulan-bulan. Katalog publik ada di https://bltdd-prioritas-6f007.web.app/katalog.html.

> GitHub Pages (`https://bamsuti.github.io/BLT-DD-prioritas/`) masih ada sebagai salinan lama, tetapi **bukan** alamat utama anymore karena build di sana memakai data simulasi di memori. Alamat resmi ada di Firebase Hosting agar tetap hidup walaupun repository GitHub ditutup atau dialihkan.

## Identitas proyek

| Item | Keterangan |
|---|---|
| Judul | Perancangan Aplikasi Penentuan Prioritas Calon Penerima BLT-DD Berbasis Cross-Platform Menggunakan Flutter dan Firebase |
| Mahasiswa | Nabhan Miqdad Mubarok |
| NIM | 23.01.55.0017 |
| Kelas | A1 |
| Mata kuliah | Mobile and Web Application Development |
| Periode | Ganjil 2026/2027 |
| Repository | https://github.com/Bamsuti/BLT-DD-prioritas |
| Web publik (resmi) | https://bltdd-prioritas-6f007.web.app |
| Web publik (cadangan) | https://bltdd-prioritas-6f007.firebaseapp.com |
| Katalog publik | https://bltdd-prioritas-6f007.web.app/katalog.html |
| Proposal UTS | [docs/proposal/PROPOSAL_UTS.pdf](docs/proposal/PROPOSAL_UTS.pdf) |
| Video presentasi | [YouTube](https://youtu.be/HNK0bMPqo08) · [MP4 6:15](docs/video/blt-dd-prioritas-promo.mp4) |
| Wireframe | [Figma](https://www.figma.com/make/xnbomh0HD3xaMEtZ0ehUwh/BLT-DD-Prioritas-Wireframe?t=xP6ZZ7tKgaItZh19-1) · [lima SVG](docs/rancangan/WIREFRAME.md) |
| Versi aplikasi | 1.0.0+1 |

## Masalah dan tujuan

Pendataan calon, pembaruan nilai, dan peninjauan peringkat sulit ditelusuri bila dikelola dalam beberapa spreadsheet terpisah. Prototipe ini menyatukan login petugas, pengelolaan data calon, penilaian tujuh kriteria, dan hasil prioritas dalam satu aplikasi responsif.

Ruang lingkup dibatasi pada:

- pengelolaan data simulasi dan perhitungan skor demo;
- tidak menangani pencairan dana atau integrasi sistem pemerintah;
- tidak memakai data warga nyata;
- tidak menggantikan verifikasi lapangan maupun musyawarah desa.

## Fitur yang tersedia

| Fitur | Keterangan | Status |
|---|---|---|
| Login petugas | Tampilan baru (gradasi merah marun, kartu krem), validasi email/kata sandi, indikator proses, pesan gagal, logout | Berfungsi di mode demo, diuji otomatis + Chrome headless |
| Daftar akun petugas (minggu 9) | Mode daftar dengan kolom ulangi kata sandi; akun baru langsung masuk; email terpakai dan kata sandi lemah ditolak dengan pesan Bahasa Indonesia | Berfungsi di mode demo, diuji otomatis + Chrome headless |
| Cek status login (minggu 9) | Halaman mengikuti aliran status sesi (`StreamBuilder` + `authStateChanges()` di Firebase); keluar dan pendaftaran otomatis mengganti halaman tanpa Navigator | Berfungsi di mode demo, diuji otomatis + Chrome headless |
| Akun otomatis saat masuk | Masuk dengan email yang belum terdaftar langsung membuat akun dengan kata sandi yang diketik (mekanisme sama dengan pendaftaran); pesan memberi tahu akun dibuat otomatis | Berfungsi di mode demo dan Firebase nyata, diuji otomatis + Chrome headless |
| Lupa kata sandi | Dialog mengirim tautan atur ulang via `sendPasswordResetEmail` pada mode Firebase; mode demo menjelaskan bahwa email tidak dapat dikirim | Berfungsi; diuji nyata pada project `bltdd-prioritas-6f007` |
| Login Firebase | Email/Password via Firebase Authentication; sesi tersimpan dipulihkan; pesan kesalahan Bahasa Indonesia | Berfungsi; diuji nyata pada project `bltdd-prioritas-6f007` (9 kasus, tabel A2) |
| Mode demo eksplisit | Akun lokal sintetis, label "Mode demo" pada layar; kotak keterangan akun demo di halaman masuk dihapus tetapi akun demo tetap berfungsi | Berfungsi, diuji otomatis |
| Beranda | Jumlah calon, jumlah kriteria, jumlah hasil dibaca langsung dari Firestore lewat `StreamBuilder`; sapaan memakai nama profil; tiga besar calon ditampilkan | Berfungsi, diuji otomatis |
| Data calon (CRUD) | Tambah, lihat, ubah, hapus dengan dialog konfirmasi; ID dokumen = `idSimulasi` sehingga ID ganda ditolak transaksi | Berfungsi, diuji otomatis |
| Validasi form | ID simulasi (`SIM-001`), nama 3–40 karakter, dusun wajib; C2 berupa angka 1–15; C1 serta C3–C7 dropdown 1–5 | Berfungsi, diuji otomatis |
| Penilaian | Tujuh kriteria + bobot demo, peringatan bila ada nilai kosong, tombol Proses Prioritas | Berfungsi, diuji otomatis |
| Hasil prioritas | Dibaca dari snapshot `hasil_prioritas`, bukan dihitung ulang; skor 0–100, urut menurun, penjelasan rumus, disclaimer | Berfungsi, diuji otomatis |
| Navigasi responsif | `NavigationBar` (< 760 px) dan `NavigationRail` (≥ 760 px) | Berfungsi, diuji otomatis |
| Firestore (minggu 10) | Tiga koleksi `users`, `calon_penerima`, `hasil_prioritas`; nilai ditulis sebagai field datar `c1`–`c7`; snapshot disimpan per proses | Berfungsi dan diuji langsung pada project nyata |
| Ubah vs timpa (minggu 11) | `update()` hanya menyentuh field yang berubah sehingga `createdAt`/`dibuatOleh` tetap utuh; ubah dan hapus dibatasi pembuat atau admin, di kode maupun di rules | Berfungsi, diuji otomatis dan diuji langsung ke Firestore |
| Aplikasi + website terpadu | Satu basis kode Flutter untuk Android dan Web, ditambah tiga halaman statis di `web/` (tentang, kebijakan privasi, hapus akun) yang saling tertaut dengan aplikasi | Berfungsi, diuji otomatis (6 test tautan) |
| Hapus akun | Menu aplikasi: konfirmasi dua lapis, autentikasi ulang dengan kata sandi, hapus profil `users/{uid}` lalu akun Authentication; mode demo menjelaskan bahwa akun demo tidak dapat dihapus | Berfungsi, diuji otomatis |
| Android siap build | Nama paket `io.github.bamsuti.bltddprioritas`, `compileSdk`/`targetSdk` 36, `minSdk` 24, penopisikan dari `android/key.properties` | Berfungsi, APK debug berhasil dibangun |

## Tujuh kriteria dan bobot demo

| Kode | Kriteria | Bobot |
|---|---|---|
| C1 | Penghasilan keluarga | 20% |
| C2 | Jumlah tanggungan | 15% |
| C3 | Kondisi dinding | 15% |
| C4 | Kondisi lantai | 15% |
| C5 | Akses air bersih | 10% |
| C6 | Sumber penerangan | 10% |
| C7 | Tabungan keluarga | 15% |
| | **Total** | **100%** |

Skala nilai 1–5, di mana **nilai lebih tinggi berarti kondisi lebih rentan**. Karena itu seluruh kriteria diperlakukan sebagai *benefit* pada perhitungan demo. Satu pengecualian: **C2 bukan skala 1–5** karena isinya jumlah anggota keluarga yang ditanggung, jadi nilainya 1–15 dan pembaginya juga 15.

Rumus SAW (Simple Additive Weighting) demo:

```
rᵢⱼ = xᵢⱼ / batasⱼ            batas = 15 untuk C2, 5 untuk kriteria lain
Vᵢ  = Σ (wⱼ × rᵢⱼ)          untuk tujuh kriteria
Skor = Vᵢ × 100
```

Contoh: SIM-001 memiliki nilai C1–C7 = 5, 4, 4, 4, 3, 4, 5.

```
C1 5/5 = 1,000 × 0,20 = 0,200
C2 4/15 = 0,267 × 0,15 = 0,040
C3 4/5 = 0,800 × 0,15 = 0,120
C4 4/5 = 0,800 × 0,15 = 0,120
C5 3/5 = 0,600 × 0,10 = 0,060
C6 4/5 = 0,800 × 0,10 = 0,080
C7 5/5 = 1,000 × 0,15 = 0,150
V = 0,770 → skor akhir 77,0
```

Kalau C2 memakai pembagi 5 seperti kriteria lain, satu keluarga dengan 15 tanggungan akan mendapat nilai 3,0 — melebihi batas skala — dan skornya bisa menembus 100. Pembagi 15 membuat semua kriteria berada di rentang 0–1 sebelum dikalikan bobot.

Bobot, skala, dan arah benefit/cost masih asumsi demo dan belum divalidasi dengan dosen atau ketentuan resmi BLT-DD.

## Screenshot runtime

Screenshot diambil dari **build Web yang benar-benar dijalankan** (Flutter Web + Chrome headless), bukan mockup. Data yang tampil adalah data simulasi bawaan aplikasi.

| Halaman | Desktop (1280×800) | Mobile (390×844) |
|---|---|---|
| Login | ![Login desktop](docs/screenshots/runtime/01-login-desktop.png) | ![Login mobile](docs/screenshots/runtime/01-login-mobile.png) |
| Beranda | ![Beranda desktop](docs/screenshots/runtime/02-beranda-desktop.png) | ![Beranda mobile](docs/screenshots/runtime/02-beranda-mobile.png) |
| Data calon | ![Data calon desktop](docs/screenshots/runtime/03-data-calon-desktop.png) | ![Data calon mobile](docs/screenshots/runtime/03-data-calon-mobile.png) |
| Penilaian & prioritas | ![Penilaian desktop](docs/screenshots/runtime/04-penilaian-desktop.png) | ![Penilaian mobile](docs/screenshots/runtime/04-penilaian-mobile.png) |
| Hasil prioritas | ![Hasil desktop](docs/screenshots/runtime/05-hasil-desktop.png) | ![Hasil mobile](docs/screenshots/runtime/05-hasil-mobile.png) |
| Form tambah calon | ![Form desktop](docs/screenshots/runtime/06-form-tambah-desktop.png) | ![Form mobile](docs/screenshots/runtime/06-form-tambah-mobile.png) |
| Validasi form | ![Validasi desktop](docs/screenshots/runtime/07-form-validasi-desktop.png) | ![Validasi mobile](docs/screenshots/runtime/07-form-validasi-mobile.png) |
| Simpan berhasil (SnackBar) | ![SnackBar desktop](docs/screenshots/runtime/08-form-snackbar-desktop.png) | — |
| Hasil dengan data baru | ![Hasil enam calon](docs/screenshots/runtime/09-hasil-enam-calon-desktop.png) | — |
| Mode daftar (minggu 9) | ![Mode daftar](docs/screenshots/runtime/09-login-mode-daftar.png) | — |
| Daftar ditolak: email terpakai | ![Email terpakai](docs/screenshots/runtime/10-daftar-email-terpakai.png) | — |
| Masuk berhasil | ![Masuk berhasil](docs/screenshots/runtime/12-login-berhasil-beranda.png) | — |
| Akun baru langsung di Beranda | ![Daftar berhasil](docs/screenshots/runtime/13-daftar-baru-beranda.png) | — |
| Empat akun terdaftar di Firebase Console | ![Console Users](docs/screenshots/runtime/19-firebase-console-users.png) | — |
| Mode Firebase: daftar akun baru | ![Firebase daftar](docs/screenshots/runtime/21-firebase-daftar-baru-beranda.png) | — |
| Mode Firebase: sesi bertahan setelah refresh | ![Firebase sesi](docs/screenshots/runtime/22-firebase-refresh-sesi-bertahan.png) | — |
| Akun otomatis saat masuk (mode demo) | ![Akun otomatis](docs/screenshots/runtime/27-akun-otomatis-beranda.png) | — |
| Dialog lupa kata sandi | ![Dialog lupa sandi](docs/screenshots/runtime/28-lupa-sandi-dialog.png) | — |
| Mode Firebase: akun dibuat otomatis saat masuk | ![Firebase akun otomatis](docs/screenshots/runtime/30-firebase-akun-otomatis-beranda.png) | — |
| Mode Firebase: tautan atur ulang terkirim | ![Firebase lupa sandi](docs/screenshots/runtime/32-firebase-lupa-sandi-terkirim.png) | — |

Wireframe rancangan awal tetap disimpan sebagai SVG di `docs/screenshots/` dan bukan bukti runtime.

## Proposal UTS

Proposal lengkap tersedia sebagai PDF 11 halaman: [docs/proposal/PROPOSAL_UTS.pdf](docs/proposal/PROPOSAL_UTS.pdf). Isinya mencakup identitas, latar belakang dan masalah, ruang lingkup, persona, sembilan user story, kebutuhan fungsional K-01–K-08, user flow, sitemap, lima wireframe, tech stack, rumus SAW, rancangan Firestore, keamanan, status verifikasi, dan tautan.

- Sumber HTML: [docs/proposal/PROPOSAL_UTS.html](docs/proposal/PROPOSAL_UTS.html)
- Berkas unggahan bernama formal (isi sama): `docs/proposal/BLT-DD Prioritas 2026-Nabhan Miqdad Mubarok-23.01.55.0017-A1.pdf` beserta versi `.docx`-nya
- Sitemap versi Mermaid: [docs/rancangan/SITEMAP.md](docs/rancangan/SITEMAP.md)
- Peta kesesuaian butir UTS: [docs/UTS_CHECKLIST.md](docs/UTS_CHECKLIST.md)

**Tautan Figma:** [BLT-DD Prioritas — Wireframe](https://www.figma.com/make/xnbomh0HD3xaMEtZ0ehUwh/BLT-DD-Prioritas-Wireframe?t=xP6ZZ7tKgaItZh19-1). Tautan ini disediakan pemilik proyek. Lima SVG di `docs/screenshots/` tetap disertakan sebagai aset rancangan yang tertanam di proposal, sehingga dokumen dapat dibuka tanpa akses Figma.

## Video penjelasan

Video 16:9 berdurasi 6 menit 15 detik, di bawah batas 10 menit, menjelaskan masalah, pengguna utama, prioritas fitur, desain, demo prototipe (termasuk form kosong ditolak, data valid disimpan, SnackBar, dan baris baru tampil), rencana teknis termasuk rencana Pertemuan 9–15, serta empat pertanyaan wajib.

- Video: [YouTube](https://youtu.be/HNK0bMPqo08) · [unduh MP4](docs/video/blt-dd-prioritas-promo.mp4) — 6:15, 1080p
- Spesifikasi: 1920×1080, 30 fps, H.264 + AAC, suara Edge TTS `id-ID-ArdiNeural`, tanpa musik
- Isi per babak dan rincian produksi: [docs/VIDEO.md](docs/VIDEO.md)
- Sumber dan cara render: `video/` (Remotion)

Bagian demo memakai rekaman runtime aplikasi yang benar-benar dijalankan (login → beranda → data calon → validasi form → penilaian → hasil), bukan mockup. Firebase belum terhubung ke proyek nyata dan seluruh skor bersifat simulasi.

## Arsitektur dan struktur proyek

```
lib/
├── main.dart                    # bootstrap + gerbang login/mode dokumentasi
├── config/firebase_config.dart  # opsi Firebase dari --dart-define
├── core/theme.dart              # warna, tema Material 3
├── data/data_simulasi.dart      # lima calon sintetis SIM-001..SIM-005
├── models/
│   ├── kriteria.dart            # tujuh kriteria, bobot, batas nilai
│   ├── calon_penerima.dart      # model calon + toMap/toMapPerubahan + skor SAW
│   ├── hasil_prioritas.dart     # snapshot peringkat per proses
│   └── pengguna.dart            # profil petugas
├── services/
│   ├── layanan_data.dart        # kontrak: apa saja yang boleh dilakukan UI
│   ├── layanan_firestore.dart   # isi kontrak dengan Cloud Firestore
│   ├── layanan_memori.dart      # isi kontrak dengan data di memori (demo/test)
│   ├── app_backend.dart         # urusan login Firebase + memilih layanan
│   └── pengecualian.dart        # DataGanda, ProsesPrioritas, OperasiDitolak
├── utils/
│   ├── validasi_calon.dart      # aturan isi form
│   ├── pesan_kesalahan.dart     # kode error Firebase → kalimat Indonesia
│   └── waktu.dart               # Timestamp/DateTime → DateTime?
├── pages/
│   ├── login_page.dart
│   ├── app_shell.dart           # tiga stream dibuat sekali di sini
│   ├── beranda_page.dart
│   ├── data_calon_page.dart     # daftar + dialog form tujuh kriteria
│   ├── penilaian_page.dart
│   └── hasil_prioritas_page.dart
└── widgets/app_widgets.dart     # SummaryCard, SectionCard, InfoBanner, dll.
test/
├── layanan_memori_test.dart     # 26 test aturan bisnis + model
└── widget_test.dart             # 26 test alur layar
tools/capture_screenshots.js     # skrip screenshot runtime
video/                           # sumber video Remotion + narasi Edge TTS
docs/                            # rancangan, Firebase, pengujian, presentasi
firestore.rules                  # aturan akses berbasis role + kepemilikan
firebase.json                    # konfigurasi Firestore rules + Hosting
```

Alur data sekarang satu arah dan tidak ada yang menyimpan salinan di halaman:

```
UI (StreamBuilder)  →  LayananData  →  LayananFirestore / LayananMemori
        ↑                                        │
        └──────────── stream perubahan ──────────┘
```

`AppShell` membuat tiga stream sekali (`streamPengguna`, `streamCalonPenerima`, `streamHasilTerbaru`) lalu membagikannya ke keempat halaman. Stream sengaja tidak dibuat di dalam `build()`: kalau dibuat di sana, setiap kali layar digambar ulang langganan baru terbentuk, tampilan berkedip, dan kuota baca Firestore cepat habis.

Saat petugas menekan simpan, halaman **tidak** memuat ulang daftar secara manual. Yang terjadi: layanan menulis ke Firestore → Firestore memberi tahu stream → `StreamBuilder` menggambar ulang. Efek sampingnya, data yang diubah petugas lain di perangkat lain ikut muncul tanpa tombol refresh.

Pemisahan `LayananData` (kontrak) dari isinya ada dua alasan. Pertama, widget test bisa memakai `LayananMemori` tanpa menyentuh `FirebaseFirestore.instance`. Kedua, aturan bisnis (tolak ID ganda, tolak proses saat nilai kosong, jangan hapus data orang lain) hanya ditulis sekali dan berlaku di kedua implementasi.

## Alur pengguna

```
Login / Daftar → Beranda → Data Calon Penerima → Penilaian & Prioritas → Hasil Prioritas → Keluar
```

- Belum punya akun petugas: beralih ke mode daftar melalui tautan "Belum punya akun? Daftar", mengisi email, kata sandi, dan ulangi kata sandi, lalu akun baru langsung membuka Beranda.
- Masuk dengan email yang belum terdaftar: akun dibuat otomatis dengan kata sandi yang diketik, lalu Beranda terbuka dengan pesan yang memberi tahu hal tersebut.
- Tautan "Lupa kata sandi?" membuka dialog pengiriman tautan atur ulang; pada mode Firebase tautan benar-benar dikirim, pada mode demo aplikasi menjelaskan keterbatasannya.
- Login gagal menampilkan pesan validasi atau pesan autentikasi dan tetap di halaman Login.
- Login berhasil membuka Beranda dengan ringkasan yang dihitung dari data termuat.
- CRUD calon memakai dialog form yang sama untuk tambah dan ubah.
- Hapus selalu meminta konfirmasi dan menampilkan pesan berhasil/gagal.
- Keluar memanggil `signOut` dan kembali ke Login; halaman berganti otomatis karena mengikuti status login.

Rincian ada di [docs/rancangan/USER_FLOW.md](docs/rancangan/USER_FLOW.md).

## Menjalankan aplikasi (mode demo)

Prasyarat: Flutter SDK 3.47.7 (Dart 3.13.5), Git, dan Chrome. Android memerlukan Android SDK.

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
```

Untuk build Web:

```bash
flutter build web
```

Akun demo lokal:

- Email: `petugas@desa.id`
- Kata sandi: `demo123`

Akun ini hanya berlaku pada mode demo dan bukan Firebase Authentication. Jangan memakai kata sandi ini untuk akun nyata. Kotak keterangan akun demo pada halaman masuk dihapus, tetapi akun tersebut tetap berfungsi. Selain itu, masuk dengan email lain yang belum terdaftar pada mode demo otomatis membuat akun demo baru dengan kata sandi yang diketik.

### Akses localhost (menjalankan salinan sendiri)

`localhost` berarti komputer tempat server dijalankan — Firebase Hosting hanya menayangkan https://bltdd-prioritas-6f007.web.app/ dan tidak dapat menyediakan link localhost untuk pengunjung. Untuk menayangkan salinan sendiri di komputer Anda:

```bash
flutter build web --release
npx http-server build/web -p 8080 -c-1
```

Lalu buka http://localhost:8080/. Tanpa `--dart-define`, build berjalan pada mode demo; tambahkan keenam `--dart-define=FIREBASE_*` (bagian Konfigurasi Firebase di bawah) agar login memakai Firebase Authentication nyata. Dari HP pada WiFi yang sama, buka `http://<IPv4-PC>:8080` — alamat IPv4 terlihat pada `ipconfig`. Untuk Android, jalankan `flutter run` dengan perangkat/emulator tersambung atau `flutter build apk --release` (perlu Android SDK).

### Mode dokumentasi (screenshot)

Build dengan `--dart-define=SCREENSHOT_MODE=true`, lalu buka `?page=N`:

| `page` | Halaman |
|---|---|
| 0 | Login |
| 1–4 | Beranda, Data Calon, Penilaian, Hasil |
| 5 | Data Calon + dialog form terbuka |
| 6 | Data Calon + dialog form dengan pesan validasi |

Mode ini hanya untuk dokumentasi dan tidak melewati autentikasi pada build normal.

## Konfigurasi Firebase

Kode membaca konfigurasi client dari `--dart-define` (lihat `lib/config/firebase_config.dart`):

- `FIREBASE_API_KEY`
- `FIREBASE_APP_ID`
- `FIREBASE_MESSAGING_SENDER_ID`
- `FIREBASE_PROJECT_ID`
- `FIREBASE_AUTH_DOMAIN` (opsional)
- `FIREBASE_STORAGE_BUCKET` (opsional, tidak dipakai fitur saat ini)

Contoh (placeholder, isi dengan nilai project Anda):

```bash
flutter run -d chrome \
  --dart-define=FIREBASE_API_KEY=ISI_SENDIRI \
  --dart-define=FIREBASE_APP_ID=ISI_SENDIRI \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=ISI_SENDIRI \
  --dart-define=FIREBASE_PROJECT_ID=ISI_SENDIRI
```

Jika konfigurasi tidak lengkap atau inisialisasi gagal, aplikasi tetap berjalan di mode demo dan menampilkan label yang sesuai. Panduan lengkap: [docs/firebase/SETUP_FIREBASE.md](docs/firebase/SETUP_FIREBASE.md).

Untuk web publik di Firebase Hosting, workflow membaca nilai yang sama dari repository secrets (`FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_AUTH_DOMAIN`, `FIREBASE_STORAGE_BUCKET`) ditambah `FIREBASE_SERVICE_ACCOUNT` untuk deployment. Secrets tersebut telah diisi sehingga build publik berjalan pada Firebase Authentication dan Cloud Firestore nyata; tanpa secrets, build kembali ke mode demo. Tambahkan juga domain `bltdd-prioritas-6f007.web.app` dan `bltdd-prioritas-6f007.firebaseapp.com` ke Authorized domains di Firebase Authentication bila memakai alur OAuth atau email link.

**Sudah dilakukan (minggu 9):** project `bltdd-prioritas-6f007` dibuat pada paket Spark gratis, Authentication Email/Password diaktifkan, aplikasi dibangun dengan nilai `--dart-define` di atas, dan alur masuk/daftar/keluar/pemulihan sesi diuji nyata (tabel A2 di [docs/PENGUJIAN.md](docs/PENGUJIAN.md)). Nilai konfigurasi tidak disimpan di repo — disuntikkan saat build, sehingga tetap aman.

**Sudah dilakukan (minggu 10–11):** Cloud Firestore diaktifkan pada project `bltdd-prioritas-6f007` (database `(default)`, lokasi `asia-southeast2`, edisi Standard, paket Spark), aturan keamanan diterbitkan lewat `firebase deploy --only firestore:rules`, dan aplikasi diuji langsung: login, lima data awal, Proses Prioritas, serta muat ulang halaman. Aturan diuji 12 kasus lewat API.

**Yang belum dilakukan:** rules belum dijalankan di Emulator Suite, sebagian tangkapan layar Firebase Console belum diambil, dan Hosting belum di-deploy.

## Cloud Firestore (minggu 10–11)

Firestore di project `bltdd-prioritas-6f007` sudah aktif. Database bawaan `(default)` dibuat 24 November 2026 di lokasi `asia-southeast2` (Jakarta), edisi Standard, tipe Firestore Native, paket Spark tanpa billing.

Menerbitkan aturan keamanan dari komputer sendiri:

```bash
npm install -g firebase-tools
firebase login
firebase deploy --only firestore:rules --project bltdd-prioritas-6f007
```

Memeriksa database yang ada:

```bash
firebase firestore:databases:list --project bltdd-prioritas-6f007
```

### Hasil uji langsung ke Firestore

| Yang diuji | Cara | Hasil |
|---|---|---|
| Aplikasi menulis data awal | Login lewat Chrome, Beranda dibuka | 5 dokumen `SIM-001`–`SIM-005` tercipta, `c1`–`c7` terisi, `createdAt` bertipe timestamp |
| Aplikasi membaca real-time | Halaman Beranda dan Data Calon | Lima calon tampil dari Firestore, bukan dari memori |
| Data bertahan setelah refresh | Tekan F5 | Sesi dipulihkan, sapaan dan daftar calon tetap tampil |
| Proses Prioritas | Tekan tombol di halaman Penilaian | 1 dokumen `hasil_prioritas`: periode `2026-11`, metode SAW, 5 calon, 5 entri peringkat; aplikasi pindah ke halaman Hasil |
| Aturan keamanan (12 kasus) | Permintaan langsung ke Firestore API dengan dua akun | 12/12 sesuai harapan: tanpa login ditolak, role tidak bisa dinaikkan sendiri, menulis atas nama orang lain ditolak, ubah/hapus milik petugas lain ditolak, snapshot tidak bisa diubah atau dihapus |

Tangkapan layar bukti: `docs/screenshots/runtime/40-minggu10-beranda-firestore.png`, `41-minggu10-setelah-refresh.png`, `42-minggu10-penilaian.png`, dan `43-minggu10-hasil-snapshot.png`.

Satu temuan yang perlu dicatat: pada percobaan pertama, menekan F5 melempar pengguna kembali ke halaman Login karena `initialize()` tidak memulihkan sesi. Sudah diperbaiki — `initialize()` kini membaca `FirebaseAuth.instance.currentUser` lalu memulihkan sesi dan menyegarkan profil.

## Keamanan dan privasi

- Tidak ada password, private key, token, atau service account di repository ini.
- Kredensial demo (`petugas@desa.id` / `demo123`) adalah akun sintetis internal mode demo, bukan akun layanan nyata.
- Data contoh memakai label fiktif (`Calon Simulasi A`–`E`, `SIM-001`–`SIM-005`), bukan NIK atau data warga.
- `firestore.rules` **tidak** membuka akses publik. Yang boleh membaca data operasional hanya pengguna yang sudah login dan punya profil `users/{uid}` dengan role `petugas` atau `admin`. Semua koleksi lain ditolak.
- Menambah calon wajib menyertakan `dibuatOleh` sama dengan UID yang sedang login; mengubah dan menghapus hanya boleh oleh pembuatnya atau admin. Ini yang mencegah satu petugas membatalkan pekerjaan petugas lain.
- `hasil_prioritas` boleh ditambah tetapi tidak boleh diubah atau dihapus siapa pun. Snapshot yang bisa diedit tidak lagi bisa dipakai sebagai bukti peringkat suatu periode.
- Role tidak bisa dinaikkan sendiri dari aplikasi; `users` hanya boleh diubah pemiliknya dan nilai `role` harus tetap sama.
- `users/{uid}` boleh dihapus oleh pemiliknya sendiri. Inilah yang dipakai tombol **Hapus akun**, dan karena itu penghapusan akun wajib melewati autentikasi ulang memakai kata sandi.
- Halaman `web/kebijakan-privasi.html` dan `web/hapus-akun.html` memuat placeholder `[ISI: ...]` yang harus diganti alamat Gmail dan tanggal sebelum rilis.
- Rules sudah disesuaikan dengan kode, tetapi **belum diuji di Emulator Suite** dan wajib diuji di lingkungan non-produksi sebelum dipakai sungguhan.

## Pengujian

Lingkungan: Windows, Flutter 3.47.7 stable, Dart 3.13.5.

Seluruh pengujian dijalankan mandiri oleh pembuat: test otomatis dan screenshot di mesin lokal, build APK di GitHub Actions. Tidak ada pengujian yang menunggu petugas desa; validasi lapangan persona dan bobot berada di luar lingkup UTS.

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Analisis statis | `flutter analyze` | **No issues found** |
| Test otomatis | `flutter test` | **64 test, semua lulus** |
| Build Web | `flutter build web` | **Berhasil** |
| Screenshot runtime | Chrome headless terhadap build Web dan demo live | **39 file** (14 utama + 2 bukti SnackBar/hasil + 13 bukti masuk/daftar/akun otomatis/lupa sandi mode demo + 1 Console + 9 bukti Firebase) |
| Uji masuk/daftar (minggu 9) | Chrome headless mengisi form login/daftar pada build Web biasa | **14/14 kasus sesuai harapan** (MD-1 s.d. MD-14) |
| Uji mode Firebase nyata (minggu 9) | Chrome headless terhadap build Web dengan `--dart-define` Firebase | **9/9 kasus sesuai harapan** (FB-1 s.d. FB-9); akun terdaftar diverifikasi di Console |
| Video penjelasan | `npm run render` di `video/` | **Berhasil**; 6 menit 15 detik, 1920×1080, audio AAC terverifikasi |
| Uji live Firebase Hosting | Chrome headless ke demo publik | **Berhasil**; form kosong ditolak per kolom, SnackBar "tersimpan", dan baris SIM-006 tampil |
| Deploy web (Firebase Hosting) | Workflow `Deploy Web to Firebase Hosting` | **Berhasil**; https://bltdd-prioritas-6f007.web.app merespons 200 dan katalog publik terbuka tanpa login |
| Build Android | GitHub Actions `flutter build apk --debug` | **Berhasil**; belum dijalankan di perangkat |
| Firebase Auth | Build dengan `--dart-define` project `bltdd-prioritas-6f007` | **Diuji nyata**; 9/9 kasus (daftar, masuk, keluar, sesi bertahan, akun otomatis, lupa kata sandi, 2 pesan galat) |
| Firebase Firestore | Firestore nyata + widget test | **Diuji nyata**; 5 dokumen calon, 7 kriteria, snapshot hasil, aturan 12 kasus sesuai harapan |
| Firebase Hosting | Workflow `Deploy Web to Firebase Hosting` | **Aktif**; seluruh halaman statis dan aplikasi balas HTTP 200 |
| Katalog publik | Koleksi `katalog_publik` + `web/katalog.html` | **Aktif**; terbaca tanpa login (200), koleksi kerja tetap tertutup (403) |

CI: [GitHub Actions](https://github.com/Bamsuti/BLT-DD-prioritas/actions) menjalankan analyze, 64 test, build Web, dan build APK debug pada setiap push ke `main`. Hasil terbaru dapat dilihat langsung di halaman Actions.

Cakupan 64 test otomatis:

- **Aturan bisnis dan model (26 test, `test/layanan_memori_test.dart`)** — tujuh kriteria dan total bobot 100%, batas nilai tiap kriteria (C2 = 15), nama field `c1`–`c7`, rentang skor 0–100, skor SIM-001 = 77,0, C2 = 15 menghasilkan skor tepat 100, isi `toMap` (audit lengkap) versus `toMapPerubahan` (tanpa `createdAt`/`dibuatOleh`), bolak-balik `fromMap`, penolakan ID ganda, penolakan proses saat data kosong maupun saat nilai belum lengkap, urutan snapshot, proses kedua menambah dokumen (bukan menimpa), `createdAt` tetap saat diubah, hapus tidak menghapus snapshot, hapus data yang tidak ada ditolak, profil hanya dibuat sekali, dan format periode.
- **Alur layar (26 test, `test/widget_test.dart`)** — login demo salah/benar, validasi email dan kata sandi, pendaftaran akun, akun otomatis saat masuk, lupa kata sandi, keluar, sapaan memakai nama profil, navigasi lebar/sempit, form kosong ditolak per kolom, format ID salah, ID ganda ditolak, tambah dan ubah calon, ID terkunci saat mengubah, batal dan lanjut pada dialog hapus, perubahan nilai mengubah skor (C1 → 61,0), Proses Prioritas menyimpan snapshot dan membuka halaman hasil, keadaan kosong halaman hasil, serta mode dokumentasi.

Matriks skenario lengkap beserta status per skenario: [docs/PENGUJIAN.md](docs/PENGUJIAN.md).

## Status verifikasi

| Area | Status |
|---|---|
| Kode inti, form, navigasi | Selesai, `flutter analyze` bersih |
| Mode demo in-memory | Berfungsi, diuji otomatis |
| Test otomatis | 52/52 lulus |
| Masuk dan daftar (minggu 9) | Selesai; mode demo diuji otomatis + Chrome headless (14 kasus) dan mode Firebase nyata (9 kasus, tabel A2) |
| Build Web | Berhasil |
| Screenshot runtime | Tersedia dan diambil dari build Web |
| Video penjelasan | Dirender 1 November 2026; 6:15, 1080p, delapan babak, narasi Edge TTS, demo runtime asli (validasi + SnackBar), tanpa musik |
| Proposal UTS | PDF dengan persona, sembilan user story, kebutuhan **Must/Should**, user flow, sitemap, wireframe, tech stack Firebase Spark, rancangan Firestore, dan jawaban Q5–Q7 |
| Deploy web | Firebase Hosting aktif di https://bltdd-prioritas-6f007.web.app (menggantikan GitHub Pages) |
| Scaffold Android | Tersedia (Gradle Kotlin DSL, `minSdk` mengikuti Flutter, izin INTERNET) |
| Build Android | APK debug berhasil dibangun di GitHub Actions; belum diuji di perangkat/emulator |
| Firebase Auth + Firestore | Auth terhubung dan diuji nyata (A2); Firestore aktif sejak 24 November 2026 dan diuji langsung dari aplikasi |
| Login Firebase | Alur Email/Password, pemulihan sesi, akun otomatis saat masuk, lupa kata sandi, dan pesan error lulus uji nyata; akun terdaftar terverifikasi di Console |
| Firestore (minggu 10) | Tiga koleksi, field datar `c1`–`c7`, ID dokumen = `idSimulasi`, transaksi penolak ID ganda, snapshot per proses — selesai dan diuji lewat layanan memori |
| CRUD dan kepemilikan (minggu 11) | `set()` untuk tambah, `update()` untuk ubah (jejak audit utuh), hapus berkonfirmasi dengan batas pembuat/admin — selesai dan diuji |
| Firestore rules | Ditulis ulang sesuai kode (role + kepemilikan + snapshot tak berubah); belum diuji di Emulator Suite dan belum di-deploy |
| CI GitHub Actions | Berjalan pada setiap push: analyze, 64 test, build Web, build APK debug |
| Firebase Hosting | Belum di-deploy |

## Roadmap

1. ~~Mengaktifkan Cloud Firestore dan menerbitkan rules~~ — selesai 24 November 2026 (database `(default)` di Jakarta, rules terbit lewat CLI).
2. Menguji rules di Emulator Suite supaya kasus penolakan bisa diulang otomatis, bukan manual seperti sekarang.
3. Build dan uji APK di perangkat/emulator Android.
4. Deploy Firebase Hosting setelah build Web final.
5. Menambahkan versi bobot ke dokumen `hasil_prioritas` supaya hasil lama tetap sah bila bobot berubah, sekaligus halaman riwayat per periode.
6. Validasi persona, bobot, subkriteria, dan formula bersama dosen/petugas.

Rincian: [docs/ROADMAP.md](docs/ROADMAP.md).

## Dokumentasi

- [Proposal UTS (PDF)](docs/proposal/PROPOSAL_UTS.pdf)
- [Checklist kesesuaian UTS](docs/UTS_CHECKLIST.md)
- [Identitas, kebutuhan, dan keterlacakan](docs/rancangan/KEBUTUHAN.md)
- [Persona](docs/rancangan/PERSONA.md)
- [User story](docs/rancangan/USER_STORY.md)
- [User flow](docs/rancangan/USER_FLOW.md)
- [Sitemap](docs/rancangan/SITEMAP.md)
- [Wireframe](docs/rancangan/WIREFRAME.md)
- [Rancangan database](docs/rancangan/DATABASE.md)
- [Panduan Firebase](docs/firebase/SETUP_FIREBASE.md)
- [Matriks pengujian](docs/PENGUJIAN.md)
- [Laporan modul minggu 10 (BLT-DD)](docs/modul/modul-minggu-10-firestore-blt-dd-prioritas.docx) dan [minggu 11](docs/modul/modul-minggu-11-crud-edit-hapus.docx) — latihan sudah terisi
- [Panduan presentasi UTS](docs/PRESENTASI_UTS.md)
- [Roadmap](docs/ROADMAP.md)
- [Keterangan screenshot](docs/screenshots/README.md)
- [Video penjelasan (spesifikasi dan produksi)](docs/VIDEO.md)

---

Prototipe ini dibuat untuk keperluan akademik. Skor dan peringkat yang dihasilkan tidak boleh digunakan sebagai dasar keputusan penerima bantuan tanpa verifikasi dan musyawarah resmi.
