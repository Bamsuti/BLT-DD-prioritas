// Ekstrak teks dari berkas PPTX untuk dibaca dan dipahami.
//
// Dipakai karena mesin slidep belum terpasang di aplikasi ini. Skrip ini
// hanya membaca XML di dalam berkas .pptx (slide, catatan pembicara, tabel,
// dan data grafik) tanpa merender berkas menjadi gambar.
//
// Jalankan:
//   node tools/extract_pptx_text.js "path/deck.pptx"

const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');

const file = process.argv[2];
if (!file) {
  console.error('Pemakaian: node tools/extract_pptx_text.js <file.pptx>');
  process.exit(1);
}

const tmp = fs.mkdtempSync(path.join(require('os').tmpdir(), 'pptx-'));

// python dipakai untuk membuka zip dan membaca XML-nya.
const script = `
import sys, zipfile, re
from xml.etree import ElementTree as ET

path = sys.argv[1]
z = zipfile.ZipFile(path)

NS = {
    'a': 'http://schemas.openxmlformats.org/drawingml/2006/main',
    'p': 'http://schemas.openxmlformats.org/presentationml/2006/main',
}

def texts(xml_bytes):
    root = ET.fromstring(xml_bytes)
    out = []
    for para in root.iter('{http://schemas.openxmlformats.org/drawingml/2006/main}p'):
        buf = []
        for node in para.iter():
            tag = node.tag.split('}')[-1]
            if tag == 't' and node.text:
                buf.append(node.text)
            elif tag == 'br':
                buf.append('\\n')
        line = ''.join(buf).strip()
        if line:
            out.append(line)
    return out

def num(name):
    m = re.search(r'(\\d+)\\.xml$', name)
    return int(m.group(1)) if m else 0

slides = sorted(
    [n for n in z.namelist() if re.match(r'ppt/slides/slide\\d+\\.xml$', n)],
    key=num)
notes = sorted(
    [n for n in z.namelist() if re.match(r'ppt/notesSlides/notesSlide\\d+\\.xml$', n)],
    key=num)

print('=' * 70)
print('FILE:', path.split('/')[-1].split('\\\\')[-1])
print('Jumlah slide:', len(slides))
print('=' * 70)

for i, name in enumerate(slides, 1):
    print()
    print('--- SLIDE %d ---' % i)
    for line in texts(z.read(name)):
        print(line)

if notes:
    print()
    print('#' * 70)
    print('# CATATAN PEMBICARA')
    print('#' * 70)
    for i, name in enumerate(notes, 1):
        body = texts(z.read(name))
        if body:
            print()
            print('--- CATATAN SLIDE %d ---' % i)
            for line in body:
                print(line)
`;

const pyFile = path.join(tmp, 'extract.py');
fs.writeFileSync(pyFile, script, 'utf8');
const out = execFileSync('python', [pyFile, file], { encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 });
process.stdout.write(out);
fs.rmSync(tmp, { recursive: true, force: true });
