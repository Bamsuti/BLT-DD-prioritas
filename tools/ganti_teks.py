"""Mengganti potongan teks tertentu pada berkas sumber.

Dipakai untuk memperbaiki kalimat dokumentasi yang contiene kata asing tanpa
menyentuh kode. Setiap pengganti ditulis eksplisit supaya bisa diperiksa
sebelum dijalankan.
"""

import pathlib
import sys

# (nama berkas, potongan lama, potongan baru)
GANTILAN = [
    (
        "lib/pages/persetujuan_page.dart",
        "Alur yang Offered: pemohon mengajukan calon yang siap diproses, admin",
        "Alur kerja: pemohon mengajukan calon yang siap diproses, admin",
    ),
    (
        "lib/pages/dashboard_bisnis_page.dart",
        "saat rapat: saat rapat",
        "saat rapat",
    ),
]


def main() -> int:
    gagal = 0
    for nama, lama, baru in GANTILAN:
        path = pathlib.Path(nama)
        if not path.exists():
            print(f"HILANG  {nama}")
            gagal += 1
            continue
        teks = path.read_text(encoding="utf-8")
        if lama in teks:
            path.write_text(teks.replace(lama, baru), encoding="utf-8")
            print(f"OK      {nama}")
        else:
            print(f"LEWATI  {nama} (potongan tidak ditemukan)")
            gagal += 1
    return 1 if gagal else 0


if __name__ == "__main__":
    sys.exit(main())
