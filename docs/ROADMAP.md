# Roadmap BLT-DD Prioritas

Status dibedakan antara artefak yang sudah diverifikasi dan pekerjaan yang masih terbuka.
Pembaruan terakhir: **28 November 2026**.

## Selesai dan terverifikasi

- [x] Model tujuh kriteria, bobot demo total 100%, dan rumus SAW.
- [x] Lima halaman: Login, Beranda, Data Calon, Penilaian, Hasil Prioritas.
- [x] CRUD calon dengan dialog form tujuh kriteria, validasi, dan konfirmasi hapus.
- [x] Navigasi responsif (`NavigationRail` ≥ 760 px, `NavigationBar` < 760 px).
- [x] Mode demo terpisah dari Firebase dengan label yang jelas.
- [x] Arsitektur berlapis: `LayananData` → `LayananFirestore` (nyata) dan `LayananMemori` (demo + test).
- [x] Firebase **Spark** aktif: project `bltdd-prioritas-6f007`, Email/Password, Cloud Firestore.
- [x] `firestore.rules` final berbasis peran + kepemilikan; rules **sudah dipublish** pada 28 November 2026 lewat `firebase deploy --only firestore:rules`; 12 kasus penolakan diuji langsung ke project nyata (403).
- [x] Snapshot `hasil_prioritas` per periode — 1 dokumen tersimpan, 5 entri peringkat.
- [x] Penyatuan aplikasi dan website: 3 halaman statis (tentang, privasi, hapus akun) tertaut dari layar login dan menu aplikasi.
- [x] Hapus akun dari aplikasi (re-authenticate → hapus profil → hapus akun) dengan penjelasan mode demo.
- [x] Identitas paket Android `io.github.bamsuti.bltddprioritas`, `targetSdk` 36, `minSdk` 24, jalur `key.properties` untuk rilis.
- [x] `flutter analyze` bersih dan **62 test otomatis lulus** (30 + 26 + 6).
- [x] Build Web release berhasil; **52 screenshot runtime** desktop/mobile termasuk tangkapan situs publik.
- [x] APK debug berhasil dibangun **lokal** dengan Microsoft OpenJDK 17 (28 November 2026) dan di GitHub Actions.
- [x] Branch `minggu-11-pemulihan` sudah di-push, digabung ke `main`, dan CI GitHub Actions hijau.
- [x] Situs **sudah online** di <https://bltdd-prioritas-6f007.web.app/> dan berjalan dalam mode Firebase (chip "Firebase"), bukan mode demo.
- [x] Placeholder `[ISI: ...]` sudah diganti: Gmail `mubaroknabhan@gmail.com`, tanggal 28 November 2026, batas pemrosesan 14 hari kerja.
- [x] Determinisme daftar calon diperbaiki: urutan diurutkan dari `idSimulasi` terkecil di mode demo dan mode Firebase, sehingga sama di Windows dan Linux (bug ditemukan lewat CI, tabel H di `docs/PENGUJIAN.md`).
- [x] Dokumentasi rancangan, Firebase, pengujian, panduan online + Google Play, panduan rilis Android, presentasi, dan roadmap.

## Berikutnya (butuh konfigurasi/keputusan)

- [ ] **Dapatkan persetujuan dosen** atas nama paket `io.github.bamsuti.bltddprioritas` (tidak dapat diubah setelah rilis pertama).
- [ ] **Buat keystore rilis** + `android/key.properties` (panduan ada di `docs/android/RILIS_ANDROID.md`).
- [ ] **Build AAB** `flutter build appbundle --release` dan unggah lewat akun Google Play Console milik dosen.
- [ ] **Instal dan jalankan APK** pada perangkat Android (belum ada perangkat yang terdeteksi lewat `adb devices`).
- [ ] **Naikkan `role`** menjadi `admin` untuk akun yang perlu, lewat Firebase Console (akun baru otomatis mendapat `petugas` saat masuk pertama kali).
- [ ] Uji `firestore.rules` di Firebase Emulator Suite (user tanpa role, role petugas, tulis `users`).
- [x] Verifikasi hasil GitHub Actions setelah push — hijau.
- [x] Publish `firestore.rules` di Firebase Console — selesai 28 November 2026.
- [x] Isi `role` tiap akun — otomatis saat profil dibuat, `admin` opsional lewat Console.
- [x] Push branch `minggu-11-pemulihan` ke GitHub dan gabungkan ke `main` — selesai.
- [x] Deploy web — selesai, <https://bltdd-prioritas-6f007.web.app/>.
- [x] Enam secret GitHub Actions sudah dibuat (9 November 2026).

## Pengembangan lanjutan

- [ ] Audit trail perubahan nilai (siap: `updatedAt` dan `diubahOleh` sudah tersimpan).
- [ ] Validasi persona, istilah, subkriteria, arah benefit/cost, dan bobot bersama dosen/petugas.
- [ ] Tambahkan pengujian aksesibilitas dan performa.
- [ ] Ekspor laporan (PDF/Excel) bila dibutuhkan.
- [ ] Verifikasi email (opsional) pada Firebase Authentication.

Tidak ada klaim Firebase aktif, Hosting ter-deploy, aplikasi berjalan di perangkat fisik, atau rilis Google Play Store berhasil sampai pekerjaan tersebut benar-benar dijalankan dan dicatat.
