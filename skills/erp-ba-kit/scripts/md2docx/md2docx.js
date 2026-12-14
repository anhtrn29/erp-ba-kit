// erp-ba-kit — Chuyển tài liệu Markdown (SRS/UC/CR/WF theo template của kit) sang Word .docx
// Dùng: node md2docx.js <in.md> [out.docx]
//  - Sơ đồ ```mermaid``` được vẽ thành ảnh bằng Microsoft Edge chạy ẩn (cần Internet để tải thư viện Mermaid).
//    Không có Edge / mất mạng → giữ nguyên mã Mermaid dạng khối chữ, kèm ghi chú.
//  - Chỉ đọc file .md, ghi file .docx mới; không sửa file nguồn.
'use strict';
const fs = require('fs');
const os = require('os');
const path = require('path');
const { execFileSync } = require('child_process');
const {
  Document, Packer, Paragraph, TextRun, Table, TableRow, TableCell, WidthType, ShadingType,
  HeadingLevel, AlignmentType, PageOrientation, ImageRun, Header, Footer, PageNumber,
  LevelFormat, BorderStyle, TableLayoutType,
} = require('docx');

const args = process.argv.slice(2);
const draftLabel = args.includes('--draft-label'); // ghi "BẢN NHÁP" ở đầu trang
const [inMd, outArg] = args.filter((a) => !a.startsWith('--'));
if (!inMd || !fs.existsSync(inMd)) { console.error('Cach dung: node md2docx.js <file.md> [file.docx] [--draft-label]'); process.exit(1); }
const outDocx = outArg || inMd.replace(/\.md$/i, '') + '.docx';
const lines = fs.readFileSync(inMd, 'utf8').replace(/^\uFEFF/, '').replace(/\r/g, '').split('\n');

const FONT = 'Arial', CODE = 'Consolas';
const PAGE_W = 16838, MARGIN = 900;              // A4 ngang
const TABLE_W = PAGE_W - 2 * MARGIN;
const BLUE = '1F4E79', HEAD_FILL = 'D9E2F3', NOTE_FILL = 'F2F2F2';
const MAX_IMG_W = 900, MAX_IMG_H = 600;           // px (96 dpi) — vừa trang A4 ngang

// ---------- Mermaid → PNG qua Edge headless ----------
function findEdge() {
  const c = [
    path.join(process.env['ProgramFiles(x86)'] || 'C:/Program Files (x86)', 'Microsoft/Edge/Application/msedge.exe'),
    path.join(process.env.ProgramFiles || 'C:/Program Files', 'Microsoft/Edge/Application/msedge.exe'),
  ];
  return c.find((p) => fs.existsSync(p));
}
const EDGE = findEdge();
const TMP = fs.mkdtempSync(path.join(os.tmpdir(), 'erp-md2docx-'));
let diagramNo = 0;

function renderMermaid(code) {
  if (!EDGE) return null;
  const n = ++diagramNo;
  const html = path.join(TMP, `d${n}.html`);
  const esc = code.replace(/&/g, '&amp;').replace(/</g, '&lt;');
  fs.writeFileSync(html, `<!doctype html><meta charset="utf-8"><style>body{margin:0;background:#fff}</style>
<pre class="mermaid">${esc}</pre>
<script type="module">
import mermaid from "https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs";
mermaid.initialize({ startOnLoad: false, theme: "neutral", securityLevel: "strict" });
try { await mermaid.run(); const r = document.querySelector("svg").getBoundingClientRect();
  document.title = "OK " + Math.ceil(r.width) + "x" + Math.ceil(r.height); }
catch (e) { document.title = "ERR " + e.message; }
</script>`);
  const url = 'file:///' + html.replace(/\\/g, '/');
  const base = ['--headless=new', '--disable-gpu', '--hide-scrollbars', '--no-first-run', '--virtual-time-budget=20000', `--user-data-dir=${path.join(TMP, 'profile')}`];
  try {
    const dom = execFileSync(EDGE, [...base, '--dump-dom', url], { encoding: 'utf8', timeout: 60000, stdio: ['ignore', 'pipe', 'ignore'] });
    const t = (dom.match(/<title>([^<]*)/) || [])[1] || '';
    const m = t.match(/^OK (\d+)x(\d+)/);
    if (!m) { console.warn(`  So do ${n}: khong ve duoc (${t || 'khong tai duoc Mermaid - kiem tra Internet'})`); return null; }
    const w = +m[1], h = +m[2];
    const png = path.join(TMP, `d${n}.png`);
    execFileSync(EDGE, [...base, '--force-device-scale-factor=2', `--window-size=${w + 4},${h + 4}`, `--screenshot=${png}`, url], { timeout: 60000, stdio: 'ignore' });
    if (!fs.existsSync(png)) return null;
    const k = Math.min(1, MAX_IMG_W / w, MAX_IMG_H / h);
    return { data: fs.readFileSync(png), w: Math.round(w * k), h: Math.round(h * k) };
  } catch (e) {
    console.warn(`  So do ${n}: loi khi goi Edge (${e.message.split('\n')[0]})`);
    return null;
  }
}

// ---------- inline: **bold**, `code` ----------
function runs(text, base = {}) {
  const out = [];
  const re = /(\*\*[^*]+\*\*|`[^`]+`)/g;
  let last = 0, m;
  while ((m = re.exec(text))) {
    if (m.index > last) out.push(new TextRun({ text: text.slice(last, m.index), font: FONT, ...base }));
    const t = m[0];
    if (t.startsWith('**')) for (const r of runs(t.slice(2, -2), { ...base, bold: true })) out.push(r);
    else out.push(new TextRun({ text: t.slice(1, -1), font: CODE, color: '7B2C2C', ...base, size: (base.size || 20) - 2 }));
    last = m.index + t.length;
  }
  if (last < text.length) out.push(new TextRun({ text: text.slice(last), font: FONT, ...base }));
  return out.length ? out : [new TextRun({ text: '', font: FONT, ...base })];
}

// ---------- bảng ----------
function splitRow(l) {
  // tách theo | nhưng giữ \| và | nằm trong `code`
  const s = l.trim().replace(/^\|/, '').replace(/\|$/, '');
  const cells = []; let cur = '', inCode = false;
  for (let i = 0; i < s.length; i++) {
    const ch = s[i];
    if (ch === '\\' && s[i + 1] === '|') { cur += '|'; i++; continue; }
    if (ch === '`') inCode = !inCode;
    if (ch === '|' && !inCode) { cells.push(cur.trim()); cur = ''; continue; }
    cur += ch;
  }
  cells.push(cur.trim());
  return cells;
}
function buildTable(rows) {
  const header = rows[0];
  const body = rows.slice(1).filter((r) => !r.every((c) => /^:?-{2,}:?$/.test(c) || c === ''));
  const n = header.length;
  const size = n >= 8 ? 16 : 18;                   // 8pt / 9pt
  const perChar = size === 16 ? 92 : 104, pad = 200;
  // độ rộng cột: tối thiểu đủ chứa từ dài nhất, phần dư chia theo độ dài nội dung
  const minW = Array(n).fill(0), want = Array(n).fill(0);
  for (const r of [header, ...body]) r.forEach((c, i) => {
    if (i >= n) return;
    const codeWords = (c.match(/`[^`]+`/g) || []).map((w) => w.slice(1, -1));
    const t = c.replace(/\*\*|`/g, '');
    const longest = Math.max(1, ...t.split(/[\s/]+/).map((w) => w.length * (codeWords.some((cw) => cw.includes(w)) ? 1.2 : 1)));
    minW[i] = Math.max(minW[i], Math.min(longest, 22) * perChar + pad);
    want[i] = Math.max(want[i], Math.min(t.length, 90) * perChar + pad);
  });
  let widths = minW.slice();
  const rest = TABLE_W - widths.reduce((a, b) => a + b, 0);
  if (rest < 0) {
    const s = widths.reduce((a, b) => a + b, 0);
    widths = widths.map((w) => (w / s) * TABLE_W);
  } else {
    const extra = want.map((w, i) => Math.max(w - minW[i], 0));
    const se = extra.reduce((a, b) => a + b, 0) || 1;
    widths = widths.map((w, i) => w + (extra[i] / se) * rest);
  }
  widths = widths.map((w) => Math.floor(w));
  widths[n - 1] += TABLE_W - widths.reduce((a, b) => a + b, 0);

  const cell = (txt, i, isHead) => new TableCell({
    width: { size: widths[i], type: WidthType.DXA },
    shading: isHead ? { type: ShadingType.CLEAR, color: 'auto', fill: HEAD_FILL } : undefined,
    margins: { top: 40, bottom: 40, left: 80, right: 80 },
    children: (txt.split(/<br\s*\/?>/i)).map((part) => new Paragraph({ spacing: { before: 0, after: 0 }, children: runs(part, { size, bold: isHead || undefined }) })),
  });
  const mkRow = (r, isHead) => new TableRow({ tableHeader: isHead, cantSplit: true, children: Array.from({ length: n }, (_, i) => cell(r[i] ?? '', i, isHead)) });
  return new Table({
    width: { size: TABLE_W, type: WidthType.DXA }, columnWidths: widths, layout: TableLayoutType.FIXED,
    rows: [mkRow(header, true), ...body.map((r) => mkRow(r, false))],
  });
}

function codeBlock(codeLines, note) {
  const out = [];
  if (note) out.push(new Paragraph({ spacing: { after: 40 }, children: [new TextRun({ text: note, italics: true, size: 18, color: '808080', font: FONT })] }));
  for (const cl of codeLines) out.push(new Paragraph({
    shading: { type: ShadingType.CLEAR, color: 'auto', fill: NOTE_FILL }, spacing: { before: 0, after: 0 },
    children: [new TextRun({ text: cl || ' ', font: CODE, size: 17 })],
  }));
  out.push(new Paragraph({ spacing: { after: 120 }, children: [] }));
  return out;
}

// ---------- duyệt Markdown ----------
const children = [];
let title = path.basename(inMd, '.md');
for (let i = 0; i < lines.length; i++) {
  const l = lines[i];
  if (!l.trim()) continue;
  let m;
  if ((m = l.match(/^```(\w*)/))) {
    const lang = m[1]; const code = [];
    while (++i < lines.length && !lines[i].startsWith('```')) code.push(lines[i]);
    if (lang === 'mermaid') {
      const img = renderMermaid(code.join('\n'));
      if (img) children.push(new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 120, after: 120 }, children: [new ImageRun({ type: 'png', data: img.data, transformation: { width: img.w, height: img.h } })] }));
      else children.push(...codeBlock(code, 'Sơ đồ Mermaid (chưa vẽ được thành ảnh — dán mã dưới đây vào công cụ hỗ trợ Mermaid để xem):'));
    } else children.push(...codeBlock(code));
    continue;
  }
  if (l.startsWith('|')) {
    const rows = [];
    while (i < lines.length && lines[i].startsWith('|')) rows.push(splitRow(lines[i++]));
    i--;
    children.push(buildTable(rows), new Paragraph({ spacing: { before: 0, after: 80 }, children: [] }));
    continue;
  }
  if ((m = l.match(/^# (.*)/))) { title = m[1].replace(/^\[[^\]]+\]\s*/, ''); children.push(new Paragraph({ heading: HeadingLevel.TITLE, children: runs(title) })); continue; }
  if ((m = l.match(/^## (.*)/))) { children.push(new Paragraph({ heading: HeadingLevel.HEADING_1, children: runs(m[1]) })); continue; }
  if ((m = l.match(/^### (.*)/))) { children.push(new Paragraph({ heading: HeadingLevel.HEADING_2, children: runs(m[1]) })); continue; }
  if ((m = l.match(/^#{4,6} (.*)/))) { children.push(new Paragraph({ heading: HeadingLevel.HEADING_3, children: runs(m[1]) })); continue; }
  if ((m = l.match(/^> ?(.*)/))) {
    children.push(new Paragraph({
      shading: { type: ShadingType.CLEAR, color: 'auto', fill: NOTE_FILL },
      border: { left: { style: BorderStyle.SINGLE, size: 18, color: BLUE, space: 6 } },
      spacing: { after: 160 }, children: runs(m[1], { italics: true, size: 19 }),
    }));
    continue;
  }
  if ((m = l.match(/^(\s*)[-*] (.*)/))) {
    children.push(new Paragraph({ numbering: { reference: 'bul', level: m[1].length >= 2 ? 1 : 0 }, spacing: { after: 40 }, children: runs(m[2]) }));
    continue;
  }
  if ((m = l.match(/^(\s*)(\d+)\. (.*)/))) {
    children.push(new Paragraph({ indent: { left: m[1].length >= 2 ? 720 : 360, hanging: 300 }, spacing: { after: 40 }, children: runs(`${m[2]}. ${m[3]}`) }));
    continue;
  }
  if (/^-{3,}$/.test(l.trim())) { children.push(new Paragraph({ border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: 'BFBFBF', space: 1 } }, children: [] })); continue; }
  children.push(new Paragraph({ spacing: { after: 100 }, children: runs(l) }));
}

const H = (size, color, before, after, extra = {}) => ({
  run: { font: FONT, size, bold: true, color },
  paragraph: { spacing: { before, after }, keepNext: true, keepLines: true, ...extra },
});
const doc = new Document({
  creator: 'erp-ba-kit', title,
  styles: {
    default: {
      document: { run: { font: FONT, size: 20 } },
      title: H(36, BLUE, 0, 200),
      heading1: H(28, BLUE, 280, 120, { outlineLevel: 0, border: { bottom: { style: BorderStyle.SINGLE, size: 6, color: BLUE, space: 2 } } }),
      heading2: H(23, '2E5C8A', 200, 80, { outlineLevel: 1 }),
      heading3: H(21, '2E5C8A', 160, 60, { outlineLevel: 2 }),
    },
  },
  numbering: { config: [{ reference: 'bul', levels: [
    { level: 0, format: LevelFormat.BULLET, text: '•', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 360, hanging: 240 } } } },
    { level: 1, format: LevelFormat.BULLET, text: '–', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 720, hanging: 240 } } } },
  ] }] },
  sections: [{
    properties: { page: { size: { width: 11906, height: 16838, orientation: PageOrientation.LANDSCAPE }, margin: { top: MARGIN, bottom: MARGIN, left: MARGIN, right: MARGIN } } },
    headers: { default: new Header({ children: [new Paragraph({ alignment: AlignmentType.RIGHT, children: [new TextRun({ text: draftLabel ?`${title} — BẢN NHÁP` : title, font: FONT, size: 16, color: '808080' })] })] }) },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ children: ['Trang ', PageNumber.CURRENT, ' / ', PageNumber.TOTAL_PAGES], font: FONT, size: 16, color: '808080' })] })] }) },
    children,
  }],
});

Packer.toBuffer(doc).then((buf) => {
  fs.writeFileSync(outDocx, buf);
  try { fs.rmSync(TMP, { recursive: true, force: true }); } catch { /* Edge co the con giu file tam */ }
  console.log(`Xong: ${outDocx} (${diagramNo} so do Mermaid)`);
});
