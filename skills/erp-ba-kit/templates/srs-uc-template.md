# [UC-<MODULE>-<NN>] <Động từ + Đối tượng, 3–7 từ — VD: Duyệt đơn mua hàng>

> Hướng dẫn: Giữ nguyên cấu trúc mục. Mục không áp dụng ghi `N/A – <lý do>`, không xóa.
> Trước khi viết: đọc `references/uc-writing-rules.md` (quy tắc viết bước, luồng, ngoại lệ) và kiểm soát của phân hệ liên quan (bảng "Kiểm soát nghiệp vụ" ở SKILL.md mục 2).
> Ký hiệu: `[GIẢ ĐỊNH]` · `[MỚI]` (mã/trường mới tạo) · `[TBD-n]` (chờ trả lời, theo dõi ở mục 12).

## 0. Thông tin tài liệu

| Thuộc tính | Giá trị |
|---|---|
| Mã UC / Tên | UC-<MODULE>-<NN> — <Tên> |
| Phân hệ | PUR / SAL / INV / PRJ / FIN / HRM / CRM / MFG / FA / MDM |
| Yêu cầu gốc | <BRD-xx / CR-yyyy-nnn / Ticket> |
| Kết luận Fit-Gap | Fit / Fit – Config / Fit – Process Change / Gap – Extension / Gap – Customize (+ lý do) |
| Mức độ ưu tiên | Must / Should / Could / Won't (MoSCoW) |
| Tần suất sử dụng | <Con số cụ thể, VD: ~200 lần/ngày, đỉnh cuối tháng> |
| Phiên bản / Ngày / Người viết | v0.1 / <YYYY-MM-DD> / <BA> |
| Tài liệu đối chiếu | <Danh sách file dự án đã đọc: Data Dictionary, SRS, WF…; file chưa đọc được ghi rõ> |

**Lịch sử thay đổi**

| Phiên bản | Ngày | Người sửa | Nội dung |
|---|---|---|---|
| 0.1 | | | Khởi tạo |

## Tóm tắt cho Key User (đọc trong 3 phút)

> Bắt buộc, tối đa ~1 trang, viết bằng ngôn ngữ nghiệp vụ (không dùng tên trường kỹ thuật, không mã BR). Phần còn lại của tài liệu dành cho Dev/QC.

- **Chức năng làm gì:** <1–2 câu>
- **Ai dùng, khi nào:** <vai trò, sự kiện kích hoạt>
- **5–7 quy tắc quan trọng nhất:** <VD: "Không nhận lô còn hạn dùng dưới 6 tháng"; "Nhận vượt tối đa 5% so với đơn mua, tính cộng dồn các lần nhận">
- **Không làm trong phạm vi này:** <2–3 ý>
- **Cần anh/chị quyết định:** <tối đa 5 câu hỏi quan trọng nhất, tham chiếu TBD-n>

## 1. Tổng quan & Scope

### 1.1. Mô tả
<2–4 câu theo cấu trúc **TẠI SAO** (nhu cầu nghiệp vụ) + **CÁI GÌ** (chức năng làm gì) + **KẾT QUẢ** (giá trị/đầu ra).>

### 1.2. Phạm vi

| Trong phạm vi | Ngoài phạm vi |
|---|---|
| | |

### 1.3. Actor

| Loại | Vai trò nghiệp vụ cụ thể | Mục tiêu |
|---|---|---|
| Primary (chính) | <VD: Nhân viên mua hàng> | |
| Secondary (phụ) | <VD: Trưởng phòng Mua hàng, Hệ thống Kế toán (tích hợp)> | |

> Không dùng "Người dùng"/"Hệ thống" làm Actor nghiệp vụ. Mỗi UC chỉ có **1 Primary Actor, 1 mục tiêu**.

### 1.4. Trigger
<Sự kiện kích hoạt UC — VD: PR được duyệt và chuyển sang Mua hàng.>

### 1.5. Preconditions (kiểm chứng được — đúng/sai)
- PRE-1: <VD: PO ở trạng thái `PENDING_APPROVAL`.>
- PRE-2: <VD: Người dùng có quyền `PO.APPROVE` trong chi nhánh của PO.>
- PRE-3: <VD: Kỳ kế toán của ngày chứng từ đang mở.>

### 1.6. Postconditions (mô tả **trạng thái**, không mô tả hành động)
- **Thành công:** <VD: PO ở trạng thái `APPROVED`; ngân sách được cam kết; NCC nhận được PO.>
- **Thất bại:** <VD: PO giữ nguyên trạng thái `PENDING_APPROVAL`; không phát sinh bút toán.>
- **Ảnh hưởng tồn kho / kế toán:** <Tăng/giảm/giữ hàng; bút toán Nợ/Có nếu có.>

## 2. Sơ đồ luồng

```mermaid
flowchart TD
    A([Bắt đầu: Trigger]) --> B[Bước 1]
    B --> C{Điều kiện?}
    C -- Có --> D[Bước tiếp theo]
    C -- Không --> E[Luồng thay thế / Ngoại lệ]
    D --> F([Kết thúc: Postcondition])
```

## 3. Đặc tả màn hình & trường dữ liệu

### 3.1. Mô tả màn hình
<Tên màn hình, bố cục chính (Header / Lưới dòng / Footer), nút chức năng. Tên nút/nhãn ghi **in đậm**, đúng nhãn hiển thị — VD: **Gửi duyệt**. Không đặc tả pixel/màu sắc.>

### 3.2. Bảng trường dữ liệu & Validation

| # | Nhãn hiển thị | Tên trường (kỹ thuật) | Kiểu | Độ dài / Thập phân | Bắt buộc | Mặc định | Nguồn / Lookup | Sửa được ở trạng thái | Validation & Mã lỗi |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Số PO | `po_no` | Text | 20 | Tự sinh | Theo dãy số | Number Range | Không | — |
| 2 | Nhà cung cấp | `vendor_id` | Lookup | — | Có | — | Vendor Master (status = Approved) | DRAFT | ERR-PUR-001 nếu NCC bị Blocked |
| 3 | Số lượng | `qty` | Decimal | 15,3 | Có | — | Nhập tay | DRAFT | > 0; số nguyên nếu UoM đếm nguyên (ERR-PUR-002) |
| 4 | Đơn vị tính | `uom` | Lookup | — | Có | Purchase UoM | Material UoM | DRAFT | Phải có hệ số quy đổi về Base UoM |
| 5 | SL quy đổi Base | `base_qty` | Decimal | 15,3 | Tự tính | — | `qty × hệ số` | Không | Làm tròn theo Base UoM, Round Half Up |

### 3.3. Mẫu in (nếu chức năng có nút In)

> Chứng từ kho/mua/bán in ra thường dùng làm chứng từ kế toán → đối chiếu `erp-controls.md` VN-04; mẫu biểu theo chế độ kế toán đơn vị đang áp dụng `[CẦN XÁC NHẬN]` với Kế toán. Không có nút In → ghi `N/A`.

| Hạng mục | Đặc tả |
|---|---|
| Tên / mẫu chứng từ | <VD: Phiếu nhập kho — theo mẫu của chế độ kế toán đang áp dụng hoặc mẫu riêng của công ty> |
| Thông tin header | <Tên đơn vị, địa chỉ, số phiếu, ngày, người giao, theo chứng từ số…, nhập tại kho…> |
| Cột chi tiết | <STT, tên/mã vật tư, ĐVT, SL theo chứng từ, SL thực nhập, số lô, hạn dùng, đơn giá, thành tiền> |
| Tổng & số tiền bằng chữ | <Có/Không> |
| Chữ ký | <Người lập, người giao hàng, thủ kho, kế toán trưởng…> |
| Điều kiện in / dấu hiệu | <VD: chứng từ chưa duyệt in kèm chữ "BẢN NHÁP"; in lại ghi "Bản sao", ghi log in> |
| Khổ giấy / định dạng | <A4 dọc, PDF> |

### 3.4. UoM & làm tròn
<UoM giao dịch, Base UoM, hệ số, số chữ số thập phân, phương pháp làm tròn — theo `erp-controls.md` mục 1.>

## 4. Business Rules

| Mã BR | Điều kiện | Hành động của hệ thống | Kết quả mong đợi (kiểm thử được) | Control tham chiếu |
|---|---|---|---|---|
| BR-<MOD>-01 | | | | VD: P2P-07 |

> Business Rule tách riêng khỏi luồng; trong các bước chỉ tham chiếu mã BR.

## 5. Normal Course (Luồng chính)

> 5–15 bước (thường 7–10). Mỗi bước **1 hành động**, chủ ngữ rõ ràng, Actor và Hệ thống luân phiên. Không có if/else, vòng lặp, ngoại lệ trong luồng chính. Bắt đầu từ Trigger, kết thúc khi đạt Postcondition.

| Bước | Thực hiện | Hành động |
|---|---|---|
| 1 | <Actor> | |
| 2 | Hệ thống | |
| 3 | <Actor> | |
| … | | |
| n | Hệ thống | <Hiển thị INF-xxx; chứng từ chuyển trạng thái …> |

## 6. Alternative Courses (Luồng thay thế)

**UC-<MOD>-<NN>.AC.1 — <Tên luồng>**
Tại bước **N** của Luồng chính, nếu <điều kiện>:

| Bước | Thực hiện | Hành động |
|---|---|---|
| Na | | |
| Nb | | |

→ Quay lại bước **M** của Luồng chính / Kết thúc UC.

> Gợi ý luồng thay thế cho ERP: lưu nháp, giao/nhận một phần, từ chối/trả về, Amendment, nhiều UoM, nhiều lô/kho, Short Close.

## 7. Exceptions (Ngoại lệ)

| Mã | Trigger (tại bước) | Phản hồi hệ thống (thông báo) | Trạng thái cuối |
|---|---|---|---|
| UC-<MOD>-<NN>.EX.1 | Bước N — rớt mạng / timeout khi lưu | ERR-xxx: "Không lưu được do mất kết nối. Dữ liệu chưa được ghi nhận, vui lòng thử lại." | Rollback toàn bộ; không tạo chứng từ trùng khi gửi lại |
| UC-<MOD>-<NN>.EX.2 | Bước N — người khác đã sửa/duyệt chứng từ | ERR-xxx: "Chứng từ đã được <Tên người> cập nhật lúc <giờ>. Vui lòng tải lại." | Không ghi đè |
| UC-<MOD>-<NN>.EX.3 | Bước N — vượt định mức / dung sai / hạn mức | ERR-xxx: "<Giá trị thực tế> vượt <giới hạn>…" | |

### 7.1. Danh mục thông báo

> Mỗi mã = **một** điều kiện. Hai tình huống khác nhau (VD "dòng không thuộc đơn mua" và "phiếu chưa có dòng") phải là hai mã. Nội dung nêu giá trị thực tế so với giới hạn.

| Mã | Loại (ERR/WRN/INF) | Nội dung tiếng Việt | Điều kiện xuất hiện | Hướng xử lý cho người dùng |
|---|---|---|---|---|
| | | | | |

## 8. Ma trận phân quyền

| Hành động \ Vai trò | <Vai trò 1> | <Vai trò 2> | <Vai trò 3> | Phạm vi dữ liệu |
|---|---|---|---|---|
| Xem | Có | Có | Có | Theo chi nhánh |
| Tạo / Sửa (DRAFT) | Có | | | Chứng từ do mình tạo |
| Gửi duyệt | Có | | | |
| Duyệt / Từ chối | | Có | | Theo hạn mức giá trị |
| Hủy / Short Close | | Có | | |
| In / Xuất file | Có | Có | Có | |

> SoD: người tạo ≠ người duyệt. Ghi rõ hạn mức duyệt nếu phân cấp theo giá trị.

## 9. Acceptance Criteria (Given / When / Then)

| Mã AC | Loại | Given (bối cảnh) | When (hành động) | Then (kết quả quan sát được) |
|---|---|---|---|---|
| AC-01 | Bình thường | | | |
| AC-02 | Không hợp lệ / Biên | | | |
| AC-03 | Phân quyền / Trạng thái | | | |

## 10. Yêu cầu phi chức năng & Includes

| Loại | Yêu cầu |
|---|---|
| Hiệu năng | <VD: Duyệt PO 200 dòng < 3 giây> |
| Bảo mật / Audit | <Ghi Audit Trail theo DOC-11> |
| Tích hợp | <Hệ thống, chiều, dữ liệu, cơ chế chống trùng> |
| Includes / Extends | <UC-xx-yy tại bước N> |

## 11. Truy vết (Traceability)

| Mục tiêu (Goal) | Yêu cầu (FR/NFR/BR) | AC | Thiết kế | Test case | Trạng thái |
|---|---|---|---|---|---|
| G-001 | FR-001 | AC-01 | | | Draft |

## 12. Giả định, Vấn đề cần làm rõ

**Giả định** (khác Preconditions — là điều chưa được xác nhận)
- [GIẢ ĐỊNH] …

**Open Issues**

| Mã | Câu hỏi / Mâu thuẫn | Người trả lời | Hạn | Kết luận |
|---|---|---|---|---|
| TBD-1 | | | | |

## 13. Kết quả tự kiểm QA
<Dán bảng kết quả theo `references/qa-checklist.md`.>
