# PLAN.md - Quản lý yêu cầu cư dân cho Ban quản lý tòa nhà

**Status:** Draft  
**Date:** 2026-06-05  
**Phase:** Thiết kế & Đề xuất kiến trúc

---

## 1. Mục tiêu chính

Xây dựng luồng xử lý yêu cầu cư dân cho Ban quản lý với phạm vi dữ liệu giới hạn theo tòa nhà/đơn vị được Admin phân công.

Mục tiêu:

* Ban quản lý chỉ xem, duyệt, từ chối, phân công và theo dõi yêu cầu thuộc tòa nhà/đơn vị đã phân công.
* Không tin thông tin `buildingId`/`apartmentComplexId` từ frontend với quyền Ban quản lý.
* Yêu cầu phải được phê duyệt trước khi phân công cho nhân viên.
* Yêu cầu phải được xử lý theo trạng thái hợp lệ: chỉ PENDING mới được duyệt/từ chối, chỉ APPROVED mới được phân công.
* Ghi nhật ký và lịch sử xử lý đầy đủ cho mục đích truy vết.

---

## 2. Kiến trúc hệ thống & thành phần chính

### 2.1 Kiến trúc tầng

```
Client UI (JSP / Browser)
        │
        ▼
ResidentRequestController
        │
        ▼
ResidentRequestService / ManagementScopeService / ValidationService / AuditService
        │
        ▼
Repository Layer (RequestRepository, ApartmentRepository, StaffRepository, StaffAssignmentRepository, AuditLogRepository)
        │
        ▼
Database
```

### 2.2 Thành phần chính

| Thành phần | Vai trò |
|---|---|
| `ResidentRequestController` | Nhận request, xác thực role, chuyển đến service |
| `ResidentRequestService` | Xử lý nghiệp vụ xem, duyệt, từ chối, phân công, lấy lịch sử |
| `ManagementScopeService` | Lấy building/apartmentComplex được phân công và kiểm tra phạm vi |
| `ValidationService` | Kiểm tra request type, priority, staff tồn tại/active, rejection reason |
| `AuthorizationService` | Kiểm tra user có quyền MANAGEMENT hoặc ADMIN |
| `ResidentRequestRepository` | Truy vấn yêu cầu cư dân theo phạm vi và trạng thái |
| `ApartmentRepository` | Xác thực request thuộc tòa nhà/quần thể được phân công |
| `StaffRepository` | Xác thực nhân viên tồn tại và đang hoạt động |
| `AuditLogRepository` | Ghi nhật ký thao tác và truy cập trái phép |
| `RequestHistoryRepository` | Lưu lịch sử trạng thái của mỗi yêu cầu |

---

## 3. Mô hình dữ liệu & ràng buộc

### 3.1 Yêu cầu cư dân (ResidentRequest)

Các trường quan trọng:

* `request_id`
* `resident_id`
* `apartment_id`
* `building_id` / `apartment_complex_id`
* `request_type`
* `priority`
* `title`
* `description`
* `status` - `PENDING`, `APPROVED`, `ASSIGNED`, `IN_PROGRESS`, `COMPLETED`, `REJECTED`
* `assigned_staff_id`
* `approved_by`, `approved_at`
* `rejected_by`, `rejected_at`, `rejection_reason`
* `created_at`, `created_by`, `updated_at`, `updated_by`

Ràng buộc:

* Yêu cầu phải thuộc căn hộ và tòa nhà/đơn vị cụ thể.
* Chỉ request `PENDING` mới được phê duyệt hoặc từ chối.
* Chỉ request `APPROVED` mới được phân công cho nhân viên.
* Khi phân công, nhân viên phải tồn tại và `active`.
* Nếu user Ban quản lý chưa được phân công tòa nhà, trả `MANAGEMENT_NOT_ASSIGNED_BUILDING`.
* Nếu xử lý request ngoài phạm vi tòa nhà, trả `ACCESS_DENIED_BUILDING`.

### 3.2 Lịch sử request (RequestHistory)

* Ghi lại các thay đổi trạng thái và thao tác quan trọng.
* Các hành động chính: `VIEW`, `APPROVE`, `REJECT`, `ASSIGN`, `STATUS_UPDATE`.
* Lưu actor, thời gian, giá trị cũ/new và ghi chú.

### 3.3 Nhân viên (Staff)

* `staff_id`, `status`, `role`.
* Danh sách nhân viên là tài nguyên dùng chung.
* Khi phân công, không cần kiểm tra tòa nhà của nhân viên, chỉ kiểm tra tính tồn tại và active.

---

## 4. Luồng dữ liệu chính

### 4.1 Xem danh sách yêu cầu

1. Ban quản lý yêu cầu danh sách.
2. Controller xác thực user và role MANAGEMENT.
3. `ManagementScopeService` xác định `assigned_building_id` hoặc `apartment_complex_id` của user.
4. `ResidentRequestService` truy vấn request theo scope đó.
5. Áp filter theo `status`, `request_type`, `priority`, `keyword` và phân trang.
6. Trả về kết quả chỉ chứa request cùng phạm vi.

### 4.2 Xem chi tiết yêu cầu

1. Controller nhận request chi tiết.
2. Xác thực role và scope.
3. Service kiểm tra `request_id` tồn tại và thuộc scope.
4. Trả về request chi tiết cùng lịch sử xử lý nếu cần.

### 4.3 Phê duyệt yêu cầu

1. Controller nhận lệnh `approve`.
2. Xác thực role MANAGEMENT.
3. Lấy scope của user.
4. Kiểm tra request thuộc scope và `status == PENDING`.
5. Cập nhật `status = APPROVED`, lưu `approved_by`, `approved_at`.
6. Ghi `AuditLog` và `RequestHistory`.

### 4.4 Từ chối yêu cầu

1. Controller nhận lệnh `reject` với lý do.
2. Xác thực role MANAGEMENT.
3. Kiểm tra request thuộc scope và `status == PENDING`.
4. Lưu `status = REJECTED`, `rejection_reason`, `rejected_by`, `rejected_at`.
5. Ghi `AuditLog` và `RequestHistory`.

### 4.5 Phân công nhân viên

1. Controller nhận lệnh `assign`.
2. Xác thực role MANAGEMENT.
3. Kiểm tra request thuộc scope và `status == APPROVED`.
4. Kiểm tra `staff_id` tồn tại và `status == ACTIVE`.
5. Cập nhật `assigned_staff_id`, `status = ASSIGNED`, `updated_by`, `updated_at`.
6. Ghi `AuditLog` và `RequestHistory`.

---

## 5. Đánh giá rủi ro & biện pháp giảm thiểu

### 5.1 Rủi ro phạm vi dữ liệu

* Rủi ro: Ban quản lý xử lý request ngoài tòa nhà phân công.
  - Giảm thiểu: Luôn xác thực `assigned_building_id`/`apartment_complex_id` từ server.
  - Phát hiện: Ghi log truy cập trái phép, trả `ACCESS_DENIED_BUILDING`.

* Rủi ro: Trust `buildingId` từ frontend.
  - Giảm thiểu: Không dùng `buildingId` từ request body hoặc query cho Ban quản lý.
  - Tùy chọn: ignore nếu tồn tại nhưng khác với scope.

### 5.2 Rủi ro quy trình xử lý

* Rủi ro: Phân công request chưa được duyệt.
  - Giảm thiểu: Trạng thái phải là `APPROVED` mới cho phép phân công.

* Rủi ro: Từ chối không có lý do.
  - Giảm thiểu: Bắt buộc `rejection_reason` khi reject.

* Rủi ro: Xử lý request đã hoàn thành hoặc đã bị từ chối.
  - Giảm thiệt: Kiểm tra trạng thái hợp lệ trước mọi thao tác.

### 5.3 Rủi ro bảo mật và audit

* Rủi ro: Không ghi nhận hành động phê duyệt/từ chối/phân công.
  - Giảm thiểu: Ghi `AuditLog` và `RequestHistory` cho mọi hành động quan trọng.

* Rủi ro: Người dùng không được phân công vẫn truy cập.
  - Giảm thiểu: Trả `MANAGEMENT_NOT_ASSIGNED_BUILDING` cho mọi thao tác.

### 5.4 Rủi ro hiệu suất

* Rủi ro: Danh sách request lớn gây chậm.
  - Giảm thiểu: Dùng phân trang và chỉ trả dữ liệu cần thiết.

### 5.5 Rủi ro dữ liệu không chính xác

* Rủi ro: Request được gán cho nhân viên inactive.
  - Giảm thiệt: Kiểm tra `staff.status == ACTIVE` trước khi gán.

* Rủi ro: Request bị từ chối nhưng vẫn được phân công.
  - Giảm thiểu: Không cho phép assign với status khác `APPROVED`.

---

## 6. Kết luận

Tính năng phải đảm bảo quyền truy cập và xử lý request được phân tách theo tòa nhà/đơn vị được phân công. Mọi thao tác quan trọng phải được ghi nhận và chỉ thực hiện khi request ở trạng thái đúng quy trình.
