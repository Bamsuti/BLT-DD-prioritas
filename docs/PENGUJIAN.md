# Matriks Pengujian

Dokumen ini mencatat pengujian yang **benar-benar dijalankan** dan yang belum. Status "Lulus" hanya diberikan bila perintah/perilaku sudah dieksekusi dan hasilnya teramati.

Seluruh pengujian fungsional dijalankan **mandiri oleh pembuat proyek**: test otomatis di mesin lokal, screenshot melalui Chrome headless, build APK lokal dengan JDK 17, dan build APK di GitHub Actions. Tidak ada skenario yang menunggu pengujian atau persetujuan petugas desa. Validasi lapangan persona dan bobot berada di luar lingkup pengujian UTS dan tidak dihitung sebagai skenario yang tertunda.

## Lingkungan pengujian

| Item | Nilai |
|---|---|
| OS | Windows 10.0.26200 (x64) |
| Flutter | 3.47.7 stable (revision abaf9c5237) |
| Dart | 3.13.5 |
| Perangkat uji Web | Chrome headless (puppeteer-core 25), viewport 1280×800 dan 390×844, DPR 2 |
| Uji live Pages | Chrome headless 1280×800 terhadap <https://bltdd-prioritas-6f007.web.app/>, 1 November 2026 |
| Android SDK | **Tersedia lokal** — platform 34 dan 36, build-tools 36 (dipasang 28 November 2026) |
| Java | **Tersedia lokal** — Microsoft OpenJDK 17.0.13+11 di `C:\Users\ADVAN\.workbuddy-ai\jdk\jdk-17.0.13+11` (gratis, lisensi Microsoft) |
| Perangkat Android | **Tidak ada** — `adb devices` kosong, tidak ada emulator/AVD terpasang |
| Project Firebase | `bltdd-prioritas-6f007` (paket Spark gratis, Authentication Email/Password aktif); konfigurasi disuntikkan saat build via `--dart-define` dan tidak disimpan di repo |
| Pelaksana uji | Pembuat proyek (mandiri), tanpa penguji eksternal atau petugas desa |

## Ringkasan hasil

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Analisis statis | `flutter analyze` | `No issues found!` (28 November 2026) |
| Test otomatis | `flutter test` | `00:11 +62: All tests passed!` (28 November 2026, Windows dan Linux CI) |
| Build Web release | `flutter build web --release` | `√ Built build\web` |
| Build Web mode dokumentasi | `flutter build web --release --dart-define=SCREENSHOT_MODE=true` | `√ Built build\web` (42,9 s) |
| Screenshot runtime | `tools/capture_screenshots.js` + tangkapan live Pages + tangkapan website | 51 PNG (7 halaman aplikasi × desktop/mobile, 3 halaman website × desktop/mobile, 1 menu aplikasi, SnackBar, hasil enam calon, 13 bukti mode demo, 1 Console, dan 9 bukti Firebase) |
| Uji masuk/daftar (minggu 9) | Chrome headless mengisi form login/daftar pada build Web biasa | 14/14 kasus sesuai harapan (tabel A1) |
| Uji mode Firebase nyata (minggu 9) | Chrome headless terhadap build Web dengan `--dart-define` Firebase | 9/9 kasus sesuai harapan (tabel A2); akun terdaftar diverifikasi di Console |
| Build Android | `flutter build apk --debug` (lokal, JDK 17) | Berhasil — `build\app\outputs\flutter-apk\app-debug.apk` (158 MB), 28 November 2026; belum dijalankan di perangkat |
| Build Android di CI | `flutter build apk --debug` di GitHub Actions | Berhasil (run #7) |
| CI | GitHub Actions run #7 | Semua langkah berhasil |
| Uji live Pages | Chrome headless ke demo publik | Form kosong ditolak per kolom; SnackBar "Data Calon Simulasi Enam (SIM-006) tersimpan." dan baris baru tampil; SIM-006 masuk peringkat hasil |
| Firebase Auth | `createUserWithEmailAndPassword`, `signInWithEmailAndPassword`, `authStateChanges()` | Diuji nyata terhadap project `bltdd-prioritas-6f007` (tabel A2) |
| Firebase Firestore | Layanan memori (`LayananMemori`) dan widget test | Kode selesai dan diuji (28 test aturan bisnis); 12 kasus penolakan Rules diuji langsung ke project nyata (tabel F) |
| Halaman website statis | Chrome headless ke `tentang.html`, `kebijakan-privasi.html`, `hapus-akun.html` | Ketiganya termuat 200 dan merender benar; tidak ada placeholder tersisa (tabel G) |

Contoh keluaran terminal yang tercatat:

```text
Analyzing blt_dd_prioritas...
No issues found! (ran in 36.5s)

00:11 +60: All tests passed!
```

## Matriks skenario

### A. Login dan autentikasi

| ID | Skenario | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|
| T-01 | Email dan kata sandi kosong | Pesan "Email wajib diisi." dan "Kata sandi wajib diisi." | **Lulus** | Test `Menolak email dan kata sandi kosong` |
| T-02 | Format email tidak valid | Pesan "Masukkan format email yang valid." | **Lulus** | Test `Menolak format email tidak valid` |
| T-03 | Kata sandi < 6 karakter | Pesan "Kata sandi minimal 6 karakter." | **Lulus** | Test `Menolak kata sandi kurang dari enam karakter` |
| T-04 | Kredensial demo salah | Tetap di Login + SnackBar pesan gagal | **Lulus** | Test `Menampilkan pesan ketika kredensial demo salah` |
| T-05 | Login demo benar | Beranda terbuka, sesi aktif | **Lulus** | Test `Login demo berhasil membuka Beranda` |
| T-06 | Logout | Sesi berakhir dan kembali ke Login | **Lulus** | Test `Keluar mengakhiri sesi dan kembali ke Login` |
| T-07 | Kredensial Firebase salah | Pesan error Firebase, tetap di Login | **Lulus** | A2 FB-7 — SnackBar "Email atau kata sandi tidak sesuai." dari kode `invalid-credential`; `26-firebase-kata-sandi-salah.png` |
| T-08 | Indikator loading saat login | Tombol menampilkan spinner dan nonaktif | **Belum diuji otomatis** | Terlihat di kode; perlu uji manual dengan latensi |

### A1. Tabel uji masuk, daftar, akun otomatis, dan lupa kata sandi (mode demo, 14 kasus)

Minggu 9 menambahkan alur pendaftaran akun dan cek status login melalui StreamBuilder; setelahnya halaman masuk/daftar ditata ulang (gradasi merah marun, kartu krem, tanpa kotak keterangan akun demo), masuk dengan email belum terdaftar membuat akun otomatis, dan tautan "Lupa kata sandi?" ditambahkan. Empat belas kasus berikut dijalankan langsung pada aplikasi Web hasil `flutter build web` (tanpa mode dokumentasi) melalui Chrome headless berukuran 1280×800: kolom diisi dan tombol ditekan seperti pengguna biasa dengan bantuan pohon semantik (`?semantics=1`), lalu setiap langkah disimpan sebagai tangkapan layar. Kasus yang sama juga ditutup oleh test otomatis.

| No | Kasus | Langkah | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| MD-1 | Halaman masuk tampil | Buka aplikasi | Kolom Email, Kata sandi, dan tombol Masuk tampil | **Lulus** | `01-login-desktop.png` |
| MD-2 | Kolom kosong ditolak | Tekan Masuk tanpa mengisi apa pun | Pesan "Email wajib diisi." dan "Kata sandi wajib diisi." | **Lulus** | Widget test `Menolak email dan kata sandi kosong`; `15-masuk-kolom-kosong.png` |
| MD-3 | Format email tidak valid | Email `bukan-email`, kata sandi 6 karakter | Pesan "Masukkan format email yang valid." | **Lulus** | Widget test `Menolak format email tidak valid`; `16-masuk-email-tidak-valid.png` |
| MD-4 | Beralih ke mode daftar | Tekan "Belum punya akun? Daftar" | Judul dan tombol berubah menjadi Daftar, kolom Ulangi kata sandi tampil | **Lulus** | `09-login-mode-daftar.png` |
| MD-5 | Daftar dengan email yang sudah dipakai | Mode daftar, email `petugas@blt-dd.local` | SnackBar "Email sudah terdaftar. Silakan masuk." | **Lulus (mode demo)** | Widget test `Daftar dengan email yang sudah dipakai ditolak`; `10-daftar-email-terpakai.png` |
| MD-6 | Ulangi kata sandi tidak sama | Mode daftar, kedua kata sandi berbeda | Pesan "Ulangi kata sandi tidak sama." dan pendaftaran ditolak | **Lulus** | Widget test `Mode daftar menolak ulangi kata sandi yang tidak sama`; `11-daftar-ulangi-tidak-sama.png` |
| MD-7 | Kata sandi salah saat masuk | Email demo, kata sandi salah | Tetap di halaman masuk, SnackBar pesan gagal | **Lulus** | `17-masuk-kata-sandi-salah.png` |
| MD-8 | Masuk berhasil | Email dan kata sandi demo benar | Beranda terbuka dengan sapaan petugas | **Lulus** | Widget test `Login demo berhasil membuka Beranda`; `12-login-berhasil-beranda.png` |
| MD-9 | Keluar dari sesi | Tekan Keluar di Beranda | Kembali ke halaman masuk | **Lulus** | Widget test `Keluar mengakhiri sesi dan kembali ke Login`; `14-keluar-kembali-masuk.png` |
| MD-10 | Daftar akun baru | Mode daftar, email baru yang valid | SnackBar "Akun berhasil dibuat. Selamat datang di BLT-DD Prioritas." dan langsung berada di Beranda | **Lulus (mode demo)** | Widget test `Daftar akun demo baru langsung membuka Beranda`; `13-daftar-baru-beranda.png` |
| MD-11 | Muat ulang halaman di mode demo | Tekan refresh pada browser saat sesi demo aktif | Kembali ke halaman masuk karena sesi demo tidak disimpan | **Lulus (perilaku terdokumentasi)** | `18-refresh-demo-kembali-masuk.png`; muatan ulang kedua memastikan form bersih |
| MD-12 | Masuk dengan email belum terdaftar | Mode masuk, email baru `petugas.otomatis@desa.id` + kata sandi | SnackBar "Email belum terdaftar, jadi akun dibuat otomatis…" dan langsung di Beranda; masuk ulang dengan email sama berhasil | **Lulus (mode demo)** | Widget test `Membuat akun otomatis saat masuk dengan email baru`; test backend `Masuk dengan email belum terdaftar membuat akun otomatis`; `27-akun-otomatis-beranda.png` |
| MD-13 | Tautan lupa kata sandi membuka dialog | Isi email di halaman masuk, tekan "Lupa kata sandi?" | Dialog terbuka dengan kolom email terisi dari halaman masuk | **Lulus** | Widget test `Lupa kata sandi membuka dialog dan menjelaskan mode demo`; `28-lupa-sandi-dialog.png` |
| MD-14 | Kirim tautan pada mode demo | Tekan Kirim pada dialog lupa kata sandi | Pesan jujur: mode demo tidak dapat mengirim email karena akun hanya tersimpan di memori | **Lulus (mode demo)** | Widget test yang sama; `29-lupa-sandi-demo-pesan.png` |

Catatan: MD-2 sampai MD-10 juga ditutup oleh test otomatis sehingga total test kini 31. Kasus MD-5, MD-10, MD-11, dan MD-12 diuji pada mode demo — akun pendaftaran disimpan di memori aplikasi. Padanannya pada mode Firebase nyata diuji pada tabel A2 di bawah. Seluruh 14 kasus diambil ulang setelah halaman masuk/daftar ditata ulang.

### A2. Tabel uji mode Firebase nyata (minggu 9, 9 kasus)

Setelah project `bltdd-prioritas-6f007` dibuat (paket Spark gratis) dan Authentication Email/Password diaktifkan, aplikasi dibangun ulang dengan konfigurasi Firebase nyata melalui `--dart-define` (apiKey, appId, messagingSenderId, projectId, authDomain, storageBucket — tidak disimpan di repo). Sembilan kasus berikut dijalankan pada build tersebut melalui Chrome headless 1280×800; pendaftaran, masuk, akun otomatis, dan lupa kata sandi benar-benar menyentuh server Firebase, dan bukti akun terdaftar diverifikasi di Firebase Console (Authentication → Users). Tujuh kasus pertama dijalankan pada minggu 9 dengan akun `petugas.desa.b@…`, lalu seluruh alur diulang setelah halaman ditata ulang memakai akun `petugas.desa.c@bltdd-prioritas.test` — screenshot 20–26 dan 30–32 berasal dari pengulangan tersebut.

| No | Kasus | Langkah | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| FB-1 | Halaman masuk mode Firebase | Buka aplikasi tanpa `SIMULASI_DEMO` | Chip "Firebase" tampil, halaman bergaya baru tanpa keterangan akun demo | **Lulus** | `20-firebase-halaman-masuk.png` |
| FB-2 | Daftar akun baru | Mode daftar, email baru + kata sandi | `createUserWithEmailAndPassword` sukses, SnackBar "Akun berhasil dibuat…", langsung di Beranda | **Lulus** | `21-firebase-daftar-baru-beranda.png`; akun terlihat di `19-firebase-console-users.png` |
| FB-3 | Sesi bertahan setelah muat ulang | Tekan refresh saat sesi aktif | `authStateChanges()` memulihkan sesi; tetap di Beranda tanpa login ulang | **Lulus** | `22-firebase-refresh-sesi-bertahan.png` |
| FB-4 | Keluar dari sesi | Tekan Keluar di Beranda | `signOut()` berjalan, kembali ke halaman masuk | **Lulus** | `23-firebase-keluar-kembali-masuk.png` |
| FB-5 | Masuk dengan akun terdaftar | Email + kata sandi benar | Beranda terbuka | **Lulus** | `24-firebase-masuk-kembali-beranda.png` |
| FB-6 | Daftar dengan email yang sudah terpakai | Mode daftar, email akun yang sudah ada | SnackBar "Email sudah terdaftar. Silakan masuk." (kode `email-already-in-use`) | **Lulus** | `25-firebase-daftar-email-terpakai.png` |
| FB-7 | Masuk dengan kata sandi salah | Email benar, kata sandi salah | SnackBar "Email atau kata sandi tidak sesuai." (kode `invalid-credential`) | **Lulus** | `26-firebase-kata-sandi-salah.png` |
| FB-8 | Masuk dengan email belum terdaftar | Mode masuk, email baru `petugas.otomatis@bltdd-prioritas.test` + kata sandi | `signInWithEmailAndPassword` gagal (`invalid-credential`) lalu `createUserWithEmailAndPassword` membuat akun; SnackBar "…akun dibuat otomatis…" dan langsung di Beranda | **Lulus** | Widget test `Membuat akun otomatis saat masuk dengan email baru`; `30-firebase-akun-otomatis-beranda.png` |
| FB-9 | Lupa kata sandi | Isi email, tekan "Lupa kata sandi?", tekan Kirim | `sendPasswordResetEmail` sukses; SnackBar "Tautan atur ulang kata sandi telah dikirim ke …" | **Lulus** | `31-firebase-lupa-sandi-dialog.png`; `32-firebase-lupa-sandi-terkirim.png` |

Catatan A2: saat tabel ini dibuat (minggu 9) Firestore belum aktif, sehingga isi Beranda pada mode Firebase masih memuat. Sejak 24 November 2026 Firestore aktif dan isi Beranda dibaca dari sana (lihat bagian F). Kasus FB-1 dan FB-3 memakai akun `petugas.desa.c@…` hasil pendaftaran FB-2; FB-8 membuat akun `petugas.otomatis@…` langsung dari halaman masuk tanpa mode daftar, membuktikan pembuatan akun otomatis di server nyata. Tangkapan layar Console (`19-firebase-console-users.png`) diambil pada 9 November 2026 langsung dari Authentication → Users sehingga menampilkan seluruh empat akun yang tersimpan di project, termasuk `petugas.desa.c@…` dan `petugas.otomatis@…` dari pengulangan terbaru.

### B. Data calon (CRUD dan validasi)

| ID | Skenario | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|
| T-09 | ID, nama, dusun kosong | Simpan ditolak dengan pesan per field | **Lulus** | Test `Form menolak data wajib yang kosong` |
| T-10 | ID simulasi duplikat | Pesan "ID simulasi sudah digunakan." | **Lulus** | Test `Form menolak ID simulasi duplikat` (widget) dan `ID simulasi duplikat ditolak` (backend) |
| T-11 | Tambah calon valid | Data tersimpan, SnackBar tampil, dan baris baru muncul di daftar | **Lulus** | Test `Tambah dan ubah calon tercermin pada daftar`; uji live Pages → `08-form-snackbar-desktop.png` |
| T-12 | Ubah calon | Nama/nilai berubah di daftar dan backend | **Lulus** | Test yang sama (assertion `Calon Simulasi A Revisi`) |
| T-13 | Batal hapus | Data tetap ada | **Lulus** | Test `Hapus dapat dibatalkan lalu dikonfirmasi` |
| T-14 | Konfirmasi hapus | Data terhapus dan empty state tampil setelah semua data dihapus | **Lulus** | Test yang sama; assertion `Belum ada data` dan `Klik "Tambah calon"` |
| T-15 | CRUD mode demo | Simpan, ubah, hapus konsisten di memori | **Lulus** | Test `CRUD calon tersimpan dan terhapus dari daftar` |
| T-16 | Nilai kriteria kosong | Validator menolak nilai null | **Tidak diuji langsung** | Dropdown selalu punya nilai awal 3; validator null tersedia di kode |
| T-17 | Perubahan nilai memengaruhi skor | Skor dihitung ulang (85,0 → 69,0 saat C1 = 1) | **Lulus** | Test `Nilai kriteria yang diubah memengaruhi skor` |
| T-18 | Penyimpanan gagal (I/O/aturan) | SnackBar pesan gagal, dialog tetap terbuka | **Belum diuji** | Butuh Firebase/kegagalan jaringan nyata |

### B1. Tabel uji formulir (8 kasus)

Formulir Data Calon memiliki 4 kolom teks (ID simulasi, nama, dusun, catatan opsional) dan 7 dropdown kriteria skala 1–5 — dua jenis input.

| No | Kasus | Input | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| F-1 | Kolom wajib kosong | Tekan Simpan tanpa mengisi apa pun | Tiga pesan per kolom: "ID simulasi wajib diisi.", "Nama calon wajib diisi.", "Dusun/kelompok wajib diisi."; data tidak tersimpan | **Lulus** | Test `Form menolak data wajib yang kosong`; uji live Pages → `07-form-validasi-desktop.png` |
| F-2 | ID simulasi duplikat | ID `SIM-001` | Pesan "ID simulasi sudah digunakan." dan simpan ditolak | **Lulus** | Test widget dan test backend |
| F-3 | Data valid | `SIM-006`, `Calon Simulasi Enam`, `Dusun Enam`, skor awal 3 | Dialog tertutup, SnackBar "Data … tersimpan.", baris baru tampil di daftar | **Lulus** | Test widget; uji live Pages → `08-form-snackbar-desktop.png` |
| F-4 | Ubah data | Ubah nama menjadi `Calon Simulasi A Revisi` | Daftar menampilkan nama baru; ID tidak berubah | **Lulus** | Test `Tambah dan ubah calon tercermin pada daftar` |
| F-5 | Batal hapus | Tekan Batal pada konfirmasi | Data tetap ada | **Lulus** | Test `Hapus dapat dibatalkan lalu dikonfirmasi` |
| F-6 | Konfirmasi hapus | Tekan Hapus pada konfirmasi | Data hilang dari daftar | **Lulus** | Test yang sama |
| F-7 | Empty state | Hapus seluruh calon | Tampil "Belum ada data" dan "Klik \"Tambah calon\" untuk memasukkan data pertama." | **Lulus** | Test yang sama; assertion teks empty state |
| F-8 | Nilai di luar 1–5 | Tidak tersedia pilihan di luar 1–5 | Tidak dapat dimasukkan karena dropdown; validator juga menolak nilai null | **Lulus secara konstruksi** | Dropdown 1–5 di form; validator null ada di kode dan tidak diuji langsung (T-16) |

Catatan: F-1, F-2, F-3, F-4, F-5, F-6, F-7 dijalankan melalui test otomatis; F-1 dan F-3 juga diverifikasi pada aplikasi live di Firebase Hosting. F-8 diverifikasi dari struktur input, bukan input manual di luar rentang.

### C. Perhitungan dan hasil

| ID | Skenario | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|
| T-19 | Tujuh kriteria dan total bobot | 7 kriteria, total 100% | **Lulus** | Test `Terdapat tujuh kriteria dengan total bobot 100 persen` |
| T-20 | Rentang skor | 0 ≤ skor ≤ 1 | **Lulus** | Test `Skor SAW berada pada rentang 0 sampai 1` |
| T-21 | Urutan ranking | Skor tertinggi di posisi pertama (85,0) | **Lulus** | Test `Ranking mengurutkan skor tertinggi ke terendah` |
| T-22 | Skor sama | Tie-break berdasarkan kode simulasi | **Lulus** | Test `Skor sama diurutkan berdasarkan kode simulasi` |
| T-23 | Serialisasi model | Tujuh nilai dan data utama tetap utuh | **Lulus** | Test `Serialisasi menyimpan tujuh kriteria dan data utama` |
| T-24 | Kontrak field Firestore | Field sesuai `docs/rancangan/DATABASE.md` | **Lulus** | Test `Nilai kontrak Firestore sesuai field yang didokumentasikan` |
| T-25 | Halaman hasil menampilkan peringkat | Peringkat 1–5 dengan skor 0–100 | **Lulus (visual)** | Screenshot `05-hasil-desktop.png` / `05-hasil-mobile.png` |

### D. Navigasi dan responsivitas

| ID | Skenario | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|
| T-26 | Navigasi empat menu (layar lebar) | `NavigationRail` tampil dan halaman berganti | **Lulus** | Test `NavigationRail tampil pada layar lebar dan berpindah halaman` |
| T-27 | Navigasi layar sempit | `NavigationBar` tampil dan Data Calon terbuka | **Lulus** | Test `NavigationBar tampil pada layar sempit` |
| T-28 | Breakpoint 760 px | Rail pada 1280 px, bar pada 420 px | **Lulus** | Dua test di atas + screenshot 390 px |
| T-29 | Render 7 halaman pada Web | Tidak blank, teks tidak terpotong | **Lulus (visual)** | 14 screenshot runtime, diperiksa satu per satu |

### E. Firebase dan deployment

| ID | Skenario | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|
| T-30 | Inisialisasi Firebase | Label "Mode Firebase" dan login Firebase | **Lulus (Auth)** | Project `bltdd-prioritas-6f007`; chip "Firebase" tampil (FB-1) dan alur masuk/daftar/sesi nyata lulus (A2 FB-1–FB-7) |
| T-31 | CRUD Firestore | Perubahan terlihat di Console | **Belum diuji** | Butuh project + role user |
| T-32 | Rules menolak user tanpa role | Permission denied | **Belum diuji** | Butuh Emulator Suite |
| T-33 | Rules menolak tulis `users` dari client | Permission denied | **Belum diuji** | Butuh Emulator Suite |
| T-34 | Firebase Hosting | URL publik dapat diakses | **Belum di-deploy** | Belum ada URL |
| T-35 | Build Android debug | APK terbentuk dan berjalan | **Lulus (build)** | APK debug berhasil dibangun **lokal** pada 28 November 2026 (158 MB) dan di GitHub Actions (run #7); belum diinstal/dijalankan di perangkat |
| T-36 | GitHub Actions | Analyze, test, build Web/APK hijau | **Lulus** | [Run #7](https://github.com/Bamsuti/BLT-DD-prioritas/actions/runs/40902045482) selesai dengan status success |

### F. Cloud Firestore dan CRUD (minggu 10–11, diuji langsung)

Diuji pada 24 November 2026 terhadap project `bltdd-prioritas-6f007` setelah database `(default)` dibuat dan aturan diterbitkan lewat `firebase deploy --only firestore:rules`.

| ID | Kasus | Cara uji | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| F-01 | Aplikasi menulis data awal | Login di Chrome, Beranda dibuka | 5 dokumen `SIM-001`–`SIM-005` tercipta dengan `c1`–`c7` dan `createdAt` bertipe timestamp | **Lulus** | `40-minggu10-beranda-firestore.png`; pemeriksaan isi lewat Firestore API |
| F-02 | Data bertahan setelah refresh | Tekan F5 | Sesi dipulihkan, sapaan dan daftar calon tetap tampil | **Lulus setelah perbaikan** | `41-minggu10-setelah-refresh.png`; semula gagal karena `initialize()` tidak memulihkan sesi |
| F-03 | Proses Prioritas menyimpan snapshot | Tekan tombol Proses Prioritas | 1 dokumen `hasil_prioritas`: periode `2026-11`, SAW, 5 calon, 5 entri peringkat | **Lulus** | `43-minggu10-hasil-snapshot.png`; peringkat 1 SIM-001 skor 77,0 |
| F-04 | Baca tanpa login | GET collection lewat API tanpa token | Ditolak | **Lulus** | 403 |
| F-05 | Role tidak bisa dinaikkan sendiri | PATCH `users/{uid}.role` menjadi admin | Ditolak | **Lulus** | 403 |
| F-06 | Menulis atas nama petugas lain | PATCH `calon_penerima` dengan `dibuatOleh` uid lain | Ditolak | **Lulus** | 403 |
| F-07 | Petugas lain mengubah data | PATCH `calon_penerima` milik akun pertama | Ditolak | **Lulus** | 403 |
| F-08 | Petugas lain menghapus data | DELETE `calon_penerima` milik akun pertama | Ditolak | **Lulus** | 403 |
| F-09 | Pemilik mengubah datanya | PATCH `catatan` oleh pemilik | Diterima | **Lulus** | 200 |
| F-10 | Snapshot diubah | PATCH dokumen `hasil_prioritas` | Ditolak | **Lulus** | 403 |
| F-11 | Snapshot dihapus | DELETE dokumen `hasil_prioritas` | Ditolak | **Lulus** | 403 |
| F-12 | Petugas membaca daftar calon | GET `calon_penerima` dengan token | Diterima | **Lulus** | 200 |

Ringkasan: 12 dari 12 kasus sesuai harapan.

### G. Penyatuan aplikasi dan website (minggu 11, 28 November 2026)

Diuji terhadap build Web lokal yang disajikan lewat server HTTP `127.0.0.1:8080`.

| ID | Kasus | Cara uji | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| G-01 | Halaman statis terbaca server | GET `tentang.html`, `kebijakan-privasi.html`, `hapus-akun.html` | HTTP 200 | **Lulus** | Ketiganya 200; `index.html` dan `main.dart.js` juga 200 |
| G-02 | Halaman statis ikut ter-build | `flutter build web --release` | Ketiganya ada di `build/web` | **Lulus** | Daftar keluaran build: `hapus-akun.html index.html kebijakan-privasi.html tentang.html` |
| G-03 | Tautan di halaman masuk | Buka halaman login | Tiga tautan tampil di kaki layar | **Lulus** | `01-login-desktop.png` — Tentang · Kebijakan Privasi · Hapus Akun |
| G-04 | Menu aplikasi | Klik tombol tiga titik | Menu "Tentang aplikasi" dan "Hapus akun" | **Lulus** | `09-aplikasi-menu.png` |
| G-05 | Alamat tautan web | Baca `lib/utils/tautan_web.dart` | Di web memakai `Uri.base.resolve` (sub-path hosting); di Android memakai URL absolut | **Lulus** | 3 test pada `test/tautan_web_test.dart` |
| G-06 | Placeholder terisi | Grep `[ISI:` pada folder `web/` | Tidak ada sisa | **Lulus** | Tidak ada hasil; alamat `mubaroknabhan@gmail.com` tampil di `08-website-hapus-akun-desktop.png` |
| G-07 | Hapus akun dari aplikasi | Menu → Hapus akun pada mode demo | Dialog menjelaskan mode demo, tidak menghapus data | **Lulus** | `test/tautan_web_test.dart` — "hapus akun pada mode demo dijelaskan, bukan dijalankan" |
| G-08 | Profil pengguna terhapus | `hapusProfilPengguna()` pada layanan memori dan Firestore | Profil hilang, data calon tidak ikut terhapus | **Lulus** | 2 test pada `test/layanan_memori_test.dart` |
| G-09 | Layout responsif | Tangkapan 1280×800 dan 390×844 | Rail di desktop, NavigationBar di mobile | **Lulus** | `02-beranda-desktop.png` dan `02-beranda-mobile.png` |

Ringkasan: 9 dari 9 kasus sesuai harapan.

### H. Cacah urutan daftar yang berbeda antar sistem operasi (28 November 2026)

Bug ditemukan sendiri ketika CI GitHub Actions berjalan di Linux, sementara test
lulus di Windows. Test-nya tidak salah — aplikasinya memang tidak deterministik.

| ID | Kasus | Cara uji | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| H-01 | Urutan daftar di Windows | `flutter test` di Windows 10 | SIM-001 tampil pertama, skor 77,0 terlihat | **Lulus** | Probe: `containingSIM001=1`, `text77_0=1` |
| H-02 | Urutan daftar di Linux | CI GitHub Actions (ubuntu-latest) | SIM-001 tampil pertama, skor 77,0 terlihat | **Gagal sebelum diperbaiki** | Probe: `containingSIM001=0`, `text77_0=0`; daftar tampil SIM-005 → SIM-004 → SIM-003 |
| H-03 | Akar masalah | Baca kode | Urutan tidak boleh bergantung pada resolusi jam sistem | **Teridentifikasi** | `LayananMemori` memakai `DateTime.now()` untuk tiap data contoh, lalu diurutkan `createdAt` DESC. Resolusi jam Windows ~milidetik sehingga beberapa baris punya waktu identik (urutan jatuh ke `idSimulasi` ASC), sedangkan Linux ~mikrodetik sehingga semua berbeda dan SIM-005 terbaca paling baru |
| H-04 | Perbaikan | Ubah kedua layanan | Urutan sama di semua platform, dan mode demo = mode Firebase | **Lulus** | `LayananMemori` memakai waktu dasar tetap; `LayananMemori` dan `LayananFirestore` sama-sama mengurutkan dari `idSimulasi` terkecil |
| H-05 | Regression test | `flutter test` | Urutan terkunci oleh test | **Lulus** | `test/layanan_memori_test.dart` — "daftar calon diurutkan dari ID simulasi terkecil" dan "waktu dibuat data contoh berurutan dan tetap" |
| H-06 | CI hijau | GitHub Actions setelah perbaikan | Semua test lulus, analyze bersih, build Web dan APK berhasil | **Lulus** | Commit `4afdd07`: `🎉 63 tests passed`, status success |

Ringkasan: 6 dari 6 kasus sesuai harapan setelah perbaikan.

Catatan: kasus ini memperlihatkan mengapa test yang sama bisa lulus di satu
sistem operasi dan gagal di sistem operasi lain. Testnya sendiri tidak salah,
dan tidak diperbaiki dengan melemahkan assertion. Aplikasinya yang diperbaiki
supaya daftar calon punya satu urutan deterministik di semua platform, lalu
sebuah regression test mengunci urutan itu.

## Cakupan test otomatis (62 test)

- `test/layanan_memori_test.dart` — 30 test: tujuh kriteria dan total bobot, batas nilai tiap kriteria (C2 = 15), nama field `c1`–`c7`, rentang skor, skor SIM-001 = 77,0, C2 = 15 menghasilkan tepat 100, isi `toMap` versus `toMapPerubahan`, bolak-balik `fromMap`, penolakan ID ganda, penolakan proses saat data kosong atau belum lengkap, urutan dan penambahan snapshot, `createdAt` tetap saat diubah, hapus tidak menghapus snapshot, penolakan ubah/hapus data milik petugas lain, data contoh tanpa pemilik tetap bisa dirapikan, profil hanya dibuat sekali, penghapusan profil pengguna, urutan daftar calon, waktu dibuat data contoh yang tetap, dan format periode.
- `test/widget_test.dart` — 26 test: validasi login, kredensial demo, pendaftaran akun, akun otomatis saat masuk, lupa kata sandi, logout, sapaan memakai nama profil, navigasi lebar/sempit, form kosong ditolak per kolom, format ID salah, ID ganda ditolak, tambah dan ubah calon, ID terkunci saat mengubah, batal dan lanjut pada dialog hapus, perubahan nilai mengubah skor, Proses Prioritas menyimpan snapshot, keadaan kosong halaman hasil, dan mode dokumentasi.
- `test/tautan_web_test.dart` — 6 test: nama berkas halaman selalu muncul di alamat, nama berkas harus sama dengan berkas di folder `web/`, alamat situs memakai basis Firebase Hosting, halaman login memuat tautan Tentang/Kebijakan Privasi/Hapus Akun, menu aplikasi menyediakan "Tentang aplikasi" dan "Hapus akun", dan hapus akun pada mode demo dijelaskan, bukan dijalankan.

Total: 30 + 26 + 6 = **62 test**, semuanya lulus di Windows (28 November 2026) dan di GitHub Actions Linux (`🎉 63 tests passed` masih mencakup satu file probe sementara yang sudah dihapus sesudahnya).

## Keterbatasan pengujian

- Widget test berjalan pada mesin uji Flutter, bukan perangkat fisik; gesture, keyboard, dan performa nyata belum diukur.
- Screenshot runtime berasal dari Chrome headless, bukan emulator Android.
- APK debug sudah berhasil dibangun **lokal** dengan JDK 17, tetapi **belum diinstal atau dijalankan pada perangkat** karena `adb devices` tidak menemukan perangkat Android dan tidak ada emulator/AVD terpasang pada mesin ini.
- Tidak ada pengujian aksesibilitas (screen reader), pengujian beban, atau pengujian keamanan dinamis.
- Pendaftaran akun pada mode demo tersimpan di memori dan hilang saat halaman dimuat ulang; padanannya pada Firebase nyata sudah diuji (A2). Reset kata sandi sudah berfungsi dan diuji pada mode Firebase (FB-9), sedangkan verifikasi email belum diterapkan.
- Firestore sudah aktif dan diuji langsung, tetapi aturan belum dijalankan di Emulator Suite sehingga kasus penolakan masih diuji manual lewat API. Hosting belum di-deploy.
- Halaman website statis sudah diuji pada server HTTP lokal **dan** pada Firebase Hosting live (seluruh halaman balas HTTP 200). Domain kustom belum diuji.
- Pengujian bersifat verifikasi fungsional mandiri, bukan validasi lapangan; tidak ada pengujian oleh petugas desa dan hasilnya tidak menunggu pengujian tersebut.

## Cara mengulang pengujian

```bash
flutter pub get
flutter analyze
flutter test

# Screenshot runtime
flutter build web --release --dart-define=SCREENSHOT_MODE=true
npx http-server build/web -p 8080
npm i puppeteer-core
CHROME_PATH="C:\Program Files\Google\Chrome\Application\chrome.exe" \
  node tools/capture_screenshots.js http://127.0.0.1:8080

# Build Android lokal (perlu JAVA_HOME menunjuk JDK 17)
export JAVA_HOME="/c/Users/ADVAN/.workbuddy-ai/jdk/jdk-17.0.13+11"
flutter build apk --debug
```
