# PLAN.md - Quản lý cư dân cho Ban quản lý tòa nhà được phân công

**Status:** Draft  
**Date:** 2026-06-05  
**Phase:** Thiết kế & Đề xuất kiến trúc

---

## 1. Mục tiêu chính

Xây dựng tính năng để Ban quản lý tòa nhà chỉ được xem, tạo, cập nhật và xóa cư dân trong tòa nhà đã được Admin phân công.

Mục tiêu:

* Giới hạn dữ liệu cư dân theo `buildingId` đã phân công.
* Không tin dữ liệu `buildingId` từ frontend cho các thao tác của Ban quản lý.
* Hỗ trợ tìm kiếm, lọc, phân trang danh sách cư dân.
* Ghi lại nhật ký audit cho các thao tác quan trọng và các truy cập trái phép.
* Trả về mã lỗi rõ ràng khi người dùng không được phép hoặc dữ liệu không hợp lệ.

---

## 2. Kiến trúc hệ thống & thành phần chính

### 2.1 Kiến trúc tầng

```
Client UI (JSP) / Browser
        │
        ▼
ResidentController  (web endpoint)
        │
        ▼
ResidentService / ManagementScopeService / ValidationService
        │
        ▼
Repository Layer (ResidentRepository, ApartmentRepository, StaffRepository, AuditLogRepository)
        │
        ▼
Database
```

### 2.2 Thành phần chính

| Thành phần | Vai trò |
|---|---|
| `ResidentController` | Nhận request, kiểm tra xác thực cơ bản, chuyển đến service |
| `ResidentService` | Xử lý nghiệp vụ CRUD cư dân, tìm kiếm, lọc, phân trang |
| `ManagementScopeService` | Lấy `buildingId` được phân công cho user, kiểm tra phạm vi truy cập |
| `ValidationService` | Kiểm tra dữ liệu đầu vào, quy tắc business |
| `AuthorizationService` | Kiểm tra quyền ADMIN/MANAGEMENT và từ chối nếu không hợp lệ |
| `ResidentRepository` | Truy vấn dữ liệu cư dân từ DB |
| `ApartmentRepository` | Kiểm tra tồn tại/apartment thuộc tòa nhà phân công |
| `AuditLogRepository` | Ghi nhật ký thao tác và truy cập trái phép |

---

## 3. Mô hình dữ liệu & ràng buộc chính

### 3.1 Bảng resident

Các trường quan trọng:

* `resident_id` - khoá chính
* `full_name`
* `phone` - duy nhất
* `email` - duy nhất nếu có
* `resident_type` - OWNER hoặc FAMILY_MEMBER
* `apartment_id` - tham chiếu đến căn hộ
* `related_owner_id` - nếu là family member
* `residence_status` - ACTIVE, MOVED_OUT, INACTIVE
* `created_by`, `updated_by`, `created_at`, `updated_at`

Ràng buộc:

* `phone` và `email` phải unique toàn cục.
* `apartment_id` phải tồn tại.
* `related_owner_id` chỉ dùng khi `resident_type = FAMILY_MEMBER`.
* Nếu thay đổi `apartment_id`, căn hộ mới phải thuộc cùng `buildingId` phân công.

### 3.2 Bảng apartment / staff / audit_log

* `apartment` phải chứa `building_id` để xác định phạm vi.
* `staff` phải chứa `assigned_building_id` cho Ban quản lý.
* `audit_log` cần lưu hành động, thực thể, actor, giá trị cũ/mới, thời gian.

---

## 4. Luồng dữ liệu chính

### 4.1 Xem danh sách cư dân

1. Người dùng Ban quản lý gửi request danh sách cư dân.
2. Controller xác thực token và role MANAGEMENT.
3. `ManagementScopeService` lấy `assigned_building_id` của user.
4. `ResidentService` gọi repository tìm cư dân theo `building_id` phân công.
5. Áp filter/tìm kiếm/phân trang.
6. Trả về kết quả chỉ chứa cư dân của tòa nhà đó.

### 4.2 Tạo cư dân mới

1. Controller nhận payload create resident.
2. Xác thực quyền MANAGEMENT.
3. `ValidationService` kiểm tra phone/email, residentType, trạng thái.
4. `ApartmentRepository` xác định apartment thuộc building phân công.
5. Nếu hợp lệ, `ResidentRepository` tạo record mới.
6. `AuditLogRepository` ghi lại thao tác tạo.

### 4.3 Cập nhật cư dân

1. Controller nhận request cập nhật.
2. Xác thực quyền MANAGEMENT.
3. `ManagementScopeService` xác thực cư dân hiện tại thuộc building phân công.
4. Nếu thay đổi `apartment_id`, kiểm tra apartment mới cùng building.
5. `ValidationService` kiểm tra dữ liệu mới.
6. Cập nhật record, ghi audit.

### 4.4 Xóa mềm cư dân

1. Controller nhận yêu cầu xóa.
2. Xác thực quyền MANAGEMENT.
3. Kiểm tra cư dân thuộc building phân công.
4. Đổi `residence_status` thành INACTIVE hoặc ghi `deleted_at` mềm.
5. Ghi audit action DELETE/soft-delete.

---

## 5. Đánh giá rủi ro & biện pháp giảm thiểu

### 5.1 Rủi ro bảo mật

* Rủi ro: Ban quản lý truy cập dữ liệu cư dân tòa nhà khác.
  - Giảm thiểu: Luôn xác thực `assigned_building_id` từ server, không tin `buildingId` từ client.
  - Phát hiện: Ghi log truy cập trái phép, trả mã lỗi `ACCESS_DENIED_BUILDING`.

* Rủi ro: Injection hoặc bypass filter tìm kiếm.
  - Giảm thiểu: Sử dụng parameterized query và validation chặt chẽ.

### 5.2 Rủi ro dữ liệu

* Rủi ro: Tạo cư dân vào căn hộ không thuộc tòa nhà phân công.
  - Giảm thiểu: Kiểm tra quan hệ `apartment.building_id` với `assigned_building_id`.

* Rủi ro: Cập nhật `apartment_id` sang căn hộ khác tòa nhà.
  - Giảm thiểu: Trong cập nhật cư dân, bắt buộc kiểm tra apartment mới cùng building.

* Rủi ro: Xoá owner khi còn family member hoạt động.
  - Giảm thiểu: Khóa nghiệp vụ xóa owner nếu còn family member active, yêu cầu chuyển trạng thái.

### 5.3 Rủi ro hoạt động

* Rủi ro: Response chậm khi danh sách cư dân lớn.
  - Giảm thiểu: Dùng phân trang, giới hạn kích thước page, chỉ trả các cột cần thiết.

* Rủi ro: Người dùng không có tòa nhà phân công vẫn được truy cập.
  - Giảm thiểu: Trả mã lỗi `BQL_NOT_ASSIGNED_BUILDING` và từ chối mọi thao tác.

### 5.4 Rủi ro audit

* Rủi ro: Không ghi nhận thao tác quan trọng.
  - Giảm thiểu: Mỗi thao tác tạo/cập nhật/trạng thái/xóa phải ghi `AuditLog`.
  - Ghi thêm truy cập trái phép để hỗ trợ điều tra.

---

## 6. Kết luận

Tính năng này phải bảo đảm phân tách dữ liệu theo tòa nhà được phân công và ghi nhận đầy đủ mọi thao tác quan trọng. Mỗi luồng CRUD phải được kiểm tra phạm vi bằng thành phần `ManagementScopeService`, đồng thời backend không được phụ thuộc vào `buildingId` do frontend gửi lên đối với quyền Ban quản lý.
