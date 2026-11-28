# Panduan Rilis Android — BLT-DD Prioritas

Dokumen ini menyiapkan aplikasi agar **siap build** dan **siap diunggah** ke
Google Play. Rilis itu sendiri dilakukan pada **pertemuan berikutnya** melalui
akun Play Console milik **dosen mata kuliah**, bukan akun pribadi mahasiswa.

Semua langkah di sini memakai layanan **gratis**. Tidak ada satu pun langkah
yang meminta pembayaran.

---

## 1. Isi folder `android/`

| Berkas | Isi | Keterangan |
|---|---|---|
| `app/build.gradle.kts` | nama paket, versi, target SDK, konfigurasi penandatanganan | satu-satunya tempat nama paket ditulis |
| `app/src/main/AndroidManifest.xml` | label aplikasi, izin internet | label sudah diisi "BLT-DD Prioritas" |
| `app/src/main/kotlin/io/github/bamsuti/bltddprioritas/MainActivity.kt` | activity utama | package-nya **harus sama** dengan `namespace` |
| `key.properties` | kata sandi keystore rilis | **rahasia — jangan pernah di-commit** |

---

## 2. Keputusan yang harus disepakati dengan dosen SEBELUM rilis

| Item | Nilai sekarang | Catatan |
|---|---|---|
| `applicationId` | `io.github.bamsuti.bltddprioritas` | **hanya bisa diisi sekali.** Setelah aplikasi terbit, nama paket tidak bisa diubah. Pastikan dosen menyetujui nama ini. |
| `namespace` | `io.github.bamsuti.bltddprioritas` | harus sama dengan `applicationId` |
| `versionName` | `1.0.0` | versi yang dilihat pengguna |
| `versionCode` | `1` | harus **ditambah** setiap kali unggahan baru |
| `targetSdk` | `36` | syarat Google Play untuk aplikasi baru sejak 31 Agustus 2026 |
| `compileSdk` | `36` | harus >= targetSdk |
| `minSdk` | `23` | Android 6.0 ke atas |

> Kalau dosen meminta nama paket lain, ubah **dua tempat** di
> `android/app/build.gradle.kts` (`appNamespace` dan `appApplicationId`), lalu
> pindahkan berkas `MainActivity.kt` ke folder package yang sama, lalu ubah
> baris `package ...` di dalamnya. Lakukan ini **sebelum** rilis pertama.

---

## 3. Membuat keystore rilis (dilakukan sekali)

Keystore adalah berkas penandatanganan aplikasi. Siapa pun yang punya berkas
ini bisa membuat rilis yang dianggap berasal dari Anda.

```bash
cd android
keytool -genkey -v -keystore blt-dd-prioritas.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias bltdd
```

Buat file `android/key.properties` (berisi rahasia — sudah masuk `.gitignore`):

```properties
storePassword=<kata sandi keystore>
keyPassword=<kata sandi kunci>
keyAlias=bltdd
storeFile=blt-dd-prioritas.jks
```

Simpan salinan `blt-dd-prioritas.jks` dan `key.properties` di tempat aman
(cloud drive pribadi). **Kalau hilang, Anda tidak bisa mengunggah versi
perPDATE berikutnya** karena sidik jari kunci harus sama.

---

## 4. Build APK untuk diuji

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Berkas hasil: `build/app/outputs/flutter-apk/app-release.apk`

Uji di perangkat:

```bash
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Atau salin `.apk` ke ponsel dan buka lewat file manager (aktifkan
"Pasang aplikasi dari sumber tidak dikenal").

---

## 5. Build App Bundle untuk Google Play

Google Play menerima format **Android App Bundle (.aab)**, bukan APK:

```bash
flutter build appbundle --release
```

Berkas hasil: `build/app/outputs/bundle/release/app-release.aab`

---

## 6. Menjalankan di perangkat yang sedang terhubung (opsional)

### Kalau ponsel bertipe USB

1. Di ponsel: **Pengaturan → Tentang ponsel** → tekan **Nomor build** 7 kali
   sampai muncul "Mode pengembang aktif".
2. **Pengaturan → Sistem → Opsi pengembang** → nyalakan **Debugging USB** (*USB debugging*).
3. Sambungkan kabel USB, lalu di layar ponsel pilih **Izinkan debug USB**.
4. Di komputer, periksa:

```bash
adb devices          # daftar perangkat yang terdeteksi
flutter devices      # daftar perangkat yang dikenali Flutter
```

5. Jalankan:

```bash
flutter run --release    # atau: flutter run -d <id-perangkat>
```

### Kalau belum ada Java di komputer

Flutter butuh Java 17 untuk membangun Android. Unduh **gratis** dari
Microsoft OpenJDK, lalu set `JAVA_HOME`:

```bash
export JAVA_HOME="C:/Users/ADVAN/.workbuddy-ai/jdk/jdk-17.0.13+11"
export PATH="$JAVA_HOME/bin:$PATH"
flutter doctor -v      # bagian "Android toolchain" harus centang hijau
```

---

## 7. Menjalankan aplikasi di mode Firebase (bukan demo)

Secara bawaan aplikasi berjalan dalam **mode demo**: data disimpan di memori
dan hilang saat aplikasi dimuat ulang. Agar terhubung ke Firebase, konfigurasi
diberikan lewat `--dart-define`:

```bash
flutter run \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=FIREBASE_AUTH_DOMAIN=... \
  --dart-define=FIREBASE_STORAGE_BUCKET=...
```

Nilai-nilai ini diambil dari:
**Firebase Console → Project settings → General → Your apps → SDK setup and
configuration → Web (pilih yang berikon `<>`)**.

> Nilai tersebut **tidak boleh** ditulis di dalam kode dan **tidak boleh**
> di-commit. Untuk CI, simpan sebagai *secret* di
> **Settings → Secrets and variables → Actions** pada repository GitHub.

---

## 8. Checklist sebelum mengunggah

- [ ] `flutter analyze` → *No issues found*
- [ ] `flutter test` → *All tests passed*
- [ ] `flutter build appbundle --release` berhasil
- [ ] `android/key.properties` ada **dan tidak** ter-commit (`git status` bersih)
- [ ] Nama paket (`applicationId`) sudah disepakati dosen
- [ ] `versionCode` sudah dinaikkan bila ini unggahan kedua
- [ ] Tangkapan layar Toko: logo 512×512, cuplikan minimal 2, deskripsi,
      kebijakan privasi tertaut
- [ ] KontakPolicies: email Gmail untuk umpan balik pengguna terisi
- [ ] Content rating: kuisioner diisi jujur — aplikasi ini prototipe/demo,
      jadi pilih kategori yang paling sesuai
- [ ] Target audience & content: pilih **Education** dan isi alasan singkat
      bahwa aplikasi adalah tugas mata kuliah, bukan aplikasi layanan publik
- [ ] Firebase Authentication: Email/Password **aktif**
- [ ] Firestore: Security Rules sudah **Publish** (bukan draf)
- [ ] **Jangan** menggunakan `allow read, write: if true;` — data bisa dibaca
      siapa saja

---

## 9. Upload ke Play Console (dilakukan dosen)

1. Dosen membuka **play.google.com/console** → **Create app**.
2. **App content** → isi setiap bagian satu per satu.
3. **Release → Production → Create new release** → unggah `app-release.aab`.
4. **Target audience and content** → pilih Education, isi alasan.
5. **Content rating** → isi questionnaire.
6. **App access** → **All users** (atau batasi dengan akun uji bila perlu).
7. Simpan sebagai **Draft**, lalu tekan **Start rollout to Production**.
8. Peninjauan Google bisa memakan **beberapa hari**. Rilis biasanya baru
   tayang setelah disetujui.

---

## 10. Yang TIDAK dilakukan di tahap ini

- Tidak membuat keystore secara otomatis.
- Tidak mengunggah apa pun ke Play Console.
- Tidak memakai layanan berbayar (Blaze), Cloud Functions, atau OTP telepon.
- Tidak mengubah `applicationId` yang sudah terbit.
