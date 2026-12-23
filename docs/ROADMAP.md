# Roadmap BLT-DD Prioritas

Status dibedakan antara artefak yang sudah diverifikasi dan pekerjaan yang masih terbuka.
Pembaruan terakhir: **23 Desember 2026** (Minggu 14–15 selesai).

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
- [x] **Minggu 12** — alur bisnis inti dari masuk sampai peringkat, ditulis sebagai test otomatis `test/alur_minggu13_test.dart`.
- [x] **Minggu 13** — pencarian pada empat field (nama/label, dusun, catatan, ID simulasi), filter status berjumlah, pengurutan daftar sebagai pilihan pengguna, dan keadaan kosong yang membedakan "belum ada data" dari "tidak ada yang cocok". Fungsi semuanya murni di `lib/utils/filter_calon.dart` dan diuji dengan 39 unit test.
- [x] **Minggu 14** — lapisan ketahanan: `KoneksiGagalException`, simulasi galat deterministik lewat `LayananMemori(gagalMuat/gagalTulis)`, widget `PanelAliran` dengan tombol "Coba Lagi" di semua halaman pembaca data, `docs/TEST_CASE.md` (30 kasus dalam 4 kondisi), dan `docs/BUG_LOG.md` (15 bug P0/P1/P2, seluruhnya ditutup).
- [x] **Minggu 15** — multi-role (Pemohon, Petugas, Admin Desa), RBAC tiga lapis (antarmuka, lapisan layanan, `firestore.rules` anti-eskalasi), persetujuan wajib beralasan minimal 5 karakter, Dashboard Bisnis dengan empat KPI dan sebaran per dusun, penerbitan di Firebase Hosting, dan dokumentasi lengkap.
- [x] `flutter analyze` bersih dan **174 test otomatis lulus**.
- [x] Build **AAB** rilis berhasil dibangun lokal dengan Microsoft OpenJDK 17 (23 Desember 2026) — `build/app/outputs/bundle/release/app-release.aab` (52,1 MB).
- [x] Deploy ulang Firebase Hosting pada 23 Desember 2026 — situs sudah memuat versi multi-role dan identitas visual Riam Berasap Jaya.
- [x] Laporan project lengkap Minggu 1–15 di `docs/LAPORAN_PROJECT.md`.
- [x] Modul Minggu 13 sudah diisi: identitas, checklist, 6 kasus uji dengan hasil nyata, rubrik nilai mandiri, dan refleksi.
- [x] Dokumentasi rancangan, Firebase, pengujian, panduan online + Google Play, panduan rilis Android, presentasi, dan roadmap.

## Berikutnya (butuh konfigurasi/keputusan)

- [ ] **Dapatkan persetujuan dosen** atas nama paket `io.github.bamsuti.bltddprioritas` (tidak dapat diubah setelah rilis pertama).
- [ ] **Buat keystore rilis** + `android/key.properties` (panduan ada di `docs/android/RILIS_ANDROID.md`).
- [x] **Build AAB** `flutter build appbundle --release` — berhasil 23 Desember 2026 (52,1 MB)./upload lewat akun Google Play Console milik dosen masih menunggu.
- [ ] **Instal dan jalankan APK** pada perangkat Android (belum ada perangkat yang terdeteksi lewat `adb devices`).
- [ ] **Naikkan `role`** menjadi `admin` untuk akun yang perlu, lewat Firebase Console (akun baru otomatis mendapat `pemohon` saat masuk pertama kali). Care: peran awal hanya boleh `pemohon` atau `petugas` — aturan `firestore.rules` menolak peran `admin` saat pendaftaran demi mencegah eskalasi.
- [ ] Validasi bobot, skala, dan arah benefit/cost bersama dosen dan petugas desa.
- [ ] Menambahkan versi bobot pada dokumen `hasil_prioritas` supaya hasil lama tetap sah bila bobot berubah.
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
