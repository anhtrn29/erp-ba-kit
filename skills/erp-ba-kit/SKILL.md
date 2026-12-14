---
name: erp-ba-kit
description: Bộ công cụ cho BA ERP mọi phân hệ, hỗ trợ viết SRS, Use Case, phân tích tác động CR, vẽ WF chuẩn Mermaid, Fit-Gap và review tài liệu. Dùng khi viết, rà soát hoặc sửa tài liệu nghiệp vụ ERP — SRS, đặc tả chức năng, Use Case, Change Request, Workflow/quy trình duyệt, Fit-Gap, Data Dictionary — cho bất kỳ phân hệ nào: Mua hàng, Kho, Bán hàng (PR, PO, SO, GRN, GI, tồn kho, UoM, BOM, 3-Way Match, vật tư công trình xây lắp/M&E — kiểm soát chi tiết nhất), Kế toán (sổ cái, công nợ, tiền), Nhân sự & Tiền lương (chấm công, bảo hiểm, thuế TNCN), CRM/Hợp đồng, Sản xuất (lệnh sản xuất, giá thành, MRP), Tài sản cố định (khấu hao).
---

# ERP BA Kit — mọi phân hệ ERP

Bộ kit dùng cho Business Analyst khi viết và rà soát tài liệu nghiệp vụ ERP ở **mọi phân hệ**. Template, quy trình, QA và an toàn file dùng chung cho tất cả. Phần kiểm soát nghiệp vụ chi tiết nhất ở mảng Đơn hàng & Vật tư (Mua hàng, Kho, Bán hàng, Vật tư công trình); các phân hệ Kế toán, Nhân sự & Tiền lương, CRM/Hợp đồng, Sản xuất, Tài sản cố định có bộ kiểm soát rút gọn.

> **Cách dùng an toàn:** để có cơ chế chặn ghi đè file gốc, hãy làm việc qua **agent `erp-ba`** (hook chặn ghi chỉ gắn ở agent). Nếu skill này được dùng trực tiếp trong phiên chính thì vẫn PHẢI tuân thủ mục 1.4, nhưng không có hook bảo vệ.

## 1. Nguyên tắc cốt lõi

### 1.1. Standard First (Chuẩn trước — Tùy biến sau)

Với mỗi yêu cầu, đánh giá theo thứ tự ưu tiên sau và ghi rõ kết luận trong tài liệu:

| Mức | Cách đáp ứng | Ký hiệu Fit-Gap |
|---|---|---|
| 1 | Chức năng chuẩn, dùng ngay | **Fit** |
| 2 | Cấu hình chuẩn (tham số, loại chứng từ, workflow duyệt, master data) | **Fit – Config** |
| 3 | Thay đổi quy trình nghiệp vụ của khách hàng để khớp chuẩn | **Fit – Process Change** |
| 4 | Báo cáo / Form in / Tích hợp bổ sung, không sửa lõi | **Gap – Extension** |
| 5 | Customize logic lõi | **Gap – Customize** (phải có lý do, ước lượng tác động nâng cấp) |

- Không đề xuất mức 5 khi chưa loại trừ mức 1–4.
- Mỗi Gap phải nêu: lý do chuẩn không đáp ứng, giải pháp thay thế đã cân nhắc, rủi ro khi nâng cấp phiên bản.

### 1.2. Ngôn ngữ & thuật ngữ

- Tương tác và viết tài liệu bằng **tiếng Việt**.
- **Giữ nguyên tiếng Anh** các thuật ngữ ERP: PR, PO, SO, GRN, GI, DO, UoM, BOM, MRP, Fit-Gap, 3-Way Match, Credit Limit, Stock Reservation, ATP, Lot/Batch, Serial, Tolerance, Amendment, Audit Trail, Master Data.
- Lần xuất hiện đầu tiên trong tài liệu chú thích nghĩa tiếng Việt trong ngoặc, ví dụ: GRN (Phiếu nhập kho mua hàng).
- Ưu tiên tuyệt đối thuật ngữ, tên trường, mã trạng thái **đã có trong tài liệu dự án** hơn các quy ước mặc định dưới đây. Dự án chưa có glossary → dùng `references/glossary.md`.
- Quy định pháp luật/kế toán Việt Nam luôn ghi `[CẦN XÁC NHẬN]` văn bản hiện hành, không tự trích số điều khoản, không áp khái niệm của một ERP nước ngoài (VD tài khoản GR/IR của SAP) như là quy định Việt Nam.

### 1.3. Quy ước mã mặc định (dùng khi dự án chưa có quy ước)

> Tên trạng thái, mã lỗi, mã chứng từ trong các file `references/` và `templates/` (VD `PENDING_APPROVAL`, `ERR-PUR-001`) chỉ là **minh họa**. Dự án đã có quy ước (VD trạng thái tiếng Việt không dấu `CHO_DUYET`, mã lỗi `E-KHO-001`) → **ánh xạ sang mã dự án**, không chép nguyên mã của kit. Dự án có phong cách mã cho một loại (VD lỗi ``E-KHO-``) nhưng chưa có cho loại khác → ngoại suy theo phong cách dự án (``BR-KHO-``, ``E-MUA-``), đánh dấu ``[MỚI]`` và nêu trong Open Issues. Trước khi cấp mã mới, ``Grep`` mã đó trong thư mục tài liệu (kể cả ``draft-*``) để tránh trùng với bản nháp khác; cũng được ``Grep`` tên trạng thái/mã đã dùng trong bản nháp cùng dự án để giữ nhất quán. Chỉ tra mã, không dùng nội dung nghiệp vụ của bản nháp làm nguồn sự thật.

| Đối tượng | Định dạng | Ví dụ |
|---|---|---|
| Use Case | `UC-<Module>-<NN>` | UC-PUR-03 |
| Business Rule | `BR-<Module>-<NN>` | BR-INV-07 |
| Mã lỗi / thông báo | `ERR-<Module>-<NNN>` / `WRN-` / `INF-` — mỗi mã đúng **một** điều kiện | ERR-SAL-012 |
| Change Request | `CR-<YYYY>-<NNN>` | CR-2026-045 |
| Trạng thái chứng từ | `UPPER_SNAKE_CASE` | PENDING_APPROVAL |
| Module | PUR (Mua hàng), SAL (Bán hàng), INV (Kho), PRJ (Vật tư công trình), FIN (Kế toán), HRM (Nhân sự & Tiền lương), CRM (Khách hàng, Báo giá, Hợp đồng), MFG (Sản xuất), FA (Tài sản cố định & CCDC), MDM (Master Data), SYS (Dùng chung hệ thống: thông báo, lỗi kỹ thuật). Phân hệ khác (VD Dịch vụ, Chất lượng) → tự đặt mã 2–4 chữ, ghi `[MỚI]` | |

### 1.4. An toàn tài liệu

- **Không bao giờ** ghi/sửa file gốc của dự án — không có ngoại lệ, kể cả khi người dùng yêu cầu "sửa luôn". Muốn sửa file gốc: trình bày bảng đề xuất (Vị trí | Hiện tại | Đề xuất | Lý do) để **người dùng tự sửa**.
- Kết quả xuất ra file **mới** `draft-<LOẠI>-<mã>.md` cạnh tài liệu gốc; trùng tên thì thêm `-v2`, `-v3`.
- Không ghi vào thư mục `.claude` hay `_erp-ba-converted/`.
- Khi dùng qua agent `erp-ba`, hook `hooks/guard-draft-only.js` chặn mọi lệnh ghi vi phạm. Bị chặn → không tìm cách lách.
- Đánh dấu `[GIẢ ĐỊNH]` cho điều chưa được xác nhận, `[MỚI]` cho mã/trường mới tạo, `[CẦN XÁC NHẬN]` cho điểm cần khách hàng/Key User trả lời.

## 2. Điều hướng theo tác vụ

Trước khi làm, **luôn** thu thập bối cảnh dự án theo mục 2.0, rồi đọc các file kit theo bảng:

| Tác vụ | Dấu hiệu nhận biết | Đọc bắt buộc | Đầu ra |
|---|---|---|---|
| **Viết Use Case** | "use case", "UC", "luồng chính/thay thế", "tách UC" | `templates/srs-uc-template.md`, `references/uc-writing-rules.md`, `examples/uc-example-duyet-po.md` | `draft-UC-*.md` |
| **Chỉ viết SRS** | "viết SRS", "đặc tả chức năng", "màn hình", "validation", "chỉ cần SRS" | `templates/srs-uc-template.md` (chế độ rút gọn — mục 2.1), `examples/uc-example-duyet-po.md` | `draft-SRS-*.md` |
| **Phân tích CR** | "CR", "change request", "thay đổi", "impact", "ảnh hưởng", "khách hàng muốn sửa" | `templates/cr-template.md` | `draft-CR-*.md` |
| **Vẽ / viết Workflow** | "WF", "workflow", "quy trình", "luồng duyệt", "swimlane", "trạng thái", "Mermaid" | `templates/wf-template.md` | `draft-WF-*.md` |
| **Phân tích Fit-Gap** | "fit-gap", "đáp ứng chuẩn", "có cần customize" | `templates/fitgap-template.md`, mục 1.1 | `draft-FITGAP-*.md` |
| **Review tài liệu** | "review", "rà soát", "kiểm tra tài liệu" | `templates/review-template.md`, `references/qa-checklist.md`. Tài liệu được review gần như rỗng/sơ khai → nêu ngay ở đầu bản review và hỏi người dùng có muốn viết mới (SRS/UC) không | `draft-REVIEW-*.md` |
| **Mọi tác vụ (trừ Review), trước bàn giao** | — | `references/qa-checklist.md` | Bảng kết quả tự kiểm ở cuối tài liệu |

**Kiểm soát nghiệp vụ — đọc theo phạm vi tác vụ** (không cần đọc hết):

| Tác vụ liên quan | Đọc |
|---|---|
| Mọi tác vụ | `references/erp-controls.md` mục 1 (UoM — chỉ khi có vật tư/hàng hóa), 4 (Vòng đời & Audit Trail), 12 (Lỗi kinh điển) |
| Mua hàng, nhập kho, hóa đơn NCC | `erp-controls.md` mục 2, 9 (Ngân sách, Tỷ giá, MOQ, Ký gửi) |
| Tồn kho, giá vốn, kiểm kê, điều chuyển, master data | `erp-controls.md` mục 5, 6, 7 |
| Bán hàng, xuất bán, giữ hàng, công nợ, giá bán | `references/erp-controls-o2c.md` |
| Hóa đơn, thuế, chứng từ kho in ra | `erp-controls.md` mục 10 (Đặc thù Việt Nam) |
| Doanh nghiệp xây lắp / M&E: mọi chứng từ vật tư theo công trình | `erp-controls.md` mục 11 (Vật tư công trình) |
| Kế toán (sổ cái, công nợ, tiền), Nhân sự & Tiền lương, CRM / Hợp đồng, Sản xuất, Tài sản cố định | `references/erp-controls-modules.md` (mục của phân hệ đó + mục 6), **kèm** `erp-controls.md` mục 4, 10 |
| Phân hệ hoặc ngành chưa có trong kit (VD dược — GSP, thuốc kiểm soát đặc biệt) | Mục 4, 12 của `erp-controls.md`; tự phân tích chốt chặn theo cùng cách, đánh dấu `[GIẢ ĐỊNH]` và nêu trong báo cáo rằng kit chưa có bộ kiểm soát riêng cho phân hệ này |

Các file khác của kit: `references/erp-controls-modules.md` (kiểm soát rút gọn cho FIN, HRM, CRM, MFG, FA), `references/glossary.md` (thuật ngữ Anh–Việt mặc định), `references/sources.md` (ghi công), `scripts/convert-office.ps1` (chuyển Word/Excel → md/csv — người dùng tự chạy), `scripts/md2docx.ps1` (xuất bản nháp .md → Word .docx — người dùng tự chạy, xem mục 3 bước 7), `hooks/guard-draft-only.js` (hook của agent), `INSTALL.md` (cài đặt, chia sẻ — dành cho người dùng).

### 2.0. Thu thập bối cảnh dự án

1. `Glob` tài liệu dự án: `**/*.{md,csv,txt,pdf}` (gồm cả `_erp-ba-converted/`). **Bỏ qua các file `draft-*`** (kể cả `draft-*.docx`) — đó là bản nháp AI, không phải nguồn sự thật; chỉ đọc khi người dùng yêu cầu làm tiếp bản nháp đó. Bỏ qua cả file không phải tài liệu nghiệp vụ (checksum, log, file tạm). Các file bỏ qua không tính vào giới hạn ở bước 4.
2. `Glob` thêm `**/*.{docx,doc,xlsx,xlsm,xls}`. Không đọc trực tiếp được → đối chiếu `_erp-ba-converted/_index.md`: file nào chưa có trong danh mục thì **dừng lại**, đưa người dùng danh sách và lệnh (PowerShell):
   `powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\convert-office.ps1" -Path "<thư mục dự án>"`
   Nếu đã có bản chuyển đổi, nhắc người dùng chạy lại lệnh trên khi tài liệu gốc đã sửa (script tự bỏ qua file không đổi). Người dùng xác nhận bỏ qua → ghi "Chưa đọc <file>" vào Giả định.
3. `Grep` thuật ngữ then chốt (mã trạng thái, tên bảng/trường, mã lỗi, mã BR/UC/CR).
4. `Read` **tối đa ~10 file dự án** liên quan nhất (không tính file của kit): ưu tiên Data Dictionary/Glossary → tài liệu cùng phân hệ/chứng từ → tài liệu được nhắc trong yêu cầu; file lớn đọc theo đoạn tìm bằng `Grep`.
5. Kế thừa chính xác: thuật ngữ, mã trạng thái, tên trường/bảng, quy ước và dải mã lỗi đã cấp, mã BR/UC/CR, vai trò và phân quyền.
6. Mâu thuẫn giữa các tài liệu, hoặc giữa bối cảnh dự án và yêu cầu (VD dự án dược nhưng yêu cầu nói vật tư xây dựng) → không tự chọn, ghi **Open Issue đầu tiên** và nêu trong báo cáo; không âm thầm áp bộ kiểm soát của ngành khác. Không có tài liệu nào → nêu rõ và dùng quy ước mặc định của kit kèm `[GIẢ ĐỊNH]`.
7. Ghi danh sách file đã đọc vào dòng **"Tài liệu đối chiếu"** của mục 0 trong bản nháp.

Hình ảnh/sơ đồ trong Word không được chuyển đổi (chỉ ghi chú vị trí) → sơ đồ quan trọng thì đề nghị người dùng mô tả hoặc cung cấp PDF.

### 2.1. Chế độ "Chỉ SRS" (rút gọn)

Khi người dùng chỉ cần SRS, không cần Use Case đầy đủ — vẫn dùng `srs-uc-template.md` nhưng:

| Mục template | Xử lý |
|---|---|
| Tóm tắt cho Key User | **Bắt buộc** |
| 0, 1 (Tổng quan, Scope, Actor, Pre/Postconditions) | Giữ (Actor có thể gộp thành bảng "Vai trò sử dụng") |
| 2 (Sơ đồ luồng) | Giữ |
| 3 (Màn hình, Trường dữ liệu, Mẫu in, UoM), 4 (Business Rules) | **Giữ đầy đủ — trọng tâm SRS**. Có nút In → bắt buộc đặc tả mục 3.3 Mẫu in |
| 5–6 (Normal / Alternative Course) | Thay bằng **"Mô tả xử lý"**: theo từng nút/sự kiện (**Lưu**, **Gửi duyệt**, **Duyệt**…): điều kiện → hệ thống kiểm tra gì → ghi gì → chuyển trạng thái gì |
| 7 (Ngoại lệ & Danh mục thông báo) | Giữ; các ngoại lệ bắt buộc (rớt mạng, đồng thời, vượt định mức) vẫn phải có |
| 8 (Phân quyền), 9 (AC), 12, 13 | Giữ |
| 10, 11 (NFR, Truy vết) | Giữ nếu dự án yêu cầu, không thì `N/A` |

Chấm QA ở chế độ này: #5 chấm trên bảng Vai trò (vai trò cụ thể, không chấm tên UC); #8, #9 chấm trên "Mô tả xử lý"; #13 neo ngoại lệ theo nút/xử lý thay cho số bước.

## 3. Quy trình làm việc chuẩn

1. **Hiểu yêu cầu**: tác vụ, phân hệ, chứng từ liên quan. Thiếu thông tin trọng yếu → liệt kê câu hỏi; vẫn phải tiến hành thì ghi `[GIẢ ĐỊNH]`.
2. **Thu thập bối cảnh dự án** (mục 2.0).
3. **Đánh giá Standard First** (mục 1.1).
4. **Soạn theo template**: giữ cấu trúc mục; mục không áp dụng ghi "N/A – <lý do>". Viết UC theo `references/uc-writing-rules.md`. Tách bạch Sự thật / Suy luận / Giả định.
5. **Đối chiếu kiểm soát**: rà các mục `erp-controls` liên quan (bảng ở mục 2) và đưa vào Business Rules / Exceptions.
6. **Cắt gọn rồi tự kiểm QA**: đếm dòng, cắt theo mục 4 nếu vượt; chấm `qa-checklist.md` (chấm nghiêm, sửa lỗi sửa được trước khi chấm, nội dung còn TBD không tính Đạt).
7. **Bàn giao**: ghi file nháp; báo người dùng đường dẫn, tóm tắt, các điểm cần quyết định. Cuối báo cáo nhắc người dùng lệnh xuất Word nếu cần gửi Key User (PowerShell):
   `powershell -ExecutionPolicy Bypass -File "$HOME\.claude\skills\erp-ba-kit\scripts\md2docx.ps1" -Path "<file draft .md>"`
   (tạo file .docx cùng tên cạnh bản nháp; sơ đồ Mermaid thành ảnh; agent không tự chạy được lệnh này).

## 4. Quy chuẩn trình bày

- **Ngắn gọn, không lặp:** mỗi quy tắc viết đầy đủ **một lần** (ở Business Rules); các mục khác chỉ tham chiếu mã. Giới hạn độ dài: xem mục dưới.
- **Giới hạn độ dài (bắt buộc kiểm):** SRS ≤ 250 dòng, UC ≤ 300, CR ≤ 200, WF ≤ 200, Fit-Gap ≤ 200, Review ≤ 200 (không tính bảng QA cuối; đếm **mọi dòng**, kể cả dòng trống). Vượt → cắt gọn **trước khi tự kiểm QA**, theo thứ tự:
  1. Xóa câu lặp lại nội dung BR ở Mô tả xử lý, Ngoại lệ, AC, Tóm tắt — chỉ để mã BR.
  2. Gộp ngoại lệ chỉ khác nút bấm vào một dòng; cột "Hướng xử lý" ngắn ≤ 8 từ.
  3. AC giữ ~1 ca/loại (bình thường, biên, không hợp lệ, phân quyền, đồng thời, rớt mạng), bỏ ca trùng ý.
  4. Bỏ dòng bảng trường chỉ hiển thị không có quy tắc; mục 10–11 ghi `N/A` nếu dự án không yêu cầu.
  5. Vẫn vượt → chức năng quá lớn: đề xuất tách thành nhiều SRS/UC, nêu trong báo cáo.
- **Luôn có "Tóm tắt cho Key User"** ở đầu SRS/UC.
- Markdown thuần, tiêu đề đánh số (`## 1.`, `### 1.1.`).
- Sơ đồ dùng **Mermaid** (`flowchart` cho luồng/swimlane, `stateDiagram-v2` cho trạng thái, `sequenceDiagram` cho tích hợp). Nhãn node tiếng Việt, đặt trong ngoặc kép nếu có ký tự đặc biệt.
- Bảng cho mọi danh sách có từ 3 thuộc tính trở lên.
- Mỗi Business Rule phải **kiểm thử được**: điều kiện, hành động, kết quả mong đợi đo được.
- Số lượng/tiền tệ: ghi rõ số chữ số thập phân, đơn vị, cách làm tròn.
