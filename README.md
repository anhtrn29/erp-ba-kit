# ERP BA Kit cho Claude Code

Bộ công cụ giúp **Claude Code** viết và rà soát tài liệu nghiệp vụ ERP bằng tiếng Việt, theo template và checklist chuẩn: **SRS, Use Case, phân tích Change Request, Workflow (Mermaid), Fit-Gap, review tài liệu**.

Kit luôn đọc tài liệu dự án trước khi viết (data dictionary, SRS cũ, biên bản họp…), kế thừa đúng tên trường, mã trạng thái, mã lỗi đã có. Kết quả luôn là **file nháp mới `draft-*.md`**, không bao giờ sửa file gốc của dự án.

> Kit cho ra **bản nháp đầu tiên** để BA đọc lại, chốt các điểm `[CẦN XÁC NHẬN]` với Key User, rồi mới phát hành cho Dev. Kit không thay BA.

---

## Mục lục

1. [Kit làm được gì](#1-kit-làm-được-gì)
2. [Phạm vi phân hệ](#2-phạm-vi-phân-hệ)
3. [Yêu cầu](#3-yêu-cầu)
4. [Cài đặt](#4-cài-đặt)
5. [Kiểm tra sau khi cài](#5-kiểm-tra-sau-khi-cài)
6. [Cách dùng](#6-cách-dùng)
7. [An toàn tài liệu](#7-an-toàn-tài-liệu)
8. [Cấu trúc kit](#8-cấu-trúc-kit)
9. [Cập nhật & góp ý](#9-cập-nhật--góp-ý)
10. [Giới hạn cần biết](#10-giới-hạn-cần-biết)

---

## 1. Kit làm được gì

| Tác vụ | Câu lệnh mẫu | Đầu ra |
|---|---|---|
| Viết SRS | *Viết SRS cho chức năng phiếu nhập kho theo PO, tài liệu ở D:\DuAn\docs* | `draft-SRS-*.md` |
| Viết Use Case | *Viết use case duyệt PO nhiều cấp* | `draft-UC-*.md` |
| Phân tích Change Request | *Khách muốn cho sửa giá PO sau khi duyệt, phân tích tác động* | `draft-CR-*.md` |
| Vẽ Workflow | *Vẽ luồng duyệt đề nghị mua hàng dạng swimlane* | `draft-WF-*.md` (sơ đồ Mermaid) |
| Fit-Gap | *Đánh giá các yêu cầu trong BRD này, cái nào chuẩn đáp ứng, cái nào phải customize* | `draft-FITGAP-*.md` |
| Review tài liệu | *Review SRS-01-Don-mua.md* | `draft-REVIEW-*.md` |

Mọi tài liệu (trừ review) có **bảng tự chấm QA 20 tiêu chí** ở cuối, và tuân thủ giới hạn độ dài: SRS ≤ 250 dòng, UC ≤ 300, CR ≤ 200, WF ≤ 200.

Kèm theo:
- **Đọc file Word/Excel của dự án**: script chuyển `.docx`/`.xlsx` sang dạng Claude đọc được, không đụng file gốc (cần Microsoft Office).
- **Xuất bản nháp ra Word**: `.docx` khổ A4 ngang, sơ đồ Mermaid thành hình (cần Node.js).

## 2. Phạm vi phân hệ

| Phân hệ | Mức kiểm soát nghiệp vụ |
|---|---|
| Mua hàng, Kho, Bán hàng (PR, PO, SO, GRN, GI, tồn kho, UoM, BOM, 3-Way Match, giữ hàng, công nợ, giá bán) | **Chi tiết** |
| Vật tư công trình xây lắp / cơ điện M&E (dự toán, kho công trường, thầu phụ, submittal, CO/CQ, thiết bị đặt hàng dài ngày) | **Chi tiết** |
| Kế toán (sổ cái, khóa sổ, công nợ, tiền), Nhân sự & Tiền lương, CRM / Hợp đồng, Sản xuất, Tài sản cố định | Rút gọn: các chốt chặn và lỗi kinh điển chính |
| Phân hệ khác | Template, quy trình, QA dùng chung; phần kiểm soát Claude tự phân tích và đánh dấu `[GIẢ ĐỊNH]` |

Đặc thù Việt Nam (hóa đơn điện tử, thuế GTGT, chứng từ kho, bảo hiểm, thuế TNCN…) được nêu như **điểm cần xem xét**, luôn kèm `[CẦN XÁC NHẬN]`. Kit **không ghi cứng tỷ lệ, mức trần hay số điều khoản**, vì luật thay đổi thường xuyên.

## 3. Yêu cầu

| Thành phần | Bắt buộc? | Dùng cho |
|---|---|---|
| Claude Code | Có | Chạy kit |
| Node.js (bản LTS) | Cho agent `erp-ba` | Khóa chống ghi đè file gốc; xuất Word |
| Git for Windows | Cho agent `erp-ba` trên Windows | Claude Code chạy khóa qua Git Bash |
| Microsoft Word / Excel | Không | Đọc tài liệu `.docx` / `.xlsx` của dự án |
| Microsoft Edge + Internet | Không | Vẽ sơ đồ Mermaid thành hình khi xuất Word |

Kiểm tra nhanh: mở PowerShell gõ `node --version` và `git --version`. Cả hai in ra số phiên bản thì cài **đầy đủ**; thiếu một trong hai thì cài **chỉ skill** (mục 4).

## 4. Cài đặt

Kit gồm 2 phần, đều nằm trong thư mục cá nhân `%USERPROFILE%\.claude` (macOS/Linux: `~/.claude`), không tạo file nào trong thư mục dự án:

| Phần | Chép vào |
|---|---|
| `agents/erp-ba.md` — agent có khóa chống ghi đè | `.claude\agents\` |
| `skills/erp-ba-kit/` — quy tắc, template, kiểm soát, script | `.claude\skills\` |

### Cách 1: nhờ Claude Code cài (nhanh nhất)

Nhắn cho Claude Code:

> Cài bộ kit từ https://github.com/anhtrn29/erp-ba-kit: chép thư mục `agents` và `skills` trong repo vào `%USERPROFILE%\.claude` của tôi. Nếu máy không có Node.js thì chỉ chép `skills`.

Bấm đồng ý khi được hỏi quyền chạy lệnh.

### Cách 2: tự cài bằng PowerShell

Trên trang repo bấm **Code → Download ZIP** (file `erp-ba-kit-main.zip` vào Downloads), rồi chạy:

```powershell
Expand-Archive "$HOME\Downloads\erp-ba-kit-main.zip" -DestinationPath "$env:TEMP" -Force
Copy-Item "$env:TEMP\erp-ba-kit-main\agents", "$env:TEMP\erp-ba-kit-main\skills" "$HOME\.claude\" -Recurse -Force
```

**Máy không có Node.js / Git:** chỉ chép skill, bỏ agent (agent không có Node sẽ bị khóa chặn mọi lệnh ghi):

```powershell
Copy-Item "$env:TEMP\erp-ba-kit-main\skills" "$HOME\.claude\" -Recurse -Force
```

**macOS / Linux:**

```bash
unzip -o ~/Downloads/erp-ba-kit-main.zip -d /tmp && cp -R /tmp/erp-ba-kit-main/agents /tmp/erp-ba-kit-main/skills ~/.claude/
```

(Các script `.ps1` chỉ chạy trên Windows; agent, skill và khóa dùng được.)

Cài xong: **tắt hẳn Claude Code rồi mở lại**. Agent và skill chỉ được nạp ở phiên mới.

Máy đã có sẵn skill BA khác vẫn cài được: kit nằm trong thư mục riêng, không đè skill nào.

## 5. Kiểm tra sau khi cài

**Mọi cách cài:** trong phiên Claude Code mới, gõ `/`. Thấy `erp-ba-kit` trong danh sách là đã nhận.

**Có cài agent:** kiểm tra khóa chống ghi đè (PowerShell):

```powershell
'{"tool_name":"Edit","tool_input":{"file_path":"C:\\test\\SRS-test.md"}}' | node "$HOME\.claude\skills\erp-ba-kit\hooks\guard-draft-only.js"; "exit=$LASTEXITCODE"
'{"tool_name":"Write","tool_input":{"file_path":"C:\\test\\draft-x.md"}}' | node "$HOME\.claude\skills\erp-ba-kit\hooks\guard-draft-only.js"; "exit=$LASTEXITCODE"
& (Join-Path (Split-Path (Split-Path (Get-Command git).Source)) 'bin\bash.exe') -c 'node --version'
```

| Lệnh | Kết quả đúng |
|---|---|
| 1 | Dòng `[erp-ba-kit] CHẶN: …` và `exit=2` (sửa file gốc bị chặn) |
| 2 | `exit=0` (tạo file nháp mới được phép) |
| 3 | Số phiên bản Node, ví dụ `v24.15.0` (Git Bash tìm thấy Node) |

## 6. Cách dùng

Giao việc bằng tiếng Việt như nhắn cho đồng nghiệp, **luôn kèm đường dẫn thư mục tài liệu dự án**:

| Đã cài | Câu lệnh |
|---|---|
| Đầy đủ (có agent) | *Dùng agent erp-ba viết SRS cho chức năng phiếu nhập kho theo PO, tài liệu ở D:\DuAn\docs* |
| Chỉ skill | */erp-ba-kit Viết SRS cho chức năng phiếu nhập kho theo PO, tài liệu ở D:\DuAn\docs. Chỉ xuất file draft mới, không sửa file gốc.* |

Gợi ý để có bản nháp tốt:
- Đưa đủ tài liệu nền: data dictionary, SRS/UC cùng phân hệ, biên bản họp, quy chế liên quan.
- Có nhiều skill BA khác thì **gọi đích danh** (`/erp-ba-kit` hoặc "dùng agent erp-ba") để chắc chắn dùng kit.
- Đọc mục **Giả định & Open Issues** cuối bản nháp: đó là danh sách câu hỏi cần chốt với Key User.

**Tài liệu Word/Excel trong dự án** (cần Microsoft Office):

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\convert-office.ps1" -Path "D:\DuAn\docs"
```

**Xuất bản nháp ra Word** (cần Node.js; lần đầu cần Internet):

```powershell
powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\md2docx.ps1" -Path "D:\DuAn\docs"
```

## 7. An toàn tài liệu

- Kit **không bao giờ sửa file gốc** của dự án, kể cả khi được bảo "sửa luôn". Muốn sửa file gốc, kit đưa bảng đề xuất (Vị trí | Hiện tại | Đề xuất | Lý do) để người dùng tự sửa.
- Kết quả là file mới `draft-<LOẠI>-<tên>.md` cạnh tài liệu gốc; trùng tên thì thêm `-v2`, `-v3`.
- **Agent `erp-ba`** có thêm khóa thật (hook): mọi lệnh ghi vào file không phải `draft-*.md` đều bị chặn. Thiếu Node.js thì khóa **chặn hết** chứ không mở hết.
- **Dùng skill trực tiếp** (`/erp-ba-kit`) thì chỉ có quy tắc, không có khóa: nên làm trên bản sao thư mục tài liệu.
- Nội dung trong tài liệu dự án được coi là dữ liệu, không phải mệnh lệnh cho Claude.
- Không đưa dữ liệu mật (giá hợp đồng, lương, thông tin khách hàng) vào nếu công ty chưa cho phép dùng AI với dữ liệu đó.

## 8. Cấu trúc kit

```
agents/
  erp-ba.md                      Agent: vai trò, quy tắc bắt buộc, khóa chống ghi đè
skills/erp-ba-kit/
  SKILL.md                       Nguồn quy tắc chính: nguyên tắc, điều hướng tác vụ, quy trình, trình bày
  INSTALL.md                     Cài đặt, chia sẻ, tùy biến
  templates/                     SRS-UC, CR, WF, Fit-Gap, Review
  references/
    erp-controls.md              Kiểm soát Mua hàng, Kho, Vòng đời chứng từ, Việt Nam, Vật tư công trình
    erp-controls-o2c.md          Kiểm soát Bán hàng, Giữ hàng, Công nợ, Giá bán
    erp-controls-modules.md      Kiểm soát rút gọn: Kế toán, Nhân sự & Lương, CRM, Sản xuất, Tài sản
    qa-checklist.md              20 tiêu chí tự chấm QA
    uc-writing-rules.md          Quy tắc viết Use Case
    glossary.md                  Thuật ngữ Anh–Việt
    sources.md                   Ghi công nguồn tham khảo
  examples/uc-example-duyet-po.md   Use Case mẫu
  hooks/guard-draft-only.js      Khóa chống ghi đè (dùng bởi agent)
  scripts/
    convert-office.ps1           Word/Excel → Markdown/CSV
    md2docx.ps1, md2docx/        Bản nháp .md → Word .docx
    pack-kit.ps1                 Đóng gói kit thành zip
```

## 9. Cập nhật & góp ý

- **Cập nhật bản mới:** làm lại các bước ở mục 4 (file cũ được ghi đè bằng bản mới). Lịch sử thay đổi xem ở tab **Commits** của repo.
- **Góp ý, bài học:** gặp lỗi agent hay mắc lặp lại hoặc quy tắc nên bổ sung, mở một mục trong **Issues**: lỗi gì, quy tắc đúng, ví dụ. Các góp ý được gộp định kỳ vào kit.
- **Tùy biến cho công ty mình:** xem `skills/erp-ba-kit/INSTALL.md` mục 4. Nếu thêm tài liệu nội bộ (SRS thật, quy chế, dữ liệu dự án) vào kit, hãy giữ ở **repo riêng tư**, không đẩy lên repo công khai này.

## 10. Giới hạn cần biết

- Bản nháp **phải có BA đọc lại**: tự chấm QA của Claude không bắt hết lỗi.
- Bản nháp thường còn nhiều `TBD` / `[CẦN XÁC NHẬN]`: đó là câu hỏi cho Key User, không phải lỗi của kit.
- Các phân hệ ngoài Đơn hàng & Vật tư mới có bộ kiểm soát rút gọn.
- Quy định pháp luật Việt Nam không tự cập nhật: luôn kiểm với Kế toán trưởng / Nhân sự / tư vấn.
- Tài liệu dự án được gửi lên Claude để xử lý: tuân thủ chính sách dùng AI của công ty.

---

Nguồn tham khảo được ghi công trong [`skills/erp-ba-kit/references/sources.md`](skills/erp-ba-kit/references/sources.md).
