# Nguồn tham khảo & Ghi công

Bộ kit tham khảo ý tưởng (diễn đạt lại bằng tiếng Việt, không sao chép nguyên văn) từ các repo mã nguồn mở sau — đều theo giấy phép MIT:

| Repo | Nội dung đã tham khảo | Áp dụng tại |
|---|---|---|
| github.com/phucnt-bazone-vietnam/use-case-writer — tác giả Phúc NT / BA Zone / Digital School | Quy tắc viết UC: phạm vi 1 actor–1 mục tiêu, đặt tên động từ+đối tượng, luồng chính không rẽ nhánh, đánh số luồng thay thế Na/Nb, ngoại lệ 3 phần, 4 chế độ làm việc, kỹ thuật tách UC, anti-pattern | `references/uc-writing-rules.md`, `templates/srs-uc-template.md`, `references/qa-checklist.md` |
| github.com/45ck/business-analysis-skills | Acceptance Criteria Given/When/Then 3 loại, chuỗi truy vết Goal→FR→AC→Design→Test, sổ yêu cầu FR/NFR/BR/CON, tách Sự thật/Suy luận/Giả định, quality gate sẵn sàng/chưa sẵn sàng | `uc-writing-rules.md`, các template, `qa-checklist.md` |
| github.com/erphq/skills | Master data 3 lớp, trạng thái vật tư/NCC, bút toán GR/IR, kiểm kê ABC, phương pháp giá, PO khung, tích hợp EDI, KPI chuỗi cung ứng | `references/erp-controls.md` mục 5–8 |

Lưu ý khi tham khảo:
- Ngưỡng hạn mức duyệt PO trong erphq/skills không nhất quán giữa các mục → kit **không** cố định ngưỡng, yêu cầu cấu hình theo khách hàng (INT-03).
- use-case-writer xuất tài liệu tiếng Anh; kit này giữ nguyên tắc **viết tiếng Việt**, giữ thuật ngữ ERP tiếng Anh.
- Nếu phân phối lại kit, giữ thông tin ghi công ở file này.
