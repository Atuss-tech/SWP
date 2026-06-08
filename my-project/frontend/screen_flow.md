# ĐẶC TẢ CHI TIẾT SCREEN FLOW TỪ CÁC BIỂU ĐỒ

Tài liệu này mô tả chi tiết các luồng màn hình (Screen Flow) dựa hoàn toàn vào dữ liệu hình ảnh được cung cấp, không thêm bớt thông tin ngoài. Các luồng được tổng hợp và đối chiếu giữa hai phiên bản ngôn ngữ (Tiếng Việt và Tiếng Anh) có trong các hình ảnh.

---

## 1. Luồng Màn Hình Quản Trị Viên (Admin Screens Flow)
*(Dựa trên hình ảnh "Admin Screens Flow" và "Luồng màn hình quản trị viên")*

**Luồng khởi đầu:** Trang chủ (Home Page) ➔ Đăng nhập (Login) ➔ Admin Dashboard

Từ **Admin Dashboard**, hệ thống phân nhánh ra các phân hệ sau:

* **Quản lý tòa nhà (Building Management)**
    * ➔ Danh sách tòa nhà (Building List)
        * ➔ Danh sách tầng (Floor List)
            * ➔ Danh sách căn hộ (Apartment List)
* **Cấu hình hệ thống (System Configuration)**
    * ➔ Cài đặt thông báo (Notification Settings)
    * ➔ Cài đặt email (Email Settings)
    * ➔ Nhật ký kiểm tra (Audit Logs)
* **Quản lý người dùng (User Management)**
    * ➔ Danh sách người dùng (User List)
        * Nhánh 1: ➔ Thêm người dùng (Cửa sổ bật lên) / Add User (Modal)
        * Nhánh 2: ➔ Chi tiết người dùng (User Detail)
            * ➔ Chỉnh sửa người dùng (Edit User)
            * ➔ Vô hiệu hóa người dùng (Deactivate User)
        * Nhánh 3: ➔ Tìm kiếm người dùng (Search User)
            * ➔ Đặt lại mật khẩu (Reset Password)
* **Quản lý vai trò (Role Management)**
    * Nhánh 1: ➔ Quyền hạn (Permission Matrix)
    * Nhánh 2: ➔ Danh sách vai trò (Role List)
        * ➔ Tạo vai trò (Create Role)
        * ➔ Chỉnh sửa quyền (Edit Permission)
        * ➔ Xóa quyền (Delete Role)

---

## 2. Luồng Màn Hình Ban Quản Lý (Management Board Screens Flow)
*(Dựa trên hình ảnh "Luồng màn hình Ban Quản Lý" và "Management Board Screens Flow")*

**Luồng khởi đầu:** Trang chủ (Home Page) ➔ Đăng nhập (Login) ➔ Admin Dashboard

Từ **Admin Dashboard**, hệ thống phân nhánh ra các phân hệ sau (Lưu ý: Không có tính năng "Quản lý vai trò" như tài khoản Admin):

* **Quản lý tòa nhà (Building Management)**
    * ➔ Danh sách tòa nhà (Building List)
        * ➔ Danh sách tầng (Floor List)
            * ➔ Danh sách căn hộ (Apartment List)
* **Cấu hình hệ thống (System Configuration)**
    * ➔ Cài đặt thông báo (Notification Settings)
    * ➔ Cài đặt email (Email Settings)
    * ➔ Nhật ký kiểm tra (Audit Logs)
* **Quản lý người dùng (User Management)**
    * ➔ Danh sách người dùng (User List)
        * Nhánh 1: ➔ Thêm người dùng (Cửa sổ bật lên) / Add User (Modal)
        * Nhánh 2: ➔ Chi tiết người dùng (User Detail)
            * ➔ Chỉnh sửa người dùng (Edit User)
            * ➔ Vô hiệu hóa người dùng (Deactivate User)
        * Nhánh 3: ➔ Tìm kiếm người dùng (Search User)
            * ➔ Đặt lại mật khẩu (Reset Password)

---

## 3. Luồng Màn Hình Quản Lý Tài Chính (Financial Management Screens Flow)
*(Dựa trên hình ảnh "Luồng màn hình quản lý tài chính" và "Financial Management Screens Flow")*

**Luồng khởi đầu:** Trang chủ (Home Page) ➔ Đăng nhập (Login) ➔ Finance Dashboard

Từ **Finance Dashboard**, hệ thống phân nhánh ra các phân hệ sau:

* **Thông báo (Notification)**
    * ➔ Gửi thông báo tới BQL (Send Notification To MB)
        * ➔ Thông báo nợ quá hạn (Overdue Debt Notice)
    * *Lưu ý đầu vào phụ:* Có một luồng từ "Nhận yêu cầu từ BQL" (Receive Request From MB) chỉ trực tiếp đến "Gửi thông báo tới BQL" (Send Notification To MB).
* **Quản lý Thanh toán** *(Trong bản tiếng Anh là Payment Management, bản tiếng Việt ghi lặp lại là Finance Dashboard)*
    * ➔ Danh sách giao dịch (Transaction List)
        * ➔ Xác nhận thanh toán (Payment Confirmation)
        * ➔ Cập nhật trạng thái (Update Status)
        * ➔ Print Receipt *(Hiển thị tiếng Anh trong cả hai phiên bản)*
* **Quản lý hóa đơn (Manage Invoices)**
    * ➔ Danh sách hóa đơn (Invoice List)
        * Hành động "Create": ➔ Tạo hóa đơn hàng tháng (Create Monthly Invoice)
        * Hành động "View Detail": ➔ Xem hóa đơn (View Invoice)
            * Hành động "Adjust": ➔ Điều chỉnh hóa đơn (Adjust Invoice)
* **Quản lý nợ (Debt Management)**
    * ➔ Danh sách nợ (Debt List)
        * Hành động "View Debt": ➔ Xem chi tiết nợ (View Debt Detail)
        * Hành động "Track Overdue": ➔ Theo dõi các khoản nợ quá hạn (Track Overdue Debts)
        * Hành động "Send Reminder": ➔ Gửi lời nhắc nợ (Send Debt Reminders)

---

## 4. Luồng Màn Hình Dành Cho Chủ Căn Hộ (Apartment Owner Screens Flow)
*(Dựa trên hình ảnh "Luồng Màn hình dành cho chủ căn hộ" và "Apartment Owner Screens Flow")*

**Luồng khởi đầu:** Trang chủ (Home Page) ➔ Đăng nhập (Login) ➔ Apartment Owner Dashboard

Từ **Apartment Owner Dashboard**, hệ thống phân nhánh ra các phân hệ sau:

* **Quản lý thông báo (Manage Notifications)**
    * ➔ Danh sách thông báo (Notification List)
    * ➔ Chi tiết thông báo (Notification Detail)
* **Quản lý yêu cầu (Manage Requests)**
    * Nhánh 1: ➔ Tạo yêu cầu (Create Request)
    * Nhánh 2: ➔ Theo dõi trạng thái yêu cầu (Track Request Status)
    * Nhánh 3: ➔ Yêu cầu chi tiết (Request Detail)
        * ➔ Yêu cầu cập nhật (Update Request)
        * ➔ Hủy yêu cầu (Cancel Request)
* **Apartment Information** *(Hiển thị tiếng Anh trong cả hai phiên bản)*
    * ➔ Add Members
    * ➔ Delete Members
* **Quản lý thông tin cá nhân (Personal Information Management)**
    * ➔ Xem thông tin cá nhân (View Personal Information)
    * ➔ Cập nhật thông tin cá nhân (Update Personal Information)
    * ➔ Thay đổi mật khẩu (Change Password)
* **Quản lý hóa đơn và thanh toán (Invoice & Payment Management)**
    * ➔ Xem hóa đơn (View Invoice)
    * ➔ Thanh toán hóa đơn (Pay Bills)
    * ➔ Lịch sử thanh toán (Payment History)

---

## 5. Luồng Màn Hình Kỹ Thuật Viên (Technician Screens Flow)
*(Dựa trên hình ảnh "Technician Screens Flow")*

**Luồng khởi đầu:** Home Page ➔ Login ➔ Technician Dashboard

Từ **Technician Dashboard**, hệ thống phân nhánh ra các phân hệ sau:

* ➔ **Receive Notifications**
* ➔ **Job Status**
* ➔ **Technical Work Management**
    * ➔ Task List
    * ➔ Job Detail
    * ➔ Update Job Status
* ➔ **Scheduled Maintenance Management**
    * ➔ Maintenance Schedule
    * ➔ Update Maintenance Results

---

## 6. Luồng Màn Hình Bảo Vệ (Security Screens Flow)
*(Dựa trên hình ảnh "Security Screens Flow")*

**Luồng khởi đầu:** Home Page ➔ Login ➔ Security Dashboard

Từ **Security Dashboard**, hệ thống phân nhánh ra các phân hệ sau:

* ➔ **Receive Notifications**
* ➔ **Assigned Requests**
    * ➔ View Request
    * ➔ Update Request Status
* ➔ **Shift Management**
    * ➔ View Shift
    * ➔ Confirm Shift
    * ➔ Report Absence
    * ➔ Change Shift