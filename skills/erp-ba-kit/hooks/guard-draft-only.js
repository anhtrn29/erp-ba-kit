#!/usr/bin/env node
// ERP BA Kit — PreToolUse guard.
// Chỉ cho phép ghi vào file nháp `draft-*.md`; không bao giờ ghi đè file gốc của dự án.
//   - Write: chỉ được tạo file MỚI có tên draft-*.md (không ghi đè file đã tồn tại, kể cả bản nháp cũ → tạo -v2, -v3).
//   - Edit / MultiEdit: chỉ được sửa file draft-*.md.
//   - Mọi trường hợp khác, hoặc lỗi đọc dữ liệu → CHẶN (fail-closed).
// Chặn bằng exit code 2: Claude Code hủy lệnh ghi và gửi nội dung stderr cho Claude.

const fs = require('fs');
const path = require('path');

function block(reason) {
  process.stderr.write(
    `[erp-ba-kit] CHẶN: ${reason}\n` +
    `Quy tắc kit: chỉ ghi ra file nháp mới dạng draft-<LOẠI>-<mã>.md (VD draft-SRS-PO-01.md); ` +
    `file đã tồn tại thì tạo phiên bản -v2, -v3; đề xuất sửa file gốc trình bày dạng bảng để người dùng tự duyệt.\n`
  );
  process.exit(2);
}

let raw = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (c) => (raw += c));
process.stdin.on('end', () => {
  let input;
  try {
    input = JSON.parse(raw.replace(/^﻿/, '').trim()); // bỏ BOM (PowerShell chèn khi pipe)
  } catch (e) {
    block('không đọc được dữ liệu hook (JSON lỗi).');
  }

  const tool = input.tool_name || '';
  const ti = input.tool_input || {};
  const target = ti.file_path || ti.notebook_path || '';

  if (!['Write', 'Edit', 'MultiEdit', 'NotebookEdit'].includes(tool)) process.exit(0);
  if (!target) block(`lệnh ${tool} không có đường dẫn file.`);

  const abs = path.isAbsolute(target) ? target : path.resolve(input.cwd || process.cwd(), target);
  const name = path.basename(abs);
  const segs = path.resolve(abs).split(/[\\/]+/).map((s) => s.toLowerCase());

  // Không cho ghi vào thư mục cấu hình của Claude (agents, skills, commands, settings…) — kể cả file draft-*,
  // tránh việc nội dung trong tài liệu dự án dẫn dụ agent tạo cấu hình lâu dài.
  if (segs.includes('.claude')) {
    block(`không được ghi vào thư mục cấu hình .claude ("${abs}").`);
  }
  // Thư mục bản chuyển đổi do script tạo — chỉ để đọc.
  if (segs.includes('_erp-ba-converted')) {
    block(`không được ghi vào thư mục _erp-ba-converted (bản đọc do script chuyển đổi tạo ra).`);
  }

  if (!/^draft-.+\.md$/i.test(name)) {
    block(`"${name}" không phải file nháp draft-*.md — không được ${tool === 'Write' ? 'tạo/ghi' : 'sửa'} file này.`);
  }

  if (tool === 'Write' && fs.existsSync(abs)) {
    block(`"${name}" đã tồn tại — không ghi đè. Hãy tạo bản mới, VD "${name.replace(/(-v\d+)?\.md$/i, '')}-v2.md", hoặc dùng Edit để sửa bản nháp.`);
  }

  process.exit(0);
});
