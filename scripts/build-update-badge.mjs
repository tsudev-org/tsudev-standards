#!/usr/bin/env node
// build-update-badge.mjs - sinh bộ huy hiệu "bản cũ" dùng chung (APP_INTEGRITY.md mục 2.6, phiếu 20261203-HD9).
//
// Nguồn sự thật DUY NHẤT là bảng MAU + hàm ve*() trong tệp này. Đầu ra (commit vào repo, repo con nhận qua sync
// `templates/`): templates/update-badge/{svg,png,ico}/ + MANIFEST.json.
//
//   node scripts/build-update-badge.mjs           sinh lại (cần sharp: dùng node_modules của
//                                                 assets/brand/tsumind - chạy `npm ci` ở đó trước)
//   node scripts/build-update-badge.mjs --check   KHÔNG cần sharp: đối chiếu SHA-256 tệp nguồn + đầu ra với MANIFEST.json (CI)
//
// Ba kiểu vẽ:
//   kinh   bóng kính 3D, gradient - cỡ >= 32 px
//   nho    rút gọn cho 16-24 px: viền dày, gradient 2 điểm, không lớp bóng phủ lên dấu chấm than (đọc được ở 16 px)
//   hc     tương phản cao: phẳng, viền đen đậm - dùng khi hệ điều hành bật High Contrast / forced-colors
import { createHash } from 'node:crypto';
import { createRequire } from 'node:module';
import { readFileSync, writeFileSync, mkdirSync, readdirSync, existsSync, rmSync, statSync } from 'node:fs';
import { join, relative, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const REPO = join(dirname(fileURLToPath(import.meta.url)), '..');
const KIT = join(REPO, 'templates', 'update-badge');
const MANIFEST = join(KIT, 'MANIFEST.json');
const SOURCES = ['scripts/build-update-badge.mjs', 'templates/update-badge/ghep-huy-hieu.mjs'];
const sha = (b) => createHash('sha256').update(b).digest('hex');
const walk = (d) =>
  existsSync(d) ? readdirSync(d).flatMap((n) => (statSync(join(d, n)).isDirectory() ? walk(join(d, n)) : [join(d, n)])) : [];

// Cỡ chuẩn: 16/20/24 lấy kiểu `nho`, từ 32 lấy kiểu `kinh`. HC mọi cỡ.
export const CO = [16, 20, 24, 32, 48, 64, 128, 256];
const CO_NHO = new Set([16, 20, 24]);

// Bảng màu. Tương phản dấu chấm than / nền thân (WCAG, điểm tối/sáng bất lợi nhất) ghi trong README.md.
const MAU = {
  warning: {
    than: ['#FFF4B8', '#FFD43B', '#FFA41B', '#D46B08'], // vàng → hổ phách
    nho: ['#FFD43B', '#F59E0B'],
    dau: '#2E1A00',
    bongDau: '#FFF7D6',
    hc: { than: '#FFD400', dau: '#000000' },
  },
  critical: {
    than: ['#FFB4A8', '#FF5A4F', '#D92632', '#8C0F1F'], // đỏ san hô → đỏ thẫm
    nho: ['#F2443A', '#B4141F'],
    dau: '#FFFFFF',
    bongDau: '#5A0610',
    hc: { than: '#B00020', dau: '#FFFFFF' },
  },
};

// Dấu chấm than: thân thuôn bo tròn + chấm. Hệ toạ độ 64 x 64, tâm (32,32).
const than = (w1, w2, y1, y2) =>
  `M${32 - w1 / 2} ${y1 + w1 / 2}a${w1 / 2} ${w1 / 2} 0 0 1 ${w1} 0L${32 + w2 / 2} ${y2}a${w2 / 2} ${w2 / 2} 0 0 1 ${-w2} 0Z`;
const dau = (fill, dy = 0, cfg = { w1: 9, w2: 6.4, y1: 13.5, y2: 37, cy: 46.5, r: 4.6 }) =>
  `<g fill="${fill}" transform="translate(0 ${dy})"><path d="${than(cfg.w1, cfg.w2, cfg.y1, cfg.y2)}"/>` +
  `<circle cx="32" cy="${cfg.cy}" r="${cfg.r}"/></g>`;

const nhan = { warning: 'Có phiên bản mới - cần cập nhật', critical: 'Đã cũ nhiều phiên bản - cần cập nhật ngay' };
const dauSvg = (muc, body) =>
  `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64" role="img" aria-label="${nhan[muc]}">` +
  `<title>${nhan[muc]}</title>${body}</svg>\n`;

function veKinh(muc) {
  const m = MAU[muc];
  const [c0, c1, c2, c3] = m.than;
  return dauSvg(
    muc,
    `<defs>` +
      `<radialGradient id="t" cx="0.38" cy="0.3" r="0.78"><stop offset="0" stop-color="${c0}"/><stop offset="0.38" stop-color="${c1}"/>` +
      `<stop offset="0.78" stop-color="${c2}"/><stop offset="1" stop-color="${c3}"/></radialGradient>` +
      `<linearGradient id="b" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0.9"/>` +
      `<stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></linearGradient>` +
      `<radialGradient id="d" cx="0.5" cy="1" r="0.6"><stop offset="0" stop-color="#FFFFFF" stop-opacity="0.45"/>` +
      `<stop offset="1" stop-color="#FFFFFF" stop-opacity="0"/></radialGradient>` +
      `<linearGradient id="v" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFFFF"/><stop offset="1" stop-color="#E6E9EF"/></linearGradient>` +
      `</defs>` +
      // viền tách nền: đường mảnh tối (nền sáng) + vòng trắng (nền tối)
      `<circle cx="32" cy="32" r="31.25" fill="#000000" fill-opacity="0.32"/>` +
      `<circle cx="32" cy="32" r="30.25" fill="url(#v)"/>` +
      `<circle cx="32" cy="32" r="26.5" fill="url(#t)"/>` +
      // ánh phản xạ đáy (khối 3D)
      `<ellipse cx="32" cy="52" rx="17" ry="7.5" fill="url(#d)"/>` +
      // bóng đổ + dấu chấm than
      dau(m.bongDau, muc === 'critical' ? 1.6 : 1.2).replace('<g ', '<g fill-opacity="0.55" ') +
      dau(m.dau) +
      // lớp bóng kính phía trên (phủ nhẹ lên dấu - hiệu ứng "dưới mặt kính")
      `<path d="M10.5 27.5C11.5 15 21 7.8 32 7.8S52.5 15 53.5 27.5C46 23.5 39.5 22.2 32 22.2S18 23.5 10.5 27.5Z" fill="url(#b)" fill-opacity="0.62"/>`,
  );
}

function veNho(muc) {
  const m = MAU[muc];
  return dauSvg(
    muc,
    `<defs><linearGradient id="t" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${m.nho[0]}"/>` +
      `<stop offset="1" stop-color="${m.nho[1]}"/></linearGradient></defs>` +
      `<circle cx="32" cy="32" r="32" fill="#000000" fill-opacity="0.45"/>` +
      `<circle cx="32" cy="32" r="29" fill="#FFFFFF"/>` +
      `<circle cx="32" cy="32" r="23.5" fill="url(#t)"/>` +
      dau(m.dau, 0, { w1: 12, w2: 9, y1: 11, y2: 36, cy: 47, r: 6 }),
  );
}

function veHc(muc) {
  const m = MAU[muc].hc;
  return dauSvg(
    muc,
    `<circle cx="32" cy="32" r="32" fill="#FFFFFF"/><circle cx="32" cy="32" r="29" fill="#000000"/>` +
      `<circle cx="32" cy="32" r="24.5" fill="${m.than}"/>` +
      dau(m.dau, 0, { w1: 12, w2: 9, y1: 11, y2: 36, cy: 47, r: 6 }),
  );
}

// ICO nhúng PNG (Windows Vista+ đọc PNG ở mọi cỡ): nhỏ hơn BMP nhiều lần, không cần thư viện.
function taoIco(entries) {
  const head = Buffer.alloc(6 + 16 * entries.length);
  head.writeUInt16LE(0, 0);
  head.writeUInt16LE(1, 2);
  head.writeUInt16LE(entries.length, 4);
  let off = head.length;
  entries.forEach(([n, png], i) => {
    const p = 6 + 16 * i;
    head.writeUInt8(n >= 256 ? 0 : n, p);
    head.writeUInt8(n >= 256 ? 0 : n, p + 1);
    head.writeUInt16LE(1, p + 4);
    head.writeUInt16LE(32, p + 6);
    head.writeUInt32LE(png.length, p + 8);
    head.writeUInt32LE(off, p + 12);
    off += png.length;
  });
  return Buffer.concat([head, ...entries.map(([, png]) => png)]);
}

function check() {
  if (!existsSync(MANIFEST)) {
    console.error('THIẾU templates/update-badge/MANIFEST.json - chạy: node scripts/build-update-badge.mjs');
    process.exit(1);
  }
  const m = JSON.parse(readFileSync(MANIFEST, 'utf8'));
  const errs = [];
  for (const [rel, h] of Object.entries({ ...m.sources, ...m.outputs })) {
    const p = join(REPO, rel);
    if (!existsSync(p)) errs.push(`thiếu ${rel}`);
    else if (sha(readFileSync(p)) !== h) errs.push(`lệch ${rel} (sửa tay đầu ra, hoặc sửa nguồn mà chưa chạy lại build)`);
  }
  const listed = new Set(Object.keys(m.outputs));
  for (const f of ['svg', 'png', 'ico'].flatMap((d) => walk(join(KIT, d)))) {
    const rel = relative(REPO, f);
    if (!listed.has(rel)) errs.push(`thừa ${rel}`);
    if (statSync(f).size === 0) errs.push(`rỗng ${rel}`);
  }
  if (errs.length) {
    console.error(`update-badge --check TRƯỢT:\n  ${errs.join('\n  ')}`);
    process.exit(1);
  }
  console.log(`update-badge --check ĐẠT: ${listed.size} tệp đầu ra khớp MANIFEST.json`);
}

async function build() {
  const req = createRequire(join(REPO, 'assets/brand/tsumind/package.json'));
  let sharp;
  try {
    sharp = req('sharp');
  } catch {
    console.error('Thiếu sharp: chạy `npm ci` trong assets/brand/tsumind trước.');
    process.exit(1);
  }
  for (const d of ['svg', 'png', 'ico']) rmSync(join(KIT, d), { recursive: true, force: true });
  const outputs = {};
  const ghi = (rel, buf) => {
    const p = join(KIT, rel);
    mkdirSync(dirname(p), { recursive: true });
    writeFileSync(p, buf);
    outputs[relative(REPO, p)] = sha(buf);
  };
  const raster = (svg, n) =>
    sharp(Buffer.from(svg), { density: (72 * n) / 64 })
      .resize(n, n)
      .png({ compressionLevel: 9, palette: false })
      .toBuffer();

  for (const muc of ['warning', 'critical']) {
    const svg = { kinh: veKinh(muc), nho: veNho(muc), hc: veHc(muc) };
    ghi(`svg/badge-update-${muc}.svg`, Buffer.from(svg.kinh));
    ghi(`svg/badge-update-${muc}-small.svg`, Buffer.from(svg.nho));
    ghi(`svg/badge-update-${muc}-hc.svg`, Buffer.from(svg.hc));
    for (const [kieu, hau] of [
      ['chuan', ''],
      ['hc', '-hc'],
    ]) {
      const bufs = [];
      for (const n of CO) {
        const src = kieu === 'hc' ? svg.hc : CO_NHO.has(n) ? svg.nho : svg.kinh;
        const b = await raster(src, n);
        ghi(`png/badge-update-${muc}${hau}-${n}.png`, b);
        bufs.push([n, b]);
      }
      ghi(`ico/badge-update-${muc}${hau}.ico`, taoIco(bufs));
    }
  }
  const sources = Object.fromEntries(SOURCES.map((s) => [s, sha(readFileSync(join(REPO, s)))]));
  const sorted = Object.fromEntries(Object.entries(outputs).sort(([a], [b]) => a.localeCompare(b)));
  writeFileSync(MANIFEST, JSON.stringify({ v: 1, sinh_boi: SOURCES[0], sources, outputs: sorted }, null, 2) + '\n');
  console.log(`Đã sinh ${Object.keys(sorted).length} tệp vào templates/update-badge/`);
}

if (process.argv.includes('--check')) check();
else await build();
