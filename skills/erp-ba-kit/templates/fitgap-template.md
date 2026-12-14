# [FITGAP-<MODULE>-<NN>] Phân tích Fit-Gap — <Phạm vi, VD: Quy trình Mua hàng P2P>

> Hướng dẫn: Mỗi dòng = 1 yêu cầu nghiệp vụ, phải có **nguồn**. Kết luận theo 5 mức Standard First (SKILL.md mục 1.1). Không kết luận "Gap – Customize" khi chưa ghi rõ vì sao các mức 1–4 không đáp ứng.
> Phần nào chưa xác nhận với hệ thống thật (chưa demo/chưa đọc tài liệu sản phẩm) → ghi `[CẦN XÁC NHẬN]` ở cột Chức năng chuẩn. Chưa biết ERP/phiên bản → vẫn chọn một mức, ghi **kết luận tạm kèm phương án dự phòng** (VD "Fit – Config; nếu không có tham số → Gap – Extension, +2–3 MD") và đưa "Xác định ERP/phiên bản" thành Open Issue đầu tiên.
> Yêu cầu nhận qua chat/email → ghi nguồn "Trao đổi ngày <dd/mm/yyyy>". Thay đổi thao tác đi kèm một yêu cầu Fit – Config cũng ghi ở mục 4. Mã yêu cầu dùng `FR-<MODULE>-<NNN>`, mã Gap dùng `GAP-<NN>` (ngoại suy theo phong cách dự án nếu đã có). Ưu tiên theo MoSCoW: Must / Should / Could / Won't.

## 0. Thông tin

| Thuộc tính | Giá trị |
|---|---|
| Hệ thống ERP / Phiên bản | <VD: Odoo 18 / SAP S/4HANA 2023 / ERP nội bộ> |
| Phạm vi | **Trong:** <quy trình, kho/chi nhánh, nhóm vật tư> · **Ngoài:** <những gì không đánh giá> |
| Nguồn yêu cầu | <BRD, biên bản workshop ngày…, khảo sát As-Is> |
| Người phân tích / Ngày | |
| Người xác nhận (Key User) | |
| Tài liệu đối chiếu | <Danh sách file dự án đã đọc: Data Dictionary, SRS, WF…; file chưa đọc được ghi rõ> |
| Phiên bản tài liệu | v0.1 – <ngày> – <người soạn> – Bản đầu |

## 1. Tổng hợp kết quả

| Kết luận | Số yêu cầu | Tỷ lệ | Effort ước tính (man-day) |
|---|---|---|---|
| Fit | | | — |
| Fit – Config | | | |
| Fit – Process Change | | | |
| Gap – Extension | | | |
| Gap – Customize | | | |
| **Tổng** | | 100% | |

**Nhận định chung:** <2–4 câu: mức độ phù hợp của hệ thống chuẩn, các Gap lớn nhất, khuyến nghị.>

## 2. Ma trận Fit-Gap

| Mã YC | Quy trình / Bước | Yêu cầu nghiệp vụ | Nguồn | Mức ưu tiên (MoSCoW) | Chức năng chuẩn tương ứng | Kết luận | Giải pháp đề xuất | Effort | Rủi ro nâng cấp | Trạng thái xác nhận |
|---|---|---|---|---|---|---|---|---|---|---|
| FR-PUR-001 | P2P / Tạo PO | | BRD mục 3.2 | Must | | Fit – Config | | | Thấp | Chờ KU |

## 3. Chi tiết các Gap

Mỗi Gap (Extension / Customize) một mục:

### GAP-<NN>: <Tên>
- **Yêu cầu:** FR-xxx
- **Vì sao chuẩn không đáp ứng:** <đã thử cấu hình gì, giới hạn ở đâu>
- **Phương án đã cân nhắc:**

| Phương án | Mô tả | Ưu | Nhược | Effort |
|---|---|---|---|---|
| A. Thay đổi quy trình | | | | |
| B. Extension | | | | |
| C. Customize | | | | |

- **Khuyến nghị:** <phương án + lý do>
- **Tác động liên phân hệ:** Kho / Kế toán / Mua–Bán / Báo cáo / Tích hợp
- **Control liên quan:** <mã trong erp-controls*.md>

## 4. Thay đổi quy trình nghiệp vụ (Fit – Process Change)

| Mã YC | Quy trình hiện tại | Quy trình theo chuẩn | Bộ phận bị ảnh hưởng | Cần đào tạo / quyết định quản lý |
|---|---|---|---|---|
| | | | | |

## 5. Nhật ký quyết định

| Ngày | Mã YC | Quyết định | Người quyết định | Ghi chú |
|---|---|---|---|---|
| | | | | |

## 6. Giả định & Open Issues

- [GIẢ ĐỊNH] …

| Mã | Câu hỏi | Người trả lời | Hạn | Kết luận |
|---|---|---|---|---|
| TBD-1 | | | | |

## 7. Kết quả tự kiểm QA
<Chấm theo bảng **Áp dụng theo loại tài liệu** của `references/qa-checklist.md` (Fit-Gap: #1–3, #18, #20); các mục khác ghi N/A.>
