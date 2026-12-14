# QA Checklist — Tự kiểm tài liệu BA trước khi bàn giao

Chạy checklist này cho **mọi** tài liệu (SRS, UC, CR, WF) trước khi bàn giao. Ghi kết quả vào bảng ở cuối tài liệu theo mẫu bên dưới. Mục không áp dụng ghi `N/A` kèm lý do.

**Cách chấm (nghiêm, có bằng chứng):**
- Chấm như một reviewer khó tính đọc tài liệu của **người khác**, không phải tự khen bài mình.
- Với mỗi mục, **rà lại tài liệu thật sự** (đếm mã, đối chiếu bảng) trước khi chấm — không chấm theo trí nhớ lúc viết.
- **Đạt** chỉ khi không tìm thấy vi phạm nào; có **một** vi phạm → **Một phần**, ghi rõ vi phạm ở cột Ghi chú; vi phạm ở mục [C] mà chưa sửa → **Chưa đạt**. Tài liệu **hoàn toàn không có** nội dung mà mục yêu cầu → **Chưa đạt** ở mọi mức [C]/[M]/[m].
- **Nội dung còn để ngỏ không được tính là Đạt:** nếu một phần nội dung mà mục kiểm tra yêu cầu đang nằm ở TBD/Open Issue, `[GIẢ ĐỊNH]` chưa chốt, hoặc ghi "chi tiết TBD" → tối đa **Một phần**, ghi rõ mã TBD ở cột Ghi chú. VD: #17 yêu cầu quy tắc Amendment, mà Amendment đang là TBD-5 → #17 Một phần. Đạt chỉ khi tài liệu tự trả lời đủ, không phải chờ ai.
- Phát hiện vi phạm sửa được ngay (VD mã lỗi dùng cho 2 điều kiện, thiếu thông báo) → **sửa trong bản nháp rồi mới chấm**, không chỉ ghi nhận. Khi **Review**: không sửa tài liệu được review, chỉ ghi nhận vi phạm và đề xuất.
- Kiểm tra nhanh bắt buộc trước khi chấm: (a) danh sách mã thông báo không có mã nào mô tả 2 điều kiện; (b) mọi mã BR/ERR được tham chiếu đều có định nghĩa; (c) không còn placeholder `<...>`; (d) với SRS/UC: mục Tóm tắt cho Key User có mặt và ≤ ~1 trang; (e) **đếm số dòng** tài liệu (không tính từ tiêu đề "Kết quả tự kiểm QA" trở xuống): SRS > 250, UC > 300, CR > 200, WF > 200, Fit-Gap > 200, Review > 200 → phải cắt gọn theo SKILL.md mục 4 rồi đếm lại; vẫn vượt thì #20 tối đa **Một phần** và ghi số dòng thực tế.
- Tài liệu không phải SRS/UC: chỉ chấm các mục có trong bảng **Áp dụng theo loại tài liệu** bên dưới; mục khác ghi `N/A`.

**Áp dụng theo loại tài liệu**

| Loại | Chấm các mục | Ghi chú |
|---|---|---|
| UC | 1–20 | Đầy đủ |
| SRS (chế độ rút gọn) | 1–20 | #5 chấm trên bảng Vai trò; #8, #9 chấm trên "Mô tả xử lý"; #13 neo ngoại lệ theo nút/xử lý thay cho số bước |
| CR | 1–4, 10–13, 16–20 | #10, #11, #13 chấm trên mục 3.2–3.4 khi CR đổi logic/màn hình (chỉ đổi báo cáo/form in → N/A). Thêm: phân tích tác động dữ liệu cũ & chứng từ đang mở |
| WF | 1, 2, 5, 9, 17, 19, 20 | #5 chấm trên vai trò swimlane (lane "Hệ thống ERP" cho tác vụ tự động là hợp lệ); #9 chấm trên nhánh của sơ đồ: trả về/từ chối, quá SLA, hủy, và nhánh nghiệp vụ đặc thù của quy trình — mục UoM/lô chỉ áp khi quy trình có vật tư |
| Fit-Gap | 1–3, 18, 20 | #3 chấm trên kết luận Standard First của từng yêu cầu; kết luận tạm kèm phương án dự phòng do chưa biết ERP → Một phần (chờ Key User) |
| Review | 1–20 (chấm **tài liệu được review**) | Không tự chấm bản review; dùng 20 mục này làm khung đánh giá tài liệu được review |

Mức độ: **[C]** Critical — chưa đạt thì không bàn giao · **[M]** Major — phải có kế hoạch xử lý · **[m]** Minor

---

## A. Phạm vi & Bối cảnh

| # | Mức | Điểm kiểm tra |
|---|---|---|
| 1 | [C] | **Scope rõ ràng**: có mục *Trong phạm vi* và *Ngoài phạm vi*; nêu phân hệ, loại chứng từ, đơn vị/chi nhánh áp dụng. |
| 2 | [M] | **Kế thừa bối cảnh dự án**: thuật ngữ, mã trạng thái, tên trường, mã lỗi khớp với SRS/WF/Data Dictionary hiện có (mã lỗi mới không trùng dải đã cấp); thuật ngữ thống nhất theo glossary dự án hoặc `glossary.md`; mọi mã mới được đánh dấu `[MỚI]`. |
| 3 | [M] | **Standard First**: đã nêu kết luận Fit/Gap; mọi đề xuất customize có lý do vì sao cấu hình chuẩn không đáp ứng. |
| 4 | [m] | **Truy vết**: có tham chiếu yêu cầu gốc (BRD/CR/Ticket); chuỗi Mục tiêu → Yêu cầu → AC → Test không có ô trống chưa giải thích; Sự thật / Suy luận / Giả định được tách bạch. |

## B. Actor & Điều kiện

| # | Mức | Điểm kiểm tra |
|---|---|---|
| 5 | [C] | **Actor cụ thể & phạm vi UC đúng**: vai trò nghiệp vụ cụ thể (VD "Nhân viên mua hàng", "Credit Controller") — không dùng "Người dùng"/"Hệ thống"; 1 Primary Actor – 1 mục tiêu; tên UC = Động từ + Đối tượng, không dùng động từ mơ hồ ("quản lý", "xử lý"). |
| 6 | [C] | **Preconditions** đầy đủ và kiểm chứng được: trạng thái chứng từ nguồn, Master Data bắt buộc (vật tư, NCC/KH, UoM, kho, giá), quyền người dùng, kỳ kế toán mở. |
| 7 | [M] | **Postconditions / Kết quả**: nêu trạng thái chứng từ sau cùng, ảnh hưởng tồn kho (tăng/giảm/giữ), bút toán kế toán (nếu có), thông báo phát sinh. |

## C. Luồng xử lý

| # | Mức | Điểm kiểm tra |
|---|---|---|
| 8 | [C] | **Happy Path (Normal Course)** đánh số bước (5–15 bước), mỗi bước **1 hành động** với chủ ngữ rõ, Actor và Hệ thống luân phiên; **không** if/else hay ngoại lệ trong luồng chính; không có "Hệ thống xử lý" chung chung; đi từ Trigger đến Postcondition. |
| 9 | [M] | **Alternative Flows** bao phủ: lưu nháp, giao/nhận một phần (Partial), trả về/từ chối duyệt, Amendment, nhiều UoM, nhiều lô/kho. Mỗi luồng neo vào bước ("Tại bước N, nếu…"), bước con đánh `Na, Nb`, ghi rõ quay về bước nào. |
| 10 | [C] | **Exception – Rớt mạng / timeout / bấm lưu 2 lần**: quy định trạng thái dữ liệu khi giao dịch dở dang (rollback toàn bộ), cơ chế chống tạo trùng (idempotency). |
| 11 | [C] | **Exception – Trùng dữ liệu & thao tác đồng thời**: 2 người cùng sửa/duyệt 1 chứng từ; nhiều đơn cùng giữ lô tồn cuối; chặn trùng số hóa đơn/mã chứng từ. |
| 12 | [C] | **Exception – Vượt định mức**: vượt dung sai nhận/giao, vượt Credit Limit, vượt ngân sách/hạn mức duyệt, tồn khả dụng không đủ, tồn âm. |
| 13 | [M] | **Mã thông báo duy nhất theo điều kiện**: mỗi mã ERR/WRN/INF chỉ ứng với **một** điều kiện (không dùng "hoặc" trong nội dung một mã), mỗi điều kiện chỉ một mã; không trùng dải mã đã cấp. **Mỗi exception đủ 3 phần** (Trigger tại bước – Phản hồi có mã ERR/WRN/INF và nội dung tiếng Việt cụ thể nêu giá trị thực tế vs giới hạn – Trạng thái cuối) và hướng xử lý cho người dùng. |

## D. Dữ liệu & Quy tắc nghiệp vụ

| # | Mức | Điểm kiểm tra |
|---|---|---|
| 14 | [C] | **Bảng đặc tả trường dữ liệu**: tên hiển thị, tên trường kỹ thuật, kiểu, độ dài/số thập phân, bắt buộc, mặc định, nguồn, sửa được ở trạng thái nào, validation. |
| 15 | [C] | **UoM & làm tròn**: nêu UoM giao dịch vs Base UoM, hệ số quy đổi, số chữ số thập phân, phương pháp làm tròn (đối chiếu `erp-controls.md` mục 1). |
| 16 | [C] | **Business Rules & Acceptance Criteria kiểm thử được**: BR có mã, điều kiện – hành động – kết quả đo được, tách khỏi luồng; AC dạng Given/When/Then đủ 3 loại (bình thường, biên/không hợp lệ, phân quyền/trạng thái); không dùng từ mơ hồ ("hợp lý", "phù hợp", "nhanh"). |
| 17 | [M] | **Vòng đời & khóa sửa**: có bảng chuyển trạng thái; quy định trường nào bị khóa sau duyệt / sau phát sinh chứng từ con; quy tắc Cancel, Short Close, Amendment, Audit Trail. |
| 18 | [M] | **Tác động liên phân hệ & tuân thủ**: đã xem xét ảnh hưởng tới Kho, Kế toán (AP/AR/GL, giá vốn, ngân sách, tỷ giá), Mua/Bán, Báo cáo, Tích hợp, **dữ liệu cũ / chứng từ đang mở**, và các điểm tuân thủ Việt Nam liên quan (hóa đơn điện tử, thuế GTGT, chứng từ kho — `erp-controls.md` mục 10) có đánh dấu `[CẦN XÁC NHẬN]`. Với doanh nghiệp xây lắp: chứng từ gắn công trình–hạng mục, kiểm soát dự toán, kho công trường, thầu phụ (`erp-controls.md` mục 11). Phân hệ Kế toán, Nhân sự & Tiền lương, CRM, Sản xuất, Tài sản: đã rà `erp-controls-modules.md` mục tương ứng; tỷ lệ/mức luật định là tham số có ngày hiệu lực. |

## E. Phân quyền & Hoàn thiện

| # | Mức | Điểm kiểm tra |
|---|---|---|
| 19 | [C] | **Ma trận phân quyền**: vai trò × hành động (Xem/Tạo/Sửa/Xóa/Duyệt/Hủy/In/Xuất) có phạm vi dữ liệu (chi nhánh/kho/phòng ban); tuân thủ phân tách nhiệm vụ (SoD) — người tạo ≠ người duyệt. CR/yêu cầu **cố ý nới SoD**: Đạt khi tài liệu nêu rõ rủi ro, kiểm soát bù và người có thẩm quyền chấp thuận rủi ro (hoặc khuyến nghị không làm kèm phương án thay thế). |
| 20 | [m] | **Hoàn thiện**: độ dài trong giới hạn (kiểm tra nhanh (e)); sơ đồ Mermaid render được, không còn placeholder `<...>` chưa điền, có mục Giả định & Open Issues, lịch sử phiên bản tài liệu. |

---

## Mẫu bảng kết quả (dán vào cuối tài liệu)

```markdown
## Kết quả tự kiểm QA

| # | Điểm kiểm tra | Mức | Kết quả | Ghi chú |
|---|---|---|---|---|
| 1 | Scope rõ ràng | C | Đạt | |
| 2 | Kế thừa bối cảnh dự án | M | Một phần | Chưa có Data Dictionary, dùng tên trường [GIẢ ĐỊNH] |
| ... | | | | |
| 12 | Exception vượt định mức | C | Chưa đạt | Chờ KH xác nhận hành vi vượt Credit Limit (Open Issue #2) |

**Độ dài:** <n> dòng / giới hạn <250|300|200>
**Tổng hợp:** Đạt x/<số mục áp dụng> · Một phần y (chờ Key User: #…; do tài liệu: #…) · Chưa đạt z · N/A w
**Kết luận:** Sẵn sàng bàn giao / Chờ Key User chốt (nội dung đã đủ, chỉ còn TBD chờ trả lời) / Cần bổ sung trước khi bàn giao (còn lỗi do tài liệu ở mục [C])
```
