// Ambil tangkapan layar runtime aplikasi Flutter Web memakai Chrome headless.
//
// Versi ini tidak memakai puppeteer-core supaya tidak perlu memasang paket
// npm tambahan. Chrome headless sudah bisa menulis PNG dengan --screenshot.
//
// Jalankan:
//   1. flutter build web --release --base-href=/ --dart-define=SCREENSHOT_MODE=true
//   2. cd build/web && python -m http.server 8099 --bind 127.0.0.1
//   3. node tools/capture_screenshots_chrome.js http://127.0.0.1:8099
//
// SCREENSHOT_MODE hanya dipakai untuk dokumentasi: halaman dibuka langsung
// tanpa melewati login dan memakai data simulasi.

const { execFileSync } = require('child_process');
const fs = require('fs');
const path = require('path');
const os = require('os');

const ROOT = path.join(__dirname, '..');
const BASE = process.argv[2] || 'http://127.0.0.1:8099';
const OUT = process.argv[3]
  ? path.resolve(process.argv[3])
  : path.join(ROOT, 'docs', 'screenshots', 'minggu-13');
const CHROME =
  process.env.CHROME_PATH ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

// Mode dokumentasi: 0 = login, 1 = beranda, 2 = data calon, 3 = penilaian,
// 4 = hasil, 5 = dialog tambah, 6 = dialog tambah dengan validasi tampil.
const HALAMAN = [
  { n: 0, slug: 'login' },
  { n: 1, slug: 'beranda' },
  { n: 2, slug: 'data-calon' },
  { n: 3, slug: 'penilaian' },
  { n: 4, slug: 'hasil-prioritas' },
  { n: 5, slug: 'form-tambah' },
  { n: 6, slug: 'form-validasi' },
];

// Dua lebar yang diminta modul Minggu 13: ponsel 390 px dan desktop 1440 px.
const LEBAR = [
  { tag: '390px', width: 390, height: 844 },
  { tag: '1440px', width: 1440, height: 900 },
];

fs.mkdirSync(OUT, { recursive: true });

// Chrome menulis berkas ke path Windows, jadi path harus pakai backslash.
function winPath(p) {
  return path.resolve(p).replace(/\//g, '\\');
}

let total = 0;
for (const vp of LEBAR) {
  for (const item of HALAMAN) {
    const nama = `${String(item.n + 1).padStart(2, '0')}-${item.slug}-${vp.tag}.png`;
    const dest = path.join(OUT, nama);
    const tmp = path.join(os.tmpdir(), `bltdd-shot-${process.pid}-${total}.png`);
    execFileSync(
      CHROME,
      [
        '--headless=new',
        '--disable-gpu',
        '--hide-scrollbars',
        '--force-device-scale-factor=1',
        `--window-size=${vp.width},${vp.height}`,
        '--virtual-time-budget=12000',
        `--screenshot=${winPath(tmp)}`,
        `${BASE}/?page=${item.n}`,
      ],
      { stdio: 'pipe' }
    );
    fs.copyFileSync(tmp, dest);
    fs.unlinkSync(tmp);
    console.log(`  ${nama}  (${vp.width}x${vp.height})`);
    total++;
  }
}
console.log(`Selesai. ${total} berkas tersimpan di ${OUT}`);
