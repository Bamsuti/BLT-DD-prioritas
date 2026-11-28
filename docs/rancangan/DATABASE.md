# Rancangan Database (Cloud Firestore)

Dokumen ini menjelaskan bentuk data yang **benar-benar dipakai kode** setelah minggu 10 dan 11. Sebelumnya data calon disimpan dengan tujuh nilai bersarang di dalam map `scores`; sekarang tujuh nilai itu ditulis sebagai field datar `c1` sampai `c7`. Perubahannya bukan gaya-gayaan: Firestore tidak bisa mengurutkan atau menyaring berdasarkan field di dalam map, sedangkan `c1`–`c7` bisa dibaca apa adanya oleh aturan keamanan.

Ada tiga koleksi, tidak lebih:

| Koleksi | Isi | ID dokumen |
|---|---|---|
| `users` | profil petugas dan perannya | UID dari Firebase Authentication |
| `calon_penerima` | data calon simulasi + tujuh nilai kriteria | `idSimulasi`, misalnya `SIM-001` |
| `hasil_prioritas` | snapshot hasil perhitungan SAW | dibuat otomatis oleh Firestore |

## 1. `users/{uid}`

| Field | Jenis | Keterangan |
|---|---|---|
| `uid` | string | Sama dengan ID dokumen dan UID Auth |
| `namaLengkap` | string | Diisi saat daftar; kalau kosong dipakai bagian depan email |
| `email` | string | Email akun |
| `role` | string | `petugas` atau `admin` |
| `createdAt` | timestamp | Waktu server saat profil pertama dibuat |

Profil dibuat **sekali**, tepat setelah login berhasil. Kode memeriksa dulu apakah dokumen sudah ada; kalau sudah, tidak ditulis ulang. Ini penting karena kalau ditimpa setiap login, role `admin` yang diberikan manual lewat Console akan turun sendiri menjadi `petugas`.

## 2. `calon_penerima/{idSimulasi}`

| Field | Jenis | Keterangan |
|---|---|---|
| `idSimulasi` | string | Kode unik, format `SIM-001` |
| `namaLabel` | string | Nama samaran, 3–40 karakter |
| `dusun` | string | Dusun simulasi |
| `catatan` | string | Opsional, maksimal 200 karakter |
| `c1` | integer 1–5 | Penghasilan keluarga |
| `c2` | integer 1–15 | Jumlah tanggungan (skalanya beda sendiri) |
| `c3` | integer 1–5 | Kondisi dinding |
| `c4` | integer 1–5 | Kondisi lantai |
| `c5` | integer 1–5 | Akses air bersih |
| `c6` | integer 1–5 | Sumber penerangan |
| `c7` | integer 1–5 | Tabungan keluarga |
| `dibuatOleh` | string | UID petugas yang menginput |
| `diubahOleh` | string | UID petugas yang terakhir memperbaiki |
| `createdAt` | timestamp | Waktu server saat dibuat |
| `updatedAt` | timestamp | Waktu server saat diubah |

Kenapa ID dokumen memakai `idSimulasi`, bukan ID acak? Supaya penolakan ID ganda tidak perlu query tambahan. Cukup `runTransaction` membaca `calon_penerima/SIM-001`; kalau dokumennya sudah ada, penyimpanan dibatalkan. Dua petugas yang menekan simpan hampir bersamaan tetap hanya menghasilkan satu dokumen.

Nilai kriteria boleh kosong (`null`) kalau petugas mengisi bertahap, tetapi Proses Prioritas akan menolak selama masih ada yang kosong. Aturan Firestore hanya memeriksa rentang: `c2` antara 1–15, sisanya 1–5.

## 3. `hasil_prioritas/{idOtomatis}`

| Field | Jenis | Keterangan |
|---|---|---|
| `idHasil` | string | Sama dengan ID dokumen |
| `periode` | string | Bulan proses, format `2026-11` |
| `metode` | string | Selalu `SAW` |
| `jumlahCalon` | integer | Berapa calon yang ikut dihitung |
| `peringkat` | array map | Satu entri per calon, urut dari skor tertinggi |
| `diprosesOleh` | string | UID petugas yang menekan Proses Prioritas |
| `createdAt` | timestamp | Waktu server saat snapshot dibuat |

Satu entri di dalam `peringkat` berisi `peringkat`, `idSimulasi`, `namaLabel`, `dusun`, dan `skorAkhir`. Nama dan dusun sengaja **disalin** (denormalisasi) supaya halaman Hasil Prioritas cukup membaca satu dokumen, tidak perlu mengambil lima dokumen calon satu per satu.

Setiap kali Proses Prioritas ditekan, satu dokumen baru dibuat. Dokumen lama tidak ditimpa. Jadi kalau nilai seorang calon diperbaiki minggu depan, peringkat yang sudah dilaporkan bulan ini tetap seperti saat dilaporkan — itulah gunanya snapshot.

## Aturan akses (`firestore.rules`)

Ringkasnya:

- Membaca data operasional hanya boleh untuk pengguna yang sudah login **dan** punya profil `users/{uid}` dengan role `petugas` atau `admin`.
- Menambah calon: `dibuatOleh` wajib sama dengan UID yang sedang login.
- Mengubah calon: hanya pembuatnya atau admin, dan `dibuatOleh` serta `createdAt` tidak boleh ikut berubah.
- Menghapus calon: hanya pembuatnya atau admin. Inilah aturan kepemilikan minggu 11.
- `hasil_prioritas` boleh ditambah, tetapi **tidak boleh diubah atau dihapus siapa pun**. Snapshot yang bisa diedit bukan lagi bukti.
- `users` hanya bisa dibaca dan diubah oleh pemiliknya, dan role tidak bisa dinaikkan sendiri dari aplikasi.
- Semua koleksi lain ditolak.

## Relasi

Tidak ada join di Firestore, jadi hubungan antar koleksi disimpan sebagai field biasa:

- `calon_penerima.dibuatOleh` → `users/{uid}`
- `hasil_prioritas.diprosesOleh` → `users/{uid}`
- `hasil_prioritas.peringkat[].idSimulasi` → `calon_penerima/{idSimulasi}` (hanya sebagai jejak, bukan kunci asing yang dipaksakan)

## Yang sengaja belum dibuat

Tiga koleksi tambahan sempat direncanakan di proposal: `penilaian`, `kriteria_bobot`, dan `riwayat_proses`. Ketiganya belum dipakai karena bobot masih berupa konstanta di `lib/models/kriteria.dart` dan belum ada kebutuhan menyimpan versi bobot per periode. Kalau nanti bobot berubah dan hasil lama harus tetap sah, versi bobot perlu ditambahkan ke dokumen `hasil_prioritas` — bukan ke koleksi terpisah.

## Catatan keamanan

Jangan pernah menyimpan NIK, alamat rumah, atau nama warga sungguhan di koleksi ini. Semua isi sekarang adalah data sintetis untuk keperluan akademik. ID `SIM-001` bukan NIK dan tidak merujuk orang mana pun.
