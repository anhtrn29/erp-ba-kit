# Kiểm soát Bán hàng & Xuất bán (Order-to-Cash)

Tách từ `erp-controls.md` — chỉ đọc khi tác vụ liên quan bán hàng, xuất bán, giữ hàng, công nợ phải thu, giá bán. Ký hiệu mức độ như file chính: 🔴 Bắt buộc · 🟠 Nên có · 🟢 Tùy dự án.

## 1. Bán hàng & Xuất kho

### 1.1. Luồng chuẩn
`Báo giá → SO → Kiểm tra Credit Limit & ATP → Duyệt SO → Stock Reservation → Picking/DO → GI (xuất kho) → Invoice khách hàng → Thu tiền (AR)`

### 1.2. Giữ hàng tồn kho (Stock Reservation)

- 🔴 **O2C-01**: Công thức tồn khả dụng: `ATP = Tồn thực tế (On-hand) – Đã giữ (Reserved) – Đã phân bổ/picking (Allocated) – Hàng bị khóa (Blocked/QC/Hỏng)` (+ hàng sắp về nếu dự án dùng ATP theo thời gian).
- 🔴 **O2C-02**: Xác định rõ **thời điểm giữ hàng**: khi SO được Approved (khuyến nghị) hay khi lưu Draft (không khuyến nghị — gây "giữ ảo").
- 🔴 **O2C-03**: Có **thời hạn giữ hàng** (Reservation Expiry) và job tự giải phóng; khi SO bị Hủy/Đóng/Giảm SL → giải phóng tương ứng ngay lập tức.
- 🟠 **O2C-04**: Mức giữ hàng: theo Kho / Vị trí / Lô (Lot) / Serial. Với hàng có hạn dùng: quy tắc chọn lô **FEFO** (hết hạn trước xuất trước) hoặc FIFO; chặn lô còn hạn < số ngày tối thiểu theo yêu cầu khách.
- 🟠 **O2C-05**: Thứ tự ưu tiên khi thiếu hàng: theo ngày giao yêu cầu, độ ưu tiên khách hàng, hay thời điểm tạo SO — phải được quy định bằng BR.

### 1.3. Tranh chấp đồng thời (Concurrency) — nhiều đơn cùng lấy lô cuối cùng

Kịch bản: Tồn lô L01 còn 10. User A (SO-1, cần 8) và User B (SO-2, cần 5) bấm Duyệt/Giữ hàng gần như cùng lúc.

- 🔴 **O2C-06**: Kiểm tra ATP và ghi Reservation phải trong **cùng một giao dịch nguyên tử** (atomic transaction) với khóa ở mức bản ghi tồn kho (row-level lock / `SELECT ... FOR UPDATE`) hoặc **Optimistic Locking** (version number) + retry.
- 🔴 **O2C-07**: Ứng dụng phải **kiểm tra lại ATP tại thời điểm lưu**, không tin vào số liệu đã hiển thị trên màn hình lúc mở form.
- 🔴 **O2C-08**: Người đến sau nhận thông báo rõ ràng (VD `ERR-SAL-0xx: Tồn khả dụng lô L01 chỉ còn 2, không đủ 5`) và lựa chọn: giữ một phần (Partial), chọn lô khác, chờ hàng (Backorder) — theo cấu hình.
- 🟠 **O2C-09**: Cấm tồn âm (Negative Stock) ở kho/vật tư thường; nếu cho phép (kho ký gửi, xuất trước nhập sau) phải là cấu hình riêng có kiểm soát và báo cáo đối soát.
- 🟠 **O2C-10**: Tác vụ hàng loạt (Mass Release, MRP) phải xử lý tuần tự theo thứ tự ưu tiên hoặc khóa theo vật tư để tránh deadlock; ghi log dòng thành công/thất bại.
- 🟠 **O2C-11**: Xử lý **double-submit** (bấm 2 lần, rớt mạng rồi gửi lại): dùng idempotency key / kiểm tra trạng thái trước khi xử lý; không tạo 2 Reservation/GI.

### 1.4. Kiểm tra hạn mức công nợ (Credit Limit)

- 🔴 **O2C-12**: `Credit Exposure = Công nợ phải thu chưa thanh toán (AR Open) + Giá trị SO đã duyệt chưa giao + Giá trị đã giao chưa xuất hóa đơn (+ SO hiện tại)`. So với `Credit Limit` của khách (hoặc nhóm khách/công ty mẹ).
- 🔴 **O2C-13**: Thời điểm kiểm tra: khi **Duyệt SO**, **trước GI/xuất kho** (kiểm tra lại vì công nợ có thể thay đổi), và khi **Amendment** tăng giá trị SO.
- 🔴 **O2C-14**: Hành vi khi vượt: **Cảnh báo** (Warning) / **Chặn** (Block) / **Chuyển duyệt** (chuyển `CREDIT_HOLD` → Credit Controller duyệt). Phải ghi rõ cấu hình áp dụng.
- 🟠 **O2C-15**: Ngoài hạn mức tiền, kiểm tra **nợ quá hạn** (Overdue > X ngày) và **số ngày nợ tối đa** → chặn dù chưa vượt hạn mức.
- 🟠 **O2C-16**: Quy đổi tiền tệ: SO ngoại tệ quy về đồng tiền hạn mức theo tỷ giá quy định (ngày SO hay ngày kiểm tra).

### 1.5. Xuất kho (GI)

- 🔴 **O2C-17**: GI chỉ cho SO/DO đã duyệt; SL GI lũy kế ≤ SL SO (+ dung sai giao vượt nếu có).
- 🔴 **O2C-18**: GI đã ghi sổ **không được sửa**; điều chỉnh bằng chứng từ đảo (Reversal) hoặc phiếu trả hàng (Return) có tham chiếu.
- 🟠 **O2C-19**: Chặn xuất lô bị khóa QC, hết hạn, hoặc kho đang kiểm kê (Inventory Freeze).


## 2. Giá bán & Giao một phần

### 2.1. Giá bán & Chiết khấu (Pricing)
- 🔴 **PRC-01**: Giá trên SO mặc định lấy từ **bảng giá đang hiệu lực** (theo khách/nhóm khách, kênh, ngày, SL bậc thang). Mọi ghi đè giá/chiết khấu phải lưu: giá gốc, giá ghi đè, người sửa, lý do.
- 🔴 **PRC-02**: Quyền ghi đè theo **ngưỡng vai trò** (VD NV kinh doanh ≤ 3%, Trưởng phòng ≤ 10%, vượt → duyệt). Vượt ngưỡng → SO chuyển trạng thái chờ duyệt giá, không được giao hàng.
- 🟠 **PRC-03**: Giá bán sau chiết khấu < giá vốn hiện hành → cảnh báo hoặc chặn theo cấu hình.
- 🟠 **PRC-04**: Hàng khuyến mại/tặng (giá 0) phải gắn mã chương trình khuyến mại; vẫn xuất kho, tính giá vốn và thể hiện trên hóa đơn theo quy định (xem VN-03).
- 🟠 **PRC-05**: Sửa bảng giá có ngày hiệu lực; SO đã duyệt giữ giá đã chốt (snapshot), không tự cập nhật.

### 2.2. Giao một phần & Đơn chờ hàng (Partial Delivery & Backorder)
- 🔴 **BO-01**: Cờ "Cho phép giao một phần" theo khách hàng và ghi đè được trên SO; nếu không cho phép → chỉ giao khi đủ toàn bộ (Complete Delivery).
- 🔴 **BO-02**: Phần thiếu chuyển thành **backorder** còn mở trên dòng SO; khi hàng về, phân bổ cho backorder theo thứ tự ưu tiên quy định ở O2C-05.
- 🟠 **BO-03**: Backorder quá N ngày → nhắc/tự hủy theo cấu hình, giải phóng giữ hàng, thông báo bán hàng.
- 🟠 **BO-04**: Xuất hóa đơn theo từng lần giao (partial invoice) và số lượng hóa đơn lũy kế ≤ số lượng đã giao.

