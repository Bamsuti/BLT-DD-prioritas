# Panduan Lengkap: Men.onlinekan BLT-DD Prioritas dan Rilis ke Google Play

> Panduan ini disusun untuk **Nabhan Miqdad Mubarok (23.01.55.0017)** sebagai
> Panduan ini disusun untuk **Nabhan Miqdad Mubarok (23.01.55.0017)**
> sebagai pembaca. Semua langkah **gratis** — tidak ada satu pun langkah yang meminta
> pembayaran. Rilis Google Play dilakukan melalui **akun Play Console milik
> dosen**, bukan akun pribadi.

---

## Bagian 1 — Ringkasan: dari mana kita sekarang ke mana tujuan kita

### 1.1 Alur proyek sejauh ini

| Pertemuan | Isi | Hasil yang sudah ada |
|---|---|---|
| Minggu 1 | Ide dan problem statement | Masalah: pengolahan data calon BLT-DD manual dengan spreadsheet |
| Minggu 2 | Analisis pengguna dan kebutuhan | Persona "Petugas Pengelola Data BLT-DD", 5 user story, K1–K5 (semua Must) |
| Minggu 3 | User flow, sitemap, daftar halaman | 5 halaman: Login, Beranda, Data Calon Penerima, Penilaian & Prioritas, Hasil Prioritas |
| Minggu 4 | Wireframe Figma | Prototipe klik + style guide (primer `#7A1C2E`) |
| Minggu 5 | Setup project & repository | Project Flutter + repo GitHub |
| Minggu 6–7 | Widget, layout, form, validasi, state | 5 halaman + form 7 kriteria |
| Minggu 9 | Firebase Authentication | Login email/password, sesi bertahan setelah refresh |
| **Minggu 10** | **Cloud Firestore** | **Tiga collection, Security Rules, Create & Read real-time** |
| **Minggu 11** | **CRUD lengkap** | **Update, Delete, dialog konfirmasi, aturan kepemilikan** |
| Pertemuan berikutnya | Rilis online | Build web + App Bundle, unggah ke Play Console dosen |

### 1.2 Fondasi yang sudah selesai

**Satu basis kode, dua platform.** Semua ditulis dalam Flutter, jadi aplikasi
Android dan situs web berasal dari kode yang sama. Tidak ada dua proyek
terpisah yang harus dijaga sinkron.

**Tiga collection di Cloud Firestore** (paket Spark, gratis):

| Collection | Document ID | Isi | Siapa yang boleh menulis |
|---|---|---|---|
| `users` | UID dari Firebase Auth | `uid`, `namaLengkap`, `email`, `role`, `createdAt` | Pembuat profilnya sendiri; `role` tidak bisa diubah dari klien |
| `calon_penerima` | `idSimulasi` (SIM-001 …) | `idSimulasi`, `namaLabel`, `dusun`, `catatan`, `c1`–`c7`, `dibuatOleh`, `diubahOleh`, `createdAt`, `updatedAt` | Pembuat data atau admin |
| `hasil_prioritas` | ID otomatis | snapshot peringkat SAW per periode | Dibuat sekali, tidak bisa diubah/dihapus |

**Aturan bisnis di satu fungsi.** `_pastikanBolehMengubah(data, uid, aksi)` di
`lib/services/layanan_firestore.dart` dipakai bersama oleh ubah dan hapus.
Pesan yang muncul ke pengguna jelas dan bahasa Indonesia.

**Website statis yang menyertai aplikasi.** `web/tentang.html`,
`web/kebijakan-privasi.html`, dan `web/hapus-akun.html` ikut ter-build bersama
aplikasi dan saling tertaut. Tautan di dalam aplikasi memakai tautan relatif
di peramban dan alamat absolut di Android, sehingga keduanya benar saat
diletakkan di sub-path hosting.

### 1.3 Yang menjadi PRONYA: aplikasi satu kesatuan

```
Flutter Project (blt_dd_prioritas)
│
├── lib/                  → satu basis kode untuk Android + Web
│   ├── main.dart
│   ├── config/firebase_config.dart   ← konfigurasi lewat --dart-define
│   ├── models/           → CalonPenerima, Pengguna, HasilPrioritas, Kriteria
│   ├── services/         → LayananData (kontrak), LayananFirestore, LayananMemori
│   ├── pages/            → login, beranda, data_calon, penilaian, hasil, app_shell
│   ├── utils/            → validasi, pesan_kesalahan, waktu, tautan_web
│   └── widgets/          → komponen tampilan bersama
│
├── web/                  → index.html + 3 halaman statis
├── android/              → konfigurasi Android (targetSdk 36)
├── firestore.rules       → aturan keamanan
├── firebase.json         → konfigurasi Firestore Rules + Hosting
└── .github/workflows/    → CI otomatis + deploy Firebase Hosting + penjaga keaktifan
```

Alur data satu arah dan mudah dibaca:

```
Widget (halaman/dialog)
      │  memanggil metode
      ▼
LayananData  ← kontrak, dipakai widget test memakai LayananMemori
      │
      ▼
LayananFirestore → Cloud Firestore (data asli,—cloud)
                    Firebase Auth (sesi)
```

---

## Bagian 2 — Apa yang sudah saya kerjakan, dan apa yang masih perlu Anda

| No. | Pekerjaan | Status | Perlu Anda? |
|---|---|---|---|
| 1 | Aplikasi Flutter dengan 5 halaman | ✅ Selesai | — |
| 2 | CRUD penuh di Firestore (tambah, tampil, ubah, hapus) | ✅ Selesai | — |
| 3 | Security Rules berbasis peran + kepemilikan | ✅ **Sudah dipublish** (28 Nov 2026) | — |
| 4 | Test otomatis | ✅ **62 test lulus** (Windows + Linux CI) | — |
| 5 | `flutter analyze` | ✅ No issues found | — |
| 6 | Build Web release | ✅ Berhasil | — |
| 7 | Build APK debug | ✅ Berhasil (lokal + CI) | — |
| 8 | Nama paket + targetSdk 36 untuk Play | ✅ Disiapkan | **Setujui dengan dosen** |
| 9 | 3 halaman statis (tentang, privasi, hapus akun) | ✅ Selesai & sudah diisi | Tinjau isi |
| 10 | Push branch ke GitHub + merge ke `main` | ✅ **Sudah** (CI hijau) | — |
| 11 | Situs online di Firebase Hosting | ✅ **Sudah online** (Firebase Auth + Cloud Firestore nyata) | — |
| 12 | Upload ke Google Play | ❌ Belum | **Dosen yang melakukan** |

> **Kabar baik per 28 November 2026:** situs sudah terbit dan berjalan di
> <https://bltdd-prioritas-6f007.web.app/> dalam mode **Firebase** (bukan
> mode demo), lengkap dengan tiga halaman website. Yang tersisa hanya bagian
> yang memang harus lewat akun dosen: persetujuan nama paket, keystore rilis,
> dan unggah AAB ke Google Play Console.

---

## Bagian 3 — Langkah manual yang wajib Anda kerjakan

### Langkah 1 — Periksa tiga halaman web (sudah diisi, tinggal dibaca)

Tiga berkas berikut **sudah saya isi** memakai Gmail Anda dan tanggal saat ini.
Cukup buka sekali untuk memastikan Anda setuju dengan isi dan formatnya.

| Berkas | Isi yang sudah terisi |
|---|---|
| `web/kebijakan-privasi.html` | Tanggal publikasi `28 November 2026`, kontak `mubaroknabhan@gmail.com` |
| `web/hapus-akun.html` | Kontak `mubaroknabhan@gmail.com`, batas pemrosesan `14 hari kerja` |
| `web/tentang.html` | Kontak `mubaroknabhan@gmail.com` |

Kalau ingin mengubahnya, buka dengan VS Code (atau Notepad), cari teksnya, lalu ganti.
Semua alamat email memakai tautan `mailto:` sehingga bisa diklik langsung.

> **Gunakan Gmail Anda sendiri: `mubaroknabhan@gmail.com`.** Gmail ini juga
> dipakai untuk:
> - menerima tautan atur ulang kata sandi dari Firebase Authentication,
> - masuk ke Firebase Console,
> - masuk ke GitHub,
> - dan (bila perlu) mendaftarkan email kontak di Google Play Console.
>
> Jangan menaruh email pribadi lain di dalam halaman publik.

### Langkah 2 — Publish Security Rules (✅ sudah selesai 28 November 2026)

Rules yang dipakai aplikasi sudah final di berkas `firestore.rules` dan **sudah
diterbitkan** ke project `bltdd-prioritas-6f007` pada 28 November 2026. Rules di
Console **sama persis** dengan berkas itu.

Kalau nanti Anda mengubah `firestore.rules`, terbitkan ulang dengan cara ini.

**Cara publish dengan CLI (dipakai untuk rules ini):**

```bash
npm install -g firebase-tools
firebase login                # masuk memakai Gmail Anda
cd blt_dd_prioritas
firebase deploy --only firestore:rules --project bltdd-prioritas-6f007
```

**Cara publish tanpa CLI (paling mudah):**

1. Buka <https://console.firebase.google.com> → pilih project **BLTDD Prioritas**
   (`bltdd-prioritas-6f007`).
2. Klik **Build → Firestore Database** → tab **Rules**.
3. Buka berkas `firestore.rules` di repository, salin seluruh isinya.
4. Tempel ke editor Rules di Console, lalu klik **Publish**.

### Langkah 3 — Peran setiap akun (✅ otomatis, tidak perlu manual)

Aplikasi membaca `role` dari dokumen `users/{uid}`.

1. **Saat akun masuk pertama kali**, aplikasi membuat dokumen profilnya sendiri
   dengan `role = 'petugas'`. Jadi **tidak ada langkah manual** untuk petugas biasa.
2. Untuk mengangkat seseorang jadi `admin`: Firebase Console → Authentication →
   Users → salin UID → Firestore Database → `users` → dokumen dengan UID itu →
   ubah field `role` menjadi `admin`.
3. Field `role` **tidak boleh** diubah dari aplikasi. Security Rules menolak
   permintaan naik privilege (sudah diuji: PATCH `role` → 403).

> Pada 28 November 2026 baru ada satu dokumen profil
> (`uji.rules.a@bltdd-prioritas.test`, role `petugas`). Empat akun lain di tab
> Authentication belum pernah masuk, jadi dokumen profilnya belum dibuat.
> Begitu salah satu masuk, profilnya otomatis terbentuk.

### Langkah 4 — Secret GitHub Actions dan push branch (✅ sudah selesai)

Aplikasi di Firebase Hosting dibangun dengan konfigurasi Firebase yang diambil dari
**secret**, bukan dari kode.

1. **Enam secret sudah dibuat** pada 9 November 2026:
   `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_MESSAGING_SENDER_ID`,
   `FIREBASE_PROJECT_ID`, `FIREBASE_AUTH_DOMAIN`, `FIREBASE_STORAGE_BUCKET`.

2. **Branch sudah di-push dan digabung ke `main`** pada 28 November 2026.
   CI *Flutter CI* dan *Deploy Web to Firebase Hosting* keduanya hijau, dan situs
   sudah terbit:

   | Halaman | Alamat |
   |---|---|
   | Aplikasi | <https://bltdd-prioritas-6f007.web.app/> |
   | Tentang | <https://bltdd-prioritas-6f007.web.app/tentang.html> |
   | Kebijakan Privasi | <https://bltdd-prioritas-6f007.web.app/kebijakan-privasi.html> |
   | Hapus Akun | <https://bltdd-prioritas-6f007.web.app/hapus-akun.html> |

3. Kalau Anda menambah perubahan dan mau menerbitkannya lagi:

```bash
cd blt_dd_prioritas
git add -A
git commit -m "deskripsi perubahan"
git push origin main
```

4. Buka tab **Actions** di GitHub. Workflow *Deploy Web to Firebase Hosting* berjalan
   otomatis. Kalau belum, klik **Run workflow** secara manual.

> **Penting:** kalau `<base href>` salah, situs akan tampil kosong. Workflow
> sudah memakai `--base-href /BLT-DD-prioritas/`. Jangan mengubahnya kecuali
> repository diganti nama.

### Langkah 5 — Setujui nama paket dengan dosen

`applicationId` saat ini `io.github.bamsuti.bltddprioritas`.

> **Nama paket tidak bisa diubah setelah aplikasi terbit di Google Play.**
> Tanyakan ke dosen dulu. Kalau perlu diganti, ubah **dua tempat** di
> `android/app/build.gradle.kts` (`appNamespace` dan `appApplicationId`), lalu
> pindahkan `MainActivity.kt` ke folder package yang sama.

### Langkah 6 — Buat keystore rilis (sekali seumur hidup)

```bash
cd blt_dd_prioritas/android
keytool -genkey -v -keystore blt-dd-prioritas.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias bltdd
```

Buat `android/key.properties`:

```properties
storePassword=<kata sandi keystore>
keyPassword=<kata sandi kunci>
keyAlias=bltdd
storeFile=blt-dd-prioritas.jks
```

> Simpan salinan `.jks` dan `key.properties` di tempat aman (Drive pribadi).
> Kalau hilang, Anda **tidak bisa** mengunggah versi pembaruan berikutnya karena
> sidik jari kunci harus sama. Kedua berkas ini sudah masuk `.gitignore`.

### Langkah 7 — Bangun App Bundle dan uji di ponsel

```bash
# Uji dulu versi release pada perangkat
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk

# Lalu buat berkas untuk Play
flutter build appbundle --release
```

Hasilnya: `build/app/outputs/bundle/release/app-release.aab`

### Langkah 8 — Unggah ke Play Console (dosen yang melakukan)

1. Dosen membuka <https://play.google.com/console> → **Create app**.
2. **App content** → isi tiap bagian:
   - *App access*: **All users**.
   - *Privacy policy*: tempel URL `https://bltdd-prioritas-6f007.web.app/kebijakan-privasi.html`.
   - *Content rating*: isi kuisioner dengan jujur.
   - *Target audience and content*: pilih **Education**, isi alasan singkat
     bahwa aplikasi adalah tugas mata kuliah.
3. **Release → Production → Create new release** → unggah `app-release.aab`.
4. Simpan sebagai **Draft**, lalu **Start rollout to Production**.
5. Tunggu peninjauan Google (biasanya beberapa hari).

---

## Bagian 4 — Kalau Anda ingin menjalankan langsung di HP sendiri

### 4.1 Menyalakan modePengembang di HP Android

1. **Pengaturan → Tentang ponsel** → tekan **Nomor build** 7 kali.
2. **Pengaturan → Sistem → Opsi pengembang** → nyalakan **Debugging USB**.
3. Sambungkan kabel USB → di layar HP pilih **Izinkan debug USB**.
4. Cek dari komputer:

```bash
adb devices
```

Kalau perangkat tidak muncul: ganti kabel USB ke kabel data (bukan kabel
charge saja), cabut-pasang lagi, dan tekan **Allow** pada layar HP.

### 4.2 Jalankan aplikasi

```bash
cd blt_dd_prioritas
flutter run --release
```

### 4.3 Kalau komputer belum punya Java

Android build butuh Java 17. Unduh **gratis** dari Microsoft OpenJDK, lalu:

```bash
export JAVA_HOME="C:/Users/ADVAN/.workbuddy-ai/jdk/jdk-17.0.13+11"
export PATH="$JAVA_HOME/bin:$PATH"
flutter doctor -v      # bagian "Android toolchain" harus centang hijau
```

### 4.4 Menjalankan versi web di HP

```bash
flutter build web --release
npx http-server build/web -p 8080 -c-1
```

Di HP pada WiFi yang sama, buka `http://<IPv4-PC>:8080`. Alamat IPv4 PC
dilihat dengan `ipconfig`.

---

## Bagian 5 — Kalau ada error

| Gejala | Penyebab | Solusi |
|---|---|---|
| Situs putih / kosong | `<base href>` salah, atau secret GitHub belum diisi | Periksa log workflow di tab Actions; pastikan `--base-href /BLT-DD-prioritas/` |
| `permission-denied` | Rules belum Publish, atau akun belum punya `role` | Publish `firestore.rules`; isi `role` di `users/{uid}` |
| `failed-precondition ... requires an index` | `where()` + `orderBy()` beda field | Hapus `orderBy()` dari query; urutkan di Dart dengan `.sort()` |
| Loading berputar terus | Database belum dibuat di Console | Build → Firestore Database → Create database |
| Halaman statis 404 | Workflow deploy Firebase Hosting belum selesai | Tunggu workflow selesai; periksa tab Actions |
| `Could not close incremental caches` | Path proyek memuat spasi + cache Kotlin inkremental | `flutter clean`, dan pastikan `kotlin.incremental=false` di `android/gradle.properties` |
| `plugin cloud_firestore requires a higher Android SDK version` | `minSdk` terlalu kecil | Pakai `minSdk = 24` (sudah diatur) |
| Login gagal padahal email benar | Domain situs belum terdaftar | Firebase Console → Authentication → Settings → Authorized domains → tambahkan domain |
| APK tidak bisa dipasang | `versionCode` sama dengan versi lama | Naikkan `appVersionCode` di `android/app/build.gradle.kts` |
| Halaman web masih versi lama | Service worker menyimpan versi lama | Buka jendela inkognito + hard reload (Ctrl+Shift+R) |

---

## Bagian 6 — Checklist akhir

**Sebelum pertemuan berikutnya**

- [x] Placeholder `[ISI: ...]` di ketiga halaman web sudah diganti (sudah saya isi: `mubaroknabhan@gmail.com`, 28 November 2026, 14 hari kerja)
- [x] `firestore.rules` di Console sama dengan berkas di repository (sudah dipublish 28 November 2026)
- [x] `role` tiap akun otomatis `petugas` saat profil dibuat; `admin` opsional lewat Console
- [x] Enam secret GitHub Actions sudah dibuat (9 November 2026)
- [x] Branch `minggu-11-pemulihan` sudah di-push, digabung ke `main`, dan workflow hijau
- [x] Situs https://bltdd-prioritas-6f007.web.app/ bisa dibuka dan berjalan dalam mode Firebase
- [x] `flutter analyze` → No issues found
- [x] `flutter test` → All tests passed (62 test, Windows dan Linux CI)
- [x] `flutter build web --release` berhasil
- [x] `flutter build apk --debug` berhasil (lokal + CI)
- [ ] `flutter build appbundle --release` berhasil
- [ ] Nama paket disetujui dosen
- [ ] Keystore dibuat dan salinannya tersimpan aman

**Saat pertemuan rilis**

- [ ] Dosen membuat app di Play Console
- [ ] Keystore dan `key.properties` diserahkan ke dosen
- [ ] `app-release.aab` diunggah ke Production
- [ ] Privacy policy tertaut
- [ ] Content rating dan target audience terisi
- [ ] Rollout dimulai

---

## Bagian 7 — Batasan yang perlu Anda akui saat presentasi

1. **Data seluruhnya simulasi.** Tidak ada NIK atau nama warga nyata. Hasil
   peringkat bukan keputusan resmi penerima bantuan.
2. **Aplikasi ini bukan aplikasi pemerintah** dan tidak berafiliasi dengan
   instansi mana pun. Label ini ada di aplikasi, di halaman web, dan di
   dokumen.
3. **Pengujian bernilai 62 test otomatis** ditambah 12 kasus penolakan yang
   diuji langsung ke Firestore. Belum ada uji lapangan dengan petugas desa
   nyata, dan belum ada uji di Emulator Suite.
4. **Pemetaan ERD berbeda dari RoomBook.** Collection `kriteria_bobot` tidak
   dipakai; bobot kriteria disimpan sebagai konstanta di
   `lib/models/kriteria.dart` supaya hanya ada satu sumber kebenaran.
5. **Rilis Play Store belum dilakukan** — langkah itu dilakukan pada pertemuan
   berikutnya melalui akun dosen.
6. **Aplikasi belum pernah dijalankan di ponsel fisik.** APK debug sudah
   berhasil dibangun di komputer dan di CI, tetapi belum ada perangkat Android
   yang terdeteksi lewat `adb devices`, jadi belum ada bukti sentuhan,
   keyboard, atau performa nyata di perangkat.
