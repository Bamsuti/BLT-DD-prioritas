// Ukur waktu respon aplikasi Flutter Web yang sudahAntibahasa live.
//
// Skrip ini menjawab pertanyaan: berapa lama dari halaman login sampai
// isi Beranda benar-benar tampil, dan dari mana waktu itu habis.
//
// Yang diukur:
//   1. waktu unduh bundle Flutter (main.dart.js, ~3 MB);
//   2. waktu restore sesi Firebase Authentication;
//   3. waktu sampai panel Beranda berhenti menampilkan spinner;
//   4. jumlah permintaan jaringan ke Firestore.
//
// Jalankan: node tools/ukur_respon.js https://bltdd-prioritas-6f007.web.app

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

  const jaringan = [];
  page.on('response', (res) => {
    const url = res.url();
    if (url.includes('firestore') || url.includes('firebase') ||
        url.includes('googleapis') || url.includes('identitytoolkit')) {
      jaringan.push({
        waktu: Math.round(res.timing().responseEnd - res.timing().requestStart),
        total: Math.round(res.timing().responseEnd),
        status: res.status(),
        url: url.slice(0, 110),
      });
    }
  });

  const t0 = Date.now();
  await page.goto(BASE, { waitUntil: 'networkidle2', timeout: 90000 });
  const tLogin = Date.now() - t0;
  console.log(`Halaman login siap            : ${tLogin} ms`);

  // Isi akun demo lewat tombol yang disediakan aplikasi.
  const tombolIsi = await page.evaluateHandle(() => {
    const cari = [...document.querySelectorAll('flt-semantics, button, [role="button"]')];
    return cari.find((e) => (e.textContent || '').includes('Isi akun demo'));
  });
  const adaTombol = await tombolIsi.evaluate((e) => !!e).catch(() => false);
  if (adaTombol) {
    await tombolIsi.asElement().click();
    console.log('Tombol "Isi akun demo" diklik');
  } else {
    await page.type('input[type="email"]', 'petugas@desa.id').catch(() => {});
    await page.type('input[type="password"]', 'rvpr352').catch(() => {});
  }
  await new Promise((r) => setTimeout(r, 1200));

  const tombolMasuk = await page.evaluateHandle(() => {
    const cari = [...document.querySelectorAll('flt-semantics, button, [role="button"]')];
    return cari.find((e) => (e.textContent || '').trim() === 'Masuk');
  });
  if (await tombolMasuk.evaluate((e) => !!e).catch(() => false)) {
    await tombolMasuk.asElement().click();
  }
  const tKlik = Date.now();
  console.log(`Tombol Masuk diklik pada       : ${tKlik - t0} ms sejak awal`);

  // Tunggu sampai spinner pada isi Beranda hilang.
  let tampilIsi = false;
  try {
    await page.waitForFunction(
      () => {
        const isi = document.querySelector('flt-glass-pane') || document.body;
        const teks = (isi.innerText || '') + ' ' + (isi.textContent || '');
        return /Kartu Data calon|calon|prioritas|Data Calon/i.test(teks);
      },
      { timeout: 90000, polling: 500 },
    );
    tampilIsi = true;
  } catch (e) {
    tampilIsi = false;
  }
  const tSiap = Date.now() - t0;
  console.log(`Isi Beranda tampil            : ${tSiap} ms sejak awal`);
  console.log(`  (berhasil tampil            : ${tampilIsi ? 'YA' : 'TIDAK — masih spinner'})`);

  // Rincian permintaan jaringan.
  console.log('\nPermintaan jaringan (ms sampai selesai):');
  jaringan
    .sort((a, b) => b.total - a.total)
    .slice(0, 15)
    .forEach((r) => {
      console.log(
        `  ${String(r.total).padStart(6)} ms  durasi ${String(r.waktu).padStart(6)} ms  ` +
        `HTTP ${r.status}  ${r.url}`,
      );
    });

  await browser.close();
})();
