// Render logo SVG BLT-DD Prioritas menjadi berbagai ukuran PNG.
//
// Memakai Chrome headless karena Inkscape/ImageMagick belum terpasang di
// komputer ini. Chrome merender SVG dengan presisi tinggi sehingga hasil
// untuk ukuran kecil (16px favicon) tetap tajam.
//
// Jalankan:
//   node tools/render_logo.js
//
// Hasil:
//   web/favicon.png
//   web/icons/Icon-192.png, Icon-512.png
//   web/icons/Icon-maskable-192.png, Icon-maskable-512.png
//   android/app/src/main/res/mipmap-*/ic_launcher.png

const { execFileSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..');
const SVG = path.join(ROOT, 'web', 'icons', 'logo-blt-dd-prioritas.svg');
const SVG_MARK = path.join(ROOT, 'web', 'icons', 'logo-blt-dd-prioritas-mark.svg');
const SVG_EMBLEM = path.join(ROOT, 'web', 'icons', 'lambang-desa-riam-berasap-jaya.svg');
const CHROME =
  process.env.CHROME_PATH ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

// Maskable butuh ruang aman: logo diperkecil ke 60% dan diberi latar penuh
// supaya bisa dipotong jadi lingkaran oleh sistem tanpa memotong simbol.
const TARGETS = [
  { out: 'web/favicon.png', size: 32, maskable: false },
  { out: 'web/favicon-16.png', size: 16, maskable: false },
  { out: 'web/icons/Icon-192.png', size: 192, maskable: false },
  { out: 'web/icons/Icon-512.png', size: 512, maskable: false },
  { out: 'web/icons/Icon-maskable-192.png', size: 192, maskable: true },
  { out: 'web/icons/Icon-maskable-512.png', size: 512, maskable: true },
  { out: 'android/app/src/main/res/mipmap-mdpi/ic_launcher.png', size: 48, maskable: false },
  { out: 'android/app/src/main/res/mipmap-hdpi/ic_launcher.png', size: 72, maskable: false },
  { out: 'android/app/src/main/res/mipmap-xhdpi/ic_launcher.png', size: 96, maskable: false },
  { out: 'android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png', size: 144, maskable: false },
  { out: 'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png', size: 192, maskable: false },
];

// Layer foreground adaptive icon.
//
// Kanvas adaptive icon adalah 108dp, sedangkan zona aman (bagian yang tidak
// pernah dipotong Android) hanya 72dp di tengah. Jadi logo digambar pada
// 60% lebar kanvas agar seluruh simbolnya pasti berada di zona aman.
const FOREGROUNDS = [
  { out: 'android/app/src/main/res/mipmap-mdpi/ic_launcher_foreground.png', size: 108 },
  { out: 'android/app/src/main/res/mipmap-hdpi/ic_launcher_foreground.png', size: 162 },
  { out: 'android/app/src/main/res/mipmap-xhdpi/ic_launcher_foreground.png', size: 216 },
  { out: 'android/app/src/main/res/mipmap-xxhdpi/ic_launcher_foreground.png', size: 324 },
  { out: 'android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png', size: 432 },
];

// Lambang desa lengkap, dipakai di header situs, dokumen laporan, dan
// presentasi. Versi situs memakai latar transparan karena ditempel di header
// gelap; versi dokumen memakai latar putih supaya aman dicetak di kertas.
const EMBLEMS = [
  { out: 'web/icons/lambang-desa-riam-berasap-jaya.png', size: 640, transparent: true },
  { out: 'docs/play-store/ikon/lambang-desa-riam-berasap-jaya.png', size: 512 },
];

// Lambang dengan latar transparan, dipakai sebagai aset di dalam aplikasi
// Flutter (folder assets/) supaya bisa ditempel di atas warna apa pun.
const EMBLEM_ASSETS = [
  { out: 'assets/lambang-desa-riam-berasap-jaya.png', size: 512 },
];

// Logo aplikasi (kotak marun bersudut membulat) versi transparan, dipakai di
// halaman login dan header aplikasi.
const APP_ICON_ASSETS = [
  { out: 'assets/logo-aplikasi.png', size: 512, transparent: true },
];

const svg = fs.readFileSync(SVG, 'utf8');
// Varian tanpa latar, dipakai untuk layer foreground adaptive icon.
const svgMark = fs.readFileSync(SVG_MARK, 'utf8');
// Lambang desa lengkap (perisai + padi + kapas + pita nama).
const svgEmblem = fs.readFileSync(SVG_EMBLEM, 'utf8');

function htmlFor(size, maskable, foreground, emblem, transparent) {
  // Untuk maskable: latar marun penuh menutupi seluruh kanvas, logo placed
  // di tengah pada skala lebih kecil supaya aman saat dipotong lingkaran.
  // Untuk foreground adaptive icon: hanya simbolnya, Android yang menyediakan
  // latar sendiri lewat <background>.
  let body;
  let bg = 'background:transparent;';

  if (emblem) {
    body = `<div class="emblem${transparent ? ' transparan' : ''}">${svgEmblem}</div>`;
    bg = transparent ? 'background:transparent;' : 'background:#FFFFFF;';
  } else if (foreground) {
    const inner = Math.round(size * 0.62);
    body = `<div class="fg">${svgMark}</div>`;
    bg = 'background:transparent;';
  } else if (maskable) {
    body = `<div class="pad">${svg}</div>`;
    bg = 'background:#5E1522;';
  } else {
    body = svg;
  }

  return `<!DOCTYPE html><html><head><meta charset="utf-8">
<style>
  html,body{margin:0;padding:0;${bg}width:${size}px;height:${size}px;overflow:hidden}
  svg{display:block;width:${size}px;height:${size}px}
  .pad{width:${size}px;height:${size}px;display:flex;align-items:center;justify-content:center;background:#5E1522}
  .pad svg{width:66%;height:66%}
  .fg{width:${size}px;height:${size}px;display:flex;align-items:center;justify-content:center;background:transparent}
  .fg svg{width:${Math.round(size * 0.62)}px;height:${Math.round(size * 0.62)}px}
  .emblem{width:${size}px;height:${size}px;display:flex;align-items:center;justify-content:center;background:#FFFFFF}
  .emblem.transparan{background:transparent}
  .emblem svg{width:${Math.round(size * 0.92)}px;height:${Math.round(size * 0.92)}px}
</style></head><body>${body}</body></html>`;
}

function render(target) {
  const tmpHtml = path.join(ROOT, 'build', 'logo-render.html');
  const tmpPng = path.join(ROOT, 'build', 'logo-render.png');
  fs.mkdirSync(path.join(ROOT, 'build'), { recursive: true });
  fs.writeFileSync(
    tmpHtml,
    htmlFor(target.size, target.maskable, target.foreground, target.emblem, target.transparent),
    'utf8'
  );

  const args = [
    '--headless=new',
    '--disable-gpu',
    '--hide-scrollbars',
    '--force-device-scale-factor=1',
    `--window-size=${target.size},${target.size}`,
    `--screenshot=${tmpPng}`,
    `file:///${tmpHtml.replace(/\\/g, '/')}`,
  ];
  if (target.transparent) args.splice(3, 0, '--default-background-color=00000000');
  execFileSync(CHROME, args, { stdio: 'pipe' });

  const dest = path.join(ROOT, target.out);
  fs.mkdirSync(path.dirname(dest), { recursive: true });
  fs.copyFileSync(tmpPng, dest);
  console.log(`  ${target.out}  (${target.size}x${target.size}${target.maskable ? ', maskable' : ''}${target.foreground ? ', foreground' : ''})`);
}

console.log('Merender logo BLT-DD Prioritas:');
for (const t of TARGETS) render(t);
for (const t of FOREGROUNDS) render({ ...t, foreground: true });
for (const t of EMBLEMS) render({ ...t, emblem: true });
for (const t of EMBLEM_ASSETS) render({ ...t, emblem: true, transparent: true });
for (const t of APP_ICON_ASSETS) render({ ...t, transparent: true });
console.log('Selesai.');
