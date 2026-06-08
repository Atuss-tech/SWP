# PLAN.md - Xem lịch trực của Bảo vệ do Admin phân công

**Status:** Draft  
**Date:** 2026-06-06  
**Phase:** Thiết kế & Đề xuất kiến trúc

---

## 1. Mục tiêu chính

Tạo tính năng xem lịch trực cá nhân cho Security Guard để họ có thể xem chính xác ca trực, địa điểm, tòa nhà và trạng thái ca trực do Admin phân công.

Mục tiêu:

* Chỉ hiển thị lịch trực của chính Security Guard đã đăng nhập.
* Không tin `guardId` do frontend gửi lên.
* Hỗ trợ lọc theo ngày, tuần, tháng và trạng thái ca trực.
* Hiển thị rõ `UPCOMING`, `ONGOING`, `COMPLETED`, `CANCELLED`, `CHANGED`.
* Trả về trạng thái và thông báo rỗng/không có kết quả phù hợp.
* Bảo đảm đồng bộ với luồng quản lý lịch bảo vệ của Admin trong `admin/security_schedule`.

---

## 2. Kiến trúc hệ thống & thành phần chính

### 2.1 Kiến trúc tầng

```
Client UI (Security Guard Dashboard)
        │
        ▼
SecurityGuardScheduleController
        │
        ▼
SecurityGuardScheduleService / GuardScopeService / ValidationService / AuditService
        │
        ▼
Repository Layer (ScheduleRepository, GuardRepository, BuildingRepository)
        │
        ▼
Database (guard_schedules, staff, buildings, shifts)
```

### 2.2 Thành phần chính

| Thành phần | Vai trò |
|---|---|
| `SecurityGuardScheduleController` | Nhận request, xác thực user, trả response |
| `SecurityGuardScheduleService` | Xử lý nghiệp vụ xem danh sách và chi tiết lịch |
| `GuardScopeService` | Xác định guard_id từ tài khoản đã đăng nhập và kiểm tra scope |
| `ValidationService` | Kiểm tra bộ lọc ngày, trạng thái, định dạng dữ liệu |
| `AuthorizationService` | Bảo đảm user có role `SECURITY_GUARD` |
| `ScheduleRepository` | Truy vấn lịch trực thuộc guard và điều kiện lọc |
| `GuardRepository` | Lấy guard info từ account nếu cần |
| `AuditService` | Ghi log truy cập trái phép và các lỗi bảo mật |

---

## 3. Mô hình dữ liệu & ràng buộc

### 3.1 Bảng lịch trực bảo vệ

Giả định đã tồn tại bảng `guard_schedules` hoặc `security_schedule` được Admin quản lý.

Các trường quan trọng:

* `schedule_id`
* `guard_id`
* `building_id`
* `work_date`
* `start_time`
* `end_time`
* `duty_location`
* `note`
* `status` - `UPCOMING`, `ONGOING`, `COMPLETED`, `CANCELLED`, `CHANGED`
* `assigned_by_admin_id`
* `created_at`, `updated_at`

Ràng buộc:

* Mỗi guard chỉ xem được lịch có `guard_id` trùng với tài khoản đã đăng nhập.
* `guardId` không được lấy từ request của frontend.
* Trạng thái ca trực phải thuộc một trong các giá trị hợp lệ.
* Lọc ngày phải dùng định dạng `YYYY-MM-DD`.
* `fromDate` phải nhỏ hơn hoặc bằng `toDate`.

### 3.2 Đồng bộ với Admin security_schedule

* Tính năng Guard view chỉ là phần xem dữ liệu đã do Admin phân công.
* Thiết kế phải phù hợp với quy trình quản lý lịch, giữ nguyên `schedule`/`shift` model của Admin.
* Guard không thực hiện CRUD lịch, chỉ truy vấn và hiển thị.

---

## 4. Luồng dữ liệu chính

### 4.1 Xem danh sách lịch trực của Guard

1. Guard đăng nhập và truy cập màn hình My Duty Schedule.
2. Controller gọi `GuardScopeService` để xác định `guard_id` từ session.
3. Service gọi `ScheduleRepository` để lấy lịch trực cho `guard_id` đó.
4. Áp filter `fromDate`, `toDate`, `status`, `period` (day/week/month) nếu có.
5. Trả về danh sách phân trang hoặc toàn bộ.
6. Nếu không có lịch, trả danh sách rỗng và message phù hợp.

### 4.2 Xem chi tiết ca trực

1. Guard chọn một ca trực từ danh sách.
2. Controller nhận `scheduleId`.
3. `GuardScopeService` xác thực ca trực thuộc `guard_id` hiện tại.
4. Trả về chi tiết ca trực nếu hợp lệ.
5. Nếu ca trực không thuộc guard, trả lỗi `SCHEDULE_OUT_OF_SCOPE`.

### 4.3 Xử lý lỗi và trạng thái rỗng

* `UNAUTHORIZED` nếu chưa đăng nhập.
* `FORBIDDEN` nếu user không phải `SECURITY_GUARD`.
* `SCHEDULE_OUT_OF_SCOPE` nếu truy cập lịch của guard khác.
* `SCHEDULE_NOT_FOUND` nếu `scheduleId` không tồn tại.
* empty list với message nếu không có lịch hoặc không có kết quả filter.

---

## 5. Đánh giá rủi ro & biện pháp giảm thiểu

### 5.1 Rủi ro phân quyền

* Rủi ro: Guard xem lịch của guard khác.
  - Giảm thiểu: Luôn sử dụng `guard_id` từ xác thực, không dùng `guardId` từ request.
  - Phát hiện: Trả `SCHEDULE_OUT_OF_SCOPE` và ghi audit nếu có truy cập trái phép.

* Rủi ro: User không phải Security Guard truy cập API.
  - Giảm thiểu: Kiểm tra role `SECURITY_GUARD`, trả `FORBIDDEN`.

### 5.2 Rủi ro dữ liệu sai

* Rủi ro: Lọc ngày sai định dạng hoặc `fromDate > toDate`.
  - Giảm thiểu: Validate định dạng `YYYY-MM-DD` và so sánh ngày.
  - Trả `INVALID_DATE_FORMAT` nếu không hợp lệ.

* Rủi ro: Tình trạng ca trực được hiển thị không chính xác.
  - Giảm thiểu: Đồng bộ trạng thái với dữ liệu Admin và hiển thị rõ trạng thái.

### 5.3 Rủi ro trải nghiệm người dùng

* Rủi ro: Guard có lịch trống không biết nguyên nhân.
  - Giảm thiễu: Trả message `You have not been assigned any duty schedule.`.

* Rủi ro: Filter không khớp trả ra giao diện trống.
  - Giảm thiểu: Trả message `No matching duty schedule found.`.

### 5.4 Rủi ro hệ thống

* Rủi ro: Server lỗi khi load lịch.
  - Giảm thiệt: Trả lỗi chung và message `Unable to load duty schedule. Please try again later.`.

* Rủi ro: Mất kết nối mạng.
  - Giảm thiểu: UI hiển thị `Network connection lost. Please check your connection.`.

---

## 6. Kết luận

Tính năng Guard view schedule cần nhanh gọn, bảo mật, và đồng bộ với kế hoạch lịch bảo vệ của Admin. Backend nên tập trung vào validate role, scope và trả về dữ liệu rõ ràng cùng thông điệp rỗng/nếu không có kết quả.
