# TASKS.md - Chia nhỏ plan notification management

**Status:** Draft  
**Date:** 2026-06-06  
**Target Audience:** Nhóm phát triển

---

## Tổng quan task

Các task được thiết kế để hoàn thành trong < 4 giờ mỗi task. Tổng cộng 11 task chính, tập trung vào backend, kiểm thử và audit.

---

## 1. Foundation & Authorization

### Task 1: Thiết kế mã lỗi và exception (2.5 giờ)

Mục tiêu:

* Định nghĩa mã lỗi `BQL_NOT_ASSIGNED_BUILDING`, `ACCESS_DENIED_BUILDING`, `NOTIFICATION_OUT_OF_SCOPE`, `FLOOR_OUT_OF_SCOPE`, `APARTMENT_OUT_OF_SCOPE`, `INVALID_TARGET_TYPE`, `VALIDATION_FAILED`.
* Tạo exception handler chuyển sang HTTP 400/403/404.

Acceptance criteria:

* Lỗi trả rõ ràng và nhất quán.
* Mã lỗi scope được xử lý đúng.

---

### Task 2: Triển khai `AuthorizationService` (2.5 giờ)

Mục tiêu:

* Kiểm tra role MANAGEMENT và ADMIN.
* Dùng chung cho tất cả endpoint thông báo.

Acceptance criteria:

* `checkManagementRole()` hoạt động.
* `checkAdminOrManagement()` hoạt động.
* Unit test cho role hợp lệ và không hợp lệ.

---

### Task 3: Triển khai `ManagementScopeService` (3 giờ)

Mục tiêu:

* Lấy `assigned_building_id` từ user.
* Nếu chưa phân công, trả `BQL_NOT_ASSIGNED_BUILDING`.
* Kiểm tra phạm vi notification theo `buildingId`.

Acceptance criteria:

* Scope luôn xác định từ server.
* Yêu cầu ngoài scope bị từ chối.

---

## 2. Mô hình dữ liệu & repository

### Task 4: Tạo entity `Notification` và enum liên quan (3.5 giờ)

Mục tiêu:

* Tạo entity với `notification_id`, `building_id`, `title`, `content`, `target_type`, `priority`, `floor_number`, `apartment_id`, `created_by`, `updated_by`.
* Tạo enum `TargetType`, `Priority`, `NotificationStatus` nếu cần.

Acceptance criteria:

* Mapping JPA chính xác.
* Ràng buộc `target_type` và `priority` rõ ràng.

---

### Task 5: Tạo repository notification và truy vấn lọc (3.5 giờ)

Mục tiêu:

* Tạo `NotificationRepository`.
* Thêm truy vấn filter `buildingId`, `targetType`, `priority`, `status`.
* Hỗ trợ phân trang.

Acceptance criteria:

* Filter theo building hoạt động.
* Phân trang đáp ứng.

---

### Task 6: Tạo repository floor/apartment scope validation (3 giờ)

Mục tiêu:

* Thêm phương thức kiểm tra floor thuộc building.
* Thêm phương thức kiểm tra apartment thuộc building.

Acceptance criteria:

* `existsFloorByBuildingIdAndFloorNumber()`.
* `existsApartmentByBuildingIdAndApartmentId()`.
* Phạm vi floor/apartment được xác thực.

---

## 3. Nghiệp vụ thông báo

### Task 7: Tạo DTO và API contract (3 giờ)

Mục tiêu:

* Tạo DTO `NotificationDto`, `CreateNotificationRequest`, `UpdateNotificationRequest`, `NotificationListResponse`.
* Thêm validation cho `targetType`, `floorNumber`, `apartmentId`.

Acceptance criteria:

* Payload API rõ ràng và valid.
* Validation annotation đầy đủ.

---

### Task 8: Triển khai API tạo thông báo (3.5 giờ)

Mục tiêu:

* Tạo endpoint `POST /api/v1/notifications`.
* Kiểm tra scope và target.
* Lưu `building_id` từ scope.

Acceptance criteria:

* `ALL` gửi đến toàn bộ tòa nhà.
* `FLOOR` chỉ chấp nhận floor trong scope.
* `APARTMENT` chỉ chấp nhận apartment trong scope.
* Audit ghi lại hành động tạo.

---

### Task 9: Triển khai API danh sách & detail thông báo (3.5 giờ)

Mục tiêu:

* Tạo `GET /api/v1/notifications` với filter và phân trang.
* Tạo `GET /api/v1/notifications/{id}` xem chi tiết.

Acceptance criteria:

* Danh sách chỉ trả thông báo cùng building.
* Chi tiết thông báo ngoài scope bị từ chối.

---

### Task 10: Triển khai API cập nhật và xóa thông báo (3.5 giờ)

Mục tiêu:

* Tạo `PUT /api/v1/notifications/{id}` và `DELETE /api/v1/notifications/{id}`.
* Kiểm tra scope và target type khi cập nhật.
* Ghi audit.

Acceptance criteria:

* Cập nhật thông báo trong scope thành công.
* Xóa thông báo trong scope thành công.
* Outside-scope bị trả lỗi.

---

## 4. Kiểm thử & audit

### Task 11: Viết unit test và integration test (4 giờ)

Mục tiêu:

* Viết test cho tất cả luồng thông báo chính.
* Cover validation và lỗi scope.

Acceptance criteria:

* Test `BQL_NOT_ASSIGNED_BUILDING`, `ACCESS_DENIED_BUILDING`, `NOTIFICATION_OUT_OF_SCOPE`, `FLOOR_OUT_OF_SCOPE`, `APARTMENT_OUT_OF_SCOPE`.
* Test create/list/detail/update/delete.

---

## Ghi chú

* Nếu cần tách thêm, có thể chia Task 8 thành phần service và phần controller riêng.
* Ưu tiên kiểm tra ôn định `ManagementScopeService` để tránh lỗi phạm vi sau này.
