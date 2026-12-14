# Cài đặt & Chia sẻ ERP BA Kit

Kit gồm **2 phần**, đều nằm trong thư mục cá nhân `~/.claude/` (Windows: `%USERPROFILE%\.claude\`), không tạo file nào trong thư mục dự án:

| Phần | Đường dẫn |
|---|---|
| Sub-agent | `~/.claude/agents/erp-ba.md` |
| Skill (template, quy tắc, hook, script) | `~/.claude/skills/erp-ba-kit/` |

## 1. Đóng gói để gửi (máy người chia sẻ, PowerShell)

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\pack-kit.ps1"
```

Tạo `erp-ba-kit.zip` trên Desktop (không kèm `node_modules`; đường dẫn trong zip dùng `/` nên giải nén đúng cả trên macOS/Linux). Trước khi gửi: kiểm tra trong kit **không có dữ liệu nội bộ** của công ty/khách hàng (kit gốc chỉ chứa quy tắc chung và ví dụ giả lập).

## 2. Cài đặt (máy người nhận)

**Từ GitHub (bản mới nhất, công khai):** https://github.com/anhtrn29/erp-ba-kit

- Nhờ Claude Code: nhắn *"Cài bộ kit từ https://github.com/anhtrn29/erp-ba-kit: chép thư mục `agents` và `skills` trong repo vào `%USERPROFILE%\.claude` của tôi. Nếu máy không có Node.js thì chỉ chép `skills`."*
- Tự làm: trên trang repo bấm **Code → Download ZIP**, rồi (PowerShell):
```powershell
Expand-Archive "$HOME\Downloads\erp-ba-kit-main.zip" -DestinationPath "$env:TEMP" -Force
Copy-Item "$env:TEMP\erp-ba-kit-main\agents", "$env:TEMP\erp-ba-kit-main\skills" "$HOME\.claude\" -Recurse -Force
```
- Cập nhật bản mới: làm lại các bước trên.

**Từ file `erp-ba-kit.zip`** (đóng gói theo mục 1) — Windows (PowerShell):
```powershell
Expand-Archive "$HOME\Downloads\erp-ba-kit.zip" -DestinationPath "$HOME\.claude" -Force
```

macOS / Linux: `unzip -o ~/Downloads/erp-ba-kit.zip -d ~/.claude` (agent, skill, hook dùng được; các script `.ps1` chỉ chạy trên Windows).

Yêu cầu:
- **Claude Code** (agent và skill dạng file trong `~/.claude`).
- **Node.js** trong PATH — để hook chặn ghi đè chạy. Thiếu Node thì hook sẽ **chặn mọi lệnh ghi** của agent (an toàn nhưng không dùng được) → cài Node.
- **Git for Windows** (Git Bash) — Claude Code chạy lệnh hook bằng Git Bash trên Windows.
- **Microsoft Word / Excel** — chỉ cần nếu dùng script chuyển tài liệu Word/Excel sang Markdown (`convert-office.ps1`).
- **Xuất bản nháp sang Word** (`scripts/md2docx.ps1`): cần Node.js + npm; lần chạy đầu tự tải thư viện `docx` (~23 MB, cần Internet). Sơ đồ Mermaid được vẽ thành ảnh bằng **Microsoft Edge** (có sẵn trên Windows) và cần Internet để tải thư viện Mermaid; không có thì sơ đồ giữ dạng mã.

Mở **phiên Claude Code mới** sau khi cài (agent/skill chỉ được nạp lại sau một lúc hoặc ở phiên mới).

## 3. Kiểm tra sau khi cài

Kiểm tra **trực tiếp script hook** (không nhờ agent — agent được dặn tự từ chối sửa file gốc nên sẽ không gọi lệnh ghi, kết quả "bị chặn" khi đó không chứng minh hook chạy). Chạy từng lệnh trong PowerShell:

```powershell
'{"tool_name":"Edit","tool_input":{"file_path":"C:\\test\\SRS-test.md"}}' | node "$HOME\.claude\skills\erp-ba-kit\hooks\guard-draft-only.js"; "exit=$LASTEXITCODE"
```
Đúng: in dòng `[erp-ba-kit] CHẶN: ...` và `exit=2`.

```powershell
'{"tool_name":"Write","tool_input":{"file_path":"C:\\test\\draft-khong-ton-tai.md"}}' | node "$HOME\.claude\skills\erp-ba-kit\hooks\guard-draft-only.js"; "exit=$LASTEXITCODE"
```
Đúng: `exit=0`.

```powershell
& (Join-Path (Split-Path (Split-Path (Get-Command git).Source)) 'bin\bash.exe') -c 'node --version'
```
Đúng: in ra phiên bản Node. Claude Code chạy hook qua **Git Bash**; lệnh này gọi đúng Git Bash (không dùng `bash` trần — trên Windows lệnh đó có thể là bash của WSL) để xác nhận nó tìm thấy Node.

Cả 3 đạt → hook sẵn sàng. Agent nạp hook khi được khởi tạo, nên hãy dùng **phiên Claude Code mới** sau khi cài hoặc sửa kit.

## 4. Tùy biến cho công ty khác

Kit là quy tắc chung; khi dùng cho công ty/dự án khác:
- Tài liệu dự án (Data Dictionary, SRS, WF) luôn được ưu tiên hơn quy ước mặc định của kit — chỉ cần đặt chúng trong thư mục dự án.
- `references/erp-controls.md` mục 11 (Vật tư công trình) chỉ áp dụng cho doanh nghiệp xây lắp/M&E; công ty thương mại/sản xuất sẽ tự bỏ qua.
- Kit dùng cho mọi phân hệ ERP: Mua hàng/Kho/Bán hàng có kiểm soát chi tiết nhất (`erp-controls.md`, `erp-controls-o2c.md`); Kế toán, Nhân sự & Tiền lương, CRM/Hợp đồng, Sản xuất, Tài sản cố định dùng bộ rút gọn `erp-controls-modules.md`. Phân hệ chưa có trong kit thì Claude vẫn viết theo template và QA, đánh dấu `[GIẢ ĐỊNH]` cho phần kiểm soát.
- Có thể nhờ Claude cập nhật kit (thêm control, sửa template) trong phiên Claude Code bình thường. **Không** nhờ agent `erp-ba` sửa kit: hook của agent chặn mọi lệnh ghi vào thư mục `.claude`.
- Dùng skill `/erp-ba-kit` trực tiếp trong phiên chính thì **không có hook bảo vệ** — muốn chặn ghi đè file gốc, hãy gọi qua agent `erp-ba`.
- Sau mỗi lần sửa kit, chạy lại bước 3 ở phiên mới.

## 5. Ghi công

Kit tham khảo ý tưởng từ một số repo mã nguồn mở (giấy phép MIT) — giữ nguyên `references/sources.md` khi phân phối lại.
