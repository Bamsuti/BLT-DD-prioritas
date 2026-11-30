// Ambil screenshot halaman untuk memeriksa tampilan logo.
//
// Catatan: Chrome headless tidak pernah merender chrome browser (tab,
// address bar), sehingga favicon tidak ikut terekam. Skrip ini berguna untuk
// memeriksa tampilan isi halaman. Untuk memastikan favicon benar-benar
// terpakai, periksa lewat DevTools (tab Elements > <head>) atau ambil
// screenshot tab browser secara manual.
//
// Jalankan:
//   node tools/capture_tab_favicon.js http://127.0.0.1:8099 build/tab-check.png

const { execFileSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

const CHROME =
  process.env.CHROME_PATH ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

const url = process.argv[2] || 'http://127.0.0.1:8099';
const outArg = process.argv[3] || path.join('build', 'tab-check.png');
const out = path.isAbsolute(outArg) ? outArg : path.join(__dirname, '..', outArg);
const profile = path.join(
  os.tmpdir(),
  `chrome-favicon-${process.pid}`
);

fs.mkdirSync(path.dirname(out), { recursive: true });
fs.rmSync(profile, { recursive: true, force: true });

// Chrome gagal menulis screenshot ke path yang memuat spasi, jadi file
// sementara ditulis di folder temp (tanpa spasi) lalu disalin ke tujuan.
const tmpPng = path.join(os.tmpdir(), `tab-check-${process.pid}.png`);

// Mode "new" menampilkan tab browser sungguhan (dengan favicon dan judul).
// Tanpa ini Chrome headless hanya menampilkan area konten.
execFileSync(
  CHROME,
  [
    '--headless=new',
    '--disable-gpu',
    '--hide-scrollbars',
    '--no-first-run',
    '--no-default-browser-check',
    '--disable-extensions',
    '--force-device-scale-factor=2',
    '--window-size=900,420',
    `--user-data-dir=${profile}`,
    `--screenshot=${tmpPng}`,
    url,
  ],
  { stdio: 'pipe' }
);

fs.rmSync(profile, { recursive: true, force: true });
fs.copyFileSync(tmpPng, out);
fs.rmSync(tmpPng, { force: true });
console.log('Tersimpan:', out);
