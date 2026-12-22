// Pratinjau cepat satu SVG menjadi PNG (untuk memeriksa hasil desain).
//
// Jalankan: node tools/preview_svg.js <masukan.svg> <keluaran.png> [lebar]
const { execFileSync } = require('child_process');
const fs = require('fs');
const path = require('path');

const ROOT = path.join(__dirname, '..');
const CHROME =
  process.env.CHROME_PATH ||
  'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe';

const input = path.resolve(process.argv[2]);
const output = path.resolve(process.argv[3]);
const width = Number(process.argv[4] || 640);

const svg = fs.readFileSync(input, 'utf8');
const tmpHtml = path.join(ROOT, 'build', 'preview-svg.html');
fs.mkdirSync(path.join(ROOT, 'build'), { recursive: true });
fs.writeFileSync(
  tmpHtml,
  `<!DOCTYPE html><html><head><meta charset="utf-8"><style>
   html,body{margin:0;padding:0;background:#FFFFFF}
   svg{display:block;width:${width}px;height:auto}
  </style></head><body>${svg}</body></html>`,
  'utf8'
);

execFileSync(
  CHROME,
  [
    '--headless=new',
    '--disable-gpu',
    '--hide-scrollbars',
    '--force-device-scale-factor=1',
    `--window-size=${width},${width}`,
    `--screenshot=${output}`,
    `file:///${tmpHtml.replace(/\\/g, '/')}`,
  ],
  { stdio: 'pipe' }
);
console.log(`OK ${output}`);
