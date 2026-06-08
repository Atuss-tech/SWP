# TASKS.md

## 1. Task Breakdown

### Task 1 — Thiết kế API Debt
- Mô tả: Xác định endpoint, query params, response contract cho debt list, debt detail và payment recording.
- Kết quả: API contract hoàn chỉnh cho `apartment-debts`.
- Ước lượng: 3 giờ

### Task 2 — Triển khai lấy danh sách debt với filter và pagination
- Mô tả: Xây dựng `GET /api/v1/apartment-debts` hỗ trợ lọc theo `apartmentId`, `residentId`, `billingMonth`, `status` và phân trang.
- Kết quả: Debt list trả về đúng dữ liệu và hỗ trợ pagination.
- Ước lượng: 3 giờ

### Task 3 — Triển khai chi tiết debt căn hộ
- Mô tả: Xây dựng `GET /api/v1/apartment-debts/{apartmentId}` trả về tổng nợ, nợ quá hạn và danh sách invoice liên quan.
- Kết quả: Debt detail hiển thị chính xác tổng nợ và trạng thái từng hóa đơn.
- Ước lượng: 3 giờ

### Task 4 — Ghi nhận thanh toán invoice
- Mô tả: Xây dựng `POST /api/v1/apartment-debts/{invoiceId}/payments` với validation `paymentAmount` và cập nhật trạng thái hóa đơn.
- Kết quả: Payment record được lưu và invoice cập nhật `paidAmount`, `remainingAmount`, `status`.
- Ước lượng: 4 giờ

### Task 5 — Phân quyền và kiểm soát truy cập
- Mô tả: Đảm bảo resident chỉ xem nợ mình, Financial Manager chỉ thao tác trong phạm vi assigned complex, Admin có quyền truy cập rộng.
- Kết quả: Quyền truy cập dữ liệu nợ được kiểm soát chặt chẽ.
- Ước lượng: 3 giờ

### Task 6 — Xử lý overdue và status debt tự động
- Mô tả: Định nghĩa luật `OVERDUE`, `PARTIALLY_PAID`, `UNPAID`, `CLEARED`; cập nhật trạng thái khi lấy danh sách và sau thanh toán.
- Kết quả: Status debt và overdue debt phản ánh chính xác.
- Ước lượng: 3 giờ

### Task 7 — Audit log cho thanh toán và cập nhật nợ
- Mô tả: Ghi log cho payment creation, invoice update, và debt status changes.
- Kết quả: Audit log chứa action, user, objectId, old/new values.
- Ước lượng: 3 giờ

### Task 8 — Viết test bảo vệ nghiệp vụ chính
- Mô tả: Viết test cho debt summary, overdue logic, payment validation và phân quyền.
- Kết quả: Bộ test bảo vệ business flow.
- Ước lượng: 4 giờ

## 2. Task phân chia nhỏ hơn

- Task 1.1 — Document API contract chi tiết
- Task 1.2 — Định nghĩa các trạng thái debt và invoice
- Task 2.1 — Implement search filter logic
- Task 2.2 — Implement pagination
- Task 3.1 — Compute `totalDebt` và `overdueDebt`
- Task 3.2 — Return debt item counts
- Task 4.1 — Validate `paymentAmount` và `remainingAmount`
- Task 4.2 — Update invoice status sau payment
- Task 5.1 — Implement resident access check
- Task 5.2 — Implement Finance Manager scope check
- Task 6.1 — Evaluate overdue based on `dueDate`
- Task 6.2 — Support `CLEARED` after full payment
- Task 7.1 — Audit log create payment
- Task 7.2 — Audit log invoice status changes
- Task 8.1 — Test happy path payment recording
- Task 8.2 — Test `PAYMENT_EXCEEDS_REMAINING_DEBT`

## 3. Ghi chú thời gian

Mỗi task được giữ dưới 4 giờ để thuận tiện phân công và ước lượng.
