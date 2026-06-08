# PLAN: Thiết kế tính năng "Resident Views Payment History"

## Mục tiêu
- Cho phép Resident xem lịch sử thanh toán của chính họ một cách minh bạch.
- Trả về chỉ các bản ghi thanh toán liên quan đến resident đang đăng nhập.
- Hỗ trợ pagination, filter theo tháng/năm/status, và detail từng transaction.
- Bảo vệ quyền truy cập dữ liệu thanh toán và tuân thủ các ràng buộc bảo mật.
- Đồng bộ nội dung với feature `view_fees` về kiểu API, security, và response structure.

## Thiết kế tổng quan

- Frontend resident-facing: payment history list page và payment history detail page.
- Backend API:
  - `GET /api/v1/resident/payments/history` — danh sách payment history.
  - `GET /api/v1/resident/payments/history/{paymentId}` — chi tiết payment record.
- Backend xác thực JWT và role `RESIDENT`, lấy `residentId`/`authorizedApartmentIds` từ token.
- Backend luôn lọc danh sách theo resident owner; detail chỉ trả khi payment record thuộc resident.
- List API hỗ trợ pagination (`page`, `size`), filters (`month`, `year`, `status`, `feeType`), và sort mặc định `paymentDate DESC`.
- Payment statuses chuẩn: `PAID`, `UNPAID`, `PENDING`, `FAILED`, `REFUNDED`.
- Detail API trả đầy đủ thông tin transaction hiện có, nhưng không hiển thị dữ liệu nhạy cảm như số thẻ đầy đủ.

## Luồng dữ liệu (Data Flow)

1. Resident mở màn hình payment history.
2. Frontend gọi `GET /api/v1/resident/payments/history` với token và optional filters.
3. Backend xác thực token → lấy residentId.
4. Backend query payment records với residentId và các filter/search, áp dụng pagination.
5. Backend trả list items gồm thông tin tóm tắt và pagination metadata.
6. Resident chọn một payment record để xem chi tiết.
7. Frontend gọi `GET /api/v1/resident/payments/history/{paymentId}`.
8. Backend xác thực ownership, load record, map status resident-facing, và trả response.
9. Nếu record không tồn tại hoặc không thuộc resident, backend trả lỗi chuẩn.

## API tóm tắt
- `GET /api/v1/resident/payments/history` — payment history list
- `GET /api/v1/resident/payments/history/{paymentId}` — payment detail

## Ràng buộc kỹ thuật quan trọng
- Auth: token bắt buộc; role phải là `RESIDENT`.
- Ownership: backend xác thực resident ownership qua `residentId` hoặc `authorizedApartmentIds`.
- Pagination: default `page=1`, `size=10`; supported range `1..100`.
- Sort default: `paymentDate DESC`.
- Supported filters: `month`, `year`, `status`, `feeType`, `apartmentId` nếu resident có nhiều apartment.
- Response time: p95 < 500ms.
- Rate limit: 100 requests/phút/user.
- Security: parameterized queries; tránh N+1 queries; không leak dữ liệu sensitive.
- Recommended indexes: `residentId`, `apartmentId`, `paymentDate`, `status`, `feeType`, `transactionCode`.
- Payment detail trả field cần thiết và chỉ thông tin xác thực cho resident.
- Error codes: `UNAUTHORIZED`, `FORBIDDEN_PAYMENT_HISTORY_ACCESS`, `PAYMENT_HISTORY_NOT_FOUND`, `INVALID_FILTER_VALUE`.
- Response structure phải nhất quán với `view_fees` và `request` feature.

## Đánh giá rủi ro & Giảm thiểu

- Rủi ro: Resident xem lịch sử thanh toán của người khác.
  - Giảm thiểu: ownership check server-side và filter theo residentId.
- Rủi ro: xuất dữ liệu sensitive như số thẻ, tài khoản.
  - Giảm thiểu: chỉ hiển thị `paymentMethod`, `transactionCode`, `paymentDate` và thông tin cần thiết.
- Rủi ro: dữ liệu lớn gây response chậm.
  - Giảm thiểu: pagination, limit page size, và chỉ query các cột cần thiết.
- Rủi ro: filter tháng/năm không hợp lệ.
  - Giảm thiểu: validate query params và trả `INVALID_FILTER_VALUE` khi sai.
- Rủi ro: response inconsistent với `view_fees`.
  - Giảm thiểu: sử dụng cùng định dạng `success/data/error`, status mapping và pagination metadata.

## Quyết định kiến trúc / Open issues
- Quyết định: sử dụng endpoint resident-prefixed để rõ ràng `resident` scope và tương tự `view_fees`.
- Quyết định: danh sách chỉ filter bằng `month`, `year`, `status`, `feeType`, `apartmentId`.
- Quyết định: API trả `transactionCode` nếu tồn tại, không bắt buộc.
- Open: Có cần export PDF/Excel không? Hiện out-of-scope.
- Open: Có cần hiển thị refund details riêng không? Hiện chỉ trả status `REFUNDED`.

---
Tham khảo `view_fees/PLAN.md` và `view_fees/TASKS.md` để bảo đảm phong cách và cấu trúc tài liệu nhất quán.