// Lacak apa yang terjadi saat aplikasi live memuat Beranda.
//
// Versi ini mencatat SEMUA permintaan jaringan dan semua pesan console,
// supaya kelambatan bisa ditelusuri ke sumbernya (bundel Flutter, sesi
// Firebase Auth, atau bacaan Firestore).
//
// Jalankan: node tools/lacak_jaringan.js https://bltdd-prioritas-6f007.web.app

const puppeteer = require('puppeteer-core');

const BASE = process.argv[2] || 'https://bltdd-prioritas-6f007.web.app';
const CHROME =
  process.env.CHROME_PATH ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

(async () => {
  const browser = await puppeteer.launch({
    executablePath: CHROME,
    headless: 'new',
    args: ['--no-sandbox', '--enable-unsafe-swiftshader'],
  });
  const page = await browser.newPage();
  await page.setViewport({ width: 1280, height: 800, deviceScaleFactor: 1 });

  const t0 = Date.now();
  const waktu = () => String(Date.now() - t0).padStart(6) + ' ms';

  console.log('=== PERMINTAAN JARINGAN ===');
  page.on('request', (req) => {
    const u = req.url();
    if (u.startsWith('data:')) return;
    console.log(`[${waktu()}] REQ  ${req.method().padEnd(4)} ${u.slice(0, 130)}`);
  });
  page.on('response', (res) => {
    const u = res.url();
    if (u.startsWith('data:')) return;
    console.log(`[${waktu()}] RES  ${res.status()} ${u.slice(0, 130)}`);
  });
  page.on('requestfailed', (req) => {
    console.log(`[${waktu()}] GAGAL ${req.failure()?.errorText} ${req.url().slice(0, 110)}`);
  });

  console.log('\n=== KONSOL BROWSER ===');
  page.on('console', (msg) => {
    const t = msg.type();
    if (t === 'error' || t === 'warning') {
      console.log(`[${waktu()}] ${t.toUpperCase()}: ${msg.text().slice(0, 300)}`);
    }
  });
  page.on('pageerror', (err) => {
    console.log(`[${waktu()}] PAGE ERROR: ${String(err).slice(0, 300)}`);
  });

  await page.goto(BASE, { waitUntil: 'domcontentloaded', timeout: 90000 });
  await new Promise((r) => setTimeout(r, 4000));

  console.log('\n=== MENUJU LOGIN ===');
  await page.evaluate(() => {
    const cari = [...document.querySelectorAll('flt-semantics, button, [role="button"]')];
    const t = cari.find((e) => (e.textContent || '').includes('Isi akun demo'));
    if (t) t.click();
  });
  await new Promise((r) => setTimeout(r, 1500));
  await page.evaluate(() => {
    const cari = [...document.querySelectorAll('flt-semantics, button, [role="button"]')];
    const t = cari.find((e) => (e.textContent || '').trim() === 'Masuk');
    if (t) t.click();
  });

  console.log('\n=== MENUNGGU 30 DETIK SETELAH LOGIN ===');
  await new Promise((r) => setTimeout(r, 30000));

  const isi = await page.evaluate(() => {
    const p = document.querySelector('flt-glass-pane') || document.body;
    return (p.innerText || p.textContent || '').slice(0, 600);
  });
  console.log('\n=== ISI HALAMAN SAAT INI ===');
  console.log(isi);

  await browser.close();
})();
