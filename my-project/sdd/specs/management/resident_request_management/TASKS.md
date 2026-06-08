# TASKS.md - Chia nhỏ plan resident request management

**Status:** Draft  
**Date:** 2026-06-05  
**Target Audience:** Nhóm phát triển

---

## Tổng quan task

Các task được thiết kế để hoàn thành trong < 4 giờ mỗi task. Tổng cộng 12 task chính, tập trung vào backend, kiểm thử và audit.

---

## 1. Cơ sở & xác thực

### Task 1: Tạo mã lỗi và exception cho yêu cầu cư dân (2.5 giờ)

Mục tiêu:

* Định nghĩa mã lỗi `MANAGEMENT_NOT_ASSIGNED_BUILDING`, `ACCESS_DENIED_BUILDING`, `INVALID_REQUEST_STATUS`, `STAFF_NOT_ACTIVE`, `STAFF_NOT_FOUND`, `REQUEST_NOT_FOUND`, `INVALID_REJECTION_REASON`.
* Tạo exception handler chuyển đổi sang HTTP 400/403/404.

Acceptance criteria:

* Error code được trả rõ ràng.
* Mã lỗi `MANAGEMENT_NOT_ASSIGNED_BUILDING` dùng khi user chưa có tòa nhà phân công.
* Mã lỗi `ACCESS_DENIED_BUILDING` dùng khi request không thuộc scope.

---

### Task 2: Triển khai `AuthorizationService` và kiểm tra role MANAGEMENT (2.5 giờ)

Mục tiêu:

* Tạo helper kiểm tra user role.
* Hỗ trợ `checkManagementRole()` và `checkAdminOrManagement()`.

Acceptance criteria:

* Chặn user không có quyền với response phù hợp.
* Có unit test cho quyền hợp lệ và không hợp lệ.

---

### Task 3: Triển khai `ManagementScopeService` (3.5 giờ)

Mục tiêu:

* Lấy building/apartment complex phân công từ staff record.
* Từ chối user chưa được phân công.
* Kiểm tra request thuộc phạm vi phân công.

Acceptance criteria:

* `getAssignedBuildingId(user)` trả đúng id.
* Request ngoài scope bị từ chối.
* Không tin `buildingId` từ phía client cho Ban quản lý.

---

## 2. Mô hình dữ liệu & repository

### Task 4: Thiết kế entity yêu cầu cư dân và history (3 giờ)

Mục tiêu:

* Tạo entity `ResidentRequest` với trạng thái, loại, độ ưu tiên, staff được gán.
* Tạo `RequestHistory` để ghi lại hành động.

Acceptance criteria:

* Mapping JPA chính xác.
* Ràng buộc trạng thái trong mô hình.
* Relationship giữa request và history.

---

### Task 5: Tạo repository request và truy vấn filter/search (3.5 giờ)

Mục tiêu:

* Tạo `ResidentRequestRepository`.
* Thêm phương thức tìm theo `buildingId`, `status`, `requestType`, `priority`.
* Hỗ trợ phân trang và tìm kiếm keyword.

Acceptance criteria:

* Truy vấn scope hoạt động.
* Search bằng keyword, status, type, priority.
* Sử dụng parameterized query.

---

### Task 6: Tạo repository staff và apartment hỗ trợ phân công (3 giờ)

Mục tiêu:

* Thêm phương thức check staff tồn tại và active.
* Thêm phương thức check apartment/request thuộc building phân công.

Acceptance criteria:

* `findActiveStaffById()` có sẵn.
* `findRequestByIdAndBuildingId()` hoặc tương đương.
* `findApartmentByIdAndBuildingId()` hỗ trợ xác thực request scope.

---

## 3. Nghiệp vụ xử lý yêu cầu

### Task 7: Tạo DTO và API contract (3 giờ)

Mục tiêu:

* Tạo request/response object cho view list, detail, approve, reject, assign.
* Tạo `ResidentRequestDto`, `RequestHistoryDto`, `ApproveRequestDto`, `RejectRequestDto`, `AssignRequestDto`.

Acceptance criteria:

* Validation annotation cho trường bắt buộc.
* Response trả đủ dữ liệu xử lý.

---

### Task 8: Triển khai API xem danh sách yêu cầu với filter/paging (3.5 giờ)

Mục tiêu:

* Tạo endpoint `GET /api/v1/requests`.
* Áp filter `status`, `requestType`, `priority`, `keyword`.
* Chỉ trả request cùng building phân công.

Acceptance criteria:

* Danh sách phân trang trả đúng scope.
* Filter hoạt động chính xác.
* Không có request ngoài scope.

---

### Task 9: Triển khai API xem chi tiết yêu cầu (3 giờ)

Mục tiêu:

* Tạo endpoint `GET /api/v1/requests/{id}`.
* Kiểm tra scope và trả lịch sử xử lý.

Acceptance criteria:

* Chi tiết request đúng.
* Request ngoài scope bị từ chối.
* Lịch sử được trả nếu có.

---

### Task 10: Triển khai phê duyệt và từ chối yêu cầu (3.5 giờ)

Mục tiêu:

* Tạo endpoint `POST /api/v1/requests/{id}/approve`.
* Tạo endpoint `POST /api/v1/requests/{id}/reject`.
* Kiểm tra `PENDING`, lưu lý do từ chối khi reject.

Acceptance criteria:

* Chỉ `PENDING` mới approve/reject.
* Approve cập nhật `APPROVED`.
* Reject cập nhật `REJECTED` và lưu `rejection_reason`.
* Ghi audit và history.

---

### Task 11: Triển khai phân công nhân viên cho yêu cầu (3.5 giờ)

Mục tiêu:

* Tạo endpoint `POST /api/v1/requests/{id}/assign`.
* Kiểm tra request ở trạng thái `APPROVED`.
* Xác thực staff tồn tại và `active`.

Acceptance criteria:

* Chỉ request `APPROVED` mới phân công.
* Request chuyển trạng thái `ASSIGNED`.
* Ghi audit và history.

---

## 4. Kiểm thử & audit

### Task 12: Viết unit test và integration test cho quy trình request (4 giờ)

Mục tiêu:

* Viết test cho scope, phê duyệt, từ chối, phân công.
* Bao gồm các trường hợp lỗi `MANAGEMENT_NOT_ASSIGNED_BUILDING`, `ACCESS_DENIED_BUILDING`, staff inactive, status không hợp lệ.

Acceptance criteria:

* Các test chính chạy xanh.
* Cover quy trình xử lý từ `PENDING` → `APPROVED` → `ASSIGNED`.
* Kiểm tra audit/history được tạo.

---

## Ghi chú

* Nếu cần thêm task nhỏ hơn, có thể tách Task 10 hoặc Task 11 thành phần DTO + service và phần controller riêng.
* Ưu tiên xây dựng `ManagementScopeService` trước để bảo đảm toàn bộ API tuân thủ phân quyền scope.
