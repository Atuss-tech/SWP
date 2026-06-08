# PLAN.md - Xem và cập nhật trạng thái lịch chuyển đến/chuyển đi của Bảo vệ

**Status:** Draft  
**Date:** 2026-06-06  
**Phase:** Thiết kế & Đề xuất kiến trúc

---

## 1. Mục tiêu chính

Tạo tính năng cho Security Guard xem và cập nhật trạng thái các lịch chuyển đến/chuyển đi của cư dân đã được Admin phân công theo ca trực.

Mục tiêu:

* Chỉ hiển thị lịch chuyển thuộc ca trực hoặc phạm vi bảo vệ của Security Guard đang đăng nhập.
* Cho phép Security Guard cập nhật trạng thái xử lý và thêm ghi chú cho lịch đã phân công.
* Yêu cầu lý do từ chối khi cập nhật trạng thái sang `REJECTED`.
* Ngăn chặn truy cập và cập nhật trái scope nếu `guardId` hoặc `shiftId` bị giả mạo.
* Đồng bộ với luồng xử lý yêu cầu cư dân ở Admin `resident_request` bằng cách giữ cùng mô hình status và audit logic.

---

## 2. Kiến trúc hệ thống & thành phần chính

### 2.1 Kiến trúc tầng

```
Client UI (Security Guard Dashboard)
        │
        ▼
SecurityGuardMoveScheduleController
        │
        ▼
SecurityGuardMoveScheduleService / GuardScopeService / ValidationService / AuditService
        │
        ▼
Repository Layer (MoveScheduleRepository, GuardRepository, ShiftRepository, RequestRepository)
        │
        ▼
Database (move_schedules, staff, shift, resident_request, apartment, building)
```

### 2.2 Thành phần chính

| Thành phần | Vai trò |
|---|---|
| `SecurityGuardMoveScheduleController` | HTTP routing cho danh sách, chi tiết và cập nhật trạng thái |
| `SecurityGuardMoveScheduleService` | Xử lý nghiệp vụ hiển thị và cập nhật trạng thái |
| `GuardScopeService` | Xác định guard_id và ca trực được phân công từ phiên đăng nhập |
| `ValidationService` | Kiểm tra dữ liệu filter, trạng thái, lý do từ chối |
| `AuthorizationService` | Đảm bảo chỉ `SECURITY_GUARD` mới truy cập được |
| `MoveScheduleRepository` | Truy vấn lịch chuyển đến/chuyển đi theo guard và shift |
| `AuditService` | Ghi lại các truy cập trái scope và cập nhật trạng thái |
| `RequestRepository` | Tham chiếu thông tin cư dân và yêu cầu ban đầu nếu cần |

---

## 3. Mô hình dữ liệu & ràng buộc

### 3.1 Move schedule model

Các trường quan trọng:

* `schedule_id`
* `guard_id`
* `shift_id`
* `resident_id`
* `apartment_id`
* `building_id`
* `move_type` - `MOVE_IN` hoặc `MOVE_OUT`
* `move_date`
* `start_time`
* `end_time`
* `item_description`
* `admin_note`
* `status` - `PENDING`, `IN_PROGRESS`, `COMPLETED`, `REJECTED`, `CANCELLED`
* `processing_note`
* `rejection_reason`
* `updated_by`
* `updated_at`

Ràng buộc:

* Security Guard chỉ nhìn thấy và cập nhật lịch có `guard_id` trùng với tài khoản đang đăng nhập.
* Nếu frontend gửi `guardId` hoặc `shiftId`, backend phải bỏ qua hoặc từ chối khi không trùng scope.
* Trạng thái cập nhật chỉ cho phép với lịch hợp lệ và chưa bị `CANCELLED`.
* Rejection reason bắt buộc khi đổi trạng thái sang `REJECTED`.
* `move_type` và `status` phải thuộc enum cho phép.

### 3.2 Đồng bộ với Admin resident_request

* Lịch chuyển đến/chuyển đi là bước thực thi cuối cùng của luồng `resident_request` do Admin phê duyệt và phân công.
* Security Guard chỉ có phần xem và cập nhật trạng thái, không tạo/duyệt yêu cầu.
* Việc ghi lịch sử và audit phải tương thích với mô hình status transition của Admin.

---

## 4. Luồng dữ liệu chính

### 4.1 Xem danh sách lịch chuyển

1. Security Guard truy cập màn hình Assigned Move Schedules.
2. Controller xác thực user và role `SECURITY_GUARD`.
3. `GuardScopeService` xác định `guard_id` và/hoặc `shift_id` được phân công.
4. Service truy vấn `MoveScheduleRepository` lấy lịch theo guard/shift.
5. Áp filter theo `moveDate`, `moveType`, `status`.
6. Trả về danh sách lịch chỉ thuộc scope của guard.

### 4.2 Xem chi tiết lịch chuyển

1. Guard chọn một lịch.
2. Controller nhận `scheduleId`.
3. Service xác thực lịch thuộc `guard_id` hiện tại và `shift_id` hiện tại.
4. Trả về chi tiết lịch với thông tin cư dân, căn hộ, loại chuyển, trạng thái.
5. Nếu không thuộc scope, trả `SCHEDULE_OUT_OF_SCOPE`.

### 4.3 Cập nhật trạng thái lịch chuyển

1. Guard gửi yêu cầu `PATCH /.../status` với `status` mới và `note`.
2. Controller xác thực role và scope.
3. ValidationService kiểm tra `status` hợp lệ, `rejection_reason` khi cần.
4. Service kiểm tra lịch không phải `CANCELLED` và thuộc scope.
5. Cập nhật `status`, `processing_note`, `rejection_reason`, `updated_by`, `updated_at`.
6. Ghi audit & `RequestHistory` nếu cần.

---

## 5. Đánh giá rủi ro & biện pháp giảm thiểu

### 5.1 Rủi ro phân quyền

* Rủi ro: Security Guard xem hoặc cập nhật lịch của guard khác hoặc ca khác.
  - Giảm thiểu: Luôn xác định `guard_id` và `shift_id` từ phiên đăng nhập, không tin request payload.
  - Phát hiện: Ghi log `SCHEDULE_OUT_OF_SCOPE` và trả 403.

* Rủi ro: User không phải Security Guard truy cập API.
  - Giảm thiểu: Kiểm tra role `SECURITY_GUARD`, trả `FORBIDDEN`.

### 5.2 Rủi ro quy trình

* Rủi ro: Rejection không có lý do.
  - Giảm thiểu: Bắt buộc `rejection_reason` khi status là `REJECTED`.

* Rủi ro: Cập nhật trạng thái cho lịch đã bị huỷ.
  - Giảm thiểu: Từ chối mọi cập nhật nếu `status = CANCELLED`.

* Rủi ro: Status không hợp lệ hoặc lộn xộn.
  - Giảm thiểu: Duy trì enum status và validate chặt.

### 5.3 Rủi ro dữ liệu

* Rủi ro: Lịch chuyển hiển thị thiếu thông tin cư dân.
  - Giảm thiểu: Trả rõ residentName, residentPhone, building, floor, apartment, itemDescription.

* Rủi ro: Lịch chuyển chưa được Admin xác nhận nhưng vẫn hiển thị sai.
  - Giảm thiểu: Security Guard chỉ xem lịch đã được Admin phân công.

### 5.4 Rủi ro audit

* Rủi ro: Không ghi lại thay đổi trạng thái.
  - Giảm thiểu: Ghi audit cho mọi status update và truy cập trái scope.

---

## 6. Kết luận

Tính năng cần tập trung vào việc bảo mật phạm vi guard, giữ đồng bộ với luồng resident request của Admin và cung cấp thao tác cập nhật trạng thái đơn giản, rõ ràng. Mỗi endpoint phải xác thực scope kỹ và trả lỗi cụ thể khi người dùng cố gắng truy cập hoặc cập nhật ngoài quyền.
