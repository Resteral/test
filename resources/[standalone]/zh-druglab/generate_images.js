// Minimal PNG generator - no external dependencies
// Creates 96x96 item images for ox_inventory
// Run with: bun run generate_images.js

const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const outDir = path.resolve('C:/Users/Sean/AppData/Roaming/3D-Agent/data/sdk-workspaces/ebbd17fa-0a6b-475e-9ff3-9c82c034a7ad/gta/resources/[ox]/ox_inventory/web/images');
const S = 96;

// Minimal PNG writer
function createPNG(width, height, pixels) {
    // pixels: array of [r,g,b,a] rows
    const raw = [];
    for (let y = 0; y < height; y++) {
        raw.push(0); // filter byte
        for (let x = 0; x < width; x++) {
            const p = pixels[y * width + x];
            raw.push(p[0], p[1], p[2], p[3]);
        }
    }
    const compressed = zlib.deflateSync(Buffer.from(raw));

    function crc32(buf) {
        let c = 0xFFFFFFFF;
        const t = new Int32Array(256);
        for (let n = 0; n < 256; n++) {
            let cc = n;
            for (let k = 0; k < 8; k++) cc = cc & 1 ? 0xEDB88320 ^ (cc >>> 1) : cc >>> 1;
            t[n] = cc;
        }
        for (let i = 0; i < buf.length; i++) c = t[(c ^ buf[i]) & 0xFF] ^ (c >>> 8);
        return (c ^ 0xFFFFFFFF) >>> 0;
    }

    function chunk(type, data) {
        const typeB = Buffer.from(type);
        const len = Buffer.alloc(4);
        len.writeUInt32BE(data.length);
        const crcData = Buffer.concat([typeB, data]);
        const crcB = Buffer.alloc(4);
        crcB.writeUInt32BE(crc32(crcData));
        return Buffer.concat([len, typeB, data, crcB]);
    }

    const sig = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);

    const ihdr = Buffer.alloc(13);
    ihdr.writeUInt32BE(width, 0);
    ihdr.writeUInt32BE(height, 4);
    ihdr[8] = 8; ihdr[9] = 6; ihdr[10] = 0; ihdr[11] = 0; ihdr[12] = 0;

    return Buffer.concat([
        sig,
        chunk('IHDR', ihdr),
        chunk('IDAT', compressed),
        chunk('IEND', Buffer.alloc(0))
    ]);
}

// Drawing helpers
const pixels = () => new Array(S * S).fill(null).map(() => [0, 0, 0, 0]);

function blend(bg, fg) {
    const a = fg[3] / 255;
    return [
        Math.round(bg[0] * (1 - a) + fg[0] * a),
        Math.round(bg[1] * (1 - a) + fg[1] * a),
        Math.round(bg[2] * (1 - a) + fg[2] * a),
        Math.min(255, Math.round(bg[3] * (1 - a) + fg[3] * a))
    ];
}

function fillRect(px, x1, y1, w, h, color) {
    for (let y = Math.max(0, y1); y < Math.min(S, y1 + h); y++)
        for (let x = Math.max(0, x1); x < Math.min(S, x1 + w); x++)
            px[y * S + x] = blend(px[y * S + x], color);
}

function fillEllipse(px, cx, cy, rx, ry, color) {
    for (let y = Math.max(0, Math.floor(cy - ry)); y < Math.min(S, Math.ceil(cy + ry)); y++)
        for (let x = Math.max(0, Math.floor(cx - rx)); x < Math.min(S, Math.ceil(cx + rx)); x++) {
            const dx = (x - cx) / rx, dy = (y - cy) / ry;
            if (dx * dx + dy * dy <= 1) px[y * S + x] = blend(px[y * S + x], color);
        }
}

function fillRoundRect(px, x, y, w, h, r, color) {
    fillRect(px, x + r, y, w - 2 * r, h, color);
    fillRect(px, x, y + r, w, h - 2 * r, color);
    fillEllipse(px, x + r, y + r, r, r, color);
    fillEllipse(px, x + w - r, y + r, r, r, color);
    fillEllipse(px, x + r, y + h - r, r, r, color);
    fillEllipse(px, x + w - r, y + h - r, r, r, color);
}

function strokeRect(px, x1, y1, w, h, color, lw) {
    fillRect(px, x1, y1, w, lw, color);
    fillRect(px, x1, y1 + h - lw, w, lw, color);
    fillRect(px, x1, y1, lw, h, color);
    fillRect(px, x1 + w - lw, y1, lw, h, color);
}

function drawLeaf(px, cx, cy, size, rot, color) {
    const cos = Math.cos(rot), sin = Math.sin(rot);
    for (let i = -size; i <= size; i++) {
        const width = size * 0.4 * (1 - Math.abs(i) / size);
        for (let j = -width; j <= width; j++) {
            const x = Math.round(cx + i * cos - j * sin);
            const y = Math.round(cy + i * sin + j * cos);
            if (x >= 0 && x < S && y >= 0 && y < S)
                px[y * S + x] = blend(px[y * S + x], color);
        }
    }
}

function save(px, name) {
    const buf = createPNG(S, S, px);
    fs.writeFileSync(path.join(outDir, name + '.png'), buf);
    console.log('Created: ' + name + '.png');
}

// ===== GENERATE ALL IMAGES =====

fs.mkdirSync(outDir, { recursive: true });

// weed_raw
{
    const px = pixels();
    const bg = [45, 138, 78, 255];
    fillEllipse(px, 48, 52, 30, 22, bg);
    const leaves = [[35,40,12,-0.4],[55,38,14,0.3],[42,55,11,-0.2],[58,52,12,0.5],[48,35,10,0],[30,52,10,-0.6],[65,48,10,0.6]];
    leaves.forEach(([x,y,r,rot]) => drawLeaf(px, x, y, r, rot, [61, 168, 94, 255]));
    fillEllipse(px, 42, 42, 15, 10, [255,255,255,25]);
    save(px, 'weed_raw');
}

// coca_seed
{
    const px = pixels();
    fillEllipse(px, 48, 48, 16, 20, [139, 105, 20, 255]);
    // Center line
    fillRect(px, 47, 30, 2, 36, [107, 79, 16, 255]);
    // Scattered seeds
    [[22,35,5],[72,38,4],[25,60,4],[70,62,5],[35,25,3],[60,28,4]].forEach(([x,y,s]) => {
        fillEllipse(px, x, y, s, s * 1.3, [160, 120, 24, 255]);
    });
    fillEllipse(px, 43, 40, 8, 12, [255,255,255,35]);
    save(px, 'coca_seed');
}

// coca_leaf
{
    const px = pixels();
    const positions = [[38,45,-0.3,58,125,68],[55,42,0.4,74,157,84],[46,55,0.1,53,135,64]];
    positions.forEach(([x,y,r,cr,cg,cb]) => drawLeaf(px, x, y, 18, r, [cr,cg,cb,255]));
    save(px, 'coca_leaf');
}

// coke_baggy
{
    const px = pixels();
    // Bag
    fillRoundRect(px, 20, 14, 56, 68, 6, [255,255,255,30]);
    strokeRoundRect: strokeRect(px, 20, 14, 56, 68, [255,255,255,80], 1);
    // Powder
    fillRect(px, 24, 50, 48, 30, [240, 236, 224, 255]);
    // Wavy top edge
    for (let x = 24; x < 72; x++) {
        const h = 50 + Math.sin((x - 24) * 0.3) * 5;
        for (let y = h; y < 50; y++) {
            if (y >= 0 && y < S && x >= 0 && x < S) px[y * S + x] = [240, 236, 224, 255];
        }
    }
    // Seal line
    fillRect(px, 22, 22, 52, 3, [255,255,255,130]);
    save(px, 'coke_baggy');
}

// pseudoephedrine
{
    const px = pixels();
    // Bottle
    fillRoundRect(px, 28, 12, 40, 72, 8, [255, 107, 53, 255]);
    // Cap
    fillRoundRect(px, 30, 10, 36, 16, 4, [204, 85, 40, 255]);
    // Label
    fillRoundRect(px, 32, 34, 32, 30, 3, [255, 255, 255, 255]);
    // Text representation with small rectangles
    fillRect(px, 36, 42, 24, 3, [255, 107, 53, 255]); // "PSEUDO"
    fillRect(px, 38, 50, 20, 2, [255, 107, 53, 255]); // "60mg"
    fillRect(px, 40, 55, 16, 2, [255, 107, 53, 255]);
    // Shine
    fillRoundRect(px, 29, 14, 8, 60, 3, [255,255,255,20]);
    save(px, 'pseudoephedrine');
}

// lithium
{
    const px = pixels();
    // Battery body
    fillRoundRect(px, 26, 18, 44, 60, 6, [45, 45, 45, 255]);
    // Terminal
    fillRoundRect(px, 38, 12, 20, 10, 3, [136, 136, 136, 255]);
    // Label
    fillRoundRect(px, 30, 36, 36, 28, 2, [232, 211, 32, 255]);
    // "Li" text
    fillRect(px, 40, 42, 16, 4, [45, 45, 45, 255]); // Li
    fillRect(px, 38, 50, 20, 3, [45, 45, 45, 255]); // 3V
    // Warning stripe
    fillRect(px, 30, 72, 36, 3, [204, 0, 0, 255]);
    save(px, 'lithium');
}

// empty_baggy
{
    const px = pixels();
    fillRoundRect(px, 22, 16, 52, 64, 6, [200, 200, 200, 20]);
    strokeRect(px, 22, 16, 52, 64, [200, 200, 200, 90], 1);
    // Zip seal dots
    for (let x = 26; x < 70; x += 4) fillRect(px, x, 23, 2, 2, [200, 200, 200, 130]);
    // Subtle fold
    for (let x = 30; x < 66; x++) {
        const y = 50 + Math.sin((x - 30) * 0.2) * 3;
        if (x >= 0 && x < S && Math.round(y) >= 0 && Math.round(y) < S)
            px[Math.round(y) * S + x] = [200, 200, 200, 40];
    }
    save(px, 'empty_baggy');
}

// fertilizer
{
    const px = pixels();
    fillRoundRect(px, 18, 22, 60, 56, 4, [92, 61, 26, 255]);
    fillRect(px, 18, 22, 60, 8, [122, 82, 37, 255]);
    fillRoundRect(px, 24, 35, 48, 28, 3, [140, 198, 63, 255]);
    // Text lines
    fillRect(px, 34, 43, 28, 3, [42, 74, 16, 255]);
    fillRect(px, 38, 51, 20, 3, [42, 74, 16, 255]);
    fillRect(px, 36, 58, 24, 2, [42, 74, 16, 255]);
    save(px, 'fertilizer');
}

// lab_equipment
{
    const px = pixels();
    fillRoundRect(px, 14, 20, 68, 56, 6, [85, 85, 85, 255]);
    fillRoundRect(px, 14, 20, 68, 18, 6, [102, 102, 102, 255]);
    // Handle
    fillRoundRect(px, 36, 14, 24, 10, 4, [136, 136, 136, 255]);
    // Latch
    fillRect(px, 42, 38, 12, 4, [170, 170, 170, 255]);
    // LAB text
    fillRect(px, 35, 52, 26, 4, [255, 170, 0, 255]);
    fillRect(px, 39, 59, 18, 3, [255, 170, 0, 255]);
    // Corner rivets
    [[20,26],[76,26],[20,70],[76,70]].forEach(([x,y]) => fillEllipse(px, x, y, 3, 3, [153,153,153,255]));
    // Shine
    fillRoundRect(px, 16, 22, 12, 48, 3, [255,255,255,15]);
    save(px, 'lab_equipment');
}

// plant_box
{
    const px = pixels();
    // Planter box body (wooden)
    fillRoundRect(px, 12, 30, 72, 46, 4, [139, 90, 43, 255]);
    // Soil inside
    fillRoundRect(px, 16, 34, 64, 20, 2, [101, 67, 33, 255]);
    // Dark soil top
    fillRect(px, 16, 34, 64, 6, [80, 50, 25, 255]);
    // Wood grain lines
    for (let y = 56; y < 74; y += 5) fillRect(px, 14, y, 68, 1, [120, 75, 35, 255]);
    // Rim at top
    fillRoundRect(px, 10, 26, 76, 8, 3, [160, 105, 55, 255]);
    // Corner posts
    fillRoundRect(px, 10, 26, 8, 52, 2, [160, 105, 55, 255]);
    fillRoundRect(px, 78, 26, 8, 52, 2, [160, 105, 55, 255]);
    // Small green sprout
    fillEllipse(px, 48, 32, 3, 8, [76, 175, 80, 200]);
    fillEllipse(px, 45, 30, 5, 3, [76, 175, 80, 180]);
    fillEllipse(px, 51, 29, 5, 3, [76, 175, 80, 180]);
    // Shine on rim
    fillRect(px, 14, 28, 30, 2, [255, 255, 255, 25]);
    save(px, 'plant_box');
}

console.log('\nAll item images generated successfully!');
