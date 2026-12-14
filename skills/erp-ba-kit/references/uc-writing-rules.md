# Quy tắc viết Use Case & Yêu cầu

Tổng hợp và Việt hóa từ các thực hành tốt (xem `references/sources.md`). Áp dụng khi viết SRS/UC, CR (phần đặc tả) và khi review.

## 1. Chế độ làm việc

| Chế độ | Khi nào | Cách làm |
|---|---|---|
| A. Viết UC mới | Có yêu cầu cho 1 chức năng | Viết đủ template `srs-uc-template.md` |
| B. Tách chức năng thành danh sách UC | Yêu cầu lớn ("quản lý mua hàng") | Dùng 3 kỹ thuật: **theo mục tiêu** (actor muốn đạt gì), **theo sự kiện** (sự kiện nghiệp vụ nào kích hoạt), **theo CRUD** (tạo/xem/sửa/hủy từng chứng từ). Xuất bảng: Mã UC · Tên · Primary Actor · Mục tiêu · Ưu tiên |
| C. Review UC có sẵn | "rà soát", "review" | Chấm theo `qa-checklist.md`, đề xuất sửa có mục tiêu (không viết lại toàn bộ) |
| D. Viết 1 mục | Chỉ cần luồng ngoại lệ, bảng trường… | Chỉ viết mục đó, giữ đúng định dạng template |

**Viết theo nhóm khi tài liệu dài** (người dùng yêu cầu làm từng phần): (1) Thông tin, Actor, Mô tả → (2) Pre/Postconditions, Ưu tiên, Tần suất → (3) Luồng chính → (4) Luồng thay thế & Ngoại lệ → (5) BR, Phân quyền, AC, NFR, Open Issues. Mặc định (không yêu cầu) thì viết trọn một lần.

**Câu hỏi làm rõ:** nếu yêu cầu chỉ có 1 dòng, hỏi tối đa 3 câu: *Ai là Primary Actor? Họ muốn đạt mục tiêu gì? Thuộc phân hệ/chứng từ nào?* Nếu không có người trả lời → ghi `[GIẢ ĐỊNH]` và tiếp tục.

## 2. Phạm vi một Use Case
- **1 Primary Actor – 1 mục tiêu – 1 phiên làm việc.**
- **Phép thử "giờ nghỉ giải lao"**: actor hoàn thành xong UC thì có thể đứng dậy đi uống cà phê vì đã đạt được điều có giá trị. Bước nhỏ hơn (chọn NCC, nhập 1 dòng) là sub-function → đưa vào *Includes*.
- UC **không phải** User Story (quá nhỏ) và **không phải** quy trình nghiệp vụ nhiều phòng ban (đó là WF).

## 3. Đặt tên & mô tả
- Mã: `UC-<MODULE>-<NN>` (thống nhất số chữ số trong toàn dự án).
- Tên: **Động từ + Đối tượng**, 3–7 từ, không chứa tên actor. Tránh động từ mơ hồ: *quản lý, xử lý, thao tác*. ✅ "Duyệt đơn mua hàng" ❌ "Quản lý PO".
- Mô tả 2–4 câu: **TẠI SAO + CÁI GÌ + KẾT QUẢ**.
- Một khái niệm = một thuật ngữ trong toàn tài liệu (theo glossary dự án).

## 4. Actor, Pre/Postconditions
- Actor là **vai trò nghiệp vụ cụ thể**; ghi rõ Primary / Secondary. Không dùng "Người dùng", "Hệ thống" làm actor.
- Preconditions: điều kiện **kiểm chứng được đúng/sai** tại thời điểm bắt đầu (trạng thái, quyền, master data). Không ghi động cơ hay giả định.
- Postconditions: mô tả **trạng thái** sau khi kết thúc (chứng từ ở trạng thái X, tồn kho tăng Y), không mô tả hành động.
- Giả định ≠ Preconditions: giả định là điều chưa được xác nhận.

## 5. Luồng chính (Normal Course)
- Đánh số từ 1; 5–15 bước (thường 7–10); mỗi bước < 30 từ.
- **Một hành động mỗi bước**, chủ ngữ tường minh; Actor và Hệ thống luân phiên — mọi hành động của actor đều có phản hồi của hệ thống.
- **Không** có if/else, vòng lặp, ngoại lệ. Lặp viết dạng: "Bước 4–6 lặp lại cho đến khi nhập đủ các dòng".
- Bắt đầu từ Trigger, kết thúc khi đạt Postcondition thành công.
- Tránh "Hệ thống xử lý" — nêu cụ thể hệ thống kiểm tra gì, tính gì, ghi gì (tham chiếu mã BR).
- Nhãn nút/trường ghi **in đậm** đúng như trên màn hình.

## 6. Luồng thay thế & Ngoại lệ
- Luồng thay thế: mã `UC-xx.AC.n`; mở đầu "Tại bước **N** của Luồng chính, nếu <điều kiện>"; bước con đánh `Na, Nb, Nc`; kết thúc bằng "Quay lại bước M" hoặc "Kết thúc UC". Thường 1–5 luồng/UC.
- Ngoại lệ: mã `UC-xx.EX.n`; đủ **3 phần**: *Trigger (bước nào)* – *Phản hồi hệ thống (mã + nội dung thông báo)* – *Trạng thái cuối*. Thường 3–7 ngoại lệ/UC.
- Mỗi mã thông báo chỉ ứng với một điều kiện; không gộp hai lỗi khác nhau vào một mã.
- Danh mục ngoại lệ tối thiểu cần xem xét: sai validation, vượt định mức/hạn mức/dung sai, hết tồn khả dụng, timeout hệ thống ngoài/tích hợp, rớt mạng, mất phiên đăng nhập, không đủ quyền, thao tác đồng thời, bấm lưu 2 lần.

## 7. Business Rules, NFR, Acceptance Criteria
- Business Rule tách thành bảng riêng, mã `BR-<MOD>-<NN>`, dạng *Điều kiện → Hành động → Kết quả đo được*; trong luồng chỉ tham chiếu mã.
- Mục Yêu cầu đặc biệt / NFR chỉ chứa yêu cầu **phi chức năng** (hiệu năng, bảo mật, audit, tích hợp, SLA, tuân thủ).
- Acceptance Criteria dạng **Given – When – Then**, tối thiểu 3 loại: bình thường; không hợp lệ/biên; phân quyền/trạng thái. Kết quả "Then" phải quan sát được.

## 8. Quản lý yêu cầu
- Sổ yêu cầu dùng tiền tố: `FR` (chức năng), `NFR` (phi chức năng), `BR` (quy tắc nghiệp vụ), `CON` (ràng buộc). Mỗi yêu cầu phải có **nguồn**.
- Chuỗi truy vết: **Mục tiêu (G) → Yêu cầu (FR/BR) → AC → Thiết kế → Test case**; ô trống = khoảng trống cần xử lý.
- Tách bạch **Sự thật** (có nguồn) / **Suy luận** / **Giả định**. Mâu thuẫn giữa nguồn phải ghi lại, không tự chọn.
- Open Issues: `TBD-n | Câu hỏi | Người trả lời | Hạn | Kết luận`.

## 9. Anti-pattern cần tránh
1. Đặc tả giao diện tới mức pixel/màu sắc trong UC.
2. Viết UC như User Story hoặc như quy trình liên phòng ban.
3. Động từ mơ hồ (quản lý, xử lý, hỗ trợ).
4. Trộn nhiều mục tiêu/actor trong một UC; hai Primary Actor.
5. Thiếu ngoại lệ hoặc ngoại lệ thiếu thông báo/trạng thái cuối.
6. Preconditions mơ hồ ("dữ liệu hợp lệ").
7. Thiếu phản hồi hệ thống sau hành động của actor.
8. Postcondition viết dạng hành động.
9. "Hệ thống xử lý" không nói xử lý gì.
10. Từ ngữ không kiểm thử được: "nhanh", "hợp lý", "thân thiện", "phù hợp".
