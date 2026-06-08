# TASKS.md

## 1. Task Breakdown

### Task 1 — Thiết kế API invoice
- Mô tả: Xác định endpoint, request/response contract, status, và nghiệp vụ tính `totalAmount`.
- Kết quả: Đầy đủ API contract cho `apartment-invoices`.
- Ước lượng: 3 giờ

### Task 2 — Triển khai validate dữ liệu đầu vào
- Mô tả: Kiểm tra `apartmentId`, `billingMonth`, và mọi khoản phí không âm.
- Kết quả: Các yêu cầu không hợp lệ trả lỗi rõ ràng.
- Ước lượng: 3 giờ

### Task 3 — Tính tổng hoá đơn và lưu invoice
- Mô tả: Tính `totalAmount`, `paidAmount`, `remainingAmount`, thiết lập trạng thái `UNPAID`, và lưu dữ liệu.
- Kết quả: Invoice được lưu với tổng tiền chính xác và dữ liệu thanh toán ban đầu.
- Ước lượng: 4 giờ

### Task 4 — Triển khai tìm kiếm và phân trang
- Mô tả: Xây dựng `GET /api/v1/apartment-invoices` với lọc theo `apartmentId`, `billingMonth`, `invoiceCode`, `status`, và pagination.
- Kết quả: Search API hoạt động và trả danh sách invoice.
- Ước lượng: 3 giờ

### Task 5 — Phân quyền và quyền truy cập tenant
- Mô tả: Áp quyền cho Financial Manager, Resident, Admin; giới hạn Resident chỉ xem invoice căn hộ mình.
- Kết quả: Quyền truy cập được thực thi chính xác.
- Ước lượng: 3 giờ

### Task 6 — Khóa chỉnh sửa invoice đã thanh toán
- Mô tả: Ngăn không cho sửa các trường phí quan trọng nếu invoice đã `PAID` trừ khi user có quyền cao.
- Kết quả: Invoice `PAID` được bảo vệ khỏi chỉnh sửa trái phép.
- Ước lượng: 3 giờ

### Task 7 — Audit log cho hoá đơn
- Mô tả: Ghi audit log cho hành động create/update/delete/close/settle invoice.
- Kết quả: Log chứa user, action, objectId, old/new values.
- Ước lượng: 3 giờ

### Task 8 — Viết test tính năng chính
- Mô tả: Viết test cho tạo invoice, validate lỗi, search, phân quyền và bảo vệ invoice đã thanh toán.
- Kết quả: Bộ test bảo vệ feature.
- Ước lượng: 4 giờ

## 2. Task phân chia nhỏ hơn

- Task 1.1 — Document request/response API
- Task 1.2 — Định nghĩa status invoice và hợp lệ trạng thái
- Task 2.1 — Validate `billingMonth` định dạng `YYYY-MM`
- Task 2.2 — Validate phí không âm
- Task 3.1 — Tính toán `totalAmount`
- Task 3.2 — Lưu invoice với `paidAmount` và `remainingAmount`
- Task 4.1 — Triển khai pagination và filter
- Task 4.2 — Kiểm tra quyền xem invoice của resident
- Task 5.1 — Áp quyền Financial Manager và Admin
- Task 5.2 — Áp quyền resident chỉ xem dữ liệu của mình
- Task 6.1 — Chặn update invoice `PAID`
- Task 7.1 — Audit log create/update
- Task 7.2 — Audit log close/delete
- Task 8.1 — Test happy path tạo invoice
- Task 8.2 — Test validation và phân quyền

## 3. Ghi chú thời gian

Mỗi task được thiết kế nhỏ hơn 4 giờ để phù hợp phân chia và đánh giá tiến độ.
