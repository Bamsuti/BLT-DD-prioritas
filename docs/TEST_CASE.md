# Dokumen Test Case — BLT-DD Prioritas Riam Berasap Jaya

Dokumen ini menjadi bukti pengujian **Minggu 14 (Pengujian dan Bug)**. Setiap
kasus di bawah benar-benar dijalankan melalui `flutter test`, bukan sekadar
rencana. Hasil yang tercatat: **164 test lulus, 0 gagal**.

Aplikasi yang diuji: **BLT-DD Prioritas Desa Riam Berasap Jaya**, Kabupaten
Kayong Utara, Kalimantan Barat. Kode yang sama berjalan di Android dan Web.

## 1. Ruang lingkup

Pengujian dibagi ke empat kondisi wajib menurut materi Minggu 14:

| Kondisi | Arti | Jumlah kasus |
|---|---|---|
| **Kondisi 1** — input benar | Data diisi sesuai aturan, sistem harus menerima dan memproses | 6 |
| **Kondisi 2** — input salah | Data melanggar aturan, sistem harus menolak dengan pesan jelas | 6 |
| **Kondition 3** — data kosong | Tidak ada data sama sekali, sistem harus memberi petunjuk, bukan crash | 6 |
| **Kondisi 4** — koneksi gagal | Server tidak terjangkau, sistem harus memberi status galat + tombol pemulihan | 6 |

Tambahan Minggu 15 (Multi-Role, Deploy, Dokumentasi): 6 kasus keamanan peran
dan KPI, diletakkan di bagian E.

## 2. Lingkungan pengujian

| Item | Nilai |
|---|---|
| OS | Windows 10.0.26200 (x64) |
| Flutter | 3.47.7 stable |
| Dart | 3.13.5 |
| Uji otomatis | `flutter test` (widget test + unit test) |
| Analisis statis | `flutter analyze` → `No issues found!` |
| Backend uji | `LayananMemori` (in-memory) dengan sakelar simulasi galat |
| Backend produksi | Firebase Spark `bltdd-prioritas-6f007` (Auth + Firestore + Hosting) |
| Perangkat uji Web | Chrome headless, viewport 390×844 (ponsel) dan 1280×800 (desktop) |
| Tanggal eksekusi | 23 Desember 2026 |

## 3. Strategi simulasi koneksi gagal

Mematikan Wi-Fi sungguhan tidak bisa diulang konsisten, jadi kondisi
"koneksi gagal" disimulasikan secara deterministik di dalam
`LayananMemori`:

```dart
final layanan = LayananMemori(gagalMuat: true);   // baca data gagal
final layanan = LayananMemori(gagalTulis: true);  // simpan data gagal
layanan.aturSimulasiGagal(gagalMuat: false);      // jaringan pulih
```

Konsekuensinya: hasil test sama di setiap mesin dan di setiap kali test
dijalankan. Ini berbeda dari mencoba memutus jaringan sungguhan yang
perilakunya bisa berbeda antara Windows, Linux CI, dan jaringan kampus.

Galat disimulasikan memakai `KoneksiGagalException`, kelas khusus yang
memakai pesan berbahasa manusia, bukan `FirebaseException` yang pesannya
teknis.

## 4. A. Kondisi 1 — input benar

| ID | Kasus uji | Langkah | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| TC-01 | Login petugas dengan akun demo | Buka aplikasi, isi email `petugas@desa.id` dan kata sandi, tekan "Masuk" | Beranda terbuka, sesi aktif, data simulasi tampil | **Lulus** | `widget_test.dart` — "Login demo berhasil membuka Beranda" |
| TC-02 | Pendaftaran akun baru | Tekan "Daftar", isi nama lengkap, email, kata sandi, konfirmasi | Akun dibuat, nama lengkap tampil di Beranda | **Lulus** | `widget_test.dart` — "Pendaftaran membuat sesi" |
| TC-03 | Menambah calon penerima | Tab Data Calon → "Tambah calon", isi SIM-001 s/d SIM-006 lengkap | Data tersimpan, baris baru tampil di daftar | **Lulus** | `widget_test.dart` — "Data calon tambah lalu ubah calon tercermin pada daftar" |
| TC-04 | Mengubah nilai kriteria | Tab Data Calon → ubah nilai satu kriteria | Skor pada baris ikut berubah | **Lulus** | `widget_test.dart` — "Data calon nilai kriteria yang diubah memengaruhi skor" |
| TC-05 | Menjalankan proses prioritas | Tab Penilaian → "Proses Prioritas" | Snapshot tersimpan, halaman Hasil terbuka | **Lulus** | `widget_test.dart` — "Proses prioritas tombol proses menyimpan snapshot dan membuka hasil" |
| TC-06 | Memilih filter dan mengurutkan | Tab Data Calon → ubah filter status + urutan | Daftar berubah sesuai filter dan urutan | **Lulus** | `alur_minggu13_test.dart`, `filter_calon_test.dart` |

## 5. B. Kondisi 2 — input salah

| ID | Kasus uji | Langkah | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| TC-07 | Email dan kata sandi kosong | Tekan "Masuk" tanpa mengisi apa pun | Pesan "Email wajib diisi." dan "Kata sandi wajib diisi." | **Lulus** | `widget_test.dart` — "Menolak email dan kata sandi kosong" |
| TC-08 | Format email tidak valid | Isi email `bukan-email` | Pesan "Masukkan format email yang valid." | **Lulus** | `widget_test.dart` — "Menolak format email tidak valid" |
| TC-09 | Kata sandi terlalu pendek | Isi kata sandi `123` | Pesan "Kata sandi minimal 6 karakter." | **Lulus** | `widget_test.dart` — "Menolak kata sandi kurang dari enam karakter" |
| TC-10 | Format ID simulasi salah | Isi ID simulasi `ABC` | Pesan ID simulasi tidak valid, data tidak tersimpan | **Lulus** | `widget_test.dart` — "Data calon form menolak format ID simulasi yang salah" |
| TC-11 | ID simulasi duplikat | Tambahkan `SIM-001` dua kali | Pesan "ID SIM-001 sudah dipakai.", data kedua tidak masuk | **Lulus** | `widget_test.dart` — "Data calon form menolak ID simulasi duplikat lewat layanan" |
| TC-12 | Kredensial salah | Masukkan kata sandi yang salah | Tetap di halaman Login, SnackBar "Email atau kata sandi tidak sesuai." | **Lulus** | `pengujian_skenario_test.dart` — "Kondisi 2 — input salah login menolak kata sandi yang salah" |

## 6. C. Kondisi 3 — data kosong

| ID | Kasus uji | Langkah | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| TC-13 | Daftar calon kosong | Hapus semua calon, buka Data Calon | Tulisan "Belum ada data" + petunjuk menambah data | **Lulus** | `pengujian_skenario_test.dart` — "daftar kosong menjelaskan cara menambah data pertama" |
| TC-14 | Halaman hasil kosong | Hasil belum pernah dihitung | Tulisan "Belum ada hasil" + petunjuk menjalankan Proses Prioritas | **Lulus** | `pengujian_skenario_test.dart` — "halaman hasil kosong memberi petunjuk menjalankan proses" |
| TC-15 | Proses prioritas tanpa data | Daftar calon kosong → tekan Proses Prioritas | Tombol proses nonaktif (`onPressed == null`), tidak ada error | **Lulus** | `pengujian_skenario_test.dart` — "proses prioritas ditolak saat tidak ada data calon" |
| TC-16 | Dashboard tanpa data | Masuk dengan basis data kosong | Kartu KPI tampil nilai nol, bukan `NaN` atau kosong | **Lulus** | `multi_role_test.dart` — "KPI pada data kosong tidak menghasilkan NaN" |
| TC-17 | Permintaan persetujuan kosong | Admin membuka tab Persetujuan | Tulisan "Belum ada permintaan" | **Lulus** | `multi_role_test.dart` — alur tab admin |
| TC-18 | Calon tanpa nilai lengkap | Calon punya `null` pada satu kriteria | Tombol "Ajukan" tidak muncul, calon ditandai "nilai belum lengkap" | **Lulus** | `multi_role_test.dart` — "calon yang belum dinilai lengkap tidak bisa diajukan" |

## 7. D. Kondisi 4 — koneksi gagal

| ID | Kasus uji | Langkah | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|---|
| TC-19 | Gagal memuat data | `LayananMemori(gagalMuat: true)` | Panel menampilkan pesan galat, bukan layar putih kosong | **Lulus** | `pengujian_skenario_test.dart` — "gagal memuat menampilkan pesan dan tombol Coba Lagi" |
| TC-20 | Pemulihan lewat "Coba Lagi" | Tekan "Coba Lagi" → `aturSimulasiGagal(gagalMuat: false)` | Data muncul kembali, tombol galat hilang | **Lulus** | `pengujian_skenario_test.dart` — "tombol Coba Lagi memulihkan tampilan setelah jaringan kembali" |
| TC-21 | Gagal menulis | `LayananMemori(gagalTulis: true)` → simpan data | Pesan "Jaringan bermasalah, data belum tersimpan." | **Lulus** | `pengujian_skenario_test.dart` — "galat menulis memakai pesan yang menyebut cara mencoba lagi" |
| TC-22 | Data lama tetap utuh saat gagal tulis | Gagal simpan data baru | Data lama tetap tampil, data baru tidak masuk daftar | **Lulus** | `pengujian_skenario_test.dart` — "gagal menulis lewat antarmuka tidak menyimpan data" |
| TC-23 | Semua halaman punya pemulihan | Buka Data Calon, Penilaian, Hasil, Beranda saat gagal muat | Keempat halaman menampilkan tombol "Coba Lagi" | **Lulus** | `app_widgets.dart` (`PanelAliran`) + `tata_letak_ponsel_test.dart` |
| TC-24 | Pesan galat diterjemahkan | Panggil `pesanKesalahanFirestore` untuk `permission-denied` | Pesan berbahasa manusia, bukan kode teknis | **Lulus** | `pesan_kesalahan_test.dart` |

## 8. E. Minggu 15 — multi-role, RBAC, dan KPI

| ID | Kasus uji | Hasil yang diharapkan | Status | Bukti |
|---|---|---|---|---|
| TC-25 | Pemohon tidak melihat tab admin | Menu Dashboard Bisnis / Persetujuan / Kelola Peran tidak tampil | **Lulus** | `multi_role_test.dart` — "pemohon tidak melihat tab khusus admin" |
| TC-26 | Pemohon tidak bisa menyetujui | Lapisan layanan melempar `OperasiDitolakException` | **Lulus** | `multi_role_test.dart` — "pemohon tidak bisa menyetujui permintaan" |
| TC-27 | Alasan persetujuan wajib | Alasan < 5 karakter ditolak, alasan kosong ditolak | **Lulus** | `multi_role_test.dart` — "alasan kurang dari lima karakter ditolak", "alasan kosong ditolak walau pemanggil admin" |
| TC-28 | Admin bisa menyetujui | Permintaan berstatus `disetujui`, tercatat nama admin + alasan | **Lulus** | `multi_role_test.dart` — "admin bisa menyetujui dengan alasan yang sah" |
| TC-29 | Anti-eskalasi peran | Hanya admin yang bisa mengubah peran; peran tak dikenal ditolak | **Lulus** | `multi_role_test.dart` — "hanya admin yang bisa mengubah peran", "peran yang tidak dikenal ditolak" |
| TC-30 | Anti-eskalasi server | `firestore.rules` menolak pemohon yang menulis field `role` sendiri | **Lulus** | `firestore.rules` + `multi_role_test.dart` |

## 9. Ringkasan hasil eksekusi

```text
Analyzing blt_dd_prioritas...
No issues found! (ran in 51.6s)

00:15 +164: All tests passed!
```

Jumlah test per berkas:

| Berkas test | Jumlah test | Fokus |
|---|---|---|
| `widget_test.dart` | 28 | Alur antarmuka utama (login, data, penilaian, hasil) |
| `alur_minggu13_test.dart` | 16 | Pencarian dan filter responsif |
| `filter_calon_test.dart` | 39 | Logika filter, pencarian, dan pengurutan |
| `layanan_memori_test.dart` | 32 | Aturan bisnis lapisan layanan |
| `multi_role_test.dart` | 22 | Peran, persetujuan, KPI (Minggu 15) |
| `pengujian_skenario_test.dart` | 13 | Empat kondisi pengujian (Minggu 14) |
| `pesan_kesalahan_test.dart` | 5 | Penerjemahan kode galat |
| `tata_letak_ponsel_test.dart` | 2 | Tata letak layar 390 piksel (tiap berkas menguji banyak halaman) |
| `tautan_web_test.dart` | 7 | Konsistensi tautan website statis |
| **Total** | **164** | Semua lulus |

## 10. Kesimpulan

- Seluruh kasus pada empat kondisi wajib **lulus** dengan hasil deterministik.
- Tidak ada bug P0 maupun P1 yang masih terbuka pada saat dokumen ini ditulis
  (lihat `docs/BUG_LOG.md`).
- Pemulihan setelah koneksi gagal tersedia di setiap halaman yang membaca
  data, melalui tombol "Coba Lagi" dengan kunci `coba-lagi`.
- Skor KPI pada data kosong menghasilkan angka nol, bukan `NaN`, sehingga
  dashboard admin tidak pernah menampilkan angka yang tidak masuk akal.
