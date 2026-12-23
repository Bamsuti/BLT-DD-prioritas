# BLT-DD Prioritas — Flutter Cross-Platform

Prototipe akademik untuk mencatat data simulasi calon penerima BLT-DD, menilai tujuh kriteria kerentanan, lalu meninjau urutan prioritas. Satu basis kode Flutter dijalankan sebagai aplikasi Web dan Android.

> **Status jujur (24 Desember 2026):** aplikasi berjalan penuh di **mode produksi** memakai **Firebase Authentication + Cloud Firestore** pada project `bltdd-prioritas-6f007` (paket Spark gratis, tanpa biaya). Minggu 9 menambah pendaftaran akun dan pemulihan sesi. Minggu 10–11 memindahkan seluruh data calon, nilai kriteria, dan hasil prioritas ke Cloud Firestore dengan tiga koleksi (`users`, `calon_penerima`, `hasil_prioritas`) plus `katalog_publik`, dilindungi aturan keamanan. Minggu 12–13 menambahkan alur bisnis inti dan pencarian/filter responsif. **Minggu 14 (Pengujian dan Bug)** membangun lapisan ketahanan: setiap halaman yang membaca data punya status galat dan tombol "Coba Lagi", galat koneksi disimulasikan secara deterministik lewat `LayananMemori(gagalMuat/gagalTulis)`, dan 15 bug tercatat di [docs/BUG_LOG.md](docs/BUG_LOG.md) dengan seluruhnya sudah ditutup. **Minggu 15 (Multi-Role, Deploy, Dokumentasi)** menambah tiga peran (Pemohon, Petugas, Admin Desa), persetujuan wajib beralasan, Dashboard Bisnis dengan empat KPI, RBAC tiga lapis (antarmuka, lapisan layanan, Security Rules), serta penerbitan di Firebase Hosting. Hasil akhir: `flutter analyze` bersih dan **174 test otomatis lulus**. Yang belum: rules belum dijalankan di Emulator Suite, APK belum diuji di perangkat fisik, dan validasi lapangan bersama petugas desa masih di luar lingkup tugas. Semua nama calon dan nilai adalah data sintetis; skor bukan keputusan resmi penerima bantuan.

**Akses web:** https://bltdd-prioritas-6f007.web.app — diterbitkan melalui **Firebase Hosting** di project `bltdd-prioritas-6f007` (paket Spark gratis). Build publik memakai **Firebase Authentication + Cloud Firestore** sungguhan: masuk dengan akun terdaftar (mis. `petugas.desa.b@bltdd-prioritas.test`), dan email yang belum terdaftar otomatis dibuatkan akun. Data calon, nilai kriteria, dan hasil prioritas dibaca langsung dari Firestore sehingga tetap ada antarsesi dan berbulan-bulan. Katalog publik ada di https://bltdd-prioritas-6f007.web.app/katalog.html.

> GitHub Pages (`https://bamsuti.github.io/BLT-DD-prioritas/`) masih ada sebagai salinan lama, tetapi **bukan** alamat utama anymore karena build di sana memakai data simulasi di memori. Alamat resmi ada di Firebase Hosting agar tetap hidup walaupun repository GitHub ditutup atau dialihkan.

## Identitas proyek

| Item | Keterangan |
|---|---|
| Judul | Perancangan Aplikasi Penentuan Prioritas Calon Penerima BLT-DD Berbasis Cross-Platform Menggunakan Flutter dan Firebase |
| Perangkat desa | Desa Riam Berasap Jaya, Kabupaten Kayong Utara, Kalimantan Barat |
| Identitas visual | Lambang Desa Riam Berasap Jaya (lambang Kabupaten Kayong Utara sebagai unsur utama, lambang BLT-DD sebagai tiga batang menanjak) |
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
| Dokumen test case | [docs/TEST_CASE.md](docs/TEST_CASE.md) — 30 kasus dalam 4 kondisi + 6 kasus multi-role |
| Dokumen bug log | [docs/BUG_LOG.md](docs/BUG_LOG.md) — 15 bug (P0/P1/P2), seluruhnya ditutup |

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

| Pencarian dan filter (minggu 13) | Pencarian pada empat field (nama/label calon, dusun, catatan, ID simulasi); chip filter status *Perlu Dinilai*, *Siap Diproses*, *Sudah Jadi Prioritas* dengan jumlah dari daftar lengkap; pengurutan sebagai pilihan pengguna (skor tertinggi, skor terendah, nama A-Z, ID simulasi); keadaan kosong "belum ada data" dibedakan dari "tidak ada yang cocok" | Berfungsi; 39 unit test `filter_calon_test.dart` |
| Multi-role (minggu 15) | Tiga peran: **Pemohon**, **Petugas**, **Admin Desa**. Peran dibaca dari dokumen `users/{uid}` dan menentukan menu yang tampil | Berfungsi; 22 test `multi_role_test.dart` |
| Dashboard Bisnis (minggu 15) | Empat KPI untuk kepala desa: total calon, calon lengkap, rasio lengkap, rata-rata skor; plus sebaran per dusun | Berfungsi; KPI dihitung oleh fungsi murni `lib/utils/metrik_bisnis.dart` |
| Persetujuan pengajuan (minggu 15) | Pemohon mengajukan calon yang siap diproses, admin menyetujui atau menolak. **Alasan wajib minimal 5 karakter** pada kedua keputusan | Berfungsi; jejaknya menyimpan nama admin, alasan, dan waktu |
| Kelola peran (minggu 15) | Admin menaikkan atau menurunkan peran pengguna; peran tidak dikenal ditolak | Berfungsi; hanya admin yang bisa memanggil |
| Pemulihan galat (minggu 14) | Setiap halaman yang membaca data punya status galat berbahasa Indonesia plus tombol "Coba Lagi" (`PanelAliran`) | Berfungsi; 13 test skenario |
| Identitas visual (minggu 14–15) | Lambang Desa Riam Berasap Jaya, favicon web, ikon Android, dan ikon Play Store | Terpasang di web, Android, dan dokumen rilis |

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

Lingkungan: Windows 10.0.26200 (x64), Flutter 3.47.7 stable, Dart 3.13.5.
Seluruh pengujian dijalankan mandiri oleh pembuat: test otomatis di mesin
lokal, screenshot lewat Chrome headless, build APK lokal dengan JDK 17, dan
build APK di GitHub Actions. Tidak ada pengujian yang menunggu petugas desa;
validasi lapangan persona dan bobot berada di luar lingkup tugas.

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Analisis statis | `flutter analyze` | **No issues found!** |
| Test otomatis | `flutter test` | **174 test, semua lulus** |
| Build Web | `flutter build web --release` | **Berhasil** |
| Screenshot runtime | `tools/capture_screenshots.js` + tangkapan live Pages | Tersedia di `docs/screenshots/` |
| Uji masuk/daftar (minggu 9) | Chrome headless mengisi form login/daftar | **14/14 kasus sesuai harapan** |
| Uji mode Firebase nyata (minggu 9) | Chrome headless dengan `--dart-define` Firebase | **9/9 kasus sesuai harapan**; akun terverifikasi di Console |
| Pengujian skenario (minggu 14) | `flutter test test/pengujian_skenario_test.dart` | **13/13 lulus** pada empat kondisi: input benar, input salah, data kosong, koneksi gagal |
| Pengujian multi-role (minggu 15) | `flutter test test/multi_role_test.dart` | **22/22 lulus** pada peran, persetujuan, dan KPI |
| Deploy web (Firebase Hosting) | Workflow `Deploy Web to Firebase Hosting` | **Berhasil**; https://bltdd-prioritas-6f007.web.app merespons 200 |
| Build Android | GitHub Actions `flutter build apk --debug` | **Berhasil**; belum dijalankan di perangkat |
| Video penjelasan | `npm run render` di `video/` | **Berhasil**; 6 menit 15 detik, 1920×1080 |

CI: [GitHub Actions](https://github.com/Bamsuti/BLT-DD-prioritas/actions) menjalankan
analyze, 174 test, build Web, dan build APK debug pada setiap push ke `main`.

### Cakupan 174 test otomatis

| Berkas test | Jumlah | Fokus |
|---|---|---|
| `test/layanan_memori_test.dart` | 32 | Aturan bisnis, bobot, validasi, jejak audit |
| `test/filter_calon_test.dart` | 39 | Logika filter, pencarian, dan pengurutan |
| `test/widget_test.dart` | 28 | Alur layar utama: login, data, penilaian, hasil |
| `test/multi_role_test.dart` | 22 | Peran, persetujuan beralasan, KPI, sebaran dusun |
| `test/alur_minggu13_test.dart` | 16 | Alur bisnis inti dan filter responsif |
| `test/pengujian_skenario_test.dart` | 13 | Empat kondisi pengujian Minggu 14 |
| `test/tautan_web_test.dart` | 7 | Konsistensi tautan website statis |
| `test/aliran_nilai_terakhir_test.dart` | 8 | Pengulangan nilai terakhir untuk pendengar baru (BUG-15) |
| `test/pesan_kesalahan_test.dart` | 5 | Penerjemahan kode galat ke Bahasa Indonesia |
| `test/beranda_muatan_test.dart` | 2 | Regresi Beranda macet di spinner (BUG-15) |
| `test/tata_letak_ponsel_test.dart` | 2 | Tata letak 390 piksel untuk tiap halaman |

Dokumentasi lengkap:

- **[docs/TEST_CASE.md](docs/TEST_CASE.md)** — 30 kasus uji dalam empat kondisi
  wajib, lengkap dengan langkah, hasil yang diharapkan, dan bukti test.
- **[docs/BUG_LOG.md](docs/BUG_LOG.md)** — 15 bug (P0/P1/P2) beserta langkah
  reproduksi dan perbaikannya.
- [docs/PENGUJIAN.md](docs/PENGUJIAN.md) — matriks skenario lengkap dari
  minggu 9 sampai minggu 15.

## Status verifikasi

| Area | Status |
|---|---|
| Kode inti, form, navigasi | Selesai, `flutter analyze` bersih |
| Test otomatis | **174/174 lulus** |
| Pengujian skenario (minggu 14) | 13/13 lulus pada empat kondisi; galat koneksi disimulasikan deterministik |
| Pemulihan galat (minggu 14) | Tombol "Coba Lagi" tersedia di Beranda, Data Calon, Penilaian, dan Hasil |
| Multi-role dan RBAC (minggu 15) | Tiga peran; 22 test lulus; aturan tiga lapis (antarmuka, layanan, Security Rules) |
| Dashboard Bisnis (minggu 15) | Empat KPI + sebaran per dusun, dihitung fungsi murni |
| Persetujuan beralasan (minggu 15) | Setujui/Tolak wajib menyertakan alasan minimal 5 karakter |
| Identitas visual | Lambang Desa Riam Berasap Jaya terpasang di web, Android, dan Play Store |
| Mode demo in-memory | Berfungsi, diuji otomatis, dan dipakai sebagai landasan simulasi galat |
| Build Web | Berhasil (`flutter build web --release`) |
| Deploy web | Firebase Hosting aktif di https://bltdd-prioritas-6f007.web.app |
| Katalog publik | `web/katalog.html` terbuka tanpa login (200) |
| Firebase Auth + Firestore | Auth dan Firestore aktif serta diuji nyata pada project `bltdd-prioritas-6f007` |
| Firestore rules | Ditulis ulang sesuai kode (peran, kepemilikan, snapshot, anti-eskalasi peran); belum diuji di Emulator Suite |
| CI GitHub Actions | Berjalan pada setiap push: analyze, 174 test, build Web, build APK debug |
| Build Android | APK debug berhasil dibangun; belum diuji di perangkat/emulator |
| Video penjelasan | Dirender 1 November 2026; 6:15, 1080p, delapan babak, narasi Edge TTS |
| Proposal UTS | PDF dengan persona, sembilan user story, kebutuhan Must/Should, user flow, sitemap, wireframe, dan rancangan Firestore |

## Roadmap

**Sudah selesai:**

1. ~~Cloud Firestore aktif dan rules terbit~~ — 24 November 2026 (database `(default)` di Jakarta).
2. ~~CRUD data calon dengan jejak audit~~ — Minggu 11.
3. ~~Alur bisnis inti, pencarian, dan filter responsif~~ — Minggu 12–13.
4. ~~Pengujian skenario, simulasi koneksi gagal, dan tombol pemulihan~~ — Minggu 14.
5. ~~Multi-role, persetujuan beralasan, Dashboard Bisnis, dan deploy~~ — Minggu 15.
6. ~~Publikasi di Firebase Hosting~~ — https://bltdd-prioritas-6f007.web.app

**Berikutnya:**

1. Menjalankan Security Rules di Emulator Suite supaya kasus penolakan bisa
   diulang otomatis, bukan diuji manual seperti sekarang.
2. Build dan uji APK di perangkat atau emulator Android sungguhan.
3. Menambahkan versi bobot ke dokumen `hasil_prioritas` supaya hasil lama
   tetap sah bila bobot berubah, sekaligus halaman riwayat per periode.
4. Validasi persona, bobot, subkriteria, dan formula bersama dosen dan
   petugas desa.
5. Menyiapkan peluncuran Google Play (build AAB) setelah ada akun Pengembang
   Google yang terverifikasi.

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
- [Dokumen test case (Minggu 14)](docs/TEST_CASE.md)
- [Bug log P0/P1/P2 (Minggu 14)](docs/BUG_LOG.md)
- [Panduan penggunaan aplikasi dan website](docs/PANDUAN_PENGGUNAAN.md)
- [Panduan rilis Android dan Google Play](docs/PANDUAN_ONLINE_DAN_GOOGLE_PLAY.md)
- [Laporan modul minggu 10 (BLT-DD)](docs/modul/modul-minggu-10-firestore-blt-dd-prioritas.docx) dan [minggu 11](docs/modul/modul-minggu-11-crud-edit-hapus.docx) — latihan sudah terisi
- [Panduan presentasi UTS](docs/PRESENTASI_UTS.md)
- [Roadmap](docs/ROADMAP.md)
- [Keterangan screenshot](docs/screenshots/README.md)
- [Video penjelasan (spesifikasi dan produksi)](docs/VIDEO.md)

---

Prototipe ini dibuat untuk keperluan akademik. Skor dan peringkat yang dihasilkan tidak boleh digunakan sebagai dasar keputusan penerima bantuan tanpa verifikasi dan musyawarah resmi.
