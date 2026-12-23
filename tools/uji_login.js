// Uji alur masuk aplikasi live: klik lewat koordinat mouse sungguhan.
//
// Flutter Web merender ke kanvas CanvasKit, jadi `element.click()` dari
// JavaScript tidak selalu sampai ke aplikasi. Yang dipakai di sini adalah
// posisi elemen dari pohon semantik, lalu mouse sungguhan diklik di sana.
//
// Jalankan:
//   node tools/uji_login.js https://bltdd-prioritas-6f007.web.app

const puppeteer = require('puppeteer-core');

const BASE = process.argv[2] || 'https://bltdd-prioritas-6f007.web.app';
const CHROME =
  process.env.CHROME_PATH ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

const cari = 'flt-semantics[role="button"], flt-semantics[flt-tappable], button';

async function klikTeks(page, teks) {
  const kotak = await page.evaluate(
    (sel, pola) => {
      const semua = [...document.querySelectorAll(sel)];
      // Nama elemen semantik Flutter bisa digabung, misalnya
      // "Tab 1 of 4Data Calon Penerima". Karena itu pencocokan memakai
      // "mengandung" dan yang paling pendek dipilih lebih dulu.
      const kandidat = semua.filter((e) => {
        const nama = (e.getAttribute('aria-label') || e.textContent || '').trim();
        return nama.includes(pola);
      });
      kandidat.sort((a, b) => {
        const na = (a.getAttribute('aria-label') || a.textContent || '').trim().length;
        const nb = (b.getAttribute('aria-label') || b.textContent || '').trim().length;
        return na - nb;
      });
      const cocok = kandidat[0];
      if (!cocok) return null;
      const r = cocok.getBoundingClientRect();
      return { x: r.x + r.width / 2, y: r.y + r.height / 2, w: r.width, h: r.height };
    },
    cari,
    teks,
  );
  if (!kotak) return 'tidak ditemukan';
  if (kotak.w === 0 || kotak.h === 0) return 'ukuran nol (di luar layar)';
  await page.mouse.click(kotak.x, kotak.y);
  return `diklik di (${Math.round(kotak.x)}, ${Math.round(kotak.y)})`;
}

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

  page.on('request', (req) => {
    const u = req.url();
    if (u.startsWith('data:')) return;
    if (/googleapis|gstatic|firebase/i.test(u)) {
      console.log(`[${waktu()}] REQ ${req.method().padEnd(4)} ${u.slice(0, 115)}`);
    }
  });
  page.on('response', (res) => {
    const u = res.url();
    if (/googleapis/i.test(u)) {
      console.log(`[${waktu()}] RES ${res.status()} ${u.slice(0, 115)}`);
    }
  });
  page.on('pageerror', (e) =>
    console.log(`[${waktu()}] PAGE ERROR ${String(e).slice(0, 250)}`),
  );
  page.on('console', (m) => {
    const teks = m.text();
    if (m.type() === 'error' || /PANEL\[/.test(teks)) {
      console.log(`[${waktu()}] ${m.type().toUpperCase()}: ${teks.slice(0, 250)}`);
    }
  });

  await page.goto(BASE + '/?semantics=1', { waitUntil: 'networkidle2', timeout: 90000 });
  await new Promise((r) => setTimeout(r, 2500));

  console.log('Klik "Isi akun demo":', await klikTeks(page, 'Isi akun demo'));
  await new Promise((r) => setTimeout(r, 1500));
  console.log('Klik "Masuk":', await klikTeks(page, 'Masuk'));

  for (let i = 1; i <= 8; i++) {
    await new Promise((r) => setTimeout(r, 5000));
    const info = await page.evaluate(() => {
      const semua = [...document.querySelectorAll('flt-semantics')];
      const label = semua
        .map((e) => (e.getAttribute('aria-label') || '').trim())
        .filter((x) => x);
      return { jumlah: semua.length, contoh: label.slice(0, 30) };
    });
    const gabungan = info.contoh.join(' | ');
    console.log(`\n[t+${i * 5}s]  elemen=${info.jumlah}`);
    console.log('  ' + gabungan.slice(0, 320));
    if (/Kartu|calon penerima|Data Calon/i.test(gabungan)) {
      console.log('  => ISI BERANDA MUNCUL pada t+' + i * 5 + 's');
      await page.screenshot({ path: 'build/probe-beranda-isi.png' });
      break;
    }
    await page.screenshot({ path: `build/probe-masuk-${i}.png` });
  }

  // Uji tab lain: Data Calon dan Hasil memakai stream yang sama dengan
  // Beranda. Kalau tab lain tampil, berarti yang macet hanya susunan
  // PanelAliran di Beranda.
  for (const tab of ['Data Calon Penerima', 'Penilaian & Prioritas', 'Hasil Prioritas']) {
    const hasil = await klikTeks(page, tab);
    await new Promise((r) => setTimeout(r, 4000));
    const isi = await page.evaluate(() => {
      const semua = [...document.querySelectorAll('flt-semantics')];
      const teks = semua
        .map((e) => (e.getAttribute('aria-label') || e.textContent || '').trim())
        .filter((x) => x)
        .join(' | ');
      return teks.slice(0, 220);
    });
    console.log(`\n=== TAB "${tab}" (${hasil}) ===`);
    console.log('   ' + (isi || '(tidak ada teks semantik)'));
    await page.screenshot({ path: `build/probe-tab-${tab.split(' ')[0].toLowerCase()}.png` });
  }

  await browser.close();
})();
