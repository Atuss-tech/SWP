# TASKS.md - Chia nhỏ plan resident move schedule cho Security Guard

**Status:** Draft  
**Date:** 2026-06-06  
**Target Audience:** Nhóm phát triển

---

## Tổng quan task

Các task được thiết kế để hoàn thành trong < 4 giờ mỗi task. Tổng cộng 10 task chính, tập trung vào quyền, phạm vi, hiển thị và kiểm thử.

---

## 1. Cơ sở & xác thực

### Task 1: Tạo mã lỗi và exception handler (2.5 giờ)

Mục tiêu:

* Định nghĩa mã lỗi: `UNAUTHORIZED`, `FORBIDDEN`, `SCHEDULE_OUT_OF_SCOPE`, `MOVE_SCHEDULE_NOT_FOUND`, `INVALID_MOVE_STATUS`, `REJECTION_REASON_REQUIRED`, `INVALID_DATE_FORMAT`.
* Tạo exception handler chuyển đổi sang HTTP 401/403/404/400.

Acceptance criteria:

* Lỗi trả về rõ ràng và nhất quán.
* `UNAUTHORIZED` với user chưa đăng nhập.
* `FORBIDDEN` với user không phải Security Guard.
* `SCHEDULE_OUT_OF_SCOPE` khi truy cập lịch guard khác.

---

### Task 2: Triển khai `GuardScopeService` để xác thực guard và ca trực (3 giờ)

Mục tiêu:

* Lấy guard_id và/hoặc shift_id từ phiên đăng nhập.
* Xác thực lịch trực thuộc guard và ca trực được phân công.
* Bỏ qua `guardId` và `shiftId` từ request nếu frontend gửi.

Acceptance criteria:

* `getCurrentGuardId()` hoạt động.
* `verifyScheduleScope(scheduleId)` trả đúng guard scope.
* Có test cho truy cập hợp lệ và trái scope.

---

## 2. Validation & mô hình

### Task 3: Triển khai validation filter và status (3 giờ)

Mục tiêu:

* Validate các bộ lọc `moveDate`, `moveType`, `status`.
* Validate `fromDate <= toDate` nếu hỗ trợ khoảng ngày.
* Validate enum status và move type.

Acceptance criteria:

* Invalid date format trả `INVALID_DATE_FORMAT`.
* Status không hợp lệ trả lỗi phù hợp.
* Rejection update bắt buộc `rejectionReason`.

---

### Task 4: Tạo DTO và API contract (3.5 giờ)

Mục tiêu:

* Tạo request/response DTO cho danh sách, chi tiết và cập nhật trạng thái.
* Tạo `MoveScheduleDto`, `MoveScheduleDetailDto`, `UpdateMoveScheduleStatusRequest`, `ScheduleFilterRequest`.

Acceptance criteria:

* DTO đủ thông tin cư dân, căn hộ, loại move, thời gian, status.
* Response dễ sử dụng cho UI.
* Validation annotation tích hợp cho request.

---

## 3. Repository & service

### Task 5: Tạo `MoveScheduleRepository` và truy vấn scope guard (3.5 giờ)

Mục tiêu:

* Tạo repository truy vấn lịch theo `guard_id`.
* Thêm filter theo `moveDate`, `moveType`, `status`.
* Support pagination nếu cần.

Acceptance criteria:

* Chỉ trả lịch thuộc guard hiện tại.
* Filter ngày và trạng thái hoạt động.
* Trả danh sách rỗng khi không có kết quả.

---

### Task 6: Triển khai `SecurityGuardMoveScheduleService` (3.5 giờ)

Mục tiêu:

* Lấy danh sách lịch và chi tiết theo scope.
* Cập nhật trạng thái lịch với ghi chú.
* Validate lịch không thuộc scope, không bị CANCELLED.

Acceptance criteria:

* `listSchedules()` hoạt động với filter.
* `getScheduleDetail()` chỉ trả schedule thuộc guard.
* `updateScheduleStatus()` cập nhật thành công hoặc trả lỗi phù hợp.

---

### Task 7: Triển khai controller cho Security Guard (3 giờ)

Mục tiêu:

* Tạo endpoint `GET /api/v1/security/move-schedules/my-shift`.
* Tạo endpoint `GET /api/v1/security/move-schedules/{scheduleId}`.
* Tạo endpoint `PATCH /api/v1/security/move-schedules/{scheduleId}/status`.

Acceptance criteria:

* Endpoint xác thực role và scope.
* Trả dữ liệu list, chi tiết và cập nhật trạng thái.
* Lỗi unauthorized/forbidden/scope được xử lý.

---

## 4. UX / empty state

### Task 8: Định nghĩa thông báo rỗng và lỗi cho UI (2.5 giờ)

Mục tiêu:

* Thiết kế message khi không có lịch hoặc filter không khớp.
* Thiết kế message khi server error hoặc mất mạng.

Acceptance criteria:

* `You have not been assigned any move schedule.`
* `No matching move schedule found.`
* `Unable to load move schedule. Please try again later.`
* `Network connection lost. Please check your connection.`

---

## 5. Kiểm thử

### Task 9: Viết unit test cho service và repository (3.5 giờ)

Mục tiêu:

* Kiểm thử filter, scope validation, status update.
* Bao gồm các trường hợp `SCHEDULE_OUT_OF_SCOPE`, `MOVE_SCHEDULE_NOT_FOUND`, invalid status.

Acceptance criteria:

* Test chạy xanh.
* Cover các quy trình chính của điều kiện guard scope.

---

### Task 10: Viết integration test API cho Security Guard move schedule (4 giờ)

Mục tiêu:

* Kiểm thử endpoint danh sách, chi tiết, cập nhật trạng thái thực tế.
* Kiểm thử 401/403, truy cập trái scope, và danh sách rỗng.

Acceptance criteria:

* Endpoint trả đúng dữ liệu cho user hợp lệ.
* User khác không thể truy cập history của guard khác.
* Unaunthenticated trả 401.

---

## Ghi chú

* Task có thể tách thêm nếu cần: service và controller riêng.
* Đảm bảo đồng bộ với mô hình trạng thái và history theo `admin/resident_request` để dễ quản lý audit và quy trình xử lý.
