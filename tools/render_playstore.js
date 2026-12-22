// Render aset ikon Google Play dari logo BLT-DD Prioritas + lambang Desa Riam Berasap Jaya.
//
// Menghasilkan:
//   docs/play-store/ikon/icon-512x512.png        ikon aplikasi 512 px
//   docs/play-store/ikon/icon-1024x1024.png      ikon aplikasi 1024 px
//   docs/play-store/ikon/feature-graphic-1024x500.png  gambar fitur
//
// Jalankan: node tools/render_playstore.js

const { execFileSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..');
const ICONS = path.join(ROOT, 'web', 'icons');
const OUT = path.join(ROOT, 'docs', 'play-store', 'ikon');
const CHROME =
  process.env.CHROME_PATH ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

const svgIcon = fs.readFileSync(
  path.join(ICONS, 'logo-blt-dd-prioritas.svg'),
  'utf8'
);
const svgEmblem = fs.readFileSync(
  path.join(ICONS, 'lambang-desa-riam-berasap-jaya.svg'),
  'utf8'
);

fs.mkdirSync(OUT, { recursive: true });
fs.mkdirSync(path.join(ROOT, 'build'), { recursive: true });

function shoot(html, width, height, out) {
  const tmpHtml = path.join(ROOT, 'build', 'playstore-render.html');
  fs.writeFileSync(tmpHtml, html, 'utf8');
  execFileSync(
    CHROME,
    [
      '--headless=new',
      '--disable-gpu',
      '--hide-scrollbars',
      '--force-device-scale-factor=1',
      `--window-size=${width},${height}`,
      `--screenshot=${out}`,
      `file:///${tmpHtml.replace(/\\/g, '/')}`,
    ],
    { stdio: 'pipe' }
  );
  console.log(`  ${path.relative(ROOT, out)}  (${width}x${height})`);
}

// --- Ikon aplikasi -------------------------------------------------------
function iconHtml(size) {
  return `<!DOCTYPE html><html><head><meta charset="utf-8"><style>
  html,body{margin:0;padding:0;width:${size}px;height:${size}px;overflow:hidden;background:#FFFFFF}
  svg{display:block;width:${size}px;height:${size}px}
  </style></head><body>${svgIcon}</body></html>`;
}

shoot(iconHtml(512), 512, 512, path.join(OUT, 'icon-512x512.png'));
shoot(iconHtml(1024), 1024, 1024, path.join(OUT, 'icon-1024x1024.png'));

// --- Gambar fitur --------------------------------------------------------
const featureHtml = `<!DOCTYPE html><html><head><meta charset="utf-8"><style>
  html,body{margin:0;padding:0;width:1024px;height:500px;overflow:hidden}
  body{
    background:linear-gradient(135deg,#70162A 0%,#5A1120 55%,#430C18 100%);
    font-family:"Segoe UI","Segoe UI Semibold",Arial,sans-serif;
    display:flex;align-items:center;gap:52px;padding:0 64px;box-sizing:border-box;
  }
  .logo{width:300px;flex:0 0 300px;display:flex;align-items:center;justify-content:center}
  .logo svg{width:290px;height:auto}
  .teks{flex:1;color:#F6E7D2}
  .garis{width:96px;height:9px;border-radius:5px;background:linear-gradient(90deg,#F0BC78,#D2913F);margin-bottom:26px}
  h1{font-size:66px;font-weight:800;margin:0 0 22px;letter-spacing:-1px;line-height:1.05;color:#FFFFFF}
  p{font-size:30px;font-weight:500;margin:0;line-height:1.45;color:#F0BC78}
</style></head><body>
  <div class="logo">${svgEmblem}</div>
  <div class="teks">
    <div class="garis"></div>
    <h1>BLT-DD Prioritas</h1>
    <p>Penentuan prioritas calon<br>penerima bantuan sosial</p>
  </div>
</body></html>`;

shoot(
  featureHtml,
  1024,
  500,
  path.join(OUT, 'feature-graphic-1024x500.png')
);
console.log('Selesai.');
