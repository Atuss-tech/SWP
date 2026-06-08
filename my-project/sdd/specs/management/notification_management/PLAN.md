# PLAN.md - Quản lý thông báo cho Ban quản lý tòa nhà được phân công

**Status:** Draft  
**Date:** 2026-06-06  
**Phase:** Thiết kế & Đề xuất kiến trúc

---

## 1. Mục tiêu chính

Xây dựng tính năng thông báo nội bộ cho Ban quản lý tòa nhà, đảm bảo mọi thông báo chỉ được gửi đến cư dân trong tòa nhà đã được Admin phân công.

Mục tiêu:

* Giới hạn phạm vi thông báo theo tòa nhà được phân công.
* Không tin `buildingId` từ frontend khi kiểm tra quyền Ban quản lý.
* Hỗ trợ gửi thông báo tới toàn bộ tòa nhà, tầng cụ thể, hoặc căn hộ cụ thể.
* Hỗ trợ ưu tiên thông báo `LOW`, `NORMAL`, `HIGH`, `URGENT`.
* Ghi lại audit cho thao tác tạo, cập nhật, xóa và các truy cập trái phép.
* Trả về mã lỗi rõ ràng khi vi phạm quyền hoặc dữ liệu không hợp lệ.

---

## 2. Kiến trúc hệ thống & thành phần chính

### 2.1 Kiến trúc tầng

```
Client UI (JSP / Browser)
        │
        ▼
NotificationController
        │
        ▼
NotificationService / ManagementScopeService / ValidationService / AuditService
        │
        ▼
Repository Layer (NotificationRepository, FloorRepository, ApartmentRepository, StaffRepository, AuditLogRepository)
        │
        ▼
Database
```

### 2.2 Thành phần chính

| Thành phần | Vai trò |
|---|---|
| `NotificationController` | Nhận request, kiểm tra xác thực, trả response |
| `NotificationService` | Xử lý nghiệp vụ tạo, xem, cập nhật, xóa thông báo |
| `ManagementScopeService` | Lấy `buildingId` phân công và kiểm tra phạm vi |
| `ValidationService` | Kiểm tra dữ liệu thông báo và phạm vi floor/apartment |
| `AuthorizationService` | Kiểm tra role MANAGEMENT và quyền truy cập |
| `NotificationRepository` | Truy vấn, lưu thông báo trong DB |
| `FloorRepository` | Kiểm tra floor thuộc tòa nhà phân công |
| `ApartmentRepository` | Kiểm tra apartment thuộc tòa nhà phân công |
| `AuditLogRepository` | Ghi audit cho thao tác và truy cập trái phép |

---

## 3. Mô hình dữ liệu & ràng buộc

### 3.1 Bảng notification

Các trường chính:

* `notification_id`
* `building_id`
* `title`
* `content`
* `target_type` - `ALL`, `FLOOR`, `APARTMENT`
* `priority` - `LOW`, `NORMAL`, `HIGH`, `URGENT`
* `floor_number` (khi `target_type = FLOOR`)
* `apartment_id` (khi `target_type = APARTMENT`)
* `status` - `DRAFT`, `PUBLISHED`, `ARCHIVED` (nếu cần phân biệt)
* `created_by`, `created_at`, `updated_by`, `updated_at`

Ràng buộc dữ liệu:

* `title` và `content` bắt buộc.
* `target_type` bắt buộc và chỉ nhận `ALL`, `FLOOR`, `APARTMENT`.
* Nếu `target_type = FLOOR`, `floor_number` là bắt buộc và phải thuộc tòa nhà phân công.
* Nếu `target_type = APARTMENT`, `apartment_id` là bắt buộc và phải thuộc tòa nhà phân công.
* `building_id` được xác định từ người dùng đã đăng nhập, không lấy từ frontend.
* Quan hệ floor/apartment phải được kiểm tra theo `building_id` phân công.

### 3.2 Data constraints / business rules

* Mỗi thông báo chỉ thuộc về một tòa nhà.
* Ban quản lý chỉ có thể thao tác trên thông báo trong tòa nhà được phân công.
* Người dùng không được phép tạo, xem hoặc cập nhật thông báo ngoài phạm vi.
* Các mã lỗi cần hỗ trợ:
  - `BQL_NOT_ASSIGNED_BUILDING`
  - `ACCESS_DENIED_BUILDING`
  - `NOTIFICATION_OUT_OF_SCOPE`
  - `FLOOR_OUT_OF_SCOPE`
  - `APARTMENT_OUT_OF_SCOPE`
  - `INVALID_TARGET_TYPE`
  - `VALIDATION_FAILED`

---

## 4. Luồng dữ liệu chính

### 4.1 Tạo thông báo mới

1. Management gửi `POST /api/v1/notifications`.
2. Controller xác thực role MANAGEMENT và lấy user.
3. `ManagementScopeService` xác định `buildingId` phân công.
4. `ValidationService` kiểm tra `title`, `content`, `targetType`, `priority`.
5. Nếu `targetType = FLOOR`, kiểm tra floor thuộc building.
6. Nếu `targetType = APARTMENT`, kiểm tra apartment thuộc building.
7. Lưu thông báo với `building_id` từ scope.
8. Ghi audit hành động tạo.

### 4.2 Xem danh sách thông báo

1. Management gửi `GET /api/v1/notifications`.
2. Controller xác thực và lấy `buildingId` phân công.
3. Service truy vấn thông báo chỉ thuộc `buildingId` đó.
4. Trả về danh sách phân trang cùng filter theo `priority` và `targetType`.

### 4.3 Xem chi tiết thông báo

1. Management gửi `GET /api/v1/notifications/{id}`.
2. Kiểm tra thông báo tồn tại và thuộc `buildingId` phân công.
3. Trả về chi tiết. Nếu thông báo không thuộc scope, trả `NOTIFICATION_OUT_OF_SCOPE`.

### 4.4 Cập nhật thông báo

1. Management gửi `PUT /api/v1/notifications/{id}`.
2. Kiểm tra thông báo thuộc `buildingId` phân công.
3. Kiểm tra dữ liệu và phạm vi nếu thay đổi target floor/apartment.
4. Lưu thông tin mới.
5. Ghi audit hành động cập nhật.

### 4.5 Xóa thông báo

1. Management gửi `DELETE /api/v1/notifications/{id}`.
2. Kiểm tra thông báo thuộc `buildingId` phân công.
3. Xóa hoặc đánh dấu vô hiệu.
4. Ghi audit hành động xóa.

---

## 5. Đánh giá rủi ro & biện pháp giảm thiểu

### 5.1 Rủi ro phân quyền phạm vi

* Rủi ro: Gửi thông báo đến cư dân tòa nhà khác.
  - Giảm thiểu: Luôn lấy `buildingId` từ `ManagementScopeService`.
  - Phát hiện: Ghi log truy cập/truyền thông báo trái phép.

* Rủi ro: Trust `buildingId` do frontend gửi.
  - Giảm thiểu: Bỏ qua hoặc từ chối nếu không trùng với scope.

### 5.2 Rủi ro dữ liệu sai mục tiêu

* Rủi ro: Chọn floor/apartment không thuộc tòa nhà.
  - Giảm thiểu: Kiểm tra bằng `FloorRepository`/`ApartmentRepository` theo `buildingId`.

* Rủi ro: Thiếu thông tin bắt buộc cho `targetType`.
  - Giảm thiểu: Validation chặt chẽ trước khi lưu.

### 5.3 Rủi ro hoạt động

* Rủi ro: Danh sách thông báo lớn gây chậm.
  - Giảm thiểu: Phân trang và chỉ trả thông tin cần thiết.

* Rủi ro: Thông báo quan trọng trôi tuột.
  - Giảm thiểu: Hỗ trợ priority và filter theo priority.

### 5.4 Rủi ro audit

* Rủi ro: Không ghi nhận thao tác tạo/cập nhật/xóa.
  - Giảm thiểu: Ghi audit cho mọi thao tác quan trọng.
* Rủi ro: Không phát hiện truy cập trái phép.
  - Giảm thiểu: Ghi log `ACCESS_DENIED_BUILDING`, `NOTIFICATION_OUT_OF_SCOPE`, `FLOOR_OUT_OF_SCOPE`, `APARTMENT_OUT_OF_SCOPE`.

---

## 6. Kết luận

Tính năng cần đảm bảo thông báo chỉ nằm trong phạm vi tòa nhà được phân công, với validation chú trọng target type và phạm vi floor/apartment. Mọi thao tác quan trọng cần được audit và trả lỗi rõ ràng khi vi phạm.
