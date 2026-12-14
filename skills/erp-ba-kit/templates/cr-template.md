# [CR-<YYYY>-<NNN>] <Tên thay đổi ngắn gọn>

> Hướng dẫn: Không xóa **mục** (tiêu đề); mục không áp dụng ghi `N/A – <lý do>`. **Hàng mẫu** trong bảng không áp dụng (VD phân hệ không bị ảnh hưởng ở 2.1) được xóa và gộp thành một dòng "Các phân hệ khác: Không ảnh hưởng". Tách bạch **Sự thật** (có nguồn) / **Suy luận** / **Giả định**. Ghi nhận mâu thuẫn, không làm "mượt" đi.
> Đối chiếu kiểm soát của phân hệ liên quan khi đánh giá tác động (`references/erp-controls.md`, `erp-controls-o2c.md`, `erp-controls-modules.md` — xem SKILL.md mục 2).

## 0. Thông tin CR

| Thuộc tính | Giá trị |
|---|---|
| Mã CR | CR-<YYYY>-<NNN> |
| Người yêu cầu / Phòng ban | |
| Ngày nhận | |
| Nguồn | Email / Biên bản họp / Ticket <số> |
| Phân hệ chính | PUR / SAL / INV / PRJ / FIN / HRM / CRM / MFG / FA / MDM |
| Loại thay đổi | Quy trình / Chức năng / Báo cáo / Form in / Master Data / Tích hợp / Phân quyền |
| Mức ưu tiên | Khẩn cấp / Cao / Trung bình / Thấp |
| Kết luận Fit-Gap | Fit / Fit – Config / Fit – Process Change / Gap – Extension / Gap – Customize |
| Trạng thái CR | Mới / Đang phân tích / Chờ duyệt / Đã duyệt / Từ chối / Hoãn |
| Tài liệu đối chiếu | <Danh sách file dự án đã đọc: Data Dictionary, SRS, WF…; file chưa đọc được ghi rõ> |
| Phiên bản tài liệu | v0.1 – <ngày> – <người soạn> – Bản đầu |

## 1. Mô tả thay đổi

### 1.1. Vấn đề / Nhu cầu nghiệp vụ
<Vấn đề hiện tại gây ra hậu quả gì (định lượng nếu được: thời gian, tiền, lỗi/tháng). Ai bị ảnh hưởng.>

### 1.2. Phạm vi

| | Nội dung |
|---|---|
| Trong phạm vi | <Chứng từ, màn hình, nhóm vật tư/khách hàng, đơn vị/chi nhánh áp dụng> |
| Ngoài phạm vi | <Những gì CR không thay đổi, dễ bị hiểu nhầm là có> |

### 1.3. As-Is vs To-Be

| Khía cạnh | As-Is (Hiện tại) | To-Be (Đề xuất) | Tài liệu gốc tham chiếu |
|---|---|---|---|
| Quy trình | | | WF-xx, bước n |
| Màn hình / Trường dữ liệu | | | SRS-xx mục 3.2 |
| Business Rule | | | BR-xx-yy |
| Trạng thái chứng từ | | | |
| Báo cáo / Form in | | | |

### 1.4. Đánh giá Standard First
| Phương án | Mô tả | Đáp ứng | Ưu / Nhược |
|---|---|---|---|
| A. Cấu hình chuẩn | | Đủ / Một phần / Không | |
| B. Thay đổi quy trình nghiệp vụ | | | |
| C. Extension (báo cáo, form, tích hợp) | | | |
| D. Customize lõi | | | Rủi ro khi nâng cấp phiên bản: |

**Khuyến nghị:** <Phương án + lý do>

## 2. Impact Analysis (Đánh giá tác động)

Mức tác động: **Cao** / **Trung bình** / **Thấp** / **Không**.

### 2.1. Phân hệ liên quan

| Phân hệ | Đối tượng bị ảnh hưởng (chứng từ, màn hình, BR, báo cáo, tích hợp) | Mô tả tác động | Mức |
|---|---|---|---|
| Kho (INV) | GRN, GI, chuyển kho, kiểm kê, tồn khả dụng, Reservation, lô/serial | | |
| Kế toán (FIN) | Bút toán nhập kho chưa có hóa đơn, giá vốn, AP/AR, 3-Way Match, khóa sổ kỳ, GRNI | | |
| Mua hàng (PUR) | PR, PO, Amendment, dung sai, duyệt | | |
| Bán hàng (SAL) | SO, Credit Limit, giá bán, giao hàng | | |
| Nhân sự & Tiền lương (HRM) | Hồ sơ, chấm công, bảng lương, bảo hiểm, thuế TNCN | | |
| CRM / Hợp đồng (CRM) | Khách hàng, báo giá, hợp đồng, pipeline | | |
| Sản xuất (MFG) | BOM, lệnh sản xuất, giá thành, MRP | | |
| Tài sản (FA) | Ghi tăng, khấu hao, điều chuyển, thanh lý | | |
| Master Data / Tích hợp / Báo cáo | | | |

### 2.2. Dữ liệu cũ (Legacy / Chứng từ đang mở)

| Câu hỏi | Trả lời |
|---|---|
| Chứng từ đang mở (Draft/Pending/Partially…) xử lý thế nào khi go-live CR? | Áp dụng rule cũ đến khi đóng / Chuyển đổi / Chặn |
| Có cần migration / cập nhật dữ liệu lịch sử? Script, đối soát trước–sau? | |
| Ảnh hưởng số liệu báo cáo kỳ trước, kỳ đã khóa sổ? | |
| Ảnh hưởng tồn kho, giá vốn đã tính? | |
| Phương án rollback nếu lỗi? | |

### 2.3. Phân quyền

| Vai trò | Quyền hiện tại | Quyền sau thay đổi | Vi phạm SoD? |
|---|---|---|---|
| | | | Có / Không |

### 2.4. Rủi ro vận hành

| # | Rủi ro | Khả năng (C/TB/T) | Ảnh hưởng (C/TB/T) | Biện pháp giảm thiểu | Người phụ trách |
|---|---|---|---|---|---|
| R1 | Gián đoạn nhập/xuất kho khi triển khai | | | | |
| R2 | Sai lệch tồn kho / công nợ | | | | |
| R3 | Người dùng chưa được đào tạo | | | | |

### 2.5. Truy vết tác động

| Yêu cầu / BR bị ảnh hưởng | AC liên quan | Test case cần chạy lại (Regression) | Tài liệu cần cập nhật |
|---|---|---|---|
| | | | |

## 3. Đặc tả thay đổi chi tiết
<Chỉ đặc tả **phần thay đổi**, theo cấu trúc `templates/srs-uc-template.md`. CR đổi logic/màn hình bắt buộc có đủ 3.2–3.4; CR chỉ đổi báo cáo/form in thì 3.3–3.4 ghi N/A. Sơ đồ Mermaid chỉ khi đổi quy trình (có thể thay bằng bảng chuyển trạng thái nếu cần gọn).>

### 3.2. Business Rules mới / sửa

| Mã BR | Mới / Sửa (mã cũ) | Điều kiện | Hành động của hệ thống | Kết quả mong đợi |
|---|---|---|---|---|
| | | | | |

### 3.3. Trạng thái & khóa sửa
<Trạng thái nào bị ảnh hưởng; chuyển trạng thái mới/bị cấm; trường nào khóa ở trạng thái nào (đối chiếu `erp-controls.md` mục 4).>

### 3.4. Thông báo & ngoại lệ

| Nút / Xử lý | Trigger (gồm: đồng thời, rớt mạng/bấm 2 lần, vượt định mức) | Mã thông báo (mỗi mã một điều kiện) | Trạng thái cuối |
|---|---|---|---|
| | | | |

### 3.5. Acceptance Criteria

| Mã AC | Loại | Given | When | Then |
|---|---|---|---|---|
| AC-01 | Bình thường | | | |
| AC-02 | Biên / Không hợp lệ | | | |
| AC-03 | Dữ liệu cũ / Phân quyền | | | |

## 4. Ước lượng & Kế hoạch

| Hạng mục | Công (man-day) | Ghi chú |
|---|---|---|
| Phân tích & tài liệu | | |
| Cấu hình / Phát triển | | |
| Kiểm thử (gồm Regression) | | |
| Migration dữ liệu | | |
| Đào tạo & Go-live | | |

## 5. Đề xuất sửa tài liệu gốc

| Tài liệu | Vị trí | Nội dung hiện tại | Nội dung đề xuất | Lý do |
|---|---|---|---|---|
| | | | | |

## 6. Giả định & Open Issues

- [GIẢ ĐỊNH] …

| Mã | Câu hỏi / Mâu thuẫn | Người trả lời | Hạn | Kết luận |
|---|---|---|---|---|
| TBD-1 | | | | |

## 7. Phê duyệt

| Vai trò | Họ tên | Quyết định | Ngày |
|---|---|---|---|
| Key User / Người yêu cầu | | | |
| PM | | | |
| Kế toán trưởng (nếu ảnh hưởng FIN) | | | |

## 8. Kết quả tự kiểm QA
<Dán bảng kết quả theo `references/qa-checklist.md`.>
