# Phân Tích Chi Tiết Màn Hình — Apartment Management System
> Sinh từ toàn bộ SPEC.md trong `sdd/specs` — Phân tích từng màn hình có thể xây dựng

---

## Tổng Quan

| Nhóm | Số màn hình (JSP Views) |
|---|:---:|
| 🔐 Auth (Xác thực) | 6 |
| 👑 Admin | 18 |
| 🏢 Management Board (BQL) | 11 |
| 💰 Finance Officer (Tài chính) | 4 |
| 🏠 Resident (Cư dân) | 8 |
| 👮 Security Guard (Bảo vệ) | 5 |
| 🔧 Technician (Kỹ thuật) | 2 |
| 🔄 Shared (Dùng chung) | 2 |
| **TỔNG CỘNG** | **56** |

---

## 🔐 NHÓM 1: AUTH — Xác Thực (6 màn hình)

---

### SCR-001 — Login (Trang Đăng Nhập)
- **Route:** `/login`
- **JSP file:** `login.jsp`
- **Vai trò:** Tất cả (public)
- **Mô tả:** Form đăng nhập chung cho tất cả vai trò hệ thống
- **UI Components:**
  - Input: Email hoặc số điện thoại
  - Input: Mật khẩu (có nút show/hide)
  - Checkbox: Ghi nhớ đăng nhập
  - Button: Đăng nhập
  - Link: Quên mật khẩu
  - Alert: Hiển thị lỗi (sai tài khoản/mật khẩu, tài khoản bị khóa)
- **Trạng thái hiển thị:**
  - Lỗi: `INVALID_CREDENTIALS`, `ACCOUNT_LOCKED`, `ACCOUNT_NOT_FOUND`
- **API:** `POST /api/v1/auth/login`
- **Spec:** `login/SPEC.md`

---

### SCR-002 — Two-Factor Authentication (Xác Minh 2 Bước)
- **Route:** `/auth/2fa`
- **JSP file:** `two-factor.jsp`
- **Vai trò:** Admin (bắt buộc), các vai trò khác (tùy cấu hình)
- **Mô tả:** Màn hình nhập mã TOTP 6 chữ số sau khi đăng nhập thành công mật khẩu. Chỉ hiển thị khi role yêu cầu 2FA.
- **UI Components:**
  - 6 ô nhập mã OTP (hoặc 1 input 6 ký tự)
  - Countdown timer (30 giây)
  - Button: Xác nhận
  - Link: Dùng mã backup
  - Alert: Lỗi mã sai, hết hạn
- **Trạng thái:** Mã hợp lệ → redirect dashboard. Sai → hiện lỗi `TOTP_INVALID`
- **API:** `POST /api/v1/auth/2fa/verify`
- **Spec:** `login/SPEC.md`

---

### SCR-003 — Forgot Password (Quên Mật Khẩu — Bước 1)
- **Route:** `/forgot-password`
- **JSP file:** `forgot-password.jsp`
- **Vai trò:** Public (chưa đăng nhập)
- **Mô tả:** Form nhập email hoặc số điện thoại để nhận link/OTP đặt lại mật khẩu
- **UI Components:**
  - Input: Email hoặc số điện thoại
  - Button: Gửi yêu cầu
  - Alert: Lỗi email không tồn tại, rate limit
- **Trạng thái:** Gửi thành công → redirect SCR-004
- **API:** `POST /api/v1/auth/forgot-password`
- **Spec:** `forgot_password/SPEC.md`

---

### SCR-004 — Forgot Password Result (Thông Báo Đã Gửi)
- **Route:** `/forgot-password/sent`
- **JSP file:** `forgot-password-sent.jsp`
- **Vai trò:** Public
- **Mô tả:** Thông báo đã gửi OTP/link reset thành công. Hướng dẫn kiểm tra email/tin nhắn.
- **UI Components:**
  - Icon thành công
  - Thông báo "Kiểm tra email/SMS của bạn"
  - Button: Gửi lại (resend, có cooldown)
  - Link: Quay lại đăng nhập
- **Spec:** `forgot_password/SPEC.md`

---

### SCR-005 — Reset Password (Đặt Lại Mật Khẩu)
- **Route:** `/reset-password?token={token}`
- **JSP file:** `reset-password.jsp`
- **Vai trò:** Public (có token hợp lệ)
- **Mô tả:** Form nhập mật khẩu mới + xác nhận mật khẩu sau khi click link hoặc nhập OTP
- **UI Components:**
  - Input: Mật khẩu mới (show/hide)
  - Input: Xác nhận mật khẩu mới
  - Password strength indicator
  - Button: Đặt lại mật khẩu
  - Alert: Token hết hạn, mật khẩu không khớp
- **Trạng thái:** Lỗi: `TOKEN_INVALID`, `TOKEN_EXPIRED`, `PASSWORD_TOO_WEAK`
- **API:** `POST /api/v1/auth/reset-password`
- **Spec:** `forgot_password/SPEC.md`

---

### SCR-006 — Reset Password Success (Đặt Lại Thành Công)
- **Route:** `/reset-password/success`
- **JSP file:** `reset-password-success.jsp`
- **Vai trò:** Public
- **Mô tả:** Xác nhận đặt lại mật khẩu thành công, hướng dẫn đăng nhập lại
- **UI Components:**
  - Icon thành công
  - Thông báo "Mật khẩu đã được đặt lại thành công"
  - Button: Đăng nhập ngay
- **Spec:** `forgot_password/SPEC.md`

---

## 👑 NHÓM 2: ADMIN — Quản Trị Hệ Thống (18 màn hình)

---

### SCR-007 — Admin Dashboard (Trang Chủ Admin)
- **Route:** `/admin/dashboard`
- **JSP file:** `admin/dashboard.jsp`
- **Vai trò:** Admin
- **Mô tả:** Tổng quan hệ thống: số tòa nhà, số cư dân, số nhân viên, số yêu cầu đang xử lý, thống kê nợ phí
- **UI Components:**
  - Stat cards: Tổng tòa nhà, Tổng cư dân, Nhân viên active, Yêu cầu chờ xử lý
  - Quick navigation links đến các tính năng chính
  - Navigation sidebar

---

### SCR-008 — Staff Management List (Danh Sách Nhân Viên)
- **Route:** `/admin/staff`
- **JSP file:** `admin/staff-list.jsp`
- **Vai trò:** Admin
- **Mô tả:** Xem, tìm kiếm, lọc danh sách nhân viên theo role/status. Tạo mới, cập nhật, kích hoạt/vô hiệu hóa tài khoản.
- **UI Components:**
  - Search bar (theo tên, email, phone)
  - Filter dropdown: Role (Admin, BQL, Technician, SecurityGuard, Finance), Status (Active/Inactive)
  - Data table: Avatar, Tên, Email, Role badge, Trạng thái badge, Ngày tạo, Actions
  - Pagination
  - Button: Thêm nhân viên mới (→ mở modal hoặc → SCR-009)
  - Action buttons: Xem chi tiết, Chỉnh sửa, Kích hoạt/Vô hiệu hóa, Reset mật khẩu
- **Trạng thái:**
  - Empty state: "Chưa có nhân viên nào"
  - Status badges: ACTIVE (xanh), INACTIVE (đỏ)
- **API:** `GET /api/v1/admin/staff`
- **Spec:** `admin/staff_management/SPEC.md`

---

### SCR-009 — Staff Detail / Edit (Chi Tiết & Chỉnh Sửa Nhân Viên)
- **Route:** `/admin/staff/{staffId}`
- **JSP file:** `admin/staff-detail.jsp`
- **Vai trò:** Admin
- **Mô tả:** Xem chi tiết thông tin nhân viên, thay đổi role, kích hoạt/vô hiệu hóa, reset mật khẩu, xem lịch sử phân quyền
- **UI Components:**
  - Profile section: Avatar, Tên, Email, Phone, Role
  - Form chỉnh sửa: Role dropdown, Status toggle
  - Button: Lưu thay đổi, Reset mật khẩu, Vô hiệu hóa tài khoản
  - Tab: Thông tin cơ bản / Lịch sử hoạt động
- **API:** `GET /api/v1/admin/staff/{id}`, `PUT /api/v1/admin/staff/{id}`
- **Spec:** `admin/staff_management/SPEC.md`

---

### SCR-010 — Staff Create Form (Tạo Nhân Viên Mới)
- **Route:** `/admin/staff/create`
- **JSP file:** `admin/staff-create.jsp`
- **Vai trò:** Admin
- **Mô tả:** Form tạo tài khoản nhân viên mới: nhập thông tin cơ bản, chọn role, thiết lập mật khẩu tạm thời
- **UI Components:**
  - Input: Họ tên, Email, Số điện thoại
  - Dropdown: Role
  - Input: Mật khẩu tạm thời (hoặc auto-generate)
  - Checkbox: Yêu cầu đổi mật khẩu lần đầu
  - Button: Tạo tài khoản, Hủy
- **Validation:** Trùng email, phone; mật khẩu không đủ mạnh
- **API:** `POST /api/v1/admin/staff`
- **Spec:** `admin/staff_management/SPEC.md`

---

### SCR-011 — Building / Floor / Room Management (Quản Lý Cấu Trúc Tòa Nhà)
- **Route:** `/admin/buildings`
- **JSP file:** `admin/building-management.jsp`
- **Vai trò:** Admin
- **Mô tả:** Quản lý toàn bộ cấu trúc: Building → Floor → Room/Apartment. CRUD đầy đủ.
- **UI Components:**
  - Breadcrumb: Buildings → [Building Name] → Floors → [Floor] → Rooms
  - Tree view hoặc 3-level tab: Buildings / Floors / Rooms
  - Data table với sorting, filter, search, pagination
  - Button: Thêm Building/Floor/Room
  - Action: Sửa, Xóa
  - Status badges: VACANT, OCCUPIED, MAINTENANCE
- **Trạng thái:**
  - Building: Tên, địa chỉ, mã, số tầng, số phòng
  - Floor: Số tầng, số phòng
  - Room: Mã phòng, loại phòng, diện tích, trạng thái
- **API:** `GET/POST/PUT/DELETE /api/v1/admin/buildings`, `/floors`, `/rooms`
- **Spec:** `admin/structure/SPEC.md`

---

### SCR-012 — Admin Resident List (Danh Sách Cư Dân — Admin)
- **Route:** `/admin/residents`
- **JSP file:** `admin/resident-list.jsp`
- **Vai trò:** Admin
- **Mô tả:** Xem tất cả cư dân toàn hệ thống, tìm kiếm, lọc, thêm mới, chỉnh sửa, cập nhật trạng thái, xóa mềm
- **UI Components:**
  - Search bar: Tên, phone, email, mã căn hộ
  - Filters: Loại cư dân (Owner/Family Member), Building, Floor, Room, Residence Status (Active/Moved Out/Inactive)
  - Data table: Mã cư dân, Tên, Phone, Loại, Building, Floor, Room, Trạng thái
  - Pagination
  - Button: Thêm cư dân mới
  - Action: Xem chi tiết, Sửa, Đổi trạng thái, Xóa
- **API:** `GET /api/v1/admin/residents`
- **Spec:** `admin/resident/SPEC.md`

---

### SCR-013 — Admin Resident Detail (Chi Tiết Cư Dân — Admin)
- **Route:** `/admin/residents/{residentId}`
- **JSP file:** `admin/resident-detail.jsp`
- **Vai trò:** Admin
- **Mô tả:** Xem thông tin chi tiết chủ hộ + danh sách thành viên gia đình. Có thể chỉnh sửa thông tin.
- **UI Components:**
  - Profile card: Mã, Tên, Phone, Email, DOB, Giới tính, Loại cư dân, Tòa nhà, Tầng, Phòng, Trạng thái
  - Family members table: Tên, Mã, Quan hệ, Trạng thái cư trú
  - Button: Sửa thông tin, Cập nhật trạng thái, Xóa
  - Empty state khi không có thành viên gia đình
- **API:** `GET /api/v1/admin/residents/{id}`, `GET /api/v1/admin/residents/owners/{ownerId}`
- **Spec:** `admin/resident/SPEC.md`

---

### SCR-014 — Admin Resident Form (Thêm/Sửa Cư Dân — Admin)
- **Route:** `/admin/residents/create` | `/admin/residents/{id}/edit`
- **JSP file:** `admin/resident-form.jsp`
- **Vai trò:** Admin
- **Mô tả:** Form thêm mới hoặc chỉnh sửa thông tin cư dân
- **UI Components:**
  - Input: Họ tên, Phone, Email, Ngày sinh, Giới tính
  - Dropdown: Loại cư dân (Owner/Family Member)
  - Dropdown: Căn hộ (lọc theo building được chọn)
  - Input: Quan hệ (nếu Family Member), Ngày vào ở, Ngày ra
  - Dropdown: Trạng thái cư trú
  - Button: Lưu, Hủy
- **Validation:** Trùng phone/email, căn hộ không tồn tại
- **API:** `POST /api/v1/admin/residents`, `PUT /api/v1/admin/residents/{id}`
- **Spec:** `admin/resident/SPEC.md`

---

### SCR-015 — Admin Notification Management (Quản Lý Thông Báo — Admin)
- **Route:** `/admin/notifications`
- **JSP file:** `admin/notification-list.jsp`
- **Vai trò:** Admin
- **Mô tả:** Tạo và gửi thông báo; xem danh sách thông báo đã gửi
- **UI Components:**
  - Button: Tạo thông báo mới
  - Data table: Tiêu đề, Loại đối tượng, Tòa nhà, Độ ưu tiên, Ngày gửi, Người gửi
  - Filter: Độ ưu tiên, Loại đối tượng
  - Action: Xem chi tiết
- **API:** `GET /api/v1/admin/notifications`
- **Spec:** `admin/notification/SPEC.md`

---

### SCR-016 — Admin Create Notification Form (Tạo Thông Báo — Admin)
- **Route:** `/admin/notifications/create`
- **JSP file:** `admin/notification-create.jsp`
- **Vai trò:** Admin
- **Mô tả:** Form tạo và gửi thông báo tới cư dân theo scope: ALL / BUILDING / FLOOR / APARTMENT
- **UI Components:**
  - Input: Tiêu đề (max 255 chars)
  - Textarea: Nội dung (max 2000 chars)
  - Radio/Select: Target Type (ALL / BUILDING / FLOOR / APARTMENT)
  - Conditional field: Building (nếu BUILDING/FLOOR/APARTMENT), Floor (nếu FLOOR), Apartment (nếu APARTMENT)
  - Dropdown: Độ ưu tiên (LOW / NORMAL / HIGH / URGENT)
  - Button: Gửi thông báo, Hủy
- **Validation:** Thiếu tiêu đề, nội dung, target; floor/apartment không tồn tại
- **API:** `POST /api/v1/admin/notifications`
- **Spec:** `admin/notification/SPEC.md`

---

### SCR-017 — Admin Resident Request Management (Quản Lý Yêu Cầu Cư Dân — Admin)
- **Route:** `/admin/resident-requests`
- **JSP file:** `admin/resident-request-list.jsp`
- **Vai trò:** Admin
- **Mô tả:** Xem tất cả yêu cầu cư dân trong hệ thống; tìm kiếm, lọc; duyệt, từ chối, phân công nhân viên
- **UI Components:**
  - Search bar: Mã yêu cầu, tên cư dân, mã căn hộ, tiêu đề
  - Filters: Trạng thái (PENDING/APPROVED/ASSIGNED/IN_PROGRESS/COMPLETED/REJECTED), Loại yêu cầu, Độ ưu tiên
  - Data table: Mã YC, Tiêu đề, Loại, Cư dân, Căn hộ, Trạng thái, Độ ưu tiên, Nhân viên được phân công, Ngày tạo
  - Pagination
  - Action: Xem chi tiết, Duyệt, Từ chối, Phân công
- **API:** `GET /api/v1/admin/resident-requests`
- **Spec:** `admin/resident_request/SPEC.md`

---

### SCR-018 — Admin Resident Request Detail (Chi Tiết Yêu Cầu — Admin)
- **Route:** `/admin/resident-requests/{id}`
- **JSP file:** `admin/resident-request-detail.jsp`
- **Vai trò:** Admin
- **Mô tả:** Chi tiết yêu cầu + lịch sử xử lý + form duyệt/từ chối/phân công nhân viên
- **UI Components:**
  - Request info card: Mã, Tiêu đề, Mô tả, Loại, Độ ưu tiên, Trạng thái
  - Resident & Apartment info card
  - Attachments section (ảnh đính kèm)
  - Assigned staff section
  - Processing history timeline
  - Action buttons (dựa theo trạng thái hiện tại):
    - PENDING: Button Duyệt (+ ghi chú), Button Từ chối (+ lý do bắt buộc)
    - APPROVED: Button Phân công nhân viên (dropdown chọn staff)
- **API:** `GET /api/v1/admin/resident-requests/{id}`, `PATCH .../approve`, `PATCH .../reject`, `PATCH .../assign`
- **Spec:** `admin/resident_request/SPEC.md`

---

### SCR-019 — Admin Security Schedule Management (Quản Lý Lịch Bảo Vệ — Admin)
- **Route:** `/admin/security-schedules`
- **JSP file:** `admin/security-schedule.jsp`
- **Vai trò:** Admin
- **Mô tả:** Tạo ca trực, xem lịch bảo vệ theo ngày/tuần/tháng/tòa nhà, phân công bảo vệ, cập nhật, hủy lịch
- **UI Components:**
  - Tab: Danh sách Ca trực / Lịch bảo vệ / Phân công
  - Calendar view (ngày/tuần/tháng) + List view
  - Filters: Tòa nhà, Bảo vệ, Ngày, Trạng thái ca
  - Button: Tạo ca mới, Phân công bảo vệ
  - Table phân công: Ngày, Ca, Bảo vệ, Tòa nhà, Trạng thái
  - Action: Sửa, Hủy lịch
- **UI Sub-views:**
  - Form tạo ca: Tên ca, Giờ bắt đầu, Giờ kết thúc, Ghi chú (hỗ trợ ca xuyên đêm)
  - Form phân công: Chọn bảo vệ, chọn tòa nhà, chọn ngày, chọn ca — kiểm tra xung đột lịch
- **API:** `GET/POST /api/v1/admin/shifts`, `GET/POST /api/v1/admin/guard-schedules`
- **Spec:** `admin/security_schedule/SPEC.md`

---

### SCR-020 — Admin Shift Change Request Management (Duyệt Yêu Cầu Đổi Ca)
- **Route:** `/admin/shift-change-requests`
- **JSP file:** `admin/shift-change-request-list.jsp`
- **Vai trò:** Admin
- **Mô tả:** Xem danh sách yêu cầu đổi ca bảo vệ, tìm kiếm, lọc, duyệt, từ chối; kiểm tra xung đột lịch tự động
- **UI Components:**
  - Search bar: Tên bảo vệ yêu cầu, tên bảo vệ thay thế, lý do
  - Filter: Trạng thái (PENDING/APPROVED/REJECTED)
  - Data table: Bảo vệ yêu cầu, Bảo vệ thay thế, Ca trực, Ngày, Tòa nhà, Trạng thái, Ngày gửi
  - Pagination
  - Action: Xem chi tiết, Duyệt (+ ghi chú), Từ chối (+ lý do)
- **Modal chi tiết:** Thông tin ca trực gốc, bảo vệ yêu cầu, bảo vệ thay thế, lý do, lịch sử xử lý
- **API:** `GET /api/v1/admin/shift-exchange-requests`, `PATCH .../approve`, `PATCH .../reject`
- **Spec:** `admin/transfer_request_security/SPEC.md`

---

### SCR-021 — Admin Operational Data Management (Nhập Dữ Liệu Vận Hành)
- **Route:** `/admin/operational-data`
- **JSP file:** `admin/operational-data.jsp`
- **Vai trò:** Admin
- **Mô tả:** Nhập/cập nhật dữ liệu vận hành tháng cho tất cả tòa nhà: chỉ số điện, nước, phí dịch vụ, chi phí sửa chữa
- **UI Components:**
  - Filter: Chọn tòa nhà, tháng/năm
  - Form nhập liệu theo từng căn hộ:
    - Chỉ số điện cũ / mới → Tự tính tiêu thụ và phí
    - Chỉ số nước cũ / mới → Tự tính tiêu thụ và phí
    - Phí dịch vụ (management fee, parking fee...)
    - Chi phí sửa chữa (gắn với căn hộ hoặc khu chung)
  - Data table: Căn hộ, Điện cũ, Điện mới, Tiêu thụ, Phí điện, Phí nước, Phí DV, Phí SC, Tổng
  - Button: Lưu, Hủy
- **Validation:** Chỉ số mới < chỉ số cũ → lỗi `INVALID_ELECTRIC_INDEX` / `INVALID_WATER_INDEX`
- **API:** `POST /api/v1/admin/operational-data`
- **Spec:** `admin/update_operationdata/SPEC.md`

---

### SCR-022 — Admin Profile / Change Password (Hồ Sơ Admin)
- **Route:** `/admin/profile`
- **JSP file:** `admin/profile.jsp`
- **Vai trò:** Admin
- **Mô tả:** Xem và cập nhật thông tin cá nhân Admin, đổi mật khẩu, cấu hình 2FA
- **UI Components:**
  - Profile info: Avatar, Tên, Email, Phone
  - Form đổi mật khẩu: Mật khẩu cũ, Mật khẩu mới, Xác nhận
  - 2FA section: Bật/tắt, QR code TOTP setup
  - Button: Lưu thay đổi

---

### SCR-023 — Admin Assign BQL to Building (Phân Công BQL Tòa Nhà)
> **Ghi chú:** Tính năng này được đề cập trong nhiều spec như một prerequisite. Có thể tích hợp vào SCR-009 (Staff Detail) hoặc SCR-011 (Building Management).
- **Route:** Tích hợp trong `/admin/staff/{id}` hoặc `/admin/buildings/{id}`
- **Mô tả:** Admin gán một tài khoản BQL vào quản lý một tòa nhà cụ thể
- **UI Components:**
  - Dropdown/Search: Chọn tài khoản BQL
  - Dropdown: Chọn tòa nhà
  - Button: Gán, Hủy gán
- **Spec:** Đề cập trong `management/resident_management/SPEC.md`, `management/view_manage_building/SPEC.md`

---

### SCR-024 — Admin View All Shift Change Requests (Full List) — *(Đã gộp vào SCR-020)*

---

## 🏢 NHÓM 3: MANAGEMENT BOARD (BQL) — 11 Màn Hình

---

### SCR-025 — BQL Dashboard (Trang Chủ BQL)
- **Route:** `/management/dashboard`
- **JSP file:** `management/dashboard.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Tổng quan tòa nhà được phân công: số cư dân, số phòng, yêu cầu chờ xử lý, thông báo mới nhất
- **UI Components:**
  - Header: Tên tòa nhà được phân công
  - Stat cards: Cư dân, Phòng trống/có người, Yêu cầu đang xử lý
  - Quick links đến các tính năng BQL

---

### SCR-026 — BQL Building Overview (Thông Tin Tòa Nhà Của Tôi)
- **Route:** `/management/my-building`
- **JSP file:** `management/building-overview.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Xem thông tin tòa nhà được phân công (buildingCode, tên, địa chỉ, số tầng, số phòng)
- **UI Components:**
  - Building info card: Mã, Tên, Địa chỉ, Số tầng, Tổng số phòng
  - Floor list summary (số phòng trống/có người theo tầng)
  - Button: Quản lý tầng & phòng (→ SCR-027)
- **API:** `GET /api/v1/bql/my-building`
- **Spec:** `management/view_manage_building/SPEC.md`

---

### SCR-027 — BQL Floor & Room Management (Quản Lý Tầng & Phòng)
- **Route:** `/management/floors-rooms`
- **JSP file:** `management/floor-room-management.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Xem danh sách tầng, chi tiết từng tầng, xem danh sách phòng/căn hộ, thêm/sửa tầng và phòng trong phạm vi tòa nhà được phân công
- **UI Components:**
  - Tab: Danh sách Tầng / Danh sách Phòng
  - Floor list: Số tầng, Số phòng, Actions (sửa)
  - Room list: Mã phòng, Loại, Diện tích, Tầng, Trạng thái, Actions (sửa)
  - Search/Filter phòng: Theo tầng, trạng thái, mã phòng
  - Pagination
  - Button: Thêm tầng mới, Thêm phòng mới
- **Form tầng:** Số tầng (tự động validate trùng)
- **Form phòng:** Mã phòng, Loại phòng, Diện tích, Trạng thái, Tầng (dropdown)
- **API:** `GET/POST/PUT /api/v1/bql/floors`, `GET/POST/PUT /api/v1/bql/rooms`
- **Spec:** `management/view_manage_building/SPEC.md`

---

### SCR-028 — BQL Resident List (Danh Sách Cư Dân — BQL)
- **Route:** `/management/residents`
- **JSP file:** `management/resident-list.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Xem, tìm kiếm, lọc cư dân trong tòa nhà được phân công; thêm, cập nhật, cập nhật trạng thái, xóa mềm
- **UI Components:** (Tương tự SCR-012 nhưng giới hạn theo tòa nhà)
  - Search + Filters (Loại, Tầng, Phòng, Trạng thái)
  - Data table + Pagination
  - Button: Thêm cư dân
  - Header hiển thị: "Tòa nhà: [Tên tòa nhà]"
- **API:** `GET /api/v1/management/residents`
- **Spec:** `management/resident_management/SPEC.md`

---

### SCR-029 — BQL Resident Detail (Chi Tiết Cư Dân — BQL)
- **Route:** `/management/residents/{residentId}`
- **JSP file:** `management/resident-detail.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Xem chi tiết chủ hộ + danh sách thành viên gia đình, chỉnh sửa, cập nhật trạng thái, xóa mềm
- **UI Components:** (Giống SCR-013)
- **API:** `GET /api/v1/management/residents/owners/{ownerId}`
- **Spec:** `management/resident_management/SPEC.md`

---

### SCR-030 — BQL Resident Form (Thêm/Sửa Cư Dân — BQL)
- **Route:** `/management/residents/create` | `/management/residents/{id}/edit`
- **JSP file:** `management/resident-form.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Form thêm/sửa cư dân — chỉ cho phép chọn căn hộ thuộc tòa nhà được phân công
- **UI Components:** (Giống SCR-014, dropdown căn hộ lọc theo assignedBuilding)
- **Validation:** Căn hộ phải thuộc tòa nhà được phân công
- **API:** `POST /api/v1/management/residents`, `PUT /api/v1/management/residents/{id}`
- **Spec:** `management/resident_management/SPEC.md`

---

### SCR-031 — BQL Notification List (Thông Báo Đã Gửi — BQL)
- **Route:** `/management/notifications`
- **JSP file:** `management/notification-list.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Xem danh sách thông báo đã tạo trong tòa nhà được phân công; tạo thông báo mới
- **UI Components:**
  - Data table: Tiêu đề, Đối tượng (ALL/Floor/Apartment), Độ ưu tiên, Ngày gửi
  - Button: Tạo thông báo mới
- **API:** `GET /api/v1/management/notifications`
- **Spec:** `management/notification_management/SPEC.md`

---

### SCR-032 — BQL Create Notification Form (Tạo Thông Báo — BQL)
- **Route:** `/management/notifications/create`
- **JSP file:** `management/notification-create.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Form tạo thông báo gửi đến cư dân trong tòa nhà được phân công. **Không** cho phép tự chọn building (hệ thống tự xác định từ account).
- **UI Components:**
  - Input: Tiêu đề, Nội dung
  - Radio: Target Type (ALL / FLOOR / APARTMENT)
  - Conditional: Floor number (nếu FLOOR), Apartment (nếu APARTMENT)
  - Dropdown: Độ ưu tiên
  - Button: Gửi, Hủy
- **API:** `POST /api/v1/management/notifications`
- **Spec:** `management/notification_management/SPEC.md`

---

### SCR-033 — BQL Resident Request Management (Yêu Cầu Cư Dân — BQL)
- **Route:** `/management/resident-requests`
- **JSP file:** `management/resident-request-list.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Xem yêu cầu cư dân trong tòa nhà được phân công; tìm kiếm, lọc, duyệt, từ chối, phân công nhân viên, xem lịch sử
- **UI Components:** (Tương tự SCR-017)
- **API:** `GET /api/v1/management/resident-requests`
- **Spec:** `management/resident_request_management/SPEC.md`

---

### SCR-034 — BQL Resident Request Detail (Chi Tiết Yêu Cầu — BQL)
- **Route:** `/management/resident-requests/{id}`
- **JSP file:** `management/resident-request-detail.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Chi tiết yêu cầu + lịch sử + form duyệt/từ chối/phân công
- **UI Components:** (Tương tự SCR-018)
  - Form phân công: Dropdown chọn staff (search theo tên, loại bộ phận)
- **API:** `GET /api/v1/management/resident-requests/{id}`, `PATCH .../approve`, `PATCH .../reject`, `PATCH .../assign`
- **Spec:** `management/resident_request_management/SPEC.md`

---

### SCR-035 — BQL Operational Data Entry (Nhập Dữ Liệu Vận Hành — BQL)
- **Route:** `/management/operational-data`
- **JSP file:** `management/operational-data.jsp`
- **Vai trò:** Management Board
- **Mô tả:** Nhập dữ liệu vận hành (điện, nước, phí dịch vụ, sửa chữa) cho tòa nhà được phân công. Tương tự SCR-021 nhưng giới hạn 1 tòa nhà.
- **UI Components:** (Giống SCR-021, không có dropdown chọn tòa nhà)
- **Spec:** `admin/update_operationdata/SPEC.md`

---

## 💰 NHÓM 4: FINANCE OFFICER — Tài Chính (4 màn hình)

---

### SCR-036 — Finance Dashboard (Trang Chủ Tài Chính)
- **Route:** `/finance/dashboard`
- **JSP file:** `finance/dashboard.jsp`
- **Vai trò:** Finance Officer
- **Mô tả:** Tổng quan tài chính: tổng nợ, tổng hóa đơn chưa thanh toán, số hóa đơn quá hạn

---

### SCR-037 — Monthly Invoice Management (Quản Lý Hóa Đơn Tháng)
- **Route:** `/finance/invoices`
- **JSP file:** `finance/invoice-list.jsp`
- **Vai trò:** Finance Officer
- **Mô tả:** Tạo hóa đơn tháng cho căn hộ; tìm kiếm, lọc, xem danh sách hóa đơn
- **UI Components:**
  - Search: Mã hóa đơn, mã căn hộ
  - Filters: Tháng/Năm, Trạng thái (UNPAID/PARTIALLY_PAID/PAID/OVERDUE)
  - Data table: Mã HĐ, Mã căn hộ, Tháng, Tổng tiền, Đã trả, Còn lại, Ngày đến hạn, Trạng thái
  - Status badges với màu sắc khác nhau
  - Pagination
  - Button: Tạo hóa đơn mới
- **Form tạo hóa đơn** (modal hoặc separate page):
  - Dropdown: Căn hộ
  - Input: Tháng thanh toán, Ngày đến hạn
  - Input fields: Tiền điện, Tiền nước, Phí dịch vụ, Phí sửa chữa, Tiền phòng
  - Tổng tiền: Auto-calculated
  - Textarea: Ghi chú
- **Validation:** Số âm, thiếu căn hộ/tháng
- **API:** `GET /api/v1/apartment-invoices`, `POST /api/v1/apartment-invoices`
- **Spec:** `finance/monthly_invoice/SPEC.md`

---

### SCR-038 — Apartment Debt List (Danh Sách Nợ Căn Hộ)
- **Route:** `/finance/debts`
- **JSP file:** `finance/debt-list.jsp`
- **Vai trò:** Finance Officer
- **Mô tả:** Xem tổng nợ, nợ quá hạn, số hóa đơn chưa thanh toán từng căn hộ; tìm kiếm, lọc
- **UI Components:**
  - Summary cards: Tổng nợ hệ thống, Số căn hộ có nợ, Số hóa đơn quá hạn
  - Search: Mã căn hộ, tên cư dân
  - Filters: Tháng, Trạng thái nợ (UNPAID/PARTIALLY_PAID/OVERDUE/CLEARED)
  - Data table: Mã căn hộ, Tên chủ hộ, Tổng nợ, Nợ quá hạn, Số HĐ chưa trả, Trạng thái
  - Pagination
  - Action: Xem chi tiết nợ, Ghi nhận thanh toán
- **API:** `GET /api/v1/apartment-debts`
- **Spec:** `finance/debt_apartment/SPEC.md`

---

### SCR-039 — Apartment Debt Detail (Chi Tiết Nợ Căn Hộ)
- **Route:** `/finance/debts/{apartmentId}`
- **JSP file:** `finance/debt-detail.jsp`
- **Vai trò:** Finance Officer
- **Mô tả:** Chi tiết nợ từng căn hộ + ghi nhận thanh toán (toàn phần / một phần)
- **UI Components:**
  - Apartment & Resident info card
  - Summary: Tổng nợ, Nợ quá hạn
  - Debt table: Mã HĐ, Tháng, Tổng tiền, Đã trả, Còn lại, Ngày đến hạn, Trạng thái
  - Payment form (modal):
    - Input: Số tiền thanh toán
    - Dropdown: Phương thức (CASH/BANK_TRANSFER)
    - Input: Ngày thanh toán
    - Textarea: Ghi chú
    - Button: Ghi nhận
  - Validation: Số tiền > số còn lại → lỗi `PAYMENT_EXCEEDS_REMAINING_DEBT`
- **API:** `GET /api/v1/apartment-debts/{apartmentId}`, `POST /api/v1/apartment-debts/{invoiceId}/payments`
- **Spec:** `finance/debt_apartment/SPEC.md`

---

## 🏠 NHÓM 5: RESIDENT — Cư Dân (8 màn hình)

---

### SCR-040 — Resident Dashboard (Trang Chủ Cư Dân)
- **Route:** `/resident/dashboard`
- **JSP file:** `resident/dashboard.jsp`
- **Vai trò:** Resident
- **Mô tả:** Trang chủ sau đăng nhập: tóm tắt thông tin căn hộ, số thông báo chưa đọc, hóa đơn tháng hiện tại, yêu cầu đang xử lý
- **UI Components:**
  - Apartment info card: Tên, Tầng, Tòa nhà
  - Unread notification badge
  - Current month invoice summary card
  - Pending requests summary

---

### SCR-041 — Resident View Monthly Fees (Xem Hóa Đơn Phí Tháng)
- **Route:** `/resident/fees`
- **JSP file:** `resident/fee-list.jsp`
- **Vai trò:** Resident
- **Mô tả:** Xem danh sách hóa đơn phí hàng tháng của căn hộ; lọc theo tháng/năm/trạng thái
- **UI Components:**
  - Filter: Tháng/Năm, Trạng thái (UNPAID/PARTIALLY_PAID/PAID/OVERDUE)
  - List/table: Tháng, Mã căn hộ, Tổng tiền, Đã trả, Còn lại, Ngày đến hạn, Status badge
  - Empty state: "Chưa có hóa đơn nào được tạo cho tháng này"
  - Click vào → SCR-042
- **Status badge colors:** UNPAID (đỏ), PARTIALLY_PAID (vàng), PAID (xanh), OVERDUE (đỏ đậm)
- **API:** `GET /api/v1/resident/monthly-fees`
- **Spec:** `resident/view_fees/SPEC.md`

---

### SCR-042 — Resident Fee Detail (Chi Tiết Hóa Đơn)
- **Route:** `/resident/fees/{monthlyFeeId}`
- **JSP file:** `resident/fee-detail.jsp`
- **Vai trò:** Resident
- **Mô tả:** Chi tiết từng hóa đơn: breakdown từng loại phí (điện, nước, dịch vụ, sửa chữa...)
- **UI Components:**
  - Header: Tháng, Mã căn hộ, Ngày đến hạn
  - Fee breakdown table: Tên phí, Số lượng, Đơn giá, Thành tiền, Ghi chú
  - Summary: Tổng tiền, Đã trả, Còn lại
  - Status badge
  - Button: Quay lại
- **API:** `GET /api/v1/resident/monthly-fees/{monthlyFeeId}`
- **Spec:** `resident/view_fees/SPEC.md`

---

### SCR-043 — Resident Payment History (Lịch Sử Thanh Toán)
- **Route:** `/resident/payments`
- **JSP file:** `resident/payment-history.jsp`
- **Vai trò:** Resident
- **Mô tả:** Xem lịch sử thanh toán; lọc theo tháng/năm/trạng thái; xem chi tiết từng giao dịch
- **UI Components:**
  - Filter: Tháng/Năm, Trạng thái (PAID/UNPAID/PENDING/FAILED/REFUNDED)
  - List/Table: Mã thanh toán, Tháng phí, Loại phí, Số tiền, Phương thức, Trạng thái, Ngày thanh toán
  - Pagination (default 10/trang)
  - Click vào → Modal chi tiết thanh toán (Mã GD, Ngày, Gốc, Giảm giá, Phạt, Tổng, Phương thức)
  - Empty state: "Chưa có lịch sử thanh toán nào"
- **API:** `GET /api/v1/residents/me/payments/history`, `GET /api/v1/residents/me/payments/{paymentId}`
- **Spec:** `resident/history_payment/SPEC.md`

---

### SCR-044 — Resident Notifications (Xem Thông Báo)
- **Route:** `/resident/notifications`
- **JSP file:** `resident/notification-list.jsp`
- **Vai trò:** Resident
- **Mô tả:** Xem danh sách thông báo từ Admin/BQL; hiển thị unread count; đánh dấu đã đọc khi mở
- **UI Components:**
  - Filter: Tất cả / Chưa đọc / Đã đọc
  - Notification list:
    - Tiêu đề, preview nội dung, tên người gửi, thời gian
    - Unread badge / chấm xanh
    - Priority badge (URGENT = đỏ, HIGH = cam, NORMAL = xám)
  - Empty state: "Không có thông báo nào"
  - Click vào → SCR-045
  - Unread count badge trên navigation
- **API:** `GET /api/v1/resident/notifications`, `GET /api/v1/resident/notifications/unread-count`
- **Spec:** `resident/receive_notification/SPEC.md`

---

### SCR-045 — Resident Notification Detail (Chi Tiết Thông Báo)
- **Route:** `/resident/notifications/{notificationId}`
- **JSP file:** `resident/notification-detail.jsp`
- **Vai trò:** Resident
- **Mô tả:** Xem nội dung đầy đủ thông báo; tự động đánh dấu đã đọc khi mở
- **UI Components:**
  - Tiêu đề
  - Thông tin người gửi, thời gian, độ ưu tiên badge
  - Nội dung đầy đủ
  - Button: Quay lại danh sách
- **API:** `GET /api/v1/resident/notifications/{id}`, `PATCH .../read`
- **Spec:** `resident/receive_notification/SPEC.md`

---

### SCR-046 — Resident Submit Request (Tạo Yêu Cầu Sửa Chữa/Bảo Trì)
- **Route:** `/resident/requests/create`
- **JSP file:** `resident/request-create.jsp`
- **Vai trò:** Resident
- **Mô tả:** Form tạo yêu cầu sửa chữa/bảo trì mới. Có thể đính kèm ảnh/PDF.
- **UI Components:**
  - Input: Tiêu đề (required)
  - Dropdown: Danh mục (REPAIR/MAINTENANCE/ELECTRICAL/WATER/AIR_CONDITIONER/ELEVATOR/COMMON_AREA/OTHER)
  - Textarea: Mô tả chi tiết (required)
  - Dropdown: Căn hộ (chỉ hiển thị căn hộ thuộc account hiện tại)
  - Dropdown: Độ ưu tiên (LOW/MEDIUM/HIGH)
  - Attachment zone: Upload tối đa 10 file (JPG/PNG/PDF, max 10MB/file)
    - Preview thumbnails + nút xóa từng file
  - Button: Gửi yêu cầu, Hủy
- **Validation:** Bắt buộc: tiêu đề, danh mục, mô tả, căn hộ; File type/size validation
- **API:** `POST /api/v1/maintenance-requests/attachments`, `POST /api/v1/maintenance-requests`
- **Spec:** `resident/request/SPEC.md`

---

### SCR-047 — Resident View My Requests (Danh Sách Yêu Cầu Của Tôi)
- **Route:** `/resident/requests`
- **JSP file:** `resident/request-list.jsp`
- **Vai trò:** Resident
- **Mô tả:** Xem danh sách yêu cầu đã gửi, theo dõi trạng thái; tìm kiếm, lọc; xem chi tiết + lịch sử
- **UI Components:**
  - Search: Mã yêu cầu, tiêu đề
  - Filters: Trạng thái (Waiting/Assigned/In Progress/Completed/Rejected), Danh mục, Độ ưu tiên
  - List/Table: Mã YC, Tiêu đề, Danh mục, Status badge (friendly display), Độ ưu tiên, Ngày tạo
  - Pagination
  - Button: Tạo yêu cầu mới
  - Click vào → Modal hoặc trang chi tiết:
    - Thông tin đầy đủ, ảnh đính kèm
    - **Timeline xử lý:** Waiting → Assigned → In Progress → Completed/Rejected
    - Lý do từ chối (nếu bị từ chối)
    - Ghi chú hoàn thành (nếu hoàn thành)
- **Status display mapping:**
  - PENDING → "Chờ tiếp nhận"
  - ASSIGNED → "Đã phân công"
  - IN_PROGRESS → "Đang xử lý"
  - COMPLETED → "Hoàn thành"
  - REJECTED → "Bị từ chối"
- **API:** `GET /api/v1/maintenance-requests`, `GET /api/v1/maintenance-requests/{id}`, `GET .../history`
- **Spec:** `resident/view_request/SPEC.md`

---

### SCR-048 — Resident Update Profile (Cập Nhật Thông Tin Cá Nhân)
- **Route:** `/resident/profile`
- **JSP file:** `resident/profile.jsp`
- **Vai trò:** Resident
- **Mô tả:** Xem và cập nhật thông tin cá nhân: họ tên, ngày sinh, giới tính, SĐT, email, địa chỉ liên hệ. **Không** được đổi mã cư dân, căn hộ, tòa nhà.
- **UI Components:**
  - Readonly fields: Mã cư dân, Căn hộ, Tòa nhà, Role
  - Editable fields: Họ tên, Ngày sinh, Giới tính, SĐT, Email, Địa chỉ liên hệ
  - Button: Lưu thay đổi
  - Validation inline: Email sai định dạng, SĐT không hợp lệ, trùng email/phone
- **API:** `PUT /api/v1/residents/me/profile`
- **Spec:** `resident/update_information/SPEC.md`

---

## 👮 NHÓM 6: SECURITY GUARD — Bảo Vệ (5 màn hình)

---

### SCR-049 — Security Guard Dashboard (Trang Chủ Bảo Vệ)
- **Route:** `/security/dashboard`
- **JSP file:** `security/dashboard.jsp`
- **Vai trò:** Security Guard
- **Mô tả:** Tổng quan: ca trực hôm nay, lịch sắp tới, số yêu cầu đổi ca đang chờ
- **UI Components:**
  - Today's shift card: Ca, Tòa nhà, Thời gian, Địa điểm
  - Upcoming shifts (3-5 ca tiếp theo)
  - Quick links: Xem lịch, Đổi ca, Di chuyển cư dân

---

### SCR-050 — Security Guard View Schedule (Lịch Trực Của Tôi)
- **Route:** `/security/schedules`
- **JSP file:** `security/my-schedule.jsp`
- **Vai trò:** Security Guard
- **Mô tả:** Xem lịch trực được phân công theo ngày/tuần/tháng; lọc theo trạng thái; xem chi tiết từng ca
- **UI Components:**
  - View toggle: Danh sách / Lịch (calendar)
  - Filter: Ngày/Tuần/Tháng, Trạng thái (UPCOMING/ONGOING/COMPLETED/CANCELLED/CHANGED)
  - Schedule list: Ngày, Ca, Tòa nhà, Địa điểm, Giờ bắt đầu/kết thúc, Trạng thái
  - Status badges: UPCOMING (xanh), ONGOING (vàng đang chạy), COMPLETED (xám), CANCELLED (đỏ)
  - Click vào → Chi tiết ca + Button "Yêu cầu đổi ca" (chỉ hiện khi UPCOMING)
  - Empty state: "Bạn chưa được phân công ca trực nào"
- **API:** `GET /api/v1/security-guards/me/schedules`, `GET /api/v1/security-guards/me/schedules/{id}`
- **Spec:** `security_guard/view_schedule/SPEC.md`

---

### SCR-051 — Security Guard Submit Shift Exchange (Yêu Cầu Đổi Ca)
- **Route:** `/security/shift-exchanges/create?scheduleId={id}`
- **JSP file:** `security/shift-exchange-create.jsp`
- **Vai trò:** Security Guard
- **Mô tả:** Form gửi yêu cầu đổi ca từ ca UPCOMING được chọn. Chọn bảo vệ thay thế, nhập lý do.
- **UI Components:**
  - Readonly: Thông tin ca cần đổi (ngày, giờ, tòa nhà, địa điểm)
  - Search/Dropdown: Chọn bảo vệ thay thế (exclude bản thân; kiểm tra xung đột lịch real-time)
  - Textarea: Lý do (required)
  - Alert: Xung đột lịch của bảo vệ được chọn
  - Button: Gửi yêu cầu, Hủy
- **Validation:** Không tự chọn mình, target guard xung đột lịch, không có lý do
- **API:** `POST /api/v1/security-guards/me/shift-exchange-requests`
- **Spec:** `security_guard/exchange_schedule/SPEC.md`

---

### SCR-052 — Security Guard My Shift Exchange Requests (Lịch Sử Yêu Cầu Đổi Ca)
- **Route:** `/security/shift-exchanges`
- **JSP file:** `security/shift-exchange-list.jsp`
- **Vai trò:** Security Guard
- **Mô tả:** Xem danh sách các yêu cầu đổi ca đã gửi và trạng thái xử lý
- **UI Components:**
  - List: Ca cần đổi, Bảo vệ thay thế, Ngày gửi, Trạng thái (PENDING/APPROVED/REJECTED)
  - Trạng thái APPROVED: hiển thị ghi chú admin
  - Trạng thái REJECTED: hiển thị lý do từ chối
  - Empty state: "Chưa có yêu cầu đổi ca nào"
- **API:** `GET /api/v1/security-guards/me/shift-exchange-requests`
- **Spec:** `security_guard/exchange_schedule/SPEC.md`

---

### SCR-053 — Security Guard Resident Move Schedule (Lịch Di Chuyển Cư Dân)
- **Route:** `/security/move-schedules`
- **JSP file:** `security/move-schedule.jsp`
- **Vai trò:** Security Guard
- **Mô tả:** Xem danh sách lịch vào/ra (move-in/move-out) được phân công cho ca trực; xem chi tiết; cập nhật trạng thái.
- **UI Components:**
  - Filter: Ngày, Trạng thái (PENDING/IN_PROGRESS/COMPLETED/REJECTED/CANCELLED), Loại (MOVE_IN/MOVE_OUT)
  - List: Tên cư dân, Phone, Tòa nhà, Tầng, Số phòng, Loại, Ngày, Khung giờ, Trạng thái
  - Click vào → Chi tiết:
    - Tên, phone, địa chỉ căn hộ, loại di chuyển, thời gian
    - Mô tả đồ vật, Ghi chú admin
    - Dropdown cập nhật trạng thái: IN_PROGRESS / COMPLETED / REJECTED (+ lý do)
    - Button: Cập nhật
  - Empty state: "Không có lịch vào/ra nào trong ca này"
- **API:** `GET /api/v1/security/move-schedules/my-shift`, `GET /api/v1/security/move-schedules/{id}`, `PATCH .../status`
- **Spec:** `security_guard/resident_move/SPEC.md`

---

## 🔧 NHÓM 7: TECHNICIAN — Kỹ Thuật (2 màn hình)

---

### SCR-054 — Technician Dashboard (Trang Chủ Kỹ Thuật)
- **Route:** `/technician/dashboard`
- **JSP file:** `technician/dashboard.jsp`
- **Vai trò:** Technician
- **Mô tả:** Tổng quan: số yêu cầu đang xử lý, số yêu cầu chờ, yêu cầu hoàn thành hôm nay
- **UI Components:**
  - Stat cards: Đang xử lý, Chờ tiếp nhận, Hoàn thành hôm nay
  - Quick link: Xem danh sách yêu cầu

---

### SCR-055 — Technician My Repair Requests (Danh Sách Yêu Cầu Sửa Chữa)
- **Route:** `/technician/requests`
- **JSP file:** `technician/repair-request-list.jsp`
- **Vai trò:** Technician
- **Mô tả:** Xem danh sách yêu cầu sửa chữa/bảo trì được phân công; xem chi tiết; cập nhật trạng thái và ghi nhận kỹ thuật
- **UI Components:**
  - Filter: Trạng thái (PENDING/IN_PROGRESS/COMPLETED/CANCELLED)
  - List/Table: Mã YC, Phòng/Căn hộ, Mô tả ngắn, Trạng thái, Ngày nhận, Người giao
  - Click vào → Chi tiết yêu cầu:
    - Thông tin phòng/căn hộ
    - Mô tả chi tiết sự cố
    - Lịch sử xử lý (work history timeline): Trạng thái, Hành động kỹ thuật, Người cập nhật, Thời gian
    - Form cập nhật:
      - Dropdown: Trạng thái mới (IN_PROGRESS / COMPLETED)
      - Textarea: Mô tả hành động kỹ thuật (bắt buộc khi COMPLETED)
      - Button: Cập nhật
  - Validation: COMPLETED phải có `technicalAction`; đã COMPLETED không được cập nhật lại
- **API:** `GET /api/v1/technician/maintenance-requests`, `GET /api/v1/technician/maintenance-requests/{id}`, `PUT .../status`
- **Spec:** `technician/receive_request/SPEC.md`

---

## 🔄 NHÓM 8: SHARED — Dùng Chung (2 màn hình)

---

### SCR-056 — Error / Access Denied Page
- **Route:** `/error/403`, `/error/404`, `/error/500`
- **JSP file:** `error/error.jsp`
- **Vai trò:** Tất cả
- **Mô tả:** Trang lỗi chung: 403 Forbidden, 404 Not Found, 500 Server Error
- **UI Components:**
  - Icon lỗi theo loại
  - Thông báo lỗi thân thiện
  - Button: Quay lại trang trước / Về trang chủ

---

### SCR-057 — Logout Confirmation / Session Expired
- **Route:** `/logout`
- **JSP file:** `auth/session-expired.jsp` (hoặc redirect về login với flash message)
- **Vai trò:** Tất cả
- **Mô tả:** Xử lý đăng xuất và thông báo phiên hết hạn

---

## Bảng Tổng Hợp Cuối

| # | Màn hình | Route | Vai trò | Spec nguồn |
|---|---|---|---|---|
| SCR-001 | Login | `/login` | Public | login |
| SCR-002 | Two-Factor Auth | `/auth/2fa` | Admin | login |
| SCR-003 | Forgot Password | `/forgot-password` | Public | forgot_password |
| SCR-004 | Forgot Password Sent | `/forgot-password/sent` | Public | forgot_password |
| SCR-005 | Reset Password | `/reset-password` | Public | forgot_password |
| SCR-006 | Reset Password Success | `/reset-password/success` | Public | forgot_password |
| SCR-007 | Admin Dashboard | `/admin/dashboard` | Admin | — |
| SCR-008 | Staff List | `/admin/staff` | Admin | admin/staff_management |
| SCR-009 | Staff Detail/Edit | `/admin/staff/{id}` | Admin | admin/staff_management |
| SCR-010 | Staff Create Form | `/admin/staff/create` | Admin | admin/staff_management |
| SCR-011 | Building/Floor/Room Mgmt | `/admin/buildings` | Admin | admin/structure |
| SCR-012 | Admin Resident List | `/admin/residents` | Admin | admin/resident |
| SCR-013 | Admin Resident Detail | `/admin/residents/{id}` | Admin | admin/resident |
| SCR-014 | Admin Resident Form | `/admin/residents/create` | Admin | admin/resident |
| SCR-015 | Admin Notification List | `/admin/notifications` | Admin | admin/notification |
| SCR-016 | Admin Create Notification | `/admin/notifications/create` | Admin | admin/notification |
| SCR-017 | Admin Resident Request List | `/admin/resident-requests` | Admin | admin/resident_request |
| SCR-018 | Admin Resident Request Detail | `/admin/resident-requests/{id}` | Admin | admin/resident_request |
| SCR-019 | Admin Security Schedule | `/admin/security-schedules` | Admin | admin/security_schedule |
| SCR-020 | Admin Shift Change Request Mgmt | `/admin/shift-change-requests` | Admin | admin/transfer_request_security |
| SCR-021 | Admin Operational Data | `/admin/operational-data` | Admin | admin/update_operationdata |
| SCR-022 | Admin Profile | `/admin/profile` | Admin | — |
| SCR-023 | Admin Assign BQL | (modal trong SCR-009 hoặc SCR-011) | Admin | management specs |
| SCR-025 | BQL Dashboard | `/management/dashboard` | BQL | — |
| SCR-026 | BQL Building Overview | `/management/my-building` | BQL | management/view_manage_building |
| SCR-027 | BQL Floor/Room Mgmt | `/management/floors-rooms` | BQL | management/view_manage_building |
| SCR-028 | BQL Resident List | `/management/residents` | BQL | management/resident_management |
| SCR-029 | BQL Resident Detail | `/management/residents/{id}` | BQL | management/resident_management |
| SCR-030 | BQL Resident Form | `/management/residents/create` | BQL | management/resident_management |
| SCR-031 | BQL Notification List | `/management/notifications` | BQL | management/notification_management |
| SCR-032 | BQL Create Notification | `/management/notifications/create` | BQL | management/notification_management |
| SCR-033 | BQL Resident Request List | `/management/resident-requests` | BQL | management/resident_request_management |
| SCR-034 | BQL Resident Request Detail | `/management/resident-requests/{id}` | BQL | management/resident_request_management |
| SCR-035 | BQL Operational Data | `/management/operational-data` | BQL | admin/update_operationdata |
| SCR-036 | Finance Dashboard | `/finance/dashboard` | Finance | — |
| SCR-037 | Invoice Management | `/finance/invoices` | Finance | finance/monthly_invoice |
| SCR-038 | Debt List | `/finance/debts` | Finance | finance/debt_apartment |
| SCR-039 | Debt Detail | `/finance/debts/{id}` | Finance | finance/debt_apartment |
| SCR-040 | Resident Dashboard | `/resident/dashboard` | Resident | — |
| SCR-041 | Resident Fee List | `/resident/fees` | Resident | resident/view_fees |
| SCR-042 | Resident Fee Detail | `/resident/fees/{id}` | Resident | resident/view_fees |
| SCR-043 | Resident Payment History | `/resident/payments` | Resident | resident/history_payment |
| SCR-044 | Resident Notifications | `/resident/notifications` | Resident | resident/receive_notification |
| SCR-045 | Notification Detail | `/resident/notifications/{id}` | Resident | resident/receive_notification |
| SCR-046 | Submit Request | `/resident/requests/create` | Resident | resident/request |
| SCR-047 | My Requests | `/resident/requests` | Resident | resident/view_request |
| SCR-048 | Update Profile | `/resident/profile` | Resident | resident/update_information |
| SCR-049 | Security Dashboard | `/security/dashboard` | Security Guard | — |
| SCR-050 | View My Schedule | `/security/schedules` | Security Guard | security_guard/view_schedule |
| SCR-051 | Submit Shift Exchange | `/security/shift-exchanges/create` | Security Guard | security_guard/exchange_schedule |
| SCR-052 | My Shift Exchange Requests | `/security/shift-exchanges` | Security Guard | security_guard/exchange_schedule |
| SCR-053 | Move Schedule | `/security/move-schedules` | Security Guard | security_guard/resident_move |
| SCR-054 | Technician Dashboard | `/technician/dashboard` | Technician | — |
| SCR-055 | My Repair Requests | `/technician/requests` | Technician | technician/receive_request |
| SCR-056 | Error Page | `/error/*` | All | — |
| SCR-057 | Logout/Session Expired | `/logout` | All | — |
