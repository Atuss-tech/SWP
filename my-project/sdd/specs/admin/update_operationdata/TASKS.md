# TASKS.md

## 1. Task Breakdown

### Task 1 — Thiết kế API và mô hình dữ liệu
- Mô tả: Xác định endpoint, request/response contract, trạng thái dữ liệu và các trường cần thiết cho operational data.
- Kết quả: API contract hoàn chỉnh cho `operational-data`.
- Ước lượng: 3 giờ

### Task 2 — Triển khai kiểm tra phân quyền và building assignment
- Mô tả: Kiểm tra vai trò người dùng, xác định `buildingId` từ profile của Building Management Board, và chặn request nếu user không hợp lệ hoặc không được gán tòa nhà.
- Kết quả: Xác thực phân quyền hoạt động cho Admin/Management/Accountant.
- Ước lượng: 3 giờ

### Task 3 — Xây dựng validate dữ liệu đầu vào
- Mô tả: Triển khai validate `billingMonth`, `amount`, `previousIndex`, `currentIndex`, và kiểm tra duplicate record.
- Kết quả: Request bị chặn với lỗi rõ ràng khi đầu vào không hợp lệ.
- Ước lượng: 3 giờ

### Task 4 — Tạo/ cập nhật operational data với trạng thái và tính toán
- Mô tả: Lưu bản ghi `DRAFT/PENDING_REVIEW` và tính toán `consumption`/`amount` cho ELECTRICITY/WATER. Hỗ trợ cập nhật dữ liệu chưa confirm.
- Kết quả: Operational data được tạo/cập nhật đúng trạng thái và giá trị.
- Ước lượng: 4 giờ

### Task 5 — Xây dựng workflow xác nhận/reject bởi Accountant
- Mô tả: Thiết kế endpoint và xử lý thay đổi trạng thái `CONFIRMED` / `REJECTED` cùng lý do từ chối.
- Kết quả: Accountant có thể xác nhận hoặc reject dữ liệu với audit trail.
- Ước lượng: 3 giờ

### Task 6 — Bổ sung audit log cho tất cả hành động
- Mô tả: Ghi log cho create, update, confirm, reject, delete, và correction. Đảm bảo lưu old/new values.
- Kết quả: Audit log đầy đủ kèm metadata cần thiết.
- Ước lượng: 3 giờ

### Task 7 — Viết test case cho nghiệp vụ chính
- Mô tả: Viết unit/integration tests cho valid create, invalid index, duplicate record, permission denied, confirm/reject workflow.
- Kết quả: Bộ test bảo vệ feature.
- Ước lượng: 4 giờ

## 2. Task phân chia nhỏ hơn

- Task 1.1 — Xác định endpoint, method, request body, response body
- Task 1.2 — Document nghĩa các trường và status transition
- Task 2.1 — Lấy `buildingId` từ user profile khi role là Building Management Board
- Task 2.2 — Áp quyền Admin toàn bộ, Accountant chỉ xem/review
- Task 3.1 — Validate định dạng `billingMonth`
- Task 3.2 — Validate `currentIndex >= previousIndex` và `amount > 0`
- Task 3.3 — Validate duplicate record theo business key
- Task 4.1 — Tính toán điện/nước và lưu record
- Task 4.2 — Cập nhật record chỉ khi chưa `CONFIRMED`
- Task 5.1 — Confirm record và chuyển trạng thái
- Task 5.2 — Reject record với lý do và cho phép chỉnh sửa lại
- Task 6.1 — Ghi audit log khi tạo/cập nhật
- Task 6.2 — Ghi audit log khi confirm/reject
- Task 7.1 — Viết test cho Happy Path
- Task 7.2 — Viết test cho lỗi validate và permission

## 3. Ghi chú thời gian

Mỗi task được giữ dưới 4 giờ để dễ phân công và ước lượng chính xác.
