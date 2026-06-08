# TASKS.md - Chia nhỏ plan view schedule cho Security Guard

**Status:** Draft  
**Date:** 2026-06-06  
**Target Audience:** Nhóm phát triển

---

## Tổng quan task

Các task được thiết kế để hoàn thành trong < 4 giờ mỗi task. Tổng cộng 10 task chính, tập trung vào kiểm tra quyền, lấy scope, xây dựng API và kiểm thử.

---

## 1. Foundation & Scope

### Task 1: Xác định mã lỗi và exception handler (2.5 giờ)

Mục tiêu:

* Định nghĩa mã lỗi `UNAUTHORIZED`, `FORBIDDEN`, `SCHEDULE_OUT_OF_SCOPE`, `SCHEDULE_NOT_FOUND`, `INVALID_DATE_FORMAT`.
* Tạo handler chuyển exception sang HTTP response phù hợp.

Acceptance criteria:

* Lỗi trả về rõ ràng.
* `FORBIDDEN` cho user không phải Security Guard.
* `SCHEDULE_OUT_OF_SCOPE` cho truy cập schedule guard khác.

---

### Task 2: Triển khai `GuardScopeService` (3 giờ)

Mục tiêu:

* Lấy `guard_id` từ phiên đăng nhập.
* Kiểm tra phạm vi schedule theo `guard_id`.
* Bỏ qua `guardId` từ request nếu frontend gửi.

Acceptance criteria:

* Chỉ dùng guard_id xác thực.
* Phạm vi đường dẫn schedule luôn được kiểm tra.
* Có test cho truy cập hợp lệ và trái scope.

---

### Task 3: Tạo validation filter và trạng thái (3 giờ)

Mục tiêu:

* Validate `YYYY-MM-DD` cho filter ngày.
* Validate `fromDate <= toDate`.
* Validate status filter nằm trong `UPCOMING`, `ONGOING`, `COMPLETED`, `CANCELLED`, `CHANGED`.

Acceptance criteria:

* Sai định dạng trả `INVALID_DATE_FORMAT`.
* fromDate > toDate trả lỗi phù hợp.
* Filter status không hợp lệ trả lỗi.

---

## 2. API & backend

### Task 4: Tạo DTO và response contract (3.5 giờ)

Mục tiêu:

* Tạo `GuardScheduleDto`, `ScheduleDetailDto`, `ScheduleFilterRequest`.
* Tạo response wrapper với message và data.

Acceptance criteria:

* DTO đầy đủ các trường `workDate`, `startTime`, `endTime`, `dutyLocation`, `buildingName`, `note`, `status`.
* Response dễ dùng cho UI.

---

### Task 5: Triển khai `ScheduleRepository` truy vấn lịch guard (3.5 giờ)

Mục tiêu:

* Tạo repository tìm schedule theo `guard_id`.
* Thêm filter theo ngày, trạng thái.
* Hỗ trợ phân trang nếu cần.

Acceptance criteria:

* Chỉ trả lịch thuộc `guard_id` xác thực.
* Filter ngày/status hoạt động.
* Trả danh sách rỗng đúng khi không có kết quả.

---

### Task 6: Triển khai `SecurityGuardScheduleService` (3.5 giờ)

Mục tiêu:

* Lấy danh sách lịch trực cho guard.
* Lấy chi tiết schedule theo `scheduleId` và guard scope.
* Trả lỗi nếu schedule không tồn tại hoặc không thuộc guard.

Acceptance criteria:

* `listSchedules(guardId, filters)` hoạt động.
* `getScheduleDetail(guardId, scheduleId)` hoạt động.
* Trả `SCHEDULE_OUT_OF_SCOPE` hoặc `SCHEDULE_NOT_FOUND` phù hợp.

---

### Task 7: Triển khai controller cho Guard schedule (3 giờ)

Mục tiêu:

* Tạo endpoint `GET /api/v1/security-guards/me/schedules`.
* Tạo endpoint `GET /api/v1/security-guards/me/schedules/{scheduleId}`.
* Kiểm tra xác thực và role.

Acceptance criteria:

* Endpoint trả danh sách và chi tiết.
* Header/auth token được xử lý.
* Lỗi unauthorized/forbidden được phản hồi.

---

## 3. UI / experience support

### Task 8: Thiết kế thông báo rỗng và lỗi (2.5 giờ)

Mục tiêu:

* Định nghĩa message trả về khi không có lịch.
* Định nghĩa message khi filter không có kết quả.
* Định nghĩa message lỗi server/network.

Acceptance criteria:

* Empty state message rõ ràng.
* Filter no-result message rõ ràng.
* Lỗi server/network có text chuẩn.

---

## 4. Kiểm thử

### Task 9: Viết unit test service và repository (3.5 giờ)

Mục tiêu:

* Kiểm thử chức năng lọc lịch và quyền scope.
* Bao gồm các trường hợp `SCHEDULE_OUT_OF_SCOPE`, `SCHEDULE_NOT_FOUND`, invalid date format.

Acceptance criteria:

* Các test chạy xanh.
* Cover các quy trình lọc, trả về rỗng, scope validation.

---

### Task 10: Viết integration test API cho Guard schedule (4 giờ)

Mục tiêu:

* Kiểm thử endpoint danh sách và chi tiết.
* Kiểm thử 401/403 và truy cập trái scope.

Acceptance criteria:

* Endpoint trả đúng dữ liệu cho guard hợp lệ.
* Guard khác không thể truy cập schedule.
* Unaunthenticated trả 401.

---

## Ghi chú

* Task có thể tách thêm nếu cần: `Task 6` service + `Task 7` controller.
* Đồng bộ với `admin/security_schedule` bằng cách giữ model schedule và trạng thái giống nhau.
