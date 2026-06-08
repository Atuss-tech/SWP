# PLAN: Thiết kế tính năng "Resident Views Monthly Fees"

## Mục tiêu
- Cho phép Resident xem các khoản phí hàng tháng của căn hộ họ được phép truy cập.
- Chỉ trả về dữ liệu fee thuộc căn hộ được liên kết với resident hiện đăng nhập.
- Hỗ trợ list, pagination, filter theo tháng/năm/trạng thái/căn hộ, và detail từng tháng.
- Đảm bảo dữ liệu tài chính được bảo mật, không leak sang người dùng khác.

## Thiết kế tổng quan

- Frontend resident-facing: monthly fee list page và monthly fee detail page.
- Backend API:
  - `GET /api/v1/resident/monthly-fees` — list monthly fee records.
  - `GET /api/v1/resident/monthly-fees/{monthlyFeeId}` — request detail.
- Auth: Xác thực JWT và role `RESIDENT`.
- Backend xác định `residentId` từ token, lấy danh sách `authorizedApartmentIds`.
- List API query theo `residentId`/`apartmentId` filter, sort mặc định `year DESC, month DESC`, pagination default `page=0, size=10`.
- Support filter `month`, `year`, `status`, `apartmentId` và search bằng `requestCode`/`title` nếu cần mở rộng.
- Detail API kiểm tra ownership trước khi trả fee và fee items.
- Tính toán backend: `remainingAmount = totalAmount - paidAmount`, `status` theo rules `UNPAID`, `PARTIALLY_PAID`, `PAID`, `OVERDUE`.
- Map status kỹ thuật sang resident-facing display status.
- Trả lỗi mặc định `UNAUTHORIZED`, `FORBIDDEN_APARTMENT_FEE_ACCESS`, `MONTHLY_FEE_NOT_FOUND`, `INVALID_MONTH`, `INVALID_YEAR`.

## Luồng dữ liệu (Data Flow)

1. Resident mở Monthly Fees.
2. Frontend gọi `GET /api/v1/resident/monthly-fees` với token và query params filter/pagination.
3. Backend xác thực token → lấy residentId.
4. Backend xác thực apartment access và apply filters; query DB.
5. Backend trả list tháng phí với thông tin summary.
6. Resident chọn một record → frontend gọi `GET /api/v1/resident/monthly-fees/{monthlyFeeId}`.
7. Backend xác thực ownership, load fee items và detail, tính `remainingAmount` và `status`, map display status, trả response.
8. Nếu invalid filter, trả `INVALID_MONTH` hoặc `INVALID_YEAR`.
9. Nếu record không tồn tại hoặc không authorized, trả 404 hoặc 403.

## API tóm tắt
- `GET /api/v1/resident/monthly-fees` — monthly fee list
- `GET /api/v1/resident/monthly-fees/{monthlyFeeId}` — monthly fee detail

## Ràng buộc kỹ thuật quan trọng
- Auth: token bắt buộc và role phải là `RESIDENT`.
- Ownership: backend phải filter theo apartment authorized cho resident.
- Access control: frontend không được tin vào quyền apartment.
- Pagination default `page=0`, `size=10`.
- Sort default `year DESC, month DESC`.
- Supported filters: `month`, `year`, `status`, `apartmentId`.
- Response time p95 < 500ms.
- Rate limit 100 requests/phút/user.
- Use parameterized queries.
- Avoid N+1 queries.
- Recommended indexes: `residentId`, `apartmentId`, `month`, `year`, `status`, `dueDate`.
- Monetary values use precise type (`BigDecimal`/`Decimal`/`long`).
- Map statuses to resident-facing strings.

## Đánh giá rủi ro & Giảm thiểu

- Rủi ro: Resident xem fee của apartment khác.
  - Kiểm soát: backend ownership check và apartment filter theo resident.
- Rủi ro: dữ liệu fee bị leak do public attachment/url.
  - Kiểm soát: chỉ trả dữ liệu liên quan; nếu có attachment, dùng endpoint auth.
- Rủi ro: tính toán status sai.
  - Kiểm soát: tính status backend, không để frontend quyết định.
- Rủi ro: filter month/year invalid.
  - Kiểm soát: validate query params và trả lỗi rõ ràng.
- Rủi ro: response inconsistent với feature request khác.
  - Kiểm soát: đồng bộ naming và response structure cùng `request` feature.

## Quyết định kiến trúc / open issues
- Quyết định: list chỉ sử dụng `page`, `size`, `status`, `month`, `year`, `apartmentId` để giữ API đơn giản.
- Quyết định: detail API trả `items` fee item breakdown và `remainingAmount` tính toán backend.
- Open: Có cần search theo `apartmentCode` hoặc `title` không? Hiện không có trong spec, có thể mở rộng sau.
- Open: Có cần trả `displayStatus` riêng cho resident? Có, để resident-facing.

---
Liên kết `SPEC.md` để đảm bảo các rule về status, filter, permission và error code khớp.
