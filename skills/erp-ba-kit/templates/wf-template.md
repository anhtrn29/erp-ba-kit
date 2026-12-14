# [WF-<MODULE>-<NN>] Quy trình <Tên quy trình — VD: Mua hàng từ PR đến nhập kho>

> Hướng dẫn: Sơ đồ dùng Mermaid. Mỗi swimlane = 1 vai trò/phòng ban cụ thể. Mã trạng thái kế thừa từ tài liệu dự án; mã mới đánh dấu `[MỚI]`.
> Đối chiếu `references/erp-controls.md` mục 4 (Vòng đời chứng từ & Audit Trail).
> Ví dụ trong mẫu (PO, Amendment, P2P-10, KPI NCC) là của Mua hàng — **thay hoàn toàn** bằng chứng từ, kiểm soát và KPI của phân hệ đang viết.

## 0. Thông tin tài liệu

| Thuộc tính | Giá trị |
|---|---|
| Mã WF | WF-<MODULE>-<NN> |
| Chứng từ chính | <PR / PO / SO / GRN / GI …> |
| Phạm vi | Bắt đầu: <sự kiện> → Kết thúc: <sự kiện> · **Trong:** <đơn vị, loại chứng từ> · **Ngoài:** <những gì không thuộc quy trình> |
| UC liên quan | UC-xx-yy, … |
| Phiên bản tài liệu | v0.1 – <ngày> – <người soạn> – Bản đầu |
| Tài liệu đối chiếu | <Danh sách file dự án đã đọc: Data Dictionary, SRS, WF…; file chưa đọc được ghi rõ> |

## 1. Vai trò tham gia (Swimlane)

| Mã lane | Vai trò / Phòng ban | Trách nhiệm chính |
|---|---|---|
| L1 | <VD: Bộ phận đề nghị> | |
| L2 | <VD: Phòng Mua hàng> | |
| L3 | <VD: Trưởng phòng / Ban Giám đốc> | |
| L4 | <VD: Kho> | |
| L5 | <VD: Kế toán> | |
| SYS | Hệ thống ERP | Tác vụ tự động (job, kiểm tra, thông báo) |

## 2. Sơ đồ Swimlane

```mermaid
flowchart LR
    subgraph L1["Bộ phận đề nghị"]
        A([Bắt đầu]) --> B[Tạo PR]
        B --> C[Gửi duyệt PR]
    end
    subgraph L3["Trưởng bộ phận"]
        D{Duyệt PR?}
    end
    subgraph L2["Phòng Mua hàng"]
        E[Tạo PO từ PR]
        F[Gửi PO cho NCC]
    end
    subgraph L4["Kho"]
        G[Nhận hàng - lập GRN]
        H{Trong dung sai?}
    end
    subgraph L5["Kế toán"]
        I[Ghi nhận Invoice - 3-Way Match]
        J([Kết thúc])
    end
    C --> D
    D -- Duyệt --> E
    D -- Từ chối --> B
    E --> F --> G --> H
    H -- Có --> I --> J
    H -- Không --> K[Chặn / Yêu cầu duyệt vượt dung sai]
    K --> G
```

> Quy ước: `([ ])` bắt đầu/kết thúc · `[ ]` hoạt động · `{ }` quyết định · nhãn nhánh ghi rõ điều kiện. Sơ đồ quá 15 node → tách quy trình con.

## 3. Mô tả các bước

| Bước | Lane | Hoạt động | Chứng từ / Trạng thái sau bước | Đầu vào | Đầu ra | SLA | BR / Control |
|---|---|---|---|---|---|---|---|
| 1 | L1 | | | | | | |

## 4. Sơ đồ trạng thái

```mermaid
stateDiagram-v2
    [*] --> DRAFT
    DRAFT --> PENDING_APPROVAL: Gửi duyệt
    PENDING_APPROVAL --> DRAFT: Thu hồi (Recall)
    PENDING_APPROVAL --> APPROVED: Duyệt
    PENDING_APPROVAL --> REJECTED: Từ chối
    REJECTED --> DRAFT: Sửa lại
    APPROVED --> PARTIALLY_RECEIVED: GRN một phần
    APPROVED --> COMPLETED: GRN đủ
    PARTIALLY_RECEIVED --> COMPLETED: GRN đủ / Short Close
    note right of APPROVED
        Amendment (T6) không đổi trạng thái:
        bật cờ revision_pending, chứng từ vẫn chạy
        theo phiên bản đã duyệt (DOC-09)
    end note
    DRAFT --> CANCELLED: Hủy
    APPROVED --> CANCELLED: Hủy (chưa có GRN)
    COMPLETED --> CLOSED: Đóng
    CLOSED --> [*]
    CANCELLED --> [*]
```

## 5. State Transition Table (Ma trận chuyển trạng thái)

> Chuyển trạng thái **không có trong bảng = bị cấm**.

| # | Trạng thái nguồn | Hành động | Điều kiện (Guard) | Trạng thái đích | Vai trò được phép | Hệ quả (Side effect) | Mã lỗi khi không thỏa |
|---|---|---|---|---|---|---|---|
| T1 | DRAFT | Gửi duyệt | Đủ trường bắt buộc; có ≥ 1 dòng | PENDING_APPROVAL | Người tạo | Gửi thông báo người duyệt | ERR-xxx |
| T2 | PENDING_APPROVAL | Thu hồi | Chưa ai duyệt cấp nào | DRAFT | Người tạo | — | |
| T3 | PENDING_APPROVAL | Duyệt | Người duyệt ≠ người tạo; trong hạn mức duyệt | APPROVED (hoặc cấp duyệt kế tiếp) | Người duyệt | Cam kết ngân sách; ghi Audit Trail | |
| T4 | PENDING_APPROVAL | Từ chối | Bắt buộc nhập lý do | REJECTED | Người duyệt | Thông báo người tạo | |
| T5 | APPROVED | Hủy | Chưa phát sinh GRN | CANCELLED | Trưởng phòng | Giải phóng ngân sách; bắt buộc lý do | |
| T6 | APPROVED / PARTIALLY_RECEIVED | Amendment | Thay đổi thuộc nhóm phải duyệt lại (P2P-10); thay đổi được phép theo bảng khóa sửa P2P mục 2.4 | **Giữ nguyên** trạng thái; bật cờ `revision_pending` | Người tạo | Tạo Revision mới chờ duyệt; GRN/Invoice tiếp tục chạy theo **phiên bản đã duyệt** (DOC-09); duyệt → phiên bản mới có hiệu lực; từ chối → hủy Revision, giữ bản cũ | ERR-xxx |
| … | | | | | | | |

## 6. Ma trận Trạng thái × Thao tác được phép

| Thao tác \ Trạng thái | DRAFT | PENDING_APPROVAL | APPROVED | PARTIALLY_RECEIVED | COMPLETED | CLOSED | CANCELLED |
|---|---|---|---|---|---|---|---|
| Sửa toàn bộ | Có | | | | | | |
| Amendment | | | Có | Có (giới hạn) | | | |
| Lập GRN | | | Có | Có | | | |
| Hủy | Có | | Có | | | | |
| Short Close | | | | Có | | | |
| In | Có | Có | Có | Có | Có | Có | |

## 6a. Business Rules & Phân quyền

| Mã BR | Điều kiện | Hành động của hệ thống | Mã thông báo |
|---|---|---|---|
| | | | |

| Vai trò | Xem | Tạo | Sửa | Duyệt | Hủy | Phạm vi dữ liệu |
|---|---|---|---|---|---|---|
| | | | | | | <chi nhánh / phòng ban / bản thân> |

SoD: người tạo ≠ người duyệt; <các cặp vai trò không được kiêm nhiệm>.

## 7. Ngoại lệ & xử lý đồng thời
- Hai người duyệt cùng lúc → chỉ giao dịch đầu tiên thành công (kiểm tra trạng thái khi lưu, DOC-03).
- Quá SLA duyệt → nhắc / chuyển cấp (escalation) sau <n> giờ.
- Người duyệt vắng mặt → ủy quyền (Delegation) có thời hạn.

## 8. KPI theo dõi quy trình (nếu có)

| KPI | Cách tính | Mục tiêu |
|---|---|---|
| Thời gian chu trình PO | Ngày duyệt − Ngày tạo | < 3 ngày |
| Tỷ lệ giao đúng hạn của NCC | GRN đúng ngày / Tổng GRN | > 95% |

## 9. Giả định, Open Issues, Kết quả tự kiểm QA
- [GIẢ ĐỊNH] …

| Mã | Câu hỏi | Người trả lời | Hạn | Kết luận |
|---|---|---|---|---|
| TBD-1 | | | | |

<Dán bảng kết quả theo `references/qa-checklist.md`.>
