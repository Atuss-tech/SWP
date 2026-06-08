# TASKS.md - Chia nhỏ plan resident management

**Status:** Draft  
**Date:** 2026-06-05  
**Target Audience:** Nhóm phát triển

---

## Tổng quan task

Mỗi task được thiết kế < 4 giờ. Tổng cộng 14 task chính, tập trung vào backend và kiểm thử.

---

## 1. Cơ sở hạ tầng & xác thực

### Task 1: Thiết kế và thêm mã lỗi, exception (3 giờ)

Mục tiêu:

* Tạo enum mã lỗi chung.
* Tạo exception riêng cho `BQL_NOT_ASSIGNED_BUILDING`, `ACCESS_DENIED_BUILDING`, `PERMISSION_DENIED`, `VALIDATION_FAILED`.
* Đảm bảo controller chuyển exception thành HTTP response phù hợp.

Acceptance criteria:

* Có error code rõ ràng.
* Trả về 403 cho truy cập trái phép.
* Trả về 400 cho dữ liệu không hợp lệ.

---

### Task 2: Triển khai `AuthorizationService` cho role MANAGEMENT (2.5 giờ)

Mục tiêu:

* Kiểm tra quyền ADMIN/MANAGEMENT từ context.
* Từ chối mọi user không có quyền.

Acceptance criteria:

* Phương thức `checkManagementRole()` hoạt động.
* Phương thức `checkAdminOrManagement()` hoạt động.
* Có unit test với role hợp lệ và không hợp lệ.

---

### Task 3: Triển khai `ManagementScopeService` (3.5 giờ)

Mục tiêu:

* Lấy `assigned_building_id` từ bản ghi staff của user.
* Nếu chưa được phân công, trả `BQL_NOT_ASSIGNED_BUILDING`.
* Kiểm tra phạm vi khi truy vấn cư dân hoặc apartment.

Acceptance criteria:

* Luôn xác định `buildingId` từ server.
* Không tin `buildingId` từ request body/query.
* Phương thức `verifyBuildingAccess()` trả buildingId hợp lệ.

---

## 2. Mô hình dữ liệu & repository

### Task 4: Thiết kế entity `Resident` và enum liên quan (3.5 giờ)

Mục tiêu:

* Tạo `Resident` entity với các trường cần thiết.
* Tạo enum `ResidentType`, `ResidenceStatus`, `Gender`.
* Đảm bảo mapping JPA đúng.

Acceptance criteria:

* `resident_id`, `apartment_id`, `related_owner_id`, `phone`, `email`, `resident_type`, `residence_status`.
* Relationship self-reference cho family member.
* Entity có equals/hashCode.

---

### Task 5: Tạo repository cư dân và truy vấn tìm kiếm (3.5 giờ)

Mục tiêu:

* Tạo `ResidentRepository`.
* Thêm method tìm theo phone/email, apartment, status.
* Thêm truy vấn search theo name, phone, email, apartment.

Acceptance criteria:

* Hỗ trợ pagination.
* Hỗ trợ các bộ lọc cần thiết.
* Tất cả query phải dùng parameterized query.

---

### Task 6: Chỉnh sửa/tao repository apartment và staff (3 giờ)

Mục tiêu:

* Thêm phương thức kiểm tra apartment thuộc building.
* Tạo phương thức lấy `assigned_building_id` từ `staff`.

Acceptance criteria:

* `findApartmentByIdAndBuildingId()` hoặc tương đương.
* `findAssignedBuildingIdByUserId()`.

---

## 3. Nghiệp vụ cư dân

### Task 7: Tạo DTO và request/response contract (3 giờ)

Mục tiêu:

* Tạo DTO cho Resident, Owner, FamilyMember, Apartment info.
* Tạo Request object cho create/update/status.
* Tạo Response wrapper.

Acceptance criteria:

* Validation annotation đầy đủ (@NotBlank, @Email, @Pattern, @Size, ...).
* Phù hợp với API REST.

---

### Task 8: Triển khai `ResidentValidationService` (3.5 giờ)

Mục tiêu:

* Tách logic validate phone/email vào service.
* Kiểm tra unique phone/email khi tạo và cập nhật.
* Kiểm tra resident type/status hợp lệ.

Acceptance criteria:

* Trả lỗi cụ thể khi phone/email bị trùng.
* Trả lỗi khi `FAMILY_MEMBER` nhưng không có `related_owner_id`.

---

### Task 9: Triển khai tạo cư dân (3.5 giờ)

Mục tiêu:

* Tạo API tạo cư dân mới.
* Kiểm tra apartment thuộc building phân công.
* Ghi audit sau khi tạo.

Acceptance criteria:

* `POST /api/v1/residents` hoạt động.
* Nếu apartment không thuộc building phân công → `ACCESS_DENIED_BUILDING`.
* Nếu user chưa được phân công → `BQL_NOT_ASSIGNED_BUILDING`.

---

### Task 10: Triển khai cập nhật cư dân (3.5 giờ)

Mục tiêu:

* Tạo API cập nhật thông tin cư dân.
* Kiểm tra cư dân thuộc building phân công.
* Nếu thay đổi `apartment_id`, phải kiểm tra apartment mới cùng building.

Acceptance criteria:

* `PUT /api/v1/residents/{id}` hoạt động.
* Cập nhật thành công cho cư dân hợp lệ.
* Từ chối với error phù hợp nếu vi phạm phạm vi.

---

### Task 11: Triển khai cập nhật trạng thái / xóa mềm cư dân (3 giờ)

Mục tiêu:

* Tạo endpoint đổi `residence_status` hoặc soft delete.
* Giữ family member/owner protection.

Acceptance criteria:

* `PATCH /api/v1/residents/{id}/status` hoặc `DELETE /api/v1/residents/{id}` hoạt động.
* Không cho xóa owner khi còn family member active.
* Ghi audit trạng thái/xóa.

---

## 4. Hiển thị & tìm kiếm

### Task 12: Triển khai API danh sách cư dân với filter/search/paging (3.5 giờ)

Mục tiêu:

* Tạo API list resident hỗ trợ keyword và filter.
* Áp `buildingId` phân công trong truy vấn server-side.

Acceptance criteria:

* `GET /api/v1/residents` trả pagination.
* Hỗ trợ filter theo `residentType`, `residenceStatus`, `apartmentId`, `keyword`.
* Chỉ trả cư dân cùng building.

---

### Task 13: Triển khai API chi tiết cư dân và gia đình (3 giờ)

Mục tiêu:

* Tạo API xem chi tiết cư dân.
* Nếu resident là owner, trả kèm danh sách family member.

Acceptance criteria:

* `GET /api/v1/residents/{id}` hoạt động.
* Kiểm tra phạm vi building.
* Nếu owner thì có quá trình load family member.

---

## 5. Kiểm thử

### Task 14: Viết unit test & integration test cho resident management (4 giờ)

Mục tiêu:

* Viết unit test cho dịch vụ, validation, và repository.
* Viết ít nhất 1 test integration cho luồng tạo/cập nhật/xóa.

Acceptance criteria:

* Cover các trường hợp `BQL_NOT_ASSIGNED_BUILDING`, `ACCESS_DENIED_BUILDING`, phone/email trùng, apartment không thuộc building.
* Đảm bảo test chạy xanh.

---

## Ghi chú

* Mỗi task phải hoàn thành trong vòng 4 giờ.
* Nếu cần tối ưu lại, nhóm có thể tách task 3.5 giờ thành hai task nhỏ hơn.
* Ưu tiên hoàn thành `ManagementScopeService` trước khi triển khai các API CRUD.
