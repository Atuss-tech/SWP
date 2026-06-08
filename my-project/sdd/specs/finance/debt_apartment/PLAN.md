# PLAN.md

## 1. Thiết kế tổng quan

Feature `Apartment Debt Management` cung cấp khả năng theo dõi nợ căn hộ dựa trên dữ liệu hóa đơn, xác định nợ quá hạn và ghi nhận thanh toán một cách tự động.

Mục tiêu:
- Tự động tính nợ từ invoice data
- Hiển thị tổng nợ và nợ quá hạn theo căn hộ
- Hỗ trợ ghi nhận thanh toán một phần và thanh toán đầy đủ
- Khóa ghi nhận thanh toán khi nợ đã thanh toán hết
- Cho phép resident chỉ xem dữ liệu nợ căn hộ của mình
- Ghi audit trail cho mọi hoạt động thanh toán

## 2. Luồng dữ liệu (Data Flow)

1. Người dùng mở trang quản lý nợ căn hộ.
2. Backend xác thực role và phạm vi truy cập.
3. Backend truy xuất các hóa đơn liên quan đến apartment từ invoice service hoặc bảng invoices.
4. Backend tính toán `remainingAmount = totalAmount - paidAmount` cho từng hóa đơn.
5. Backend xác định `OVERDUE` nếu `remainingAmount > 0` và `dueDate < today`.
6. Backend tổng hợp:
   - `totalDebt`: tổng `remainingAmount` của tất cả invoice chưa CLEARED
   - `overdueDebt`: tổng `remainingAmount` của invoice quá hạn
   - `unpaidInvoiceCount`, `overdueInvoiceCount`
7. Backend trả về danh sách debt summary theo filter và pagination.
8. Với detail view, backend trả về chi tiết các invoice chưa thanh toán và trạng thái mỗi invoice.
9. Khi Financial Manager ghi nhận thanh toán `POST /api/v1/apartment-debts/{invoiceId}/payments`:
   - Validate payment amount không vượt quá `remainingAmount`
   - Tạo payment record và cập nhật `paidAmount`
   - Cập nhật `remainingAmount`
   - Cập nhật invoice status:
     - `PAID` nếu `remainingAmount == 0`
     - `PARTIALLY_PAID` nếu `remainingAmount > 0`
   - Cập nhật debt summary và trạng thái nợ
   - Ghi audit log

## 3. Thiết kế API và nghiệp vụ

### 3.1. API chính

- `GET /api/v1/apartment-debts` — lấy danh sách nợ căn hộ với filter và pagination
- `GET /api/v1/apartment-debts/{apartmentId}` — lấy chi tiết nợ của một căn hộ
- `POST /api/v1/apartment-debts/{invoiceId}/payments` — ghi nhận thanh toán cho hóa đơn cụ thể

### 3.2. Phân quyền

- Admin: xem toàn bộ dữ liệu nợ, xem audit logs, override khi cần
- Financial Manager: xem và ghi nhận thanh toán trong phạm vi quản lý
- Resident: chỉ xem nợ và invoice của căn hộ mình
- Auditor: xem log, kiểm tra dữ liệu nợ và thanh toán

### 3.3. Logic nghiệp vụ

- Debt chỉ được tính từ invoice data, không tạo hoặc chỉnh sửa thủ công
- Debt tồn tại nếu còn `remainingAmount > 0`
- Invoice quá hạn khi `remainingAmount > 0` và `dueDate` đã qua
- Payment không được vượt quá `remainingAmount`
- Khóa ghi nhận thanh toán khi invoice đã `PAID` nếu không có quyền Admin
- Tính `totalDebt` và `overdueDebt` tự động từ hóa đơn

## 4. Kiểm tra đặc tả và validation

- `billingMonth` đúng định dạng `YYYY-MM` khi lọc
- `paymentAmount > 0`
- `paymentAmount <= remainingAmount`
- `invoiceId` phải tồn tại và thuộc phạm vi để ghi nhận thanh toán
- Resident chỉ được xem nợ căn hộ của mình
- Search filter gồm `apartmentId`, `residentId`, `billingMonth`, `status`

## 5. Đánh giá rủi ro

### 5.1. Rủi ro chính

- Thanh toán vượt quá nợ còn lại gây sai số tài chính
- Invoice chưa thanh toán hoặc quá hạn bị tính sai do dữ liệu không được cập nhật
- Resident xem dữ liệu nợ không thuộc căn hộ của mình
- Thiếu audit trail khi ghi nhận thanh toán
- Truy vấn nợ chậm, không hỗ trợ pagination
- Cập nhật thanh toán đồng thời gây race condition và sai số `remainingAmount`

### 5.2. Biện pháp giảm thiểu

- Validate payment atomic và không cho phép `paymentAmount > remainingAmount`
- Tính trạng thái overdue dựa vào `dueDate` và `remainingAmount`
- Giới hạn quyền truy cập bằng apartment assignment
- Ghi audit log cho mỗi lần ghi nhận thanh toán
- Hỗ trợ pagination cho danh sách nợ
- Xử lý transaction/lock khi cập nhật `paidAmount` để tránh race condition

## 6. Giới hạn và giả định

- Debt được tính từ hóa đơn hiện tại, không bao gồm hóa đơn bị hủy hoặc chưa phát sinh
- Resident không tự ghi nhận thanh toán qua feature này
- Không xử lý hoàn tiền, hủy giao dịch, hoặc reversal trong giai đoạn này
- Không hỗ trợ reminder tự động, penalty, hay dashboard phân tích nợ
- Payment method chỉ là metadata và không tích hợp cổng thanh toán trong phase này
- Dữ liệu tiền dùng decimal hoặc đơn vị nhỏ để tránh sai số
