# PLAN.md

## 1. Thiết kế tổng quan

Feature này cho phép Admin và Building Management Board cập nhật dữ liệu vận hành hàng tháng cho mỗi tòa nhà/apartment, gồm:

- Điện (ELECTRICITY)
- Nước (WATER)
- Phí dịch vụ (SERVICE)
- Chi phí sửa chữa (REPAIR)

Dữ liệu phải được lưu theo trạng thái và phân quyền rõ ràng:

- `DRAFT`: dữ liệu mới hoặc đang sửa
- `PENDING_REVIEW`: dữ liệu đã sẵn sàng cho Accountant xem
- `CONFIRMED`: dữ liệu đã xác nhận, không cho sửa trực tiếp
- `REJECTED`: dữ liệu bị từ chối cần chỉnh sửa lại

Truy cập và xác thực `buildingId` được thực hiện dựa trên quyền và tòa nhà được gán cho người dùng, không tin vào giá trị `buildingId` từ frontend đối với Building Management Board.

## 2. Luồng dữ liệu (Data Flow)

1. Người dùng gửi yêu cầu qua API `/api/v1/operational-data`.
2. Hệ thống xác thực token và xác định vai trò người dùng.
3. Nếu người dùng là Building Management Board:
   - Lấy `buildingId` gán trong profile của họ.
   - Bỏ qua hoặc kiểm tra `buildingId` do frontend gửi.
4. Nếu người dùng là Admin:
   - Cho phép `buildingId` bất kỳ.
5. Thực hiện xác thực đầu vào theo `type`:
   - ELECTRICITY/WATER: cần `previousIndex`, `currentIndex`, và `currentIndex >= previousIndex`.
   - SERVICE/REPAIR: cần `amount > 0`.
6. Kiểm tra trùng lặp dữ liệu theo tổ hợp `buildingId`, `apartmentId`, `billingMonth`, `type`.
7. Tính toán tiêu thụ và phí nếu là ELECTRICITY/WATER.
8. Lưu bản ghi với trạng thái mặc định là `DRAFT` hoặc `PENDING_REVIEW`.
9. Ghi audit log cho hành động tạo, cập nhật, hoặc thay đổi trạng thái.
10. Accountant truy vấn dữ liệu, duyệt và xác nhận/reject.

## 3. Thiết kế API và nghiệp vụ

### 3.1. API chính

- `POST /api/v1/operational-data` — tạo mới dữ liệu vận hành
- `PUT /api/v1/operational-data/{id}` — cập nhật dữ liệu chưa xác nhận
- `GET /api/v1/operational-data` — lấy danh sách dữ liệu theo quyền
- `GET /api/v1/operational-data/{id}` — lấy chi tiết dữ liệu
- `POST /api/v1/operational-data/{id}/confirm` — Accountant xác nhận
- `POST /api/v1/operational-data/{id}/reject` — Accountant từ chối với lý do

### 3.2. Phân quyền

- Admin: toàn quyền CRUD dữ liệu cho mọi tòa nhà
- Building Management Board: tạo/cập nhật/đọc dữ liệu chỉ cho tòa nhà được gán
- Accountant: xem, review, confirm/reject; không tạo/cập nhật raw operational data trực tiếp
- Resident: không có quyền với feature này

### 3.3. Kiểm tra dữ liệu

- `billingMonth` phải đúng định dạng `YYYY-MM`
- `currentIndex >= previousIndex` đối với điện/nước
- `amount > 0` đối với service/repair
- Không trùng bản ghi cùng `buildingId`, `apartmentId`, `billingMonth`, `type`
- `buildingId` của Building Management Board phải đến từ account assignment
- Xác thực role trước khi thực hiện hành động

## 4. Luồng xác nhận và workflow

- Building Management Board/ Admin tạo dữ liệu, lưu trạng thái `DRAFT` hoặc `PENDING_REVIEW`.
- Người dùng có thể gửi dữ liệu sang `PENDING_REVIEW` để Accountant kiểm tra.
- Accountant xem và xác nhận sang `CONFIRMED` nếu đúng.
- Nếu sai, Accountant reject về `REJECTED` với lý do.
- Dữ liệu `REJECTED` có thể được chỉnh sửa lại bởi Building Management Board hoặc Admin.
- Dữ liệu `CONFIRMED` không được phép sửa trực tiếp; chỉ có Admin thực hiện correction workflow hoặc tạo bản ghi điều chỉnh.

## 5. Thiết kế audit

Mọi thao tác cần ghi log:

- Tạo bản ghi: CREATE_OPERATION_DATA
- Cập nhật bản ghi: UPDATE_OPERATION_DATA
- Xóa bản ghi: DELETE_OPERATION_DATA
- Chuyển trạng thái: CONFIRM_OPERATION_DATA, REJECT_OPERATION_DATA
- Sửa sau khi reject/correction: CORRECT_OPERATION_DATA

Thông tin audit log cần bao gồm:

- userId, userRole, action, objectId, buildingId, apartmentId, billingMonth, type, timestamp, oldValue, newValue, reason

## 6. Đánh giá rủi ro

### 6.1. Rủi ro chính

1. Dữ liệu vận hành nhập sai khiến tính phí sai
2. Người dùng Building Management Board truy cập hoặc cập nhật dữ liệu tòa nhà khác
3. Dữ liệu trùng lặp gây duplicate invoice/revenue
4. Dữ liệu đã xác nhận bị sửa không kiểm soát
5. Thiếu audit trail cho các thay đổi quan trọng
6. Giá trị tiền tệ và index không được validate đúng

### 6.2. Biện pháp giảm thiểu

- Xác thực `buildingId` dựa trên assignment, không tin theo frontend.
- Ràng buộc `currentIndex >= previousIndex` và `amount > 0`.
- Kiểm tra duplicate trước khi tạo mới.
- Trạng thái `CONFIRMED` khóa chỉnh sửa trực tiếp.
- Ghi audit log đầy đủ cho mọi action.
- Phân quyền rõ ràng: Admin/Management/Accountant cách biệt.
- Định dạng `billingMonth` chính xác để tránh sai kỳ tính toán.

## 7. Giới hạn và giả định

- Mỗi Building Management Board chỉ quản lý một tòa nhà.
- Accountant không được tạo raw operational data.
- Quy trình billing và hoá đơn sẽ được thực hiện ở features khác.
- Phần xử lý resident dispute, thanh toán, và e-invoice không bao gồm.
- Tiền dùng kiểu thập phân, không dùng float.
- API chỉ xử lý 4 loại dữ liệu: ELECTRICITY, WATER, SERVICE, REPAIR.
