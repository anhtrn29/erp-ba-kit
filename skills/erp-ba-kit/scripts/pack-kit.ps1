<#
.SYNOPSIS
  erp-ba-kit — Đóng gói kit (agent erp-ba + skill erp-ba-kit) thành file zip để chia sẻ.
.DESCRIPTION
  - Bỏ thư mục node_modules (máy nhận tự cài lại khi chạy md2docx lần đầu).
  - Đường dẫn trong zip dùng dấu "/" chuẩn → giải nén đúng trên Windows, macOS, Linux.
  - Mặc định ghi ra Desktop: erp-ba-kit.zip
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\pack-kit.ps1"
#>
param([string]$OutFile = (Join-Path ([Environment]::GetFolderPath('Desktop')) 'erp-ba-kit.zip'))
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem

$root = Join-Path $HOME '.claude'
$items = @()
$items += Get-Item (Join-Path $root 'agents\erp-ba.md')
$items += Get-ChildItem (Join-Path $root 'skills\erp-ba-kit') -Recurse -File |
  Where-Object { $_.FullName -notmatch '[\\/]node_modules[\\/]' }

if (Test-Path -LiteralPath $OutFile) { Remove-Item -LiteralPath $OutFile -Force }
$zip = [IO.Compression.ZipFile]::Open($OutFile, [IO.Compression.ZipArchiveMode]::Create)
try {
  foreach ($f in $items) {
    $rel = $f.FullName.Substring($root.Length).TrimStart('\', '/').Replace('\', '/')
    [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $f.FullName, $rel, [IO.Compression.CompressionLevel]::Optimal) | Out-Null
  }
} finally { $zip.Dispose() }
Write-Host ("Da dong goi {0} file -> {1} ({2:N0} KB)" -f $items.Count, $OutFile, ((Get-Item $OutFile).Length / 1KB))
Write-Host 'Truoc khi gui: kiem tra kit khong chua du lieu noi bo cua cong ty/khach hang.'
