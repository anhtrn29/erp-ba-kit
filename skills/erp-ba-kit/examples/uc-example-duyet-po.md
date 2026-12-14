# [UC-PUR-04] Duyệt đơn mua hàng

> **VÍ DỤ MẪU CỦA KIT** — minh họa mức chi tiết mong đợi. Mã trường, mã lỗi, hạn mức, vai trò ở đây là **giả lập**; khi viết cho dự án thật PHẢI thay bằng quy ước của dự án (đọc Data Dictionary/SRS hiện có). Không sao chép số liệu sang tài liệu thật.

## 0. Thông tin tài liệu

| Thuộc tính | Giá trị |
|---|---|
| Mã UC / Tên | UC-PUR-04 — Duyệt đơn mua hàng |
| Phân hệ | PUR |
| Yêu cầu gốc | BRD-PUR mục 4.3 (giả lập) |
| Kết luận Fit-Gap | Fit – Config (workflow duyệt nhiều cấp theo giá trị là chức năng chuẩn; chỉ cấu hình ma trận hạn mức) |
| Mức độ ưu tiên | Must |
| Tần suất sử dụng | ~120 PO/ngày; đỉnh ~300 PO/ngày vào 3 ngày cuối tháng |
| Phiên bản / Ngày / Người viết | v1.0 / 2026-12-14 / BA mẫu |
| Tài liệu đối chiếu | BRD-PUR, WF-PUR-01 Vòng đời PO, Data Dictionary PUR (đều giả lập) |

## Tóm tắt cho Key User (đọc trong 3 phút)

- **Chức năng làm gì:** Cho người có thẩm quyền duyệt hoặc từ chối đơn mua hàng trước khi gửi nhà cung cấp.
- **Ai dùng, khi nào:** Trưởng phòng Mua hàng, Giám đốc tài chính, Tổng giám đốc — khi có đơn mua chờ mình duyệt.
- **Quy tắc quan trọng nhất:**
  - Số cấp duyệt tùy giá trị đơn (đến 50 triệu: 1 cấp; đến 500 triệu: 2 cấp; trên nữa: 3 cấp).
  - Không ai được tự duyệt đơn do mình lập.
  - Ở cấp duyệt cuối, hệ thống kiểm tra ngân sách còn đủ; không đủ thì không duyệt được.
  - Từ chối bắt buộc ghi lý do; đơn quay về người lập.
  - Hai người cùng bấm duyệt một đơn thì chỉ một người thành công.
- **Không làm trong phạm vi này:** tạo/sửa đơn mua, gửi đơn cho nhà cung cấp, cấu hình ma trận duyệt.
- **Cần anh/chị quyết định:** có cho Tổng giám đốc duyệt vượt ngân sách không (TBD-1); đơn chờ duyệt lâu có tự nhắc/chuyển cấp không (TBD-2).

## 1. Tổng quan & Scope

### 1.1. Mô tả
Công ty cần kiểm soát cam kết chi tiêu trước khi gửi đơn cho nhà cung cấp, tránh mua vượt ngân sách hoặc mua sai giá. Chức năng cho phép người có thẩm quyền xem xét PO đang chờ duyệt và duyệt hoặc từ chối theo hạn mức giá trị của mình. Kết quả: PO hợp lệ chuyển sang `APPROVED` để gửi NCC, ngân sách được cam kết; PO bị từ chối quay về người tạo kèm lý do.

### 1.2. Phạm vi

| Trong phạm vi | Ngoài phạm vi |
|---|---|
| Duyệt / từ chối PO hàng hóa và dịch vụ, mọi chi nhánh | Tạo / sửa PO (UC-PUR-03) |
| Duyệt nhiều cấp theo ma trận hạn mức giá trị | Duyệt Amendment PO (UC-PUR-06, dùng lại luồng này) |
| Kiểm tra ngân sách khi duyệt cấp cuối | Gửi PO cho NCC qua email/EDI (UC-PUR-05) |
| Ủy quyền duyệt khi vắng mặt (chỉ áp dụng, không cấu hình) | Cấu hình ma trận duyệt (Master Data) |

### 1.3. Actor

| Loại | Vai trò nghiệp vụ | Mục tiêu |
|---|---|---|
| Primary | Người duyệt PO (Trưởng phòng Mua hàng / Giám đốc tài chính / Tổng giám đốc theo hạn mức) | Ra quyết định duyệt hoặc từ chối PO trong hạn mức của mình |
| Secondary | Nhân viên mua hàng (người tạo PO) | Nhận kết quả duyệt |
| Secondary | Phân hệ Ngân sách (FIN) | Kiểm tra và ghi nhận cam kết ngân sách |

### 1.4. Trigger
Người duyệt mở thông báo "PO chờ duyệt" hoặc chọn PO trong danh sách **PO chờ tôi duyệt**.

### 1.5. Preconditions
- PRE-1: PO ở trạng thái `PENDING_APPROVAL`.
- PRE-2: Người duyệt là người được phân công ở cấp duyệt hiện tại của PO (trực tiếp hoặc qua ủy quyền còn hiệu lực).
- PRE-3: Người duyệt ≠ người tạo PO.
- PRE-4: Ngày chứng từ PO thuộc kỳ kế toán đang mở.

### 1.6. Postconditions
- **Thành công – cấp cuối:** PO ở trạng thái `APPROVED`; ngân sách của trung tâm chi phí giảm khả dụng bằng giá trị PO (trước thuế); người tạo nhận thông báo.
- **Thành công – chưa phải cấp cuối:** PO vẫn `PENDING_APPROVAL`, cấp duyệt hiện tại tăng 1; người duyệt cấp kế tiếp nhận thông báo.
- **Từ chối:** PO ở trạng thái `REJECTED`, lưu lý do; không phát sinh cam kết ngân sách.
- **Thất bại:** PO giữ nguyên trạng thái và cấp duyệt như trước khi thực hiện.
- **Tồn kho / Kế toán:** Không ảnh hưởng tồn kho; không phát sinh bút toán sổ cái (chỉ cam kết ngân sách).

## 2. Sơ đồ luồng

```mermaid
flowchart TD
    A([Người duyệt mở PO chờ duyệt]) --> B[Hệ thống hiển thị PO, lịch sử duyệt, ngân sách]
    B --> C{Quyết định}
    C -- Duyệt --> D{Kiểm tra trạng thái & hạn mức}
    C -- Từ chối --> R[Nhập lý do → REJECTED]
    D -- Không hợp lệ --> X[Báo lỗi, giữ nguyên PO]
    D -- Hợp lệ --> E{Cấp cuối?}
    E -- Chưa --> F[Chuyển cấp duyệt kế tiếp]
    E -- Rồi --> G{Đủ ngân sách?}
    G -- Đủ --> H([APPROVED + cam kết ngân sách])
    G -- Không đủ --> X
```

## 3. Đặc tả màn hình & trường dữ liệu

### 3.1. Mô tả màn hình
Màn hình **Chi tiết PO – Chế độ duyệt**: Header PO (chỉ đọc), lưới dòng PO (chỉ đọc), khung **Lịch sử duyệt**, khung **Ngân sách khả dụng**. Nút: **Duyệt**, **Từ chối**, **Đóng**. Nút **Duyệt**/**Từ chối** chỉ hiển thị khi thỏa PRE-1 đến PRE-3.

### 3.2. Bảng trường dữ liệu

| # | Nhãn hiển thị | Tên trường | Kiểu | Độ dài / TP | Bắt buộc | Mặc định | Nguồn | Sửa được | Validation & Mã lỗi |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Số PO | `po_no` | Text | 20 | — | — | PO Header | Không | — |
| 2 | Tổng giá trị trước thuế | `amount_untaxed` | Decimal | 18,0 (VND) | — | — | Tính từ dòng | Không | Dùng để xác định hạn mức (BR-PUR-12) |
| 3 | Cấp duyệt hiện tại | `approval_level` | Integer | 1 | — | 1 khi gửi duyệt | Workflow | Không | — |
| 4 | Ngân sách khả dụng | `budget_available` | Decimal | 18,0 (VND) | — | — | FIN | Không | Tính tại thời điểm mở và **tính lại khi bấm Duyệt** |
| 5 | Lý do từ chối | `reject_reason` | Text | 500 | Có khi Từ chối | Trống | Nhập tay | Khi từ chối | ≥ 10 ký tự (ERR-PUR-041) |
| 6 | Ghi chú duyệt | `approval_note` | Text | 500 | Không | Trống | Nhập tay | Khi duyệt | — |
| 7 | Phiên bản bản ghi | `version` | Integer | — | — | Tăng 1 mỗi lần lưu | Hệ thống | Không | Optimistic locking (BR-PUR-14) |

### 3.3. Mẫu in
N/A – UC chỉ duyệt, không có nút In.

### 3.4. UoM & làm tròn
N/A – UC chỉ duyệt, không thay đổi số lượng/UoM. Giá trị so sánh hạn mức dùng `amount_untaxed` quy đổi VND theo tỷ giá đã chốt trên PO.

## 4. Business Rules

| Mã BR | Điều kiện | Hành động | Kết quả mong đợi | Control |
|---|---|---|---|---|
| BR-PUR-11 | Người duyệt là người tạo PO | Ẩn nút **Duyệt**/**Từ chối**; nếu gọi qua API → từ chối | Không thể tự duyệt | P2P-11 |
| BR-PUR-12 | Xác định số cấp duyệt theo `amount_untaxed` | Tra ma trận: ≤ 50tr: 1 cấp; > 50tr–500tr: 2 cấp; > 500tr: 3 cấp *(giả lập)* | Số cấp đúng ma trận cấu hình | INT-03 |
| BR-PUR-13 | Duyệt ở cấp cuối | Kiểm tra `budget_available ≥ amount_untaxed` **trong cùng giao dịch** với chuyển trạng thái | Không bao giờ cam kết vượt ngân sách | BUD-02 |
| BR-PUR-14 | `version` khi lưu ≠ `version` lúc mở | Từ chối lưu | Không ghi đè quyết định của người khác | DOC-03 |
| BR-PUR-15 | Mọi quyết định duyệt/từ chối | Ghi Audit Trail: người, thời điểm server, cấp, quyết định, lý do, kênh | Tra cứu được lịch sử đầy đủ | DOC-11 |

## 5. Normal Course

| Bước | Thực hiện | Hành động |
|---|---|---|
| 1 | Người duyệt | Mở PO từ thông báo hoặc danh sách **PO chờ tôi duyệt**. |
| 2 | Hệ thống | Hiển thị chi tiết PO, lịch sử duyệt và ngân sách khả dụng của trung tâm chi phí. |
| 3 | Người duyệt | Xem nội dung và bấm **Duyệt**, có thể nhập **Ghi chú duyệt**. |
| 4 | Hệ thống | Kiểm tra PO vẫn `PENDING_APPROVAL` và `version` không đổi (BR-PUR-14). |
| 5 | Hệ thống | Kiểm tra người duyệt hợp lệ cho cấp hiện tại (PRE-2, BR-PUR-11). |
| 6 | Hệ thống | Xác định đây là cấp cuối theo ma trận hạn mức (BR-PUR-12). |
| 7 | Hệ thống | Kiểm tra và ghi cam kết ngân sách trong cùng giao dịch (BR-PUR-13). |
| 8 | Hệ thống | Chuyển PO sang `APPROVED`, ghi Audit Trail (BR-PUR-15). |
| 9 | Hệ thống | Hiển thị INF-PUR-040 "Đã duyệt PO {po_no}" và gửi thông báo cho người tạo PO. |

## 6. Alternative Courses

**UC-PUR-04.AC.1 — Chưa phải cấp duyệt cuối**
Tại bước **6** của Luồng chính, nếu còn cấp duyệt tiếp theo:

| Bước | Thực hiện | Hành động |
|---|---|---|
| 6a | Hệ thống | Tăng `approval_level` thêm 1, giữ PO ở `PENDING_APPROVAL`, ghi Audit Trail. |
| 6b | Hệ thống | Gửi thông báo cho người duyệt cấp kế tiếp; hiển thị INF-PUR-042 "Đã duyệt cấp {n}, chuyển cấp {n+1}". |

→ Kết thúc UC.

**UC-PUR-04.AC.2 — Từ chối PO**
Tại bước **3** của Luồng chính, nếu người duyệt bấm **Từ chối**:

| Bước | Thực hiện | Hành động |
|---|---|---|
| 3a | Hệ thống | Hiển thị hộp nhập **Lý do từ chối**. |
| 3b | Người duyệt | Nhập lý do và bấm **Xác nhận từ chối**. |
| 3c | Hệ thống | Thực hiện kiểm tra như bước 4–5, kiểm tra lý do ≥ 10 ký tự. |
| 3d | Hệ thống | Chuyển PO sang `REJECTED`, ghi Audit Trail, thông báo người tạo kèm lý do. |

→ Kết thúc UC.

**UC-PUR-04.AC.3 — Duyệt qua ủy quyền**
Tại bước **5** của Luồng chính, nếu người duyệt đang thay người được phân công theo ủy quyền còn hiệu lực:

| Bước | Thực hiện | Hành động |
|---|---|---|
| 5a | Hệ thống | Ghi nhận quyết định với "Duyệt thay cho: {người ủy quyền}" trong Audit Trail. |

→ Quay lại bước **6**.

## 7. Exceptions

| Mã | Trigger (tại bước) | Phản hồi hệ thống | Trạng thái cuối |
|---|---|---|---|
| UC-PUR-04.EX.1 | Bước 4 — PO đã được người khác duyệt/từ chối hoặc đã bị sửa | ERR-PUR-043 "PO {po_no} đã được {user} cập nhật lúc {time}. Vui lòng tải lại." | PO giữ nguyên theo quyết định trước đó |
| UC-PUR-04.EX.2 | Bước 5 — người duyệt không còn quyền (ủy quyền hết hạn, đổi vai trò) | ERR-PUR-044 "Bạn không còn quyền duyệt PO này ở cấp {n}." | PO giữ nguyên |
| UC-PUR-04.EX.3 | Bước 7 — ngân sách không đủ | ERR-PUR-045 "Ngân sách khả dụng {budget_available} nhỏ hơn giá trị PO {amount_untaxed}. Không thể duyệt." | PO giữ nguyên `PENDING_APPROVAL`, không cam kết ngân sách |
| UC-PUR-04.EX.4 | Bước 7–8 — mất kết nối / timeout khi lưu | ERR-SYS-001 "Không lưu được do mất kết nối. Vui lòng tải lại PO để kiểm tra kết quả." | Rollback toàn bộ; bấm lại không tạo cam kết ngân sách lần 2 (idempotency theo `po_no` + `approval_level`) |
| UC-PUR-04.EX.5 | Bước 4 — kỳ kế toán của PO đã khóa | ERR-PUR-046 "Kỳ kế toán {period} đã khóa. Liên hệ Kế toán để xử lý." | PO giữ nguyên |

### 7.1. Danh mục thông báo

| Mã | Loại | Nội dung | Điều kiện | Hướng xử lý |
|---|---|---|---|---|
| INF-PUR-040 | INF | Đã duyệt PO {po_no} | Duyệt cấp cuối thành công | — |
| ERR-PUR-041 | ERR | Lý do từ chối tối thiểu 10 ký tự | Lý do < 10 ký tự | Nhập lại lý do |
| INF-PUR-042 | INF | Đã duyệt cấp {n}, chuyển cấp {n+1} | Duyệt cấp trung gian | — |
| ERR-PUR-043 | ERR | PO đã được cập nhật bởi người khác | Xung đột version | Tải lại PO |
| ERR-PUR-044 | ERR | Không còn quyền duyệt | Mất quyền giữa chừng | Liên hệ quản trị |
| ERR-PUR-045 | ERR | Ngân sách không đủ | BR-PUR-13 | Điều chỉnh ngân sách hoặc từ chối PO |
| ERR-PUR-046 | ERR | Kỳ kế toán đã khóa | PRE-4 không thỏa | Liên hệ Kế toán |

## 8. Ma trận phân quyền

| Hành động \ Vai trò | NV Mua hàng | TP Mua hàng | GĐ Tài chính | TGĐ | Phạm vi dữ liệu |
|---|---|---|---|---|---|
| Xem PO chờ duyệt | ✔ (PO của mình) | ✔ | ✔ | ✔ | Theo chi nhánh |
| Duyệt / Từ chối cấp 1 | | ✔ | | | ≤ 50tr *(giả lập)* |
| Duyệt / Từ chối cấp 2 | | | ✔ | | ≤ 500tr |
| Duyệt / Từ chối cấp 3 | | | | ✔ | Không giới hạn |
| Xem lịch sử duyệt | ✔ | ✔ | ✔ | ✔ | |

SoD: người tạo PO không được duyệt PO của chính mình ở bất kỳ cấp nào (BR-PUR-11).

## 9. Acceptance Criteria

| Mã AC | Loại | Given | When | Then |
|---|---|---|---|---|
| AC-01 | Bình thường | PO 30tr `PENDING_APPROVAL`, ngân sách còn 100tr, người duyệt là TP Mua hàng | Bấm **Duyệt** | PO `APPROVED`; ngân sách khả dụng còn 70tr; Audit Trail có 1 bản ghi duyệt |
| AC-02 | Bình thường – nhiều cấp | PO 200tr, TP Mua hàng duyệt cấp 1 | Bấm **Duyệt** | PO vẫn `PENDING_APPROVAL`, cấp 2; GĐ Tài chính nhận thông báo |
| AC-03 | Biên | PO 30tr, ngân sách còn đúng 30tr | Duyệt cấp cuối | Duyệt thành công, ngân sách khả dụng = 0 |
| AC-04 | Không hợp lệ | PO 30tr, ngân sách còn 29.999.999 | Duyệt cấp cuối | ERR-PUR-045; PO giữ nguyên |
| AC-05 | Đồng thời | Hai người cùng mở PO ở cấp 1 (cùng có quyền) | Cả hai bấm **Duyệt** gần như cùng lúc | Chỉ 1 người thành công; người còn lại nhận ERR-PUR-043; chỉ 1 bản ghi duyệt |
| AC-06 | Phân quyền | NV Mua hàng là người tạo PO và có vai trò TP | Mở PO của chính mình | Không thấy nút **Duyệt**/**Từ chối** |

## 10. Yêu cầu phi chức năng & Includes

| Loại | Yêu cầu |
|---|---|
| Hiệu năng | Thao tác Duyệt PO ≤ 200 dòng phản hồi ≤ 3 giây (P95) |
| Audit | Theo BR-PUR-15, lưu trữ theo DOC-12 |
| Includes | UC-SYS-02 Gửi thông báo (bước 9, 6b, 3d) |

## 11. Truy vết

| Goal | Yêu cầu | AC | Thiết kế | Test | Trạng thái |
|---|---|---|---|---|---|
| G-01 Kiểm soát chi tiêu | FR-PUR-040, BR-PUR-11..15 | AC-01..06 | — | — | Draft |

## 12. Giả định & Open Issues

- [GIẢ ĐỊNH] Ngân sách kiểm tra theo giá trị trước thuế, chỉ ở cấp duyệt cuối.
- [GIẢ ĐỊNH] Từ chối ở bất kỳ cấp nào đưa PO về `REJECTED` (không trả về cấp trước).

| Mã | Câu hỏi | Người trả lời | Hạn | Kết luận |
|---|---|---|---|---|
| TBD-1 | Ngân sách vượt có cho phép "duyệt vượt" bởi TGĐ không? | Kế toán trưởng | | |
| TBD-2 | PO quá X ngày chưa duyệt có tự nhắc / chuyển cấp không? | TP Mua hàng | | |

## 13. Kết quả tự kiểm QA

| Nhóm | Kết quả |
|---|---|
| A. Phạm vi & Bối cảnh (#1–4) | ✅ 4/4 (#2 dùng mã giả lập — tài liệu mẫu) |
| B. Actor & Điều kiện (#5–7) | ✅ 3/3 |
| C. Luồng xử lý (#8–13) | ✅ 5/6 · ⚠️ #12 Một phần: hành vi khi vượt ngân sách (có cho TGĐ duyệt vượt không) còn để ngỏ ở TBD-1 |
| D. Dữ liệu & BR (#14–18) | ✅ 3/5 · #15 N/A (không đổi UoM) · ⚠️ #17 Một phần: không có bảng chuyển trạng thái riêng (tham chiếu WF-PUR-01), chưa nêu Amendment khi PO đang chờ duyệt |
| E. Phân quyền & Hoàn thiện (#19–20) | ✅ 2/2 |

**Độ dài:** 244 dòng / giới hạn 300 (UC)
**Tổng hợp:** Đạt 17/20 · Một phần 2 (#12, #17) · N/A 1 · **Sẵn sàng bàn giao** (không còn mục [C] chưa đạt; chốt TBD-1, TBD-2 trước khi phát hành).
