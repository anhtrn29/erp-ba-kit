# Bộ quy tắc kiểm soát nội bộ — Đơn hàng & Vật tư ERP

Tài liệu tham chiếu các chốt chặn (controls) và lỗi kinh điển. Khi viết SRS/UC/CR/WF, rà từng mục liên quan và chuyển thành **Business Rule** hoặc **Exception** cụ thể, có mã và kiểm thử được.

> Ký hiệu mức độ: 🔴 Bắt buộc (thiếu là lỗi nghiêm trọng) · 🟠 Nên có · 🟢 Tùy dự án
>
> Tên trạng thái và mã trong file này là minh họa — luôn ánh xạ sang mã đã có của dự án (SKILL.md mục 1.3).

---

## 1. Quản lý Đơn vị tính (UoM)

### 1.1. Phân loại đơn vị trên Master Data vật tư

| Loại UoM | Ý nghĩa | Ví dụ |
|---|---|---|
| **Base UoM** (Đơn vị lưu kho / cơ sở) | Đơn vị duy nhất dùng để ghi sổ tồn kho, tính giá vốn. Mọi giao dịch quy về đơn vị này. | Cái, Kg, Mét |
| **Purchase UoM** (Đơn vị mua) | Đơn vị đặt hàng với NCC, in trên PO. | Thùng (24 cái), Cuộn (100 m) |
| **Sales UoM** (Đơn vị bán) | Đơn vị báo giá/bán cho khách, in trên SO/hóa đơn. | Hộp (6 cái), Lốc |
| **Issue UoM** (Đơn vị xuất dùng/sản xuất) | Đơn vị xuất cho sản xuất/BOM. | Gram, Cm |
| **Pricing UoM** (Đơn vị tính giá) | Có thể khác đơn vị giao dịch (giá theo Kg nhưng mua theo Bao). | Đồng/Kg |

### 1.2. Quy tắc bắt buộc

- 🔴 **UOM-01**: Mỗi vật tư có đúng **1 Base UoM**; **không cho sửa Base UoM** khi vật tư đã phát sinh tồn kho hoặc chứng từ mở (PO/SO/GRN/GI chưa đóng).
- 🔴 **UOM-02**: Mọi cặp quy đổi phải khai báo dạng `1 <Alt UoM> = <Hệ số> <Base UoM>`; hệ số > 0. Không suy ngược bắc cầu ngầm định (Thùng→Hộp→Cái) nếu chưa khai báo.
- 🔴 **UOM-03**: Ghi sổ kho luôn theo Base UoM; chứng từ lưu **cả** số lượng theo UoM giao dịch **và** số lượng quy đổi Base UoM (không tính lại động khi hiển thị, tránh lệch khi hệ số thay đổi sau này).
- 🔴 **UOM-04**: Khi **sửa hệ số quy đổi**: chỉ áp dụng cho chứng từ tạo mới; chứng từ đang mở giữ hệ số đã chốt tại thời điểm tạo (snapshot hệ số trên dòng chứng từ).
- 🟠 **UOM-05**: Đơn vị đếm nguyên (Cái, Chiếc, Bộ) bắt buộc số lượng là **số nguyên** — chặn nhập 1.5 Cái.
- 🟠 **UOM-06**: Phân biệt **hệ số cố định** (Thùng = 24 cái) và **hệ số biến đổi** (Bao gạo ≈ 50 kg, cân thực tế) → biến đổi cần nhập số lượng thực tế cả hai đơn vị (Catch Weight).

### 1.3. Quy tắc làm tròn khi quy đổi

| Hạng mục | Quy tắc khuyến nghị |
|---|---|
| Số chữ số thập phân số lượng | Khai báo theo từng UoM (VD: Cái = 0, Kg = 3, Mét = 2). |
| Thứ tự tính | Quy đổi → **rồi** làm tròn theo độ chính xác của **UoM đích**. Không làm tròn trung gian. |
| Phương pháp làm tròn | Mặc định **Round Half Up**. Xuất kho / giữ hàng cho đơn vị nguyên: **làm tròn lên** để không thiếu hàng; nhận hàng: theo số thực đếm. |
| Chênh lệch làm tròn | Phát sinh chênh lệch nhỏ (VD còn 0.001 kg) → quy định ngưỡng tự động điều chỉnh tồn về 0 (Rounding Write-off) và tài khoản hạch toán. |
| Đơn giá quy đổi | `Đơn giá Base = Đơn giá UoM giao dịch / Hệ số`; giữ ≥ 4–6 số thập phân nội bộ, chỉ làm tròn khi hiển thị/hạch toán. |
| Thành tiền | `Thành tiền = Số lượng (UoM giao dịch) × Đơn giá (UoM giao dịch)` — **không** tính từ Base để tránh lệch so với PO/hóa đơn NCC. |

**Lỗi kinh điển cần chặn**
- Mua 10 Thùng × 24 = 240 Cái; NCC giao lẻ 238 Cái → GRN phải nhận được theo Base UoM, PO hiển thị 9.917 Thùng (làm tròn hiển thị, không làm tròn ghi sổ).
- Xuất 1/3 cuộn = 33.333 m nhiều lần → tồn âm 0.001 m. Cần rule xử lý chênh lệch làm tròn.
- Đổi hệ số Thùng 24→20 khi còn PO mở → GRN tính sai số lượng Base.

---

## 2. Kiểm soát Mua hàng & Nhập kho (Procure-to-Pay)

### 2.1. Luồng chuẩn
`PR → (RFQ/Báo giá) → PO → Duyệt PO → GRN (nhập kho, có thể kèm QC) → Invoice NCC → 3-Way Match → Thanh toán (AP)`

### 2.2. Đối chiếu 3 chiều (3-Way Match)

| Chiều | Đối tượng | So sánh |
|---|---|---|
| 1 | PO | Số lượng đặt, đơn giá, điều khoản, thuế |
| 2 | GRN | Số lượng thực nhận (đạt QC) |
| 3 | Invoice NCC | Số lượng & đơn giá NCC tính tiền |

- 🔴 **P2P-01**: Invoice chỉ được ghi nhận/thanh toán khi `SL Invoice ≤ SL GRN đã nhận (lũy kế) – SL đã lập Invoice trước đó` **và** `Đơn giá Invoice` nằm trong dung sai giá so với PO.
- 🔴 **P2P-02**: Vượt dung sai → Invoice chuyển trạng thái `BLOCKED_FOR_PAYMENT` (chặn thanh toán), cần người có thẩm quyền duyệt (Price/Quantity Variance Approval), lưu lý do.
- 🟠 **P2P-03**: Dung sai giá khai báo cả **% và giá trị tuyệt đối** (VD: ±2% nhưng không quá 500.000đ/dòng) — lấy ngưỡng chặt hơn.
- 🟠 **P2P-04**: Hàng dịch vụ/không nhập kho dùng **2-Way Match** (PO–Invoice) hoặc xác nhận dịch vụ (Service Entry) thay GRN; phải nêu rõ loại PO áp dụng.
- 🟠 **P2P-05**: Chênh lệch giá giữa GRN (giá PO) và Invoice → quy định hạch toán: điều chỉnh giá vốn tồn kho (nếu hàng còn) hoặc vào chênh lệch giá/giá vốn (nếu đã xuất).
- 🔴 **P2P-06**: Chặn trùng hóa đơn: cùng NCC + Số hóa đơn + Ký hiệu + Ngày → cảnh báo/chặn.

### 2.3. Dung sai nhận hàng (Over/Under Delivery Tolerance)

| Tham số | Mô tả | Hành vi |
|---|---|---|
| Over Delivery Tolerance (%) | Cho phép nhận vượt SL PO | Trong ngưỡng → cho nhận, cảnh báo. Vượt ngưỡng → **chặn** (ERR) hoặc yêu cầu duyệt, tùy cấu hình. |
| Unlimited Over Delivery | Cờ cho phép nhận không giới hạn | Chỉ bật cho vật tư đặc thù (hàng rời, hóa chất). |
| Under Delivery Tolerance (%) | Cho phép đóng dòng PO khi nhận thiếu | SL thiếu trong ngưỡng → dòng PO tự động đóng (`DELIVERY_COMPLETED`); ngoài ngưỡng → dòng còn mở (`PARTIALLY_RECEIVED`). |
| Thứ tự ưu tiên cấu hình | Dòng PO > Vật tư–NCC (Info Record) > Nhóm vật tư > Mặc định hệ thống | |

- 🔴 **P2P-07**: Kiểm tra dung sai trên **lũy kế** các GRN của dòng PO, không chỉ GRN hiện tại.
- 🔴 **P2P-08**: Nhận hàng phải gắn với PO đã duyệt (`APPROVED`/`RELEASED`); chặn GRN cho PO `DRAFT`/`PENDING_APPROVAL`/`CLOSED`/`CANCELLED`. PO đang có Amendment chờ duyệt vẫn nhận hàng theo **phiên bản đã duyệt trước đó** (DOC-09) — không chặn nhận hàng chỉ vì đang điều chỉnh.
- 🟠 **P2P-09**: Hàng trả lại NCC (Return to Vendor) giảm SL đã nhận lũy kế, mở lại dòng PO nếu cần, và phát sinh Debit Note.

### 2.4. Khóa sửa sau khi duyệt / đã phát sinh nhập kho

| Trạng thái PO | Được sửa | Không được sửa |
|---|---|---|
| `DRAFT` / `REJECTED` | Toàn bộ | — |
| `PENDING_APPROVAL` | Không sửa (phải Recall về `DRAFT`) | Toàn bộ |
| `APPROVED`, chưa GRN | Sửa qua **Amendment** (tạo phiên bản mới, duyệt lại nếu thay đổi giá trị/số lượng/NCC) | NCC, Loại tiền (nên chặn hẳn) |
| `PARTIALLY_RECEIVED` | Tăng SL, sửa ngày giao, ghi chú qua Amendment | Giảm SL dưới SL đã nhận; đổi vật tư, UoM, kho nhận của dòng đã nhận; đổi đơn giá nếu đã có Invoice |
| Đã Invoice | Chỉ ghi chú/ngày giao | Đơn giá, SL đã Invoice, thuế |
| `CLOSED` / `CANCELLED` | Không | Toàn bộ |

- 🔴 **P2P-10**: Mọi thay đổi làm **tăng giá trị** PO vượt ngưỡng (VD > 5% hoặc vượt hạn mức duyệt của người duyệt trước) → bắt buộc **duyệt lại**.
- 🔴 **P2P-11**: Phân tách nhiệm vụ (SoD): người tạo PO ≠ người duyệt PO ≠ người nhận hàng (GRN) ≠ người ghi nhận Invoice.
- 🟠 **P2P-12**: PR → PO: SL PO lũy kế không vượt SL PR đã duyệt (hoặc trong dung sai); PR đã chuyển hết sang PO thì đóng.

---

## 3. Kiểm soát Bán hàng & Xuất kho (Order-to-Cash)

→ Tách sang `references/erp-controls-o2c.md` (O2C-01..19: giữ hàng/ATP, concurrency, Credit Limit, xuất kho; PRC: giá bán; BO: giao một phần/backorder). Chỉ đọc khi tác vụ liên quan bán hàng/xuất bán. Concurrency và chống trùng (O2C-06, O2C-07, O2C-11) áp dụng cho **mọi** chứng từ trừ tồn/giữ hàng — kể cả xuất vật tư cho công trình.

---

## 4. Vòng đời chứng từ & Lưu vết (Audit Trail)

### 4.1. Vòng đời chuẩn (áp dụng cho PR/PO/SO; điều chỉnh tên theo dự án)

```
DRAFT → PENDING_APPROVAL → APPROVED → (IN_PROGRESS / PARTIALLY_RECEIVED|DELIVERED) → COMPLETED → CLOSED
          ↓        ↑ Recall          ↓ Amendment → PENDING_APPROVAL (nếu cần duyệt lại)
       REJECTED → DRAFT                CANCELLED (chỉ khi chưa phát sinh chứng từ sau)
```

### 4.2. Quy tắc chuyển trạng thái

- 🔴 **DOC-01**: Mọi chuyển trạng thái phải định nghĩa trong **State Transition Table**: Trạng thái nguồn → Hành động → Điều kiện (guard) → Trạng thái đích → Vai trò được phép → Hệ quả (side effect: giữ hàng, hạch toán, thông báo).
- 🔴 **DOC-02**: Chuyển trạng thái **không định nghĩa = bị cấm**. Không cho sửa trực tiếp trường Status qua giao diện/import.
- 🔴 **DOC-03**: Kiểm tra trạng thái hiện tại tại thời điểm lưu (tránh 2 người cùng duyệt/hủy một chứng từ — optimistic locking).
- 🟠 **DOC-04**: Luồng duyệt nhiều cấp theo giá trị/loại chứng từ/phòng ban; người tạo không tự duyệt; quy định ủy quyền (Delegation) khi vắng mặt và thời hạn ủy quyền.

### 4.3. Hủy chứng từ (Cancel)

| Tình huống | Quy tắc |
|---|---|
| Chưa phát sinh chứng từ sau (PO chưa GRN, SO chưa GI) | Cho phép Cancel, bắt buộc nhập **lý do**; giải phóng Reservation/ngân sách đã cam kết. |
| Đã phát sinh một phần | Không Cancel toàn bộ; dùng **Short Close** (đóng phần còn lại) cho các dòng chưa thực hiện. |
| Đã phát sinh toàn bộ / đã hạch toán | Cấm Cancel; phải đảo chứng từ con theo thứ tự ngược (Invoice → GRN/GI → PO/SO). |
| Kỳ kế toán đã khóa | Chứng từ đảo ghi vào kỳ mở hiện tại, tham chiếu chứng từ gốc. |

- 🔴 **DOC-05**: Không xóa vật lý (hard delete) chứng từ đã qua Draft. Draft xóa được nhưng nên giữ log.
- 🔴 **DOC-06**: Số chứng từ cấp theo dãy số liên tục, **không tái sử dụng** số của chứng từ đã hủy.

### 4.4. Điều chỉnh (Amendment)

- 🔴 **DOC-07**: Amendment tạo **phiên bản mới** (Revision No. tăng dần), giữ nguyên số chứng từ; lưu snapshot phiên bản cũ.
- 🔴 **DOC-08**: Xác định trường nào thay đổi thì **bắt buộc duyệt lại** (giá, SL, NCC/KH, điều khoản thanh toán, tổng giá trị vượt ngưỡng) và trường nào không (ghi chú, ngày giao trong biên độ).
- 🟠 **DOC-09**: Trong khi Amendment chờ duyệt: phiên bản đã duyệt trước vẫn là phiên bản hiệu lực cho GRN/GI (hoặc chặn giao dịch — phải quy định rõ).
- 🟠 **DOC-10**: In lại PO/SO sau Amendment phải thể hiện số Revision và gửi lại cho đối tác.

### 4.5. Audit Trail

- 🔴 **DOC-11**: Ghi log cho mọi tạo/sửa/xóa/chuyển trạng thái: `Ai – Khi nào (timestamp server) – Chứng từ/Dòng – Trường – Giá trị cũ – Giá trị mới – Hành động – Lý do – Kênh (UI/API/Import/Job)`.
- 🔴 **DOC-12**: Audit log **chỉ thêm (append-only)**, không ai sửa/xóa được kể cả Admin; có thời gian lưu trữ theo quy định (VD ≥ 10 năm cho chứng từ kế toán theo pháp luật Việt Nam — `[CẦN XÁC NHẬN]` với Kế toán trưởng).
- 🟠 **DOC-13**: Lưu vết thay đổi **Master Data** nhạy cảm: giá mua/bán, hạn mức công nợ, hệ số UoM, thông tin ngân hàng NCC, dung sai.
- 🟠 **DOC-14**: Có màn hình/ báo cáo tra cứu lịch sử theo chứng từ và theo người dùng.

---

## 5. Master Data & Quản trị dữ liệu gốc

- 🟠 **MDM-01**: Tách vật tư 3 lớp: **Vật tư chung** (mã, tên, Base UoM, loại: nguyên liệu / bán thành phẩm / thành phẩm / dịch vụ / vật tư tiêu hao / MRO) → **Vật tư–Kho/Site** (tồn an toàn, điểm đặt hàng, lead time theo kho) → **Vật tư–NCC** (giá, lead time, MOQ, dung sai riêng).
- 🔴 **MDM-02**: Trạng thái vật tư (VD Active / Phase-out / Discontinued / Blocked) và NCC (Approved / Probationary / Blocked / Inactive) phải chặn giao dịch tương ứng: NCC Blocked không được tạo PO; vật tư Discontinued không được tạo PR/PO mới nhưng vẫn xuất được tồn còn lại.
- 🔴 **MDM-03**: Kiểm tra trùng khi tạo NCC/KH/vật tư (Mã số thuế, tên chuẩn hóa, số tài khoản ngân hàng).
- 🔴 **MDM-04**: Thay đổi dữ liệu nhạy cảm (tài khoản ngân hàng NCC, hạn mức công nợ, giá, hệ số UoM, dung sai) cần **duyệt 2 người** (maker–checker) và lưu Audit Trail.
- 🟠 **MDM-05**: Giá, BOM, hệ số quy đổi có **ngày hiệu lực** (effective from/to); không sửa đè bản ghi cũ.

## 6. Tồn kho, Giá vốn & Khóa sổ

- 🔴 **INV-01**: Phương pháp tính giá xuất kho khai báo theo vật tư/công ty, chỉ dùng các phương pháp mà chế độ kế toán đang áp dụng cho phép (thường gặp: Bình quân gia quyền — cuối kỳ hoặc tức thời, Nhập trước xuất trước, Thực tế đích danh — `[CẦN XÁC NHẬN]` danh sách hiện hành) và **nhất quán trong năm tài chính** (thay đổi phải có quyết định và thuyết minh). Giá tiêu chuẩn (Standard Cost) chỉ dùng cho **kế toán quản trị/nội bộ** nếu có nhu cầu, không thay giá xuất kho trên sổ kế toán tài chính.
- 🔴 **INV-02**: **Hàng về chưa có hóa đơn**: phải quy định rõ cách ghi nhận theo chế độ kế toán đang áp dụng — `[CẦN XÁC NHẬN]` với Kế toán trưởng. Thường gặp: nhập kho theo **giá tạm tính** (giá PO) và ghi nhận công nợ phải trả tạm; khi có hóa đơn thì điều chỉnh chênh lệch (hàng còn tồn → điều chỉnh giá trị tồn; đã xuất → điều chỉnh giá vốn/chi phí). Tài khoản trung gian kiểu GR/IR của một số ERP nước ngoài chỉ là thiết kế hệ thống, phải ánh xạ về hệ thống tài khoản Việt Nam. Cuối kỳ có báo cáo **hàng đã nhận chưa có hóa đơn** để Kế toán đối chiếu.
- 🔴 **INV-03**: **Chi phí mua (Landed Cost)** — vận chuyển, thuế NK, bảo hiểm — phân bổ vào giá trị tồn kho theo tiêu thức (giá trị / số lượng / trọng lượng); phân bổ sau khi hàng đã xuất một phần → phần đã xuất vào giá vốn.
- 🔴 **INV-04**: Điều chỉnh tồn kho (kiểm kê, hỏng, mất) bắt buộc **mã lý do** và **duyệt** theo giá trị.
- 🟠 **INV-05**: Kiểm kê luân phiên theo ABC (gợi ý: A hàng tháng, B hàng quý, C hàng năm; dung sai chênh lệch A 0.5%, B 1%, C 2%). Khi kiểm kê: **đóng băng** giao dịch vị trí đang đếm.
- 🔴 **INV-06**: Cấm ghi sổ vào kỳ đã khóa; chứng từ trễ hạn ghi vào kỳ mở và tham chiếu chứng từ gốc. Quy định thời điểm khóa kho trước khóa sổ kế toán.
- 🟠 **INV-07**: Chuyển kho 2 bước (Xuất chuyển → Hàng đi đường → Nhận chuyển) cho kho khác địa điểm; chuyển giữa các pháp nhân (Intercompany) phải sinh cặp chứng từ bán–mua với giá chuyển nhượng.
- 🟠 **INV-08**: Lô/Serial: truy vết xuôi–ngược (từ lô NVL tới khách hàng và ngược lại), sẵn sàng thu hồi (recall).

## 7. Trả hàng, PO khung & Tích hợp

- 🔴 **RET-01**: Trả hàng NCC (RTV) tham chiếu GRN gốc, SL trả ≤ SL đã nhận – đã trả; sinh Debit Note/giảm công nợ phải trả. Khách trả hàng (RMA) tham chiếu GI/hóa đơn gốc, kiểm tra chất lượng trước khi nhập lại tồn khả dụng.
- 🟠 **PO-01**: PO khung (Blanket/Contract) theo dõi 3 số: **Cam kết – Đã gọi hàng (Release) – Đã nhận**; chặn Release vượt giá trị/số lượng khung và hết hiệu lực.
- 🔴 **INT-01**: Mọi giao dịch nhận qua tích hợp (EDI, API, import) phải có **khóa chống trùng (idempotency key)** — gửi lại cùng một thông điệp không tạo chứng từ thứ hai.
- 🟠 **INT-02**: Quy định cơ chế retry, hàng đợi lỗi, đối soát định kỳ giữa hai hệ thống và người chịu trách nhiệm xử lý lỗi tích hợp.
- 🟠 **INT-03**: Hạn mức duyệt PO theo giá trị phải là **ma trận cấu hình** (loại PO × giá trị × phòng ban), không hard-code; xác nhận ngưỡng với khách hàng.

## 8. KPI tham khảo cho mảng Đơn hàng & Vật tư

| KPI | Mục tiêu tham khảo |
|---|---|
| Thời gian chu trình PO (tạo → duyệt) | < 3 ngày |
| Tỷ lệ giao đúng hạn của NCC | > 95% |
| Tỷ lệ đáp ứng đơn hàng bán (Fill Rate) | > 98% |
| Độ chính xác tồn kho nhóm A | > 99% |
| Hàng tồn chậm luân chuyển / chết | < 5% giá trị tồn |

---

## 9. Kiểm soát bổ sung: Ngân sách, Tỷ giá, MOQ, Ký gửi

> Giá bán (PRC) và Giao một phần/Backorder (BO) nằm ở `references/erp-controls-o2c.md`.

### 9.1. Kiểm tra ngân sách (Budget Check)
- 🔴 **BUD-01**: Xác định thời điểm kiểm tra: PR (giữ chỗ – pre-commitment), PO duyệt (cam kết – commitment), Invoice (thực chi – actual). Khi PO thay PR thì giải phóng phần đã giữ ở PR.
- 🔴 **BUD-02**: Kiểm tra và ghi cam kết **trong cùng giao dịch** với việc duyệt (tránh 2 PO cùng lấy phần ngân sách cuối).
- 🔴 **BUD-03**: Hủy PO / Short Close / giảm giá trị qua Amendment → **giải phóng** cam kết tương ứng ngay.
- 🟠 **BUD-04**: Hành vi khi vượt: Cảnh báo / Chặn / Cho phép duyệt vượt bởi cấp có thẩm quyền — phải ghi rõ cấu hình, kèm lý do bắt buộc.
- 🟠 **BUD-05**: Định nghĩa rõ giá trị so sánh: trước hay sau thuế, có gồm thuế GTGT được khấu trừ không, quy đổi ngoại tệ theo tỷ giá nào.

### 9.2. Đa tiền tệ & Tỷ giá
- 🔴 **FX-01**: Chứng từ ngoại tệ lưu **cả nguyên tệ và giá trị quy đổi VND**, kèm tỷ giá và nguồn tỷ giá (ngân hàng nào, mua/bán/chuyển khoản).
- 🔴 **FX-02**: Tỷ giá trên PO chỉ dùng để ước tính/duyệt/ngân sách. Giá trị nhập kho ghi theo tỷ giá giao dịch thực tế tại thời điểm ghi nhận (phần đã ứng trước cho NCC dùng tỷ giá ngày ứng trước) — `[CẦN XÁC NHẬN]` với Kế toán trưởng theo chế độ kế toán đang áp dụng.
- 🔴 **FX-03**: Chênh lệch tỷ giá khi thanh toán ghi vào doanh thu/chi phí tài chính, **không** điều chỉnh lại giá trị tồn kho/giá vốn.
- 🟠 **FX-04**: Đánh giá lại số dư công nợ ngoại tệ cuối kỳ là nghiệp vụ Kế toán — chỉ ghi nhận ảnh hưởng, không đặc tả trong phạm vi Kho/Mua-Bán trừ khi được yêu cầu.

### 9.3. MOQ & Bội số đặt hàng
- 🟠 **MOQ-01**: Theo Vật tư–NCC: SL đặt tối thiểu (MOQ) và bội số đặt hàng (Order Multiple, VD bội số 12). SL PO không thỏa → cảnh báo, gợi ý làm tròn lên; không tự đổi SL khi chưa có xác nhận của người dùng.
- 🟠 **MOQ-02**: MRP/đề xuất mua tự động phải áp dụng MOQ và bội số khi sinh PR/PO.

### 9.4. Hàng ký gửi (Consignment)
- 🔴 **CSG-01**: Hàng của NCC ký gửi tại kho mình: quản lý số lượng riêng (tồn ký gửi), **không** thuộc tồn kho sở hữu, không hạch toán giá trị; khi lấy dùng/bán mới phát sinh nghĩa vụ mua (quyết toán ký gửi) và công nợ NCC.
- 🔴 **CSG-02**: Hàng của mình gửi bán tại khách/đại lý: vẫn là tồn kho của mình (hàng gửi đi bán) cho đến khi bên nhận xác nhận đã bán; doanh thu ghi nhận theo thời điểm đó.
- 🟠 **CSG-03**: Báo cáo tồn khả dụng và giữ hàng phải phân biệt rõ tồn sở hữu và tồn ký gửi.

---

## 10. Đặc thù Việt Nam (Tuân thủ)

> Các quy định dưới đây là điểm cần **xem xét** khi đặc tả; văn bản pháp luật thay đổi thường xuyên → luôn ghi `[CẦN XÁC NHẬN]` văn bản hiện hành với Kế toán trưởng/tư vấn thuế trước khi chốt. Không trích số điều khoản khi chưa kiểm chứng.

- 🔴 **VN-01 Hóa đơn điện tử đầu vào (3-Way Match)**: Khi ghi nhận Invoice NCC, đối chiếu thêm: MST người bán khớp Vendor Master; ký hiệu, số, ngày hóa đơn; mã của cơ quan thuế (nếu là hóa đơn có mã); kiểm tra **trạng thái hóa đơn** (hợp lệ / đã hủy / bị điều chỉnh / bị thay thế) trên cổng tra cứu của cơ quan thuế trước khi thanh toán; lưu file XML gốc làm chứng từ. Hóa đơn điều chỉnh/thay thế phải liên kết với hóa đơn gốc và chạy lại 3-Way Match.
- 🔴 **VN-02 Thời điểm lập hóa đơn bán hàng**: Theo nguyên tắc chung, thời điểm lập hóa đơn là khi chuyển giao quyền sở hữu/quyền sử dụng hàng hóa, không phụ thuộc đã thu tiền → đặc tả rõ liên kết GI ↔ hóa đơn, cảnh báo GI đã ghi sổ mà chưa lập hóa đơn. **Hợp đồng xây lắp**: thời điểm lập hóa đơn thường gắn với nghiệm thu/bàn giao khối lượng hoàn thành theo hợp đồng `[CẦN XÁC NHẬN]` — thuộc phân hệ hợp đồng/doanh thu, không gắn với phiếu xuất vật tư cho công trình.
- 🔴 **VN-03 Thuế GTGT trên từng dòng**: Thuế suất xác định theo vật tư/nhóm hàng (có thể có chính sách giảm thuế theo từng thời kỳ); quy định **làm tròn tiền thuế** theo dòng hay theo tổng hóa đơn để khớp hóa đơn điện tử; hàng khuyến mại, hàng biếu tặng, hàng tiêu dùng nội bộ có cách thể hiện hóa đơn và tính thuế riêng.
- 🟠 **VN-04 Chứng từ kho**: Phiếu nhập kho, Phiếu xuất kho, Biên bản kiểm nghiệm vật tư, Biên bản kiểm kê, Phiếu xuất kho kiêm vận chuyển nội bộ (dùng khi điều chuyển hàng giữa các địa điểm, thường phải lập dưới dạng điện tử). Mẫu biểu theo chế độ kế toán doanh nghiệp đang áp dụng (chế độ cho doanh nghiệp lớn hoặc doanh nghiệp nhỏ và vừa — xác nhận văn bản hiện hành).
- 🟠 **VN-05 Đồng tiền & ngôn ngữ**: Đồng tiền ghi sổ mặc định VND (trừ khi đơn vị đủ điều kiện dùng ngoại tệ); chứng từ kế toán thể hiện bằng tiếng Việt (có thể kèm tiếng nước ngoài).
- 🟠 **VN-06 Mã số thuế**: Validate định dạng MST doanh nghiệp (10 số, đơn vị phụ thuộc 13 số dạng `XXXXXXXXXX-XXX`); lưu ý cá nhân có thể dùng số định danh cá nhân làm MST — `[CẦN XÁC NHẬN]` quy định hiện hành.
- 🟠 **VN-07 Lưu trữ chứng từ**: Chứng từ kế toán dùng trực tiếp để ghi sổ và lập báo cáo tài chính phải lưu trữ dài hạn (thường tối thiểu 10 năm) — áp dụng cho Audit Trail (DOC-12) và file hóa đơn XML.

---

## 11. Vật tư công trình (Xây lắp / Cơ điện M&E)

Áp dụng khi doanh nghiệp là nhà thầu: vật tư được mua, cấp và tính chi phí **theo từng công trình**. Cấu trúc gốc: **Dự án / Công trình → Hạng mục (WBS) → Dự toán vật tư (BOQ × định mức)**. Mọi tài liệu cho mảng này phải nêu rõ chứng từ gắn ở cấp nào (công trình, hạng mục hay tổ đội).

> Tên vai trò, mã hạng mục, tỷ lệ hao hụt dưới đây là ví dụ → thay bằng quy ước của dự án; tài khoản kế toán chi phí công trình `[CẦN XÁC NHẬN]` với Kế toán trưởng.

### 11.1. Dự toán & Kiểm soát vượt định mức
- 🔴 **PRJ-01**: Mọi PR, PO, phiếu nhập/xuất/điều chuyển liên quan công trình **bắt buộc** gắn mã công trình + hạng mục (WBS). Chặn lưu chứng từ của kho công trường nếu thiếu mã. Đây là điều kiện để tập hợp chi phí vật tư vào giá thành công trình.
- 🔴 **PRJ-02**: Kiểm soát theo dự toán: `SL PR lũy kế (vật tư × hạng mục) ≤ SL dự toán × (1 + dung sai)`. Vượt → cảnh báo hoặc chặn, chuyển duyệt **phát sinh** (theo cấu hình). Kiểm tra cả **giá trị**: đơn giá PO so với đơn giá dự toán.
- 🔴 **PRJ-03**: Dự toán có **phiên bản** (gốc, điều chỉnh, phát sinh/Variation Order). Điều chỉnh dự toán phải duyệt (QS/Ban dự toán → Giám đốc dự án) và lưu lịch sử. PR/PO tham chiếu phiên bản đang hiệu lực tại thời điểm tạo.
- 🟠 **PRJ-04**: Vật tư ngoài dự toán (không có trong BOQ): chỉ được đề nghị qua luồng phát sinh có lý do, không cho mua thẳng.

### 11.2. Mua hàng & Nhận hàng tại công trường
- 🟠 **PRJ-05**: Được gom PR của nhiều công trình vào một PO (mua tập trung), nhưng **mỗi dòng PO giữ phân bổ** công trình/hạng mục và SL tương ứng; GRN phân bổ đúng theo đó.
- 🔴 **PRJ-06**: **Giao thẳng công trình**: NCC giao tới công trường; GRN do thủ kho công trường hoặc chỉ huy trưởng lập, kèm biên bản giao nhận có chữ ký (đính kèm ảnh/scan). 3-Way Match và dung sai nhận (P2P-01..08) vẫn áp dụng như kho tổng.
- 🔴 **PRJ-07**: **Vật tư do chủ đầu tư cấp**: nhận vào kho công trường nhưng **không** thuộc tồn kho sở hữu, không phát sinh công nợ/giá trị mua (tương tự CSG-01); theo dõi số lượng riêng để quyết toán với chủ đầu tư.

### 11.3. Kho công trường & Điều chuyển
- 🔴 **PRJ-08**: Mỗi công trình có kho riêng (hoặc vị trí riêng), gắn thủ kho công trường; người dùng chỉ thấy và thao tác chứng từ của công trình được phân công (phạm vi dữ liệu theo công trình).
- 🔴 **PRJ-09**: Điều chuyển kho tổng ↔ công trường, công trường ↔ công trường theo **2 bước** (Xuất chuyển → Hàng đi đường → Xác nhận nhận). Chênh lệch khi nhận → biên bản và xử lý trách nhiệm; hàng đi đường quá N ngày chưa xác nhận → cảnh báo.
- 🟠 **PRJ-10**: Điều chuyển giữa các công trình đồng thời chuyển **chi phí**: giảm chi phí công trình chuyển đi, tăng chi phí công trình nhận, theo giá xuất kho.

### 11.4. Xuất vật tư cho thi công
- 🔴 **PRJ-11**: Phiếu xuất cho thi công ghi rõ hạng mục và người nhận (tổ đội / thầu phụ). SL xuất lũy kế theo hạng mục so với dự toán; vượt → chỉ huy trưởng duyệt, kèm lý do.
- 🟠 **PRJ-12**: Kiểm soát theo tiến độ (nếu dự án yêu cầu): `SL được phép xuất = Khối lượng nghiệm thu/kế hoạch × Định mức tiêu hao × (1 + % hao hụt cho phép)`. Xuất vượt mức này → cảnh báo, báo cáo hao hụt bất thường.
- 🟠 **PRJ-13**: Hiện trường mạng chập chờn: thao tác lưu phải có chống trùng (O2C-11) và quy định rõ có hỗ trợ ghi nhận offline/đồng bộ sau hay không.

### 11.5. Vật tư cấp cho thầu phụ
- 🔴 **PRJ-14**: Phân biệt **vật tư cấp theo hợp đồng** (trừ vào giá trị thanh toán thầu phụ) và **vật tư mượn/tạm ứng** (phải hoàn trả). Theo dõi số dư vật tư theo từng thầu phụ × hợp đồng.
- 🔴 **PRJ-15**: Quyết toán vật tư thầu phụ: `Chênh lệch = Đã cấp − (Khối lượng nghiệm thu × Định mức × (1 + hao hụt cho phép)) − Đã hoàn trả`. Chênh lệch dương → trừ tiền khi thanh toán. Không chốt thanh toán cuối cho thầu phụ khi chưa quyết toán vật tư.

### 11.6. Thu hồi, Kiểm kê & Đóng công trình
- 🟠 **PRJ-16**: Vật tư thừa thu hồi về kho tổng hoặc chuyển công trình khác: hoàn nhập theo giá đã xuất, giảm chi phí công trình. Vật tư kém phẩm chất → kho chờ xử lý/thanh lý, không trộn vào tồn tốt.
- 🔴 **PRJ-17**: Kiểm kê kho công trường định kỳ và **trước khi đóng công trình**; lập **Bảng quyết toán vật tư công trình**: Dự toán – Thực mua – Thực nhận – Thực xuất – Thu hồi – Tồn – Hao hụt (so với định mức).
- 🔴 **PRJ-18**: Điều kiện đóng công trình trên hệ thống: tồn kho công trường = 0 (đã thu hồi/chuyển), không còn PR/PO mở, không còn phiếu chưa duyệt, hàng đi đường = 0, đã quyết toán vật tư thầu phụ và vật tư chủ đầu tư cấp. Sau khi đóng: chặn mọi chứng từ mới gắn công trình đó.
- 🟠 **PRJ-19**: Công cụ dụng cụ, thiết bị thi công luân chuyển (giàn giáo, cốp pha, máy cầm tay) quản lý theo **cấp phát – thu hồi** và phân bổ chi phí nhiều kỳ, không xử lý như vật tư tiêu hao. Nếu ngoài phạm vi, ghi rõ N/A.

### 11.7. Đặc thù nhà thầu cơ điện (MEP)
- 🔴 **PRJ-22**: **Phê duyệt vật tư (Material Submittal) & danh mục hãng được duyệt**: vật tư/thiết bị chính phải thuộc danh mục hãng/model đã được chủ đầu tư/tư vấn phê duyệt cho công trình. PR/PO chặn hoặc cảnh báo (theo cấu hình) khi chọn mã ngoài danh mục; lưu số hồ sơ phê duyệt trên dòng PO.
- 🔴 **PRJ-23**: **CO/CQ & kiểm tra vật tư đầu vào**: GRN cho vật tư/thiết bị yêu cầu CO (chứng nhận xuất xứ)/CQ (chứng nhận chất lượng) phải đính kèm hồ sơ hoặc đánh dấu "chờ bổ sung"; có biên bản kiểm tra vật tư (nội bộ hoặc cùng tư vấn giám sát). Vật tư chưa đủ hồ sơ để ở tồn **chờ kiểm tra**, chưa được xuất thi công (theo cấu hình). Hồ sơ này phục vụ nghiệm thu và hoàn công.
- 🟠 **PRJ-24**: **Thiết bị đặt hàng dài ngày** (chiller, AHU, tủ điện, máy phát…): theo dõi các mốc (duyệt bản vẽ chế tạo, nghiệm thu tại xưởng – FAT, giao hàng theo đợt/kiện); giao một phần theo cụm; quản lý serial; ghi nhận bảo hành (thời hạn, tính từ ngày giao hàng hay ngày bàn giao) để bàn giao cho chủ đầu tư.
- 🟠 **PRJ-25**: **Vật tư cắt đoạn** (cáp điện, ống, máng/thang cáp): nhập theo cuộn/rulô/cây, xuất theo mét — khai báo UoM và hệ số rõ ràng (UOM-06 nếu chiều dài thực tế mỗi cuộn khác nhau). Quyết định theo dõi tồn theo từng cuộn/đoạn hay theo tổng mét (theo giá trị vật tư); hao hụt cắt đoạn theo định mức; đoạn ngắn dưới ngưỡng sử dụng chuyển phế liệu có duyệt.

### 11.8. Chi phí & Phân quyền
- 🔴 **PRJ-20**: Giá trị vật tư xuất cho công trình tập hợp vào chi phí sản xuất kinh doanh dở dang **theo công trình/hạng mục** — tài khoản và cách phân bổ `[CẦN XÁC NHẬN]` theo chế độ kế toán đang áp dụng.
- 🔴 **PRJ-21**: Ma trận duyệt điển hình (ví dụ): PR vật tư trong dự toán → chỉ huy trưởng; vượt dự toán/phát sinh → QS + Giám đốc dự án; xuất vượt định mức → chỉ huy trưởng; điều chỉnh dự toán → Ban dự toán + Giám đốc dự án. SoD: người lập dự toán ≠ người duyệt phát sinh; thủ kho công trường ≠ người duyệt xuất vượt.

### 11.9. KPI tham khảo

| KPI | Cách tính |
|---|---|
| Tỷ lệ thực xuất / dự toán theo hạng mục | SL xuất lũy kế / SL dự toán |
| Hao hụt thực tế so với định mức | (Thực xuất − Định mức × KL nghiệm thu) / (Định mức × KL nghiệm thu) |
| Giá trị tồn kho công trường | Theo công trình, cảnh báo khi công trình sắp bàn giao |
| Vật tư thầu phụ chưa quyết toán | Giá trị chênh lệch theo thầu phụ |
| Hàng đi đường quá hạn | Số phiếu điều chuyển chưa xác nhận > N ngày |

---

## 12. Danh mục lỗi kinh điển cần rà soát nhanh

> Mã `O2C-`, `PRC-`, `BO-` được định nghĩa trong `references/erp-controls-o2c.md`.

| # | Lỗi | Control liên quan |
|---|---|---|
| 1 | Sửa Base UoM/hệ số khi còn tồn hoặc chứng từ mở | UOM-01, UOM-04 |
| 2 | Làm tròn trung gian gây lệch tồn | UOM-03, mục 1.3 |
| 3 | Kiểm tra dung sai chỉ trên GRN hiện tại, quên lũy kế | P2P-07 |
| 4 | Thanh toán hóa đơn khi chưa nhận hàng / vượt giá | P2P-01, P2P-02 |
| 5 | Sửa giá PO sau khi đã có Invoice | P2P bảng 2.4 |
| 6 | Hai SO cùng giữ một lô cuối cùng → tồn âm | O2C-06, O2C-07 |
| 7 | Bấm lưu 2 lần tạo 2 phiếu xuất | O2C-11 |
| 8 | Chỉ kiểm tra Credit Limit lúc tạo SO, không kiểm lại lúc xuất | O2C-13 |
| 9 | Hủy PO/SO đã phát sinh chứng từ con | Mục 4.3 |
| 10 | Người tạo tự duyệt chứng từ của mình | P2P-11, DOC-04 |
| 11 | Reservation không tự giải phóng → "giữ ảo" | O2C-03 |
| 12 | Không lưu snapshot phiên bản cũ khi Amendment | DOC-07 |
| 13 | Tích hợp gửi lại tạo chứng từ trùng | INT-01 |
| 14 | Quên chi phí mua (Landed Cost) / GRNI cuối kỳ | INV-02, INV-03 |
| 15 | Ghi sổ vào kỳ đã khóa | INV-06 |
| 16 | Sửa tài khoản ngân hàng NCC không qua duyệt | MDM-04 |
| 17 | Điều chỉnh tồn kho không lý do / không duyệt | INV-04 |
| 18 | Nhân viên tự hạ giá bán / tăng chiết khấu không qua duyệt | PRC-01, PRC-02 |
| 19 | Hai PO cùng lấy phần ngân sách cuối; hủy PO không giải phóng ngân sách | BUD-02, BUD-03 |
| 20 | Điều chỉnh giá vốn theo chênh lệch tỷ giá khi thanh toán | FX-03 |
| 21 | Thanh toán hóa đơn điện tử đã bị hủy/thay thế; MST người bán không khớp | VN-01 |
| 22 | Làm tròn thuế GTGT khác cách hóa đơn điện tử → lệch vài đồng | VN-03 |
| 23 | Tính hàng ký gửi của NCC vào tồn kho sở hữu | CSG-01 |
| 24 | Giao thiếu nhưng không tạo backorder, hoặc backorder không bao giờ đóng | BO-02, BO-03 |
| 25 | Chứng từ vật tư không gắn công trình/hạng mục → không tính được giá thành | PRJ-01 |
| 26 | Mua/xuất vượt dự toán mà không ai được cảnh báo | PRJ-02, PRJ-11 |
| 27 | Dự toán bị sửa đè, không biết PR dựa trên phiên bản nào | PRJ-03 |
| 28 | Vật tư chủ đầu tư cấp bị tính vào tồn kho / công nợ | PRJ-07 |
| 29 | Điều chuyển sang công trường không xác nhận nhận → mất hàng đi đường | PRJ-09 |
| 30 | Thanh toán hết cho thầu phụ khi chưa quyết toán vật tư đã cấp | PRJ-15 |
| 31 | Đóng công trình khi còn tồn kho, PO mở hoặc hàng đi đường | PRJ-18 |
| 32 | Mua thiết bị ngoài danh mục hãng đã được chủ đầu tư phê duyệt | PRJ-22 |
| 33 | Xuất thi công vật tư chưa có CO/CQ, thiếu hồ sơ khi nghiệm thu | PRJ-23 |
| 34 | Tồn cáp/ống theo tổng mét lệch thực tế vì không theo dõi đoạn thừa | PRJ-25 |
