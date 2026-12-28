// mkc2p.js - builds the data for part 23 (the c2p plasma + video part).
//
//   node tools/mkc2p.js [--preview file.png] [--frame N] [--shift N]
//
// Reads    gfx/t1claw.png        192x1420 atlas, ten 192x142 frames, 8 bit palette
// Writes   gfx/c2pclaw.raw       10 frames of 160x100 chunky bytes, brightness level 0-7 in bits 5-7
//          gfx/c2pplasma.raw     416x256 chunky bytes, hue 0-31 in bits 0-4 (256 wide, 160 columns repeated)
//          gfx/c2p.pal           256 colours as copper moves, same layout as the video strips' .pal
//
// A screen pixel is  level<<5 | hue  and its colour is hue's rainbow colour at level's brightness,
// so ORing the video byte into the plasma byte mixes them, and adding to the plasma byte's hue cycles the rainbow.
// --preview writes what the part shows (320x200 doubled to 640x400) for a frame of the video and a hue shift.

const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const ROOT = path.join(__dirname, '..');
const SRC_W = 192, SRC_H = 142, FRAMES = 10;
const W = 160, H = 100;                 // Chunky size; the screen is doubled to 320x200
const TEX_W = 256, TEX_H = 256, TEX_STRIDE = TEX_W + W;
const LEVELS = 8, HUES = 32;

// ---------------------------------------------------------------- PNG in

function readPng(file) {
    const b = fs.readFileSync(file);
    let p = 8, width = 0, height = 0, plte = null;
    const idat = [];
    while (p < b.length) {
        const len = b.readUInt32BE(p), type = b.toString('latin1', p + 4, p + 8), data = b.subarray(p + 8, p + 8 + len);
        if (type === 'IHDR') {
            width = data.readUInt32BE(0); height = data.readUInt32BE(4);
            if (data[8] !== 8 || data[9] !== 3 || data[12] !== 0) throw new Error('Need an 8 bit palette PNG, not interlaced');
        } else if (type === 'PLTE') plte = data;
        else if (type === 'IDAT') idat.push(data);
        p += 12 + len;
    }
    const raw = zlib.inflateSync(Buffer.concat(idat));
    const px = Buffer.alloc(width * height);
    for (let y = 0; y < height; y++) {
        const f = raw[y * (width + 1)];
        for (let x = 0; x < width; x++) {
            const a = x ? px[y * width + x - 1] : 0, u = y ? px[(y - 1) * width + x] : 0, c = x && y ? px[(y - 1) * width + x - 1] : 0;
            let v = raw[y * (width + 1) + 1 + x];
            if (f === 1) v += a; else if (f === 2) v += u; else if (f === 3) v += (a + u) >> 1;
            else if (f === 4) { const pp = a + u - c, pa = Math.abs(pp - a), pb = Math.abs(pp - u), pc = Math.abs(pp - c); v += pa <= pb && pa <= pc ? a : pb <= pc ? u : c; }
            px[y * width + x] = v & 255;
        }
    }
    return { width, height, px, plte };
}

// ---------------------------------------------------------------- PNG out

function writePng(file, width, height, rgb) {
    const crcTab = [];
    for (let n = 0; n < 256; n++) { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; crcTab[n] = c >>> 0; }
    const crc = buf => { let c = 0xffffffff; for (const x of buf) c = crcTab[(c ^ x) & 255] ^ (c >>> 8); return (c ^ 0xffffffff) >>> 0; };
    const chunk = (type, data) => {
        const out = Buffer.alloc(12 + data.length);
        out.writeUInt32BE(data.length, 0); out.write(type, 4, 'latin1'); data.copy(out, 8);
        out.writeUInt32BE(crc(out.subarray(4, 8 + data.length)), 8 + data.length);
        return out;
    };
    const ihdr = Buffer.alloc(13);
    ihdr.writeUInt32BE(width, 0); ihdr.writeUInt32BE(height, 4); ihdr[8] = 8; ihdr[9] = 2;
    const raw = Buffer.alloc((width * 3 + 1) * height);
    for (let y = 0; y < height; y++) rgb.copy(raw, y * (width * 3 + 1) + 1, y * width * 3, (y + 1) * width * 3);
    fs.writeFileSync(file, Buffer.concat([Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]), chunk('IHDR', ihdr), chunk('IDAT', zlib.deflateSync(raw)), chunk('IEND', Buffer.alloc(0))]));
}

// ---------------------------------------------------------------- Palette

function hsv(h, s, v) {
    const i = Math.floor(h * 6), f = h * 6 - i, p = v * (1 - s), q = v * (1 - f * s), t = v * (1 - (1 - f) * s);
    return [[v, t, p], [q, v, p], [p, v, t], [p, q, v], [t, p, v], [v, p, q]][i % 6];
}

// Colour of palette index level<<5|hue, 0-255 per channel.
function colour(level, hue) {
    if (level === 0) return [0, 0, 0];
    const k = level / (LEVELS - 1);
    const base = hsv(hue / HUES, 0.9, 1);
    const bright = Math.pow(k, 0.7);
    const white = Math.pow(k, 4) * 0.4;                // The brightest level washes out a little
    return base.map(c => Math.round(255 * Math.min(1, c * bright * (1 - white) + white)));
}

function copperPalette() {
    const words = [];
    for (let bank = 0; bank < 8; bank++) {
        for (const lo of [0, 1]) {
            words.push(0x0106, (bank << 13) | (lo ? 0x0200 : 0));        // BPLCON3: bank, LOCT
            for (let i = 0; i < 32; i++) {
                const [r, g, b] = colour(bank, i);
                words.push(0x0180 + i * 2, lo
                    ? ((r & 15) << 8) | ((g & 15) << 4) | (b & 15)
                    : ((r >> 4) << 8) | ((g >> 4) << 4) | (b >> 4));
            }
        }
    }
    const out = Buffer.alloc(words.length * 2);
    words.forEach((w, i) => out.writeUInt16BE(w, i * 2));
    return out;
}

// ---------------------------------------------------------------- Video

function videoFrames() {
    const png = readPng(path.join(ROOT, 'gfx', 't1claw.png'));
    if (png.width !== SRC_W || png.height !== SRC_H * FRAMES) throw new Error('Unexpected atlas size ' + png.width + 'x' + png.height);
    const luma = new Float32Array(256);
    for (let i = 0; i < 256; i++) luma[i] = (0.299 * png.plte[i * 3] + 0.587 * png.plte[i * 3 + 1] + 0.114 * png.plte[i * 3 + 2]) / 255;

    // Area average down to the chunky size
    const sx = SRC_W / W, sy = SRC_H / H;
    const frames = [];
    for (let f = 0; f < FRAMES; f++) {
        const l = new Float32Array(W * H);
        for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
            let sum = 0, wsum = 0;
            for (let yy = Math.floor(y * sy); yy < Math.min(SRC_H, Math.ceil((y + 1) * sy)); yy++) {
                const wy = Math.min(yy + 1, (y + 1) * sy) - Math.max(yy, y * sy);
                for (let xx = Math.floor(x * sx); xx < Math.min(SRC_W, Math.ceil((x + 1) * sx)); xx++) {
                    const w = wy * (Math.min(xx + 1, (x + 1) * sx) - Math.max(xx, x * sx));
                    sum += w * luma[png.px[(f * SRC_H + yy) * SRC_W + xx]]; wsum += w;
                }
            }
            l[y * W + x] = sum / wsum;
        }
        frames.push(l);
    }

    // Stretch the whole atlas so 2% is black and 98% is white
    const all = Float32Array.from(frames.flatMap(a => Array.from(a))).sort();
    const lo = all[Math.floor(all.length * 0.02)], hi = all[Math.floor(all.length * 0.98)];

    const bayer = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5];
    return frames.map(l => {
        const out = Buffer.alloc(W * H);
        for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
            const v = Math.pow(Math.min(1, Math.max(0, (l[y * W + x] - lo) / (hi - lo))), 0.9) * (LEVELS - 1);
            const level = Math.min(LEVELS - 1, Math.floor(v + (bayer[(y & 3) * 4 + (x & 3)] + 0.5) / 16));
            out[y * W + x] = level << 5;
        }
        return out;
    });
}

// ---------------------------------------------------------------- Plasma

// Wraps seamlessly at 256 in both directions, so the part can slide a window over it anywhere.
function plasmaTexture() {
    const tau = Math.PI * 2, out = Buffer.alloc(TEX_STRIDE * TEX_H);
    for (let y = 0; y < TEX_H; y++) {
        for (let x = 0; x < TEX_STRIDE; x++) {
            const u = (x % TEX_W) / TEX_W, w = y / TEX_H;
            const a = Math.sin(tau * u + 1.3 * Math.sin(tau * w));
            const b = Math.sin(tau * 2 * w + 1.1 * Math.sin(tau * u));
            const c = Math.sin(tau * (u + w) + 0.9 * Math.sin(tau * (u - w)));
            const v = (a + b + c) / 3;                          // -1..1
            out[y * TEX_STRIDE + x] = Math.floor((v * 0.5 + 0.5) * HUES * 1.5) & (HUES - 1);
        }
    }
    return out;
}

// ---------------------------------------------------------------- Main

const arg = n => { const i = process.argv.indexOf(n); return i < 0 ? null : process.argv[i + 1]; };

const video = videoFrames();
const tex = plasmaTexture();
fs.writeFileSync(path.join(ROOT, 'gfx', 'c2pclaw.raw'), Buffer.concat(video));
fs.writeFileSync(path.join(ROOT, 'gfx', 'c2pplasma.raw'), tex);
fs.writeFileSync(path.join(ROOT, 'gfx', 'c2p.pal'), copperPalette());
console.log(`gfx/c2pclaw.raw ${video.length * W * H} bytes, gfx/c2pplasma.raw ${tex.length} bytes, gfx/c2p.pal ${copperPalette().length} bytes`);

if (arg('--preview')) {
    const frame = +(arg('--frame') || 4), shift = +(arg('--shift') || 0), ox = +(arg('--ox') || 40), oy = +(arg('--oy') || 60);
    const rgb = Buffer.alloc(640 * 400 * 3);
    for (let y = 0; y < 400; y++) for (let x = 0; x < 640; x++) {
        const cx = x >> 2, cy = y >> 2;
        const v = video[frame][cy * W + cx] | ((tex[((oy + cy) & 255) * TEX_STRIDE + ox + cx] + shift) & (HUES - 1));
        colour(v >> 5, v & 31).forEach((c, i) => { rgb[(y * 640 + x) * 3 + i] = c; });
    }
    writePng(arg('--preview'), 640, 400, rgb);
}
