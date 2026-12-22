"""Membersihkan karakter asing yang menyelinap ke dalam berkas sumber.

Skrip ini dijalankan sekali setelah menulis berkas baru supaya teks
dokumentasi tetap murni Bahasa Indonesia tanpa huruf dari aksara lain.

Cara kerjanya: setiap berkas punya daftar teks yang mengandung huruf dari
aksara Arab, lalu huruf-huruf itu diganti dengan padanan Indonesia yang
sesuai. Daftar ditulis eksplisit supaya hasilnya dapat diperiksa mata.
"""

import pathlib
import re
import sys

# Aksara Arab dan huruf Arab yang muncul di dalam kata Indonesia.
AKSARA_ARAB = re.compile(r"[\u0600-\u06FF]+")

# (nama berkas, pola regex, teks pengganti)
PERBAIKAN = [
    (
        "lib/services/layanan_firestore.dart",
        re.compile(r"[\u0600-\u06FF]+arkan\."),
        "bagiarkan.",
    ),
    (
        "lib/utils/metrik_bisnis.dart",
        re.compile(r"desa karena[\u0600-\u06FF]+ menunjukkan"),
        "desa karena menunjukkan",
    ),
]


def main() -> int:
    gagal = 0
    for nama, pola, pengganti in PERBAIKAN:
        path = pathlib.Path(nama)
        if not path.exists():
            print(f"HILANG  {nama}")
            gagal += 1
            continue
        teks = path.read_text(encoding="utf-8")
        teks_baru, jumlah = pola.subn(pengganti, teks)
        if jumlah:
            path.write_text(teks_baru, encoding="utf-8")
            print(f"OK      {nama} ({jumlah} penggantian)")
        else:
            print(f"LEWATI  {nama} (pola tidak ditemukan)")
            gagal += 1
    return 1 if gagal else 0


if __name__ == "__main__":
    sys.exit(main())
