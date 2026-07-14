// Generates assets/icon.png (a simple calendar+bell glyph) using only Node's
// built-in zlib — no image libraries are available in this environment.
'use strict';
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const SIZE = 256;

function crc32(buf) {
  let table = crc32.table;
  if (!table) {
    table = crc32.table = new Uint32Array(256);
    for (let n = 0; n < 256; n++) {
      let c = n;
      for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
      table[n] = c >>> 0;
    }
  }
  let crc = 0xffffffff;
  for (let i = 0; i < buf.length; i++) crc = table[(crc ^ buf[i]) & 0xff] ^ (crc >>> 8);
  return (crc ^ 0xffffffff) >>> 0;
}

function chunk(type, data) {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length, 0);
  const typeBuf = Buffer.from(type, 'ascii');
  const crcBuf = Buffer.alloc(4);
  crcBuf.writeUInt32BE(crc32(Buffer.concat([typeBuf, data])), 0);
  return Buffer.concat([len, typeBuf, data, crcBuf]);
}

// Pixel buffer, RGBA
const px = new Uint8Array(SIZE * SIZE * 4);
function setPixel(x, y, r, g, b, a) {
  if (x < 0 || y < 0 || x >= SIZE || y >= SIZE) return;
  const i = (y * SIZE + x) * 4;
  px[i] = r; px[i + 1] = g; px[i + 2] = b; px[i + 3] = a;
}

// Background: rounded square, indigo gradient
const bg1 = [79, 70, 229]; // indigo-600
const bg2 = [124, 58, 237]; // violet-600
const radius = 40;
function inRoundedSquare(x, y) {
  const m = 8;
  const x0 = m, y0 = m, x1 = SIZE - m, y1 = SIZE - m;
  const cx = Math.min(Math.max(x, x0 + radius), x1 - radius);
  const cy = Math.min(Math.max(y, y0 + radius), y1 - radius);
  if (x >= x0 + radius && x <= x1 - radius) return y >= y0 && y <= y1;
  if (y >= y0 + radius && y <= y1 - radius) return x >= x0 && x <= x1;
  const dx = x - cx, dy = y - cy;
  return dx * dx + dy * dy <= radius * radius;
}

for (let y = 0; y < SIZE; y++) {
  for (let x = 0; x < SIZE; x++) {
    if (inRoundedSquare(x, y)) {
      const t = (x + y) / (SIZE * 2);
      const r = Math.round(bg1[0] + (bg2[0] - bg1[0]) * t);
      const g = Math.round(bg1[1] + (bg2[1] - bg1[1]) * t);
      const b = Math.round(bg1[2] + (bg2[2] - bg1[2]) * t);
      setPixel(x, y, r, g, b, 255);
    }
  }
}

// White calendar card
function fillRect(x0, y0, x1, y1, r, g, b, a) {
  for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) setPixel(x, y, r, g, b, a);
}
fillRect(56, 76, 200, 208, 255, 255, 255, 235);
fillRect(56, 76, 200, 100, 226, 232, 240, 255); // header strip
// binder rings
fillRect(80, 62, 90, 90, 30, 41, 59, 255);
fillRect(166, 62, 176, 90, 30, 41, 59, 255);

// grid dots (job entries)
const dotColor = [79, 70, 229];
for (let row = 0; row < 3; row++) {
  for (let col = 0; col < 4; col++) {
    const cx = 78 + col * 32;
    const cy = 128 + row * 26;
    for (let y = -5; y <= 5; y++) {
      for (let x = -5; x <= 5; x++) {
        if (x * x + y * y <= 25) {
          const on = (row + col) % 3 !== 2; // vary which look "checked"
          setPixel(cx + x, cy + y, on ? dotColor[0] : 203, on ? dotColor[1] : 213, on ? dotColor[2] : 225, 255);
        }
      }
    }
  }
}

// Bell (alarm) badge, bottom-right
const bellCx = 190, bellCy = 190, bellR = 46;
const amber = [245, 158, 11];
for (let y = -bellR; y <= bellR + 10; y++) {
  for (let x = -bellR; x <= bellR; x++) {
    const d = x * x + y * y;
    if (y <= 4 && d <= bellR * bellR) {
      setPixel(bellCx + x, bellCy + y, amber[0], amber[1], amber[2], 255);
    }
  }
}
fillRect(bellCx - 14, bellCy + 8, bellCx + 14, bellCy + 16, amber[0], amber[1], amber[2], 255);
for (let x = -6; x <= 6; x++) {
  for (let y = -6; y <= 6; y++) {
    if (x * x + y * y <= 36) setPixel(bellCx + x, bellCy - bellR - 2 + y, 255, 255, 255, 255);
  }
}

// Build raw scanlines with filter byte 0
const stride = SIZE * 4;
const raw = Buffer.alloc((stride + 1) * SIZE);
for (let y = 0; y < SIZE; y++) {
  raw[y * (stride + 1)] = 0;
  for (let x = 0; x < stride; x++) {
    raw[y * (stride + 1) + 1 + x] = px[y * stride + x];
  }
}

const idat = zlib.deflateSync(raw, { level: 9 });

const ihdr = Buffer.alloc(13);
ihdr.writeUInt32BE(SIZE, 0);
ihdr.writeUInt32BE(SIZE, 4);
ihdr[8] = 8; // bit depth
ihdr[9] = 6; // color type RGBA
ihdr[10] = 0;
ihdr[11] = 0;
ihdr[12] = 0;

const signature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
const png = Buffer.concat([
  signature,
  chunk('IHDR', ihdr),
  chunk('IDAT', idat),
  chunk('IEND', Buffer.alloc(0)),
]);

const outDir = path.join(__dirname, '..', 'assets');
fs.mkdirSync(outDir, { recursive: true });
fs.writeFileSync(path.join(outDir, 'icon.png'), png);
console.log('Wrote', path.join(outDir, 'icon.png'), png.length, 'bytes');
