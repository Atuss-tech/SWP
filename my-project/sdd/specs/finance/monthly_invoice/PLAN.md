# PLAN.md

## 1. Thiết kế tổng quan

Feature `Monthly Apartment Invoice Management` cung cấp quy trình tạo, quản lý và theo dõi hoá đơn hàng tháng cho từng căn hộ. Mục tiêu là đảm bảo:

- Tổng hoá đơn được tính tự động trong backend
- Mỗi hoá đơn chỉ thuộc về một căn hộ và một kỳ thanh toán
- Hoá đơn đã thanh toán không thể sửa bởi Financial Manager thông thường
- Người cư dân chỉ được xem hoá đơn của căn hộ mình
- Mọi thay đổi đều được ghi audit log

## 2. Luồng dữ liệu (Data Flow)

1. Financial Manager gửi yêu cầu tạo hoá đơn tới `POST /api/v1/apartment-invoices`.
2. Backend xác thực token và quyền hạn người dùng.
3. Backend kiểm tra dữ liệu bắt buộc: `apartmentId`, `billingMonth`, các khoản phí không âm.
4. Backend tính `totalAmount = electricityFee + waterFee + serviceFee + repairFee + roomFee + otherCharges`.
5. Backend tạo hoá đơn với trạng thái ban đầu `UNPAID` và `paidAmount = 0`, `remainingAmount = totalAmount`.
6. Backend ghi audit log cho hành động tạo hoá đơn.
7. Người dùng có thể dùng `GET /api/v1/apartment-invoices` để tìm kiếm/lọc hoá đơn.
8. Resident truy vấn `GET /api/v1/apartment-invoices?apartmentId=<own>` để xem hoá đơn của mình.
9. Khi hoá đơn được thanh toán, trạng thái thay đổi và hoá đơn khóa chỉnh sửa nếu đã `PAID`.

## 3. Thiết kế API và nghiệp vụ

### 3.1. API chính

- `POST /api/v1/apartment-invoices` — tạo hoá đơn mới
- `GET /api/v1/apartment-invoices` — tìm kiếm hoá đơn với filter và pagination
- `GET /api/v1/apartment-invoices/{id}` — lấy chi tiết hoá đơn
- `PUT /api/v1/apartment-invoices/{id}` — cập nhật hoá đơn chưa `PAID`
- `POST /api/v1/apartment-invoices/{id}/close` — đóng hoá đơn khi thanh toán xong
- `DELETE /api/v1/apartment-invoices/{id}` — xóa hoá đơn nếu cho phép

### 3.2. Phân quyền

- Admin: xem toàn bộ hoá đơn, quản lý permissions, override khi cần
- Financial Manager: tạo và chỉnh sửa hoá đơn chưa thanh toán, tìm kiếm hoá đơn
- Resident: chỉ xem hoá đơn căn hộ của mình
- System Auditor: xem log, kiểm tra hoạt động tài chính

### 3.3. Kiểm tra dữ liệu

- `apartmentId` phải tồn tại và thuộc phạm vi quản lý của người dùng
- `billingMonth` phải đúng định dạng `YYYY-MM`
- Các khoản phí không được âm
- Backend tính `totalAmount`; frontend không gửi `totalAmount`
- Không cho phép sửa hoá đơn đã `PAID` khi user không có quyền cao

## 4. Workflow hoá đơn

- Financial Manager tạo hoá đơn mới => trạng thái `UNPAID`
- Financial Manager có thể cập nhật hoá đơn nếu `status != PAID`
- Hoá đơn được đóng / đánh dấu `PAID` khi thanh toán hoàn tất
- Hoá đơn `PAID` sẽ khóa các trường phí quan trọng
- Resident chỉ được xem hoá đơn của căn hộ mình
- Audit log lưu lại create/update/delete/close và metadata biến đổi

## 5. Audit và kiểm soát rủi ro

### 5.1. Rủi ro chính

- Hoá đơn bị tạo sai do tự nhập số liệu
- Hoá đơn trùng cùng apartment + billingMonth gây duplicate receivable
- Hoá đơn đã thanh toán bị sửa không kiểm soát
- Resident xem hoá đơn không phải căn hộ của mình
- Thiếu audit trail cho thao tác tài chính
- Tổng tiền tính sai do frontend gửi `totalAmount`

### 5.2. Biện pháp giảm thiểu

- Xác thực `apartmentId` và `billingMonth`
- Kiểm tra mọi khoản phí `>= 0`
- Tính `totalAmount` trên backend
- Kiểm tra duplicate invoice cùng `apartmentId` và `billingMonth`
- Khóa chỉnh sửa hoá đơn khi trạng thái `PAID`
- Phân quyền chặt chẽ giữa Financial Manager, Admin và Resident
- Ghi audit log đầy đủ cho create/update/delete/close

## 6. Giới hạn và giả định

- Mỗi tháng mỗi căn hộ chỉ có một hoá đơn tiêu chuẩn
- Hoá đơn thanh toán một lần; hỗ trợ partial payment hoặc chuyển trạng thái `PARTIALLY_PAID` có thể được mở rộng sau
- Các khoản phí khác ngoài electricity/water/service/repair/room là tuỳ chọn và cần có tên rõ ràng nếu thiết kế sau này mở rộng
- Tính năng thanh toán, thông báo và xuất hoá đơn nằm ngoài phạm vi
- Các giá trị tiền tệ dùng decimal hoặc đơn vị nhỏ để tránh sai số
