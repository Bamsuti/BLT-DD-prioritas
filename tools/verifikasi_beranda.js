// Verifikasi perbaikan halaman Beranda di peramban sungguhan.
//
// Menguji dua hal sekaligus:
//   1. Beranda selesai memuat (tidak ada spinner yang menggantung);
//   2. tab "Hasil Prioritas" juga selesai memuat.
//
// Jalankan: node tools/verifikasi_beranda.js http://127.0.0.1:8099

const puppeteer = require('puppeteer-core');

const BASE = process.argv[2] || 'http://127.0.0.1:8099';
const CHROME =
  process.env.CHROME_PATH ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

const t0 = Date.now();
const stempel = () => `[${String(Date.now() - t0).padStart(6)} ms]`;

(async () => {
  const browser = await puppeteer.launch({
    executablePath: CHROME,
    headless: 'new',
    args: ['--no-sandbox', '--enable-unsafe-swiftshader'],
  });
  const page = await browser.newPage();
  await page.setViewport({ width: 1280, height: 800, deviceScaleFactor: 1 });

  async function klikSemantik(pola) {
    await page.waitForFunction(
      (pola) =>
        [...document.querySelectorAll('flt-semantics, button, [role="button"]')]
          .some((e) => (e.textContent || '').trim().includes(pola)),
      { timeout: 30000, polling: 250 },
      pola,
    );
    const target = await page.evaluateHandle((pola) => {
      const cari = [
        ...document.querySelectorAll('flt-semantics, button, [role="button"]'),
      ];
      const cocok = cari.filter((e) =>
        (e.textContent || '').trim().includes(pola),
      );
      return cocok.sort(
        (a, b) => (a.textContent || '').length - (b.textContent || '').length,
      )[0];
    }, pola);
    const el = target.asElement();
    if (!el) return false;
    const box = await el.boundingBox();
    if (!box) return false;
    await page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
    return true;
  }

  async function adaSpinner() {
    return page.evaluate(() => {
      // Lingkaran berputar pada Flutter Web tidak punya label teks, jadi
      // dideteksi lewat elemen semantik berlabel "loading".
      const cari = [
        ...document.querySelectorAll('flt-semantics, [role="progressbar"]'),
      ];
      return cari.some((e) => {
        const t = ((e.textContent || '') + ' ' + (e.getAttribute('aria-label') || ''))
          .toLowerCase();
        return t.includes('loading') || t.includes('memuat');
      });
    });
  }

  async function teksLayar() {
    return page.evaluate(() => {
      // Teks Flutter Web hidup di pohon semantik, bukan di innerText.
      const semantik = [...document.querySelectorAll('flt-semantics')]
        .map((e) => e.textContent || '')
        .join(' ');
      const isi = document.querySelector('flt-glass-pane') || document.body;
      return ((semantik || '') + ' ' + (isi.innerText || '')).replace(/\s+/g, ' ');
    });
  }

  await page.goto(`${BASE}/?semantics=1`, {
    waitUntil: 'networkidle2',
    timeout: 90000,
  });
  console.log(`${stempel()} halaman login siap`);

  await klikSemantik('Isi akun demo');
  await new Promise((r) => setTimeout(r, 1500));
  await klikSemantik('Masuk');
  console.log(`${stempel()} tombol Masuk diklik`);

  await new Promise((r) => setTimeout(r, 9000));

  const teks = await teksLayar();
  const berandaSiap =
    /Semua nilai sudah lengkap/.test(teks) &&
    /Snapshot periode/.test(teks) &&
    /Calon Simulasi/.test(teks);
  console.log(`${stempel()} Beranda selesai memuat : ${berandaSiap ? 'YA' : 'TIDAK'}`);
  console.log(`${stempel()} spinner masih ada       : ${await adaSpinner() ? 'YA' : 'TIDAK'}`);
  await page.screenshot({ path: 'build/verifikasi-beranda.png' });

  // Tab Hasil Prioritas.
  await klikSemantik('Hasil Prioritas');
  await new Promise((r) => setTimeout(r, 6000));
  const teksHasil = await teksLayar();
  const hasilSiap = /metode SAW/.test(teksHasil) && /Cara skor dihitung/.test(teksHasil);
  console.log(`${stempel()} Hasil Prioritas siap    : ${hasilSiap ? 'YA' : 'TIDAK'}`);
  console.log(`${stempel()} spinner masih ada       : ${await adaSpinner() ? 'YA' : 'TIDAK'}`);
  await page.screenshot({ path: 'build/verifikasi-hasil.png' });

  // Tab Data Calon Penerima.
  await klikSemantik('Data Calon Penerima');
  await new Promise((r) => setTimeout(r, 5000));
  const teksData = await teksLayar();
  const dataSiap = /Tambah calon/.test(teksData) && /Urutkan/.test(teksData);
  console.log(`${stempel()} Data Calon siap         : ${dataSiap ? 'YA' : 'TIDAK'}`);
  await page.screenshot({ path: 'build/verifikasi-data.png' });

  await browser.close();
})();
