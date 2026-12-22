// Mengubah latar putih pada logo bitmap menjadi transparan.
//
// Dipakai untuk logo Kabupaten Kayong Utara: berkas aslinya berlatar putih,
// sedangkan lambang desa harus bisa ditempel di atas warna apa pun.
//
// Cara kerja: gambar dimuat ke canvas, lalu setiap piksel yang putih murni
// (R, G, B hampir sama dan sangat terang) diganti jadi transparan. Warna
// putih yang menjadi bagian dari gambar (misalnya pita nama) ikut hilang,
// jadi ambang batasnya dibuat sangat ketat: hanya piksel yang benar-benar
// putih (>= 250 di semua kanal) yang dibersihkan.
//
// Jalankan: node tools/transparankan.js <masukan.png> <keluaran.png> [lebar]
const fs = require('fs');
const path = require('path');
const puppeteer = require('puppeteer-core');

const CHROME =
  process.env.CHROME_PATH ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

async function main() {
  const input = path.resolve(process.argv[2]);
  const output = path.resolve(process.argv[3]);
  // Lebar hasil akhir. Berkas logo asli beresolusi tinggi (1628 piksel),
  // padahal untuk lambang di aplikasi cukup 512 piksel.
  const lebarFinal = Number(process.argv[4] || 512);
  if (!input || !output) {
    console.error('Pemakaian: node tools/transparankan.js <masukan> <keluaran>');
    process.exit(1);
  }

  const dataUrl =
    'data:image/png;base64,' + fs.readFileSync(input).toString('base64');

  const browser = await puppeteer.launch({
    executablePath: CHROME,
    headless: 'new',
    args: ['--no-sandbox', '--disable-gpu', '--allow-file-access-from-files'],
  });

  try {
    const page = await browser.newPage();
    const hasil = await page.evaluate(async (src, lebar) => {
      const img = new Image();
      img.src = src;
      await img.decode();

      const skala = lebar / img.naturalWidth;
      const canvas = document.createElement('canvas');
      canvas.width = Math.round(img.naturalWidth * skala);
      canvas.height = Math.round(img.naturalHeight * skala);
      const ctx = canvas.getContext('2d');
      ctx.imageSmoothingQuality = 'high';
      ctx.drawImage(img, 0, 0, canvas.width, canvas.height);

      const data = ctx.getImageData(0, 0, canvas.width, canvas.height);
      const px = data.data;

      for (let i = 0; i < px.length; i += 4) {
        const r = px[i];
        const g = px[i + 1];
        const b = px[i + 2];
        // Putih murni (termasuk sedikit kebiruan dari kompresi JPEG/PNG).
        if (r >= 248 && g >= 248 && b >= 248) {
          px[i + 3] = 0;
        }
      }
      ctx.putImageData(data, 0, 0);
      return canvas.toDataURL('image/png');
    }, dataUrl, lebarFinal);

    const base64 = hasil.split(',')[1];
    fs.writeFileSync(output, Buffer.from(base64, 'base64'));
    console.log(`OK ${output}`);
  } finally {
    await browser.close();
  }
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
