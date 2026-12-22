// Ambil tangkapan layar runtime aplikasi Flutter Web memakai puppeteer-core.
//
// Perbedaan penting dari tools/capture_screenshots_chrome.js:
//   Chrome headless biasa memiliki lebar jendela minimum 512 piksel, sehingga
//   tangkapan layar "390 piksel" hanya berisi potongan gambar 512 piksel.
//   Puppeteer memakai CDP Emulation.setDeviceMetricsOverride sehingga viewport
//   benar-benar 390 piksel CSS.
//
// Jalankan:
//   1. flutter build web --release --base-href=/ --dart-define=SCREENSHOT_MODE=true
//   2. cd build/web && python -m http.server 8099 --bind 127.0.0.1
//   3. npm install --no-save puppeteer-core
//   4. node tools/capture_screenshots.js http://127.0.0.1:8099
//
// SCREENSHOT_MODE hanya dipakai untuk dokumentasi: halaman dibuka langsung
// tanpa melewati login dan memakai data simulasi.

const puppeteer = require('puppeteer-core');
const path = require('path');
const fs = require('fs');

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
  { tag: '390px', width: 390, height: 844, dpr: 2 },
  { tag: '1440px', width: 1440, height: 900, dpr: 1 },
];

(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const browser = await puppeteer.launch({
    executablePath: CHROME,
    headless: 'new',
    args: ['--hide-scrollbars', '--no-sandbox', '--enable-unsafe-swiftshader'],
  });

  for (const vp of LEBAR) {
    const page = await browser.newPage();
    await page.setViewport({
      width: vp.width,
      height: vp.height,
      deviceScaleFactor: vp.dpr,
      isMobile: vp.dpr === 2,
      hasTouch: vp.dpr === 2,
    });
    for (const item of HALAMAN) {
      await page.goto(`${BASE}/?page=${item.n}`, {
        waitUntil: 'networkidle2',
        timeout: 60000,
      });
      // Tunggu font, gambar, dan animasi Flutter selesai agar teks tidak
      // terpotong dan lambang sudah tampil.
      await new Promise((resolve) => setTimeout(resolve, 4000));
      const name = `${String(item.n + 1).padStart(2, '0')}-${item.slug}-${vp.tag}.png`;
      await page.screenshot({ path: path.join(OUT, name) });
      console.log(`  ${name}  (${vp.width}x${vp.height} @${vp.dpr}x)`);
    }
    await page.close();
  }

  await browser.close();
  console.log(`Selesai. Tersimpan di ${OUT}`);
})();
