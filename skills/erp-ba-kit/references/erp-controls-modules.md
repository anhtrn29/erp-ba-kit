# Kiểm soát các phân hệ ERP khác

Bộ kiểm soát **rút gọn** cho các phân hệ ngoài Đơn hàng & Vật tư. Mỗi phân hệ chỉ liệt kê các chốt chặn và lỗi kinh điển hay bị bỏ sót nhất. Đây là **điểm khởi đầu để rà soát, không phải danh sách đầy đủ**. Gặp nghiệp vụ không có ở đây thì phân tích theo cùng cách: điều kiện → chốt chặn → kết quả kiểm thử được, và ghi `[GIẢ ĐỊNH]` cho điều chưa được Key User xác nhận.

Ký hiệu mức độ như file chính: 🔴 Bắt buộc · 🟠 Nên có · 🟢 Tùy dự án.

**Luôn dùng kèm `erp-controls.md`**, vì các phần sau áp dụng cho **mọi phân hệ**:
- mục 4: vòng đời chứng từ, hủy, Amendment, Audit Trail (DOC-)
- mục 5: Master Data (MDM-)
- mục 6: khóa sổ (INV-06)
- mục 7: tích hợp (INT-)
- mục 9.2: tỷ giá (FX-)
- mục 10: đặc thù Việt Nam (VN-)

> **Quy định pháp luật Việt Nam** (thuế, BHXH, lao động, khấu hao, chế độ kế toán) thay đổi thường xuyên:
> - luôn ghi `[CẦN XÁC NHẬN]` văn bản hiện hành với Kế toán trưởng / bộ phận Nhân sự / tư vấn;
> - **không tự ghi tỷ lệ, mức trần hay số điều khoản**;
> - đặc tả để các giá trị đó là **tham số có hiệu lực theo ngày**, không viết cứng trong code.

| Phân hệ | Mã module (SKILL 1.3) | Tiền tố control | Mục |
|---|---|---|---|
| Kế toán tổng hợp, Công nợ, Tiền | FIN | GL-, AP-, AR-, CSH- | 1 |
| Nhân sự & Tiền lương | HRM | HR-, PAY- | 2 |
| Bán hàng trước đơn / CRM / Hợp đồng | CRM | CRM- | 3 |
| Sản xuất | MFG | MFG- | 4 |
| Tài sản cố định & Công cụ dụng cụ | FA | FA- | 5 |

---

## 1. Kế toán (FIN)

### 1.1. Sổ cái & Khóa sổ (GL)
- 🔴 **GL-01**: Mọi bút toán phải **cân Nợ = Có** theo từng đồng tiền và theo đơn vị hạch toán, kiểm tra trước khi ghi sổ. Bút toán tự sinh từ phân hệ khác cũng kiểm tra như vậy.
- 🔴 **GL-02**: Bút toán đã ghi sổ **không sửa, không xóa**. Muốn điều chỉnh thì lập bút toán đảo (reversal) hoặc bút toán điều chỉnh, có liên kết với bút toán gốc.
- 🔴 **GL-03**: Kỳ kế toán có trạng thái Mở / Khóa tạm / Khóa. Kỳ đã khóa không nhận bút toán từ **bất kỳ phân hệ nào**. Mở lại kỳ cần quyền riêng, bắt buộc nhập lý do và được ghi Audit Trail.
- 🔴 **GL-04**: Chứng từ phân hệ (hóa đơn, phiếu kho, bảng lương…) ghi sổ GL phải truy được hai chiều: từ chứng từ đến bút toán và ngược lại. Hủy chứng từ nguồn phải đảo bút toán tương ứng.
- 🟠 **GL-05**: Tài khoản tổng hợp (có tài khoản con) không cho hạch toán trực tiếp. Tài khoản bắt buộc đối tượng chi tiết (khách hàng, NCC, nhân viên, công trình, khoản mục phí) thì chặn khi thiếu.
- 🟠 **GL-06**: Bút toán định kỳ / phân bổ (chi phí trả trước, phân bổ chi phí chung) chạy theo lịch. Chạy lại cùng kỳ **không được sinh trùng**.
- 🟠 **GL-07**: Hệ thống tài khoản và mẫu báo cáo tài chính theo chế độ kế toán đơn vị đang áp dụng `[CẦN XÁC NHẬN]`. Không áp sơ đồ tài khoản của ERP nước ngoài như là quy định Việt Nam.

### 1.2. Công nợ phải trả (AP)
- 🔴 **AP-01**: Hóa đơn NCC hàng hóa / dịch vụ theo PO: áp dụng 3-Way / 2-Way Match (`erp-controls.md` P2P-01, P2P-02) và kiểm tra hóa đơn điện tử (VN-01).
- 🔴 **AP-02**: Chặn **trùng hóa đơn**: cùng NCC + ký hiệu + số hóa đơn (+ ngày). Kiểm tra cả hóa đơn đang ở trạng thái nháp.
- 🔴 **AP-03**: Tạm ứng / trả trước cho NCC phải được **cấn trừ** khi thanh toán hóa đơn. Báo cáo tuổi nợ hiển thị số dư sau cấn trừ.
- 🟠 **AP-04**: Đề nghị thanh toán duyệt theo hạn mức giá trị. Người lập lệnh chi không được là người duyệt (DOC-04).

### 1.3. Công nợ phải thu (AR)
- 🔴 **AR-01**: Thu tiền phải **phân bổ** vào hóa đơn cụ thể (hoặc ghi nhận là trả trước). Không để tiền thu "treo" không đối tượng.
- 🔴 **AR-02**: Tuổi nợ tính theo **ngày đến hạn** (ngày hóa đơn + điều khoản thanh toán), không theo ngày hóa đơn. Hạn mức công nợ dùng chung dữ liệu với `erp-controls-o2c.md` (Credit Limit).
- 🟠 **AR-03**: Xóa nợ / lập dự phòng phải thu khó đòi: quy trình duyệt riêng, căn cứ hồ sơ và điều kiện theo quy định hiện hành `[CẦN XÁC NHẬN]`.
- 🟠 **AR-04**: Đối chiếu công nợ định kỳ với khách hàng / NCC: biên bản đối chiếu xuất từ hệ thống, có số dư theo từng hóa đơn.

### 1.4. Tiền & Ngân hàng (CSH)
- 🔴 **CSH-01**: Không chi vượt số dư quỹ tiền mặt. Chi vượt số dư ngân hàng thì cảnh báo, trừ tài khoản có hạn mức thấu chi.
- 🔴 **CSH-02**: Đối chiếu sổ phụ ngân hàng (bank reconciliation) theo từng giao dịch. Chênh lệch chưa đối chiếu được phải hiển thị trên báo cáo, không tự cân.
- 🟠 **CSH-03**: File lệnh chi gửi ngân hàng / tích hợp ngân hàng: mỗi lệnh chi có khóa duy nhất, **không gửi trùng** khi gửi lại (INT-01). Số tài khoản người nhận lấy từ master đã duyệt (MDM-04), không cho gõ tay.

---

## 2. Nhân sự & Tiền lương (HRM)

### 2.1. Hồ sơ nhân sự & Dữ liệu cá nhân (HR)
- 🔴 **HR-01**: Dữ liệu cá nhân (số định danh, lương, tài khoản ngân hàng, sức khỏe) là **dữ liệu nhạy cảm**: phân quyền xem theo vai trò và theo phạm vi đơn vị; ghi Audit Trail cả thao tác **xem** dữ liệu lương; tuân thủ quy định bảo vệ dữ liệu cá nhân hiện hành `[CẦN XÁC NHẬN]`.
- 🔴 **HR-02**: Thông tin có hiệu lực theo thời gian (hợp đồng, chức danh, lương cơ bản, phụ cấp, phòng ban) lưu **theo lịch sử, có ngày hiệu lực**. Không ghi đè giá trị cũ, vì bảng lương các kỳ trước phải tính lại ra đúng số cũ.
- 🔴 **HR-03**: Một nhân viên không có hai hợp đồng lao động chồng chéo thời gian (trừ khi dự án cho phép kiêm nhiệm). Cảnh báo hợp đồng sắp hết hạn theo số ngày cấu hình.
- 🟠 **HR-04**: Nghỉ việc: chốt ngày làm việc cuối và khóa tài khoản hệ thống. Quyết toán phép, lương, tạm ứng, tài sản cấp phát (liên kết FA / công cụ dụng cụ) trước khi đóng hồ sơ.

### 2.2. Chấm công & Tiền lương (PAY)
- 🔴 **PAY-01**: Chu kỳ lương có trạng thái (Nháp → Đã tính → Đã duyệt → Đã chi → Khóa). Bảng lương đã duyệt **không tính lại**. Sai sót xử lý bằng khoản truy thu / truy lĩnh ở kỳ sau, có liên kết kỳ gốc.
- 🔴 **PAY-02**: Tỷ lệ và mức trần bảo hiểm bắt buộc, lương tối thiểu vùng, biểu thuế TNCN, giảm trừ gia cảnh là **tham số có ngày hiệu lực** `[CẦN XÁC NHẬN]` giá trị hiện hành. Kỳ lương dùng tham số hiệu lực tại kỳ đó.
- 🔴 **PAY-03**: Quy tắc làm tròn công thức lương (từng khoản hay tổng, đến đồng / nghìn đồng) phải ghi rõ, vì lệch vài đồng sẽ làm sai đối chiếu với ngân hàng và cơ quan BHXH / thuế.
- 🔴 **PAY-04**: Dữ liệu chấm công khóa theo kỳ trước khi tính lương. Sửa công sau khóa phải đi qua điều chỉnh có duyệt, không sửa thẳng dữ liệu máy chấm công.
- 🟠 **PAY-05**: Làm thêm giờ: kiểm tra giới hạn giờ làm thêm theo ngày / tháng / năm và hệ số theo loại ngày (thường, nghỉ hằng tuần, lễ tết, ban đêm) `[CẦN XÁC NHẬN]` theo quy định hiện hành. Vượt giới hạn thì cảnh báo hoặc chặn theo cấu hình.
- 🟠 **PAY-06**: Lương tháng không trọn (vào / nghỉ giữa tháng, nghỉ không lương) tính theo công thức đã thống nhất (ngày công chuẩn cố định hay theo lịch thực tế) và ghi rõ trong SRS.

---

## 3. Bán hàng trước đơn / CRM / Hợp đồng (CRM)

- 🔴 **CRM-01**: Báo giá có **ngày hết hiệu lực**. Chuyển báo giá thành SO thì lấy giá trên báo giá còn hiệu lực. Báo giá đã hết hạn phải duyệt lại giá (`erp-controls-o2c.md` PRC-).
- 🔴 **CRM-02**: Chặn trùng khách hàng / đầu mối: kiểm tra MST, số điện thoại, email trước khi tạo mới. Gộp trùng phải chuyển toàn bộ lịch sử giao dịch sang bản ghi giữ lại.
- 🔴 **CRM-03**: Hợp đồng bán: theo dõi giá trị hợp đồng, phụ lục điều chỉnh (Amendment, DOC-07), giá trị đã giao / đã xuất hóa đơn / đã thu. Không cho xuất hóa đơn vượt giá trị hợp đồng còn lại khi chưa có phụ lục.
- 🟠 **CRM-04**: Phân quyền dữ liệu theo người phụ trách / nhóm / vùng. Chuyển giao khách hàng khi nhân viên nghỉ việc phải chuyển cả cơ hội và việc đang mở.
- 🟠 **CRM-05**: Giai đoạn cơ hội (pipeline) có tiêu chí vào / ra rõ ràng. Tỷ lệ thắng dùng cho dự báo doanh thu phải là tham số, không gõ tay theo từng cơ hội.
- 🟠 **CRM-06**: Doanh thu ghi nhận theo tiến độ (dịch vụ dài hạn, hợp đồng xây dựng) là nghiệp vụ Kế toán. CRM chỉ cung cấp dữ liệu nghiệm thu / tiến độ, không tự ghi nhận doanh thu `[CẦN XÁC NHẬN]` phương pháp với Kế toán.
- 🟢 **CRM-07**: Đồng ý nhận tiếp thị (email / SMS) lưu theo từng kênh, có ngày đồng ý và nguồn. Đầu mối đã từ chối thì không đưa vào chiến dịch.

---

## 4. Sản xuất (MFG)

- 🔴 **MFG-01**: BOM và quy trình công nghệ (routing) có **phiên bản và ngày hiệu lực**. Lệnh sản xuất lưu snapshot BOM tại thời điểm phát hành. Sửa BOM không làm đổi lệnh đang chạy.
- 🔴 **MFG-02**: Xuất nguyên vật liệu cho lệnh sản xuất: kiểm tra định mức theo BOM × số lượng lệnh. Xuất vượt định mức phải có lý do và duyệt (tương tự PRJ- vượt định mức trong `erp-controls.md` mục 11.1).
- 🔴 **MFG-03**: Nhập thành phẩm không vượt số lượng lệnh + dung sai. Phế phẩm / bán thành phẩm hỏng ghi nhận riêng, có lý do.
- 🔴 **MFG-04**: Giá thành: xác định rõ phương pháp (thực tế / định mức + chênh lệch) và cách phân bổ chi phí chung (theo giờ máy, giờ công, nguyên vật liệu) `[CẦN XÁC NHẬN]` với Kế toán. Lệnh chưa đóng thì chi phí nằm ở sản phẩm dở dang.
- 🟠 **MFG-05**: Đóng lệnh sản xuất: chặn khi còn nguyên vật liệu chưa trả lại hoặc chưa quyết toán; sau khi đóng thì không nhận thêm phiếu xuất / nhập.
- 🟠 **MFG-06**: MRP dùng tồn khả dụng (trừ hàng đã giữ, hàng QC chưa đạt, hàng ký gửi CSG-01), áp dụng MOQ / bội số (MOQ-02) và lead time của NCC.
- 🟠 **MFG-07**: Truy xuất lô (lot traceability): thành phẩm lưu được lô nguyên vật liệu đã dùng, để truy ngược khi có khiếu nại chất lượng.

---

## 5. Tài sản cố định & Công cụ dụng cụ (FA)

- 🔴 **FA-01**: Tiêu chuẩn ghi nhận tài sản cố định (ngưỡng giá trị, thời gian sử dụng) là **tham số** `[CẦN XÁC NHẬN]` quy định hiện hành. Dưới ngưỡng thì theo dõi là công cụ dụng cụ và phân bổ chi phí.
- 🔴 **FA-02**: Nguyên giá gồm giá mua + chi phí đưa tài sản vào sử dụng (vận chuyển, lắp đặt, chạy thử). Ghi tăng từ GRN / hóa đơn phải gom được nhiều chứng từ vào một tài sản.
- 🔴 **FA-03**: Khấu hao: phương pháp, thời gian, ngày bắt đầu tính (tháng đưa vào sử dụng) phải ghi rõ; khung thời gian theo quy định hiện hành `[CẦN XÁC NHẬN]`. Chạy khấu hao lại cùng kỳ không sinh trùng (GL-06). Kỳ đã khóa không chạy lại (GL-03).
- 🔴 **FA-04**: Điều chỉnh nguyên giá / thời gian khấu hao chỉ áp dụng **từ kỳ hiện tại trở đi**, không tính lại các kỳ đã khóa.
- 🟠 **FA-05**: Điều chuyển tài sản giữa bộ phận / công trình: chi phí khấu hao chuyển theo nơi sử dụng từ ngày điều chuyển. Giữ lịch sử người / nơi sử dụng.
- 🟠 **FA-06**: Thanh lý / nhượng bán: dừng khấu hao từ ngày thanh lý, ghi giảm nguyên giá và hao mòn lũy kế, ghi nhận lãi / lỗ. Tài sản đã thanh lý không cho điều chuyển hay khấu hao tiếp.
- 🟠 **FA-07**: Kiểm kê tài sản định kỳ (mã / tem tài sản): chênh lệch thừa / thiếu xử lý qua biên bản có duyệt, không sửa thẳng thẻ tài sản.

---

## 6. Lỗi kinh điển theo phân hệ

| # | Phân hệ | Lỗi | Control |
|---|---|---|---|
| 1 | FIN | Xóa / sửa bút toán đã ghi sổ thay vì đảo | GL-02 |
| 2 | FIN | Phân hệ khác vẫn ghi được vào kỳ kế toán đã khóa | GL-03 |
| 3 | FIN | Hủy chứng từ nguồn nhưng bút toán GL vẫn còn | GL-04 |
| 4 | FIN | Nhập trùng hóa đơn NCC → thanh toán hai lần | AP-02 |
| 5 | FIN | Thanh toán đủ hóa đơn mà quên cấn trừ tạm ứng | AP-03 |
| 6 | FIN | Tiền khách trả không phân bổ hóa đơn → tuổi nợ sai | AR-01, AR-02 |
| 7 | HRM | Sửa lương cơ bản ghi đè → tính lại kỳ cũ ra số khác | HR-02 |
| 8 | HRM | Tỷ lệ bảo hiểm / thuế viết cứng trong code | PAY-02 |
| 9 | HRM | Tính lại bảng lương đã chi thay vì truy thu / truy lĩnh | PAY-01 |
| 10 | HRM | Ai cũng xem được lương của người khác | HR-01 |
| 11 | CRM | Chuyển báo giá hết hạn thành SO với giá cũ | CRM-01 |
| 12 | CRM | Khách hàng trùng → công nợ và hạn mức tách làm hai | CRM-02 |
| 13 | MFG | Sửa BOM làm đổi định mức của lệnh đang chạy | MFG-01 |
| 14 | MFG | MRP tính cả hàng đã giữ / hàng QC chưa đạt là tồn khả dụng | MFG-06 |
| 15 | FA | Chạy khấu hao hai lần trong một kỳ | FA-03, GL-06 |
| 16 | FA | Đổi thời gian khấu hao rồi tính lại các kỳ đã khóa | FA-04 |
