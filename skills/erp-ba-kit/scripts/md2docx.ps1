<#
.SYNOPSIS
  erp-ba-kit — Chuyển tài liệu Markdown (bản nháp SRS/UC/CR/WF) sang Word .docx.

.DESCRIPTION
  - Bảng Markdown → bảng Word (hàng tiêu đề tô màu, lặp lại khi sang trang); tiêu đề → Heading 1/2/3 (chèn được mục lục).
  - Sơ đồ ```mermaid``` → ảnh, vẽ bằng Microsoft Edge chạy ẩn (cần Internet để tải thư viện Mermaid).
    Không vẽ được → giữ mã Mermaid dạng khối chữ.
  - Đầu trang ghi tiêu đề tài liệu; thêm -DraftLabel để ghi kèm "BẢN NHÁP" khi gửi bản chưa duyệt.
  - Khổ A4 ngang. File .md gốc không bị sửa; file .docx ghi cạnh file .md (cùng tên) hoặc theo -OutFile.
  - Lần chạy đầu tự cài thư viện "docx" (npm) vào scripts\md2docx\node_modules.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\md2docx.ps1" -Path ".\docs\draft-SRS-PO-01.md"
.EXAMPLE
  # Chuyển mọi file draft-*.md trong thư mục
  powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\md2docx.ps1" -Path ".\docs"
#>
param(
  [Parameter(Mandatory = $true)][string]$Path,
  [string]$OutFile,
  [switch]$Force,
  [switch]$DraftLabel   # ghi kèm "BẢN NHÁP" ở đầu trang Word (mặc định không ghi)
)
$ErrorActionPreference = 'Stop'
$tool = Join-Path $PSScriptRoot 'md2docx'

if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'Chua cai Node.js (https://nodejs.org) - can de chuyen sang Word.' }
if (-not (Test-Path (Join-Path $tool 'node_modules\docx'))) {
  Write-Host 'Lan dau chay: cai thu vien docx (npm)...'
  Push-Location $tool
  try { npm install --no-audit --no-fund --silent; if ($LASTEXITCODE -ne 0) { throw 'npm install that bai.' } } finally { Pop-Location }
}

$item = Get-Item -LiteralPath $Path
if ($item.PSIsContainer) {
  if ($OutFile) { throw '-OutFile chi dung khi -Path la mot file.' }
  $files = @(Get-ChildItem -LiteralPath $item.FullName -Filter 'draft-*.md' -File)
  if ($files.Count -eq 0) { Write-Host 'Khong co file draft-*.md nao trong thu muc.'; exit 0 }
} else {
  if ($item.Extension -ne '.md') { throw 'Chi nhan file .md' }
  $files = @($item)
}

foreach ($f in $files) {
  $out = if ($OutFile) { $OutFile } else { [IO.Path]::ChangeExtension($f.FullName, '.docx') }
  if ((Test-Path -LiteralPath $out) -and -not $Force) {
    if ((Get-Item -LiteralPath $out).LastWriteTime -ge $f.LastWriteTime) { Write-Host "Bo qua (da moi nhat): $out"; continue }
  }
  Write-Host "Dang chuyen: $($f.Name)"
  $nodeArgs = @((Join-Path $tool 'md2docx.js'), $f.FullName, $out)
  if ($DraftLabel) { $nodeArgs += '--draft-label' }
  node @nodeArgs
  if ($LASTEXITCODE -ne 0) { Write-Warning "Loi khi chuyen $($f.Name)" }
}
