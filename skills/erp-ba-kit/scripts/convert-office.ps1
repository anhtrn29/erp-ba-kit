<#
.SYNOPSIS
  ERP BA Kit — Chuyển tài liệu Word/Excel sang Markdown/CSV để agent erp-ba đọc được.

.DESCRIPTION
  - Word (.docx/.doc)  -> Markdown (.md): giữ Heading, danh sách, bảng (pipe table).
  - Excel (.xlsx/.xlsm/.xls) -> mỗi sheet 1 file CSV UTF-8.
  - File gốc được mở ở chế độ CHỈ ĐỌC, không bị thay đổi.
  - Kết quả ghi vào thư mục con "_erp-ba-converted" (giữ cấu trúc thư mục con), kèm _index.md.
  - Bỏ qua file đã chuyển nếu bản chuyển mới hơn bản gốc (dùng -Force để chuyển lại).
  Yêu cầu: Microsoft Word / Excel cài trên máy.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\convert-office.ps1" -Path "D:\DuAn\TaiLieu"
#>
param(
  [Parameter(Mandatory = $true)][string]$Path,
  [string]$OutDir,
  [switch]$Force
)

$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)

$item = Get-Item -LiteralPath $Path
if ($item.PSIsContainer) {
  $root = $item.FullName
  # Lọc theo đuôi bằng Where-Object: trên Windows PowerShell 5.1, -Include bị bỏ qua khi dùng với -LiteralPath
  $files = @(Get-ChildItem -LiteralPath $root -Recurse -File |
    Where-Object { $_.Extension -match '^\.(docx?|xlsx|xlsm|xls)$' -and $_.Name -notlike '~$*' -and $_.FullName -notlike '*\_erp-ba-converted\*' })
} else {
  $root = $item.DirectoryName
  if ($item.Extension -notmatch '^\.(docx?|xlsx|xlsm|xls)$') { Write-Error "Chi ho tro .docx/.doc/.xlsx/.xlsm/.xls: $($item.Name)"; exit 1 }
  $files = @($item)
}
if (-not $OutDir) { $OutDir = Join-Path $root '_erp-ba-converted' }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

function Get-OutBase($f) {
  $rel = $f.FullName.Substring($root.Length).TrimStart('\')
  $relDir = Split-Path $rel -Parent
  $dir = if ($relDir) { Join-Path $OutDir $relDir } else { $OutDir }
  New-Item -ItemType Directory -Force -Path $dir | Out-Null
  return (Join-Path $dir ([IO.Path]::GetFileNameWithoutExtension($f.Name)))
}

function Clean-Text([string]$s) {
  if ($null -eq $s) { return '' }
  $s = $s -replace "[\r\a\f]", "`n" -replace "\v", "`n"
  return $s.Trim()
}

function Convert-Table($t) {
  $grid = @{}; $maxRow = 0; $maxCol = 0
  foreach ($c in $t.Range.Cells) {
    $txt = (Clean-Text $c.Range.Text) -replace "`n+", '<br>' -replace '\|', '\|'
    $grid["$($c.RowIndex),$($c.ColumnIndex)"] = $txt
    if ($c.RowIndex -gt $maxRow) { $maxRow = $c.RowIndex }
    if ($c.ColumnIndex -gt $maxCol) { $maxCol = $c.ColumnIndex }
  }
  $lines = New-Object System.Collections.Generic.List[string]
  for ($r = 1; $r -le $maxRow; $r++) {
    $cells = for ($k = 1; $k -le $maxCol; $k++) { $v = $grid["$r,$k"]; if ($null -eq $v) { '' } else { $v } }
    $lines.Add('| ' + ($cells -join ' | ') + ' |')
    if ($r -eq 1) { $lines.Add('|' + ((1..$maxCol | ForEach-Object { '---' }) -join '|') + '|') }
  }
  return $lines
}

function Convert-Word($word, $f, $outBase) {
  # ConfirmConversions=false, ReadOnly=true, AddToRecentFiles=false, PasswordDocument giả:
  # file có mật khẩu sẽ báo lỗi ngay thay vì mở hộp thoại ẩn làm treo script.
  $doc = $word.Documents.Open($f.FullName, $false, $true, $false, 'erp-ba-no-password')
  try {
    $out = New-Object System.Collections.Generic.List[string]
    $out.Add("> Chuyển đổi tự động từ ``$($f.Name)`` lúc $(Get-Date -Format 'yyyy-MM-dd HH:mm') — bản đọc tham khảo, KHÔNG phải tài liệu gốc.")
    # Track changes: chấp nhận trong bộ nhớ (tài liệu mở chỉ đọc, đóng không lưu → file gốc không đổi)
    $revCount = 0; try { $revCount = $doc.Revisions.Count } catch {}
    if ($revCount -gt 0) {
      try { $doc.Revisions.AcceptAll(); $out.Add("> ⚠ Tài liệu gốc có $revCount thay đổi đang theo dõi (track changes) chưa chấp nhận — bản này hiển thị nội dung SAU KHI chấp nhận tất cả. Xác nhận với tác giả trước khi coi là chính thức.") }
      catch { $out.Add("> ⚠ Tài liệu gốc có $revCount thay đổi đang theo dõi (track changes) — nội dung dưới đây có thể lẫn phần đã bị xóa.") }
    }
    $cmtCount = 0; try { $cmtCount = $doc.Comments.Count } catch {}
    if ($cmtCount -gt 0) { $out.Add("> Tài liệu gốc có $cmtCount bình luận (comment) — không được chuyển sang bản này.") }
    $out.Add('')
    $tables = @()
    foreach ($t in $doc.Tables) { $tables += [pscustomobject]@{ Start = $t.Range.Start; End = $t.Range.End; Obj = $t } }
    $tables = @($tables | Sort-Object Start)
    $ti = 0
    foreach ($p in $doc.Paragraphs) {
      $r = $p.Range
      $rs = $r.Start
      while ($ti -lt $tables.Count -and $rs -ge $tables[$ti].End) { $ti++ }
      if ($ti -lt $tables.Count -and $rs -ge $tables[$ti].Start) {
        if (-not $tables[$ti].Done) {
          $tables[$ti] | Add-Member -NotePropertyName Done -NotePropertyValue $true -Force
          $out.Add(''); foreach ($l in (Convert-Table $tables[$ti].Obj)) { $out.Add($l) }; $out.Add('')
        }
        continue
      }
      $text = (Clean-Text $r.Text) -replace "`n+", ' '
      if ($r.InlineShapes.Count -gt 0 -and -not $text) { $out.Add('[Hình ảnh / sơ đồ trong tài liệu gốc]'); continue }
      if (-not $text) { if ($out.Count -gt 0 -and $out[$out.Count - 1] -ne '') { $out.Add('') }; continue }
      $lvl = [int]$p.OutlineLevel
      if ($lvl -ge 1 -and $lvl -le 6) {
        $num = ''; try { $num = ([string]$r.ListFormat.ListString).Trim() } catch {}
        if ($num -and $text -notlike "$num*") { $text = "$num $text" }   # giữ số mục (VD "3.2") để trích dẫn được
        $out.Add(''); $out.Add(('#' * $lvl) + ' ' + $text); $out.Add('')
      } elseif ($r.ListFormat.ListType -ne 0) {
        $indent = '  ' * [Math]::Max(0, $r.ListFormat.ListLevelNumber - 1)
        $ls = [string]$r.ListFormat.ListString
        $bullet = if ($ls -match '^[0-9A-Za-z]{1,4}[\.\)]$') { $ls } else { '-' }
        $out.Add("$indent$bullet $text")
      } else {
        $out.Add($text)
      }
    }
    [IO.File]::WriteAllText("$outBase.md", ($out -join "`r`n"), $utf8)
    return @("$outBase.md")
  } finally {
    $doc.Close($false) | Out-Null
  }
}

function Convert-Excel($xl, $f, $outBase) {
  # UpdateLinks=0, ReadOnly=true, Password giả: file có mật khẩu báo lỗi thay vì treo
  $wb = $xl.Workbooks.Open($f.FullName, 0, $true, [Type]::Missing, 'erp-ba-no-password')
  $written = @()
  try {
    $idx = 0
    foreach ($ws in $wb.Worksheets) {
      $idx++
      $safe = ($ws.Name -replace '[\\/:*?"<>|\s]+', '_')
      $target = "$outBase`__{0:D2}_{1}.csv" -f $idx, $safe   # số thứ tự sheet tránh trùng tên ("A B" và "A_B")
      $ws.Copy()                                  # tạo workbook tạm chỉ chứa sheet này
      $tmp = $xl.ActiveWorkbook
      try {
        try { $tmp.SaveAs($target, 62) }          # xlCSVUTF8 (Excel 2016+)
        catch { $target = [IO.Path]::ChangeExtension($target, '.txt'); $tmp.SaveAs($target, 42) }  # Unicode Text (tab) dự phòng
      } finally { $tmp.Close($false) | Out-Null }
      $written += $target
    }
  } finally { $wb.Close($false) | Out-Null }
  return $written
}

$word = $null; $xl = $null
$index = New-Object System.Collections.Generic.List[string]
$index.Add('# Danh mục tài liệu đã chuyển đổi (erp-ba-kit)')
$index.Add('')
$index.Add('| File gốc | Sửa đổi lần cuối | File chuyển đổi | Ghi chú |')
$index.Add('|---|---|---|---|')
try {
  foreach ($f in $files) {
    $outBase = Get-OutBase $f
    $isWord = $f.Extension -match '^\.docx?$'
    $existing = if ($isWord) { @(Get-Item -LiteralPath "$outBase.md" -ErrorAction SilentlyContinue) } else { @(Get-ChildItem -Path "$outBase`__*" -ErrorAction SilentlyContinue) }
    $rel = $f.FullName.Substring($root.Length).TrimStart('\')
    if (-not $Force -and $existing.Count -gt 0 -and ($existing | Where-Object { $_.LastWriteTime -lt $f.LastWriteTime }).Count -eq 0) {
      Write-Host "Bo qua (da moi nhat): $rel"
      $index.Add("| $rel | $($f.LastWriteTime.ToString('yyyy-MM-dd HH:mm')) | $(($existing | ForEach-Object { $_.FullName.Substring($OutDir.Length).TrimStart('\') }) -join '<br>') | Không đổi |")
      continue
    }
    Write-Host "Dang chuyen: $rel"
    try {
      if ($isWord) {
        if (-not $word) {
          $word = New-Object -ComObject Word.Application; $word.Visible = $false; $word.DisplayAlerts = 0
          $word.AutomationSecurity = 3   # msoAutomationSecurityForceDisable: không chạy macro trong file nhận từ bên ngoài
        }
        $outs = Convert-Word $word $f $outBase
      } else {
        if (-not $xl) {
          $xl = New-Object -ComObject Excel.Application; $xl.Visible = $false; $xl.DisplayAlerts = $false
          $xl.AutomationSecurity = 3     # tắt macro
          $xl.EnableEvents = $false      # không chạy macro sự kiện (Workbook_Open…)
        }
        $outs = Convert-Excel $xl $f $outBase
      }
      $index.Add("| $rel | $($f.LastWriteTime.ToString('yyyy-MM-dd HH:mm')) | $(($outs | ForEach-Object { $_.Substring($OutDir.Length).TrimStart('\') }) -join '<br>') | OK |")
    } catch {
      $msg = ($_.Exception.Message -replace '\s+', ' ' -replace '\|', '/').Trim()
      Write-Warning "Loi khi chuyen $rel : $msg"
      $hint = if ($msg -match 'password|mật khẩu') { ' (file có mật khẩu — mở bằng tay, lưu bản không mật khẩu rồi chạy lại)' } else { '' }
      $index.Add("| $rel | $($f.LastWriteTime.ToString('yyyy-MM-dd HH:mm')) | — | LỖI: $msg$hint |")
    }
  }
} finally {
  if ($word) { $word.Quit(); [void][Runtime.InteropServices.Marshal]::ReleaseComObject($word) }
  if ($xl) { $xl.Quit(); [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl) }
}
$indexPath = Join-Path $OutDir '_index.md'
if (-not $item.PSIsContainer -and (Test-Path -LiteralPath $indexPath)) {
  # Chạy cho một file: giữ các dòng cũ của file khác, chỉ thay dòng của file vừa chuyển
  $newRows = @($index | Select-Object -Skip 4)
  $keys = $newRows | ForEach-Object { ($_ -split '\|')[1].Trim() }
  $old = [IO.File]::ReadAllLines($indexPath, [Text.Encoding]::UTF8)
  $kept = @($old | Select-Object -Skip 4 | Where-Object { $_ -and ($keys -notcontains ($_ -split '\|')[1].Trim()) })
  $index = @($old | Select-Object -First 4) + $kept + $newRows
}
[IO.File]::WriteAllText($indexPath, ($index -join "`r`n"), $utf8)
Write-Host "Xong. Ket qua: $OutDir"
