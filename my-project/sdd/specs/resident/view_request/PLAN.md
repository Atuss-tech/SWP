# PLAN: Thiết kế tính năng "Resident Views and Tracks Repair / Maintenance Requests"

## Mục tiêu
- Cho phép Resident xem và theo dõi tiến trình các maintenance request họ đã gửi.
- Trả về chỉ các request thuộc tài khoản resident hiện đang đăng nhập.
- Hỗ trợ pagination, filter, search, request detail và history.
- Bảo vệ quyền truy cập request, attachment, và dữ liệu resident-facing.
- Đồng bộ phong cách với feature `view_fees` về cấu trúc API, security và response format.

## Thiết kế tổng quan

- Frontend resident-facing: request list page, request detail page, và processing history view.
- Backend API:
  - `GET /api/v1/resident/maintenance-requests` — danh sách request của resident.
  - `GET /api/v1/resident/maintenance-requests/{id}` — chi tiết request.
  - `GET /api/v1/resident/maintenance-requests/{id}/history` — lịch sử xử lý.
- Backend xác thực JWT và role `RESIDENT`, lấy `residentId` từ token.
- Backend luôn lọc list theo `residentId`; detail/history chỉ trả khi record thuộc resident.
- List hỗ trợ pagination (`page`, `size`), filter (`status`, `category`, `priority`) và search (`requestCode`, `title`).
- Backend map technical status sang resident-facing `displayStatus` theo quy tắc chuẩn.
- Attachment URLs chỉ trả cho owner hoặc authorized user qua endpoint bảo mật.

## Luồng dữ liệu (Data Flow)

1. Resident mở màn hình request tracking.
2. Frontend gọi `GET /api/v1/resident/maintenance-requests` với token và optional filters/search.
3. Backend xác thực → lấy residentId → query request list với filter/search và pagination.
4. Backend trả list gồm request summary và thông tin trang.
5. Resident mở detail request → frontend gọi `GET /api/v1/resident/maintenance-requests/{id}`.
6. Backend xác thực ownership, load request + attachments + history, map display statuses, trả detail.
7. Nếu resident cần history riêng, frontend gọi `GET /api/v1/resident/maintenance-requests/{id}/history`.
8. Nếu request không tồn tại hoặc không thuộc owner, backend trả lỗi chuẩn.

## API tóm tắt
- `GET /api/v1/resident/maintenance-requests` — request list
- `GET /api/v1/resident/maintenance-requests/{id}` — request detail
- `GET /api/v1/resident/maintenance-requests/{id}/history` — processing history

## Ràng buộc kỹ thuật quan trọng
- Auth: token bắt buộc; role phải là `RESIDENT`.
- Ownership: backend xác thực `residentId` với `maintenance_requests.residentId`.
- Pagination: default `page=0`, `size=10`; default sort `createdAt DESC`.
- Filter/search: hỗ trợ `status`, `category`, `priority`, `requestCode`, `title`.
- Response time: p95 < 500ms.
- Rate limit: 100 req/min/user.
- Security: parameterized queries; tránh N+1 queries.
- Recommended indexes: `residentId`, `status`, `category`, `priority`, `createdAt`, `requestCode`.
- Attachments: không trả URL public; trả URL hoặc attachmentId qua endpoint bảo mật.
- Error codes: `UNAUTHORIZED`, `FORBIDDEN`, `MAINTENANCE_REQUEST_NOT_FOUND`.
- Response structure: nhất quán với `view_fees` và `request` feature.

## Đánh giá rủi ro & Giảm thiểu

- Rủi ro: Resident xem request của người khác.
  - Giảm thiểu: ownership check server-side và query filter residentId.
- Rủi ro: request detail load gây N+1 query.
  - Giảm thiểu: preload attachments/history bằng join hoặc batched query.
- Rủi ro: attachment bị public do URL không bảo mật.
  - Giảm thiểu: trả chỉ URL bảo mật và validate access.
- Rủi ro: search/filter không chính xác hoặc trả quá nhiều dữ liệu.
  - Giảm thiểu: giới hạn page size, validate query params.
- Rủi ro: response format không đồng bộ với `view_fees`.
  - Giảm thiểu: sử dụng cùng cấu trúc `success/data/error` và mapping status resident-facing.

## Quyết định kiến trúc / open issues
- Quyết định: dùng endpoint resident-prefixed để giữ consistency với `view_fees`.
- Quyết định: `displayStatus` mapped cho resident-facing statuses dựa trên cùng quy tắc với `view_fees`.
- Open: có cần hiển thị `assignedTo`/staff name không? Hiện out-of-scope.
- Open: có cần filter theo apartment không? Có thể thêm nếu resident có nhiều apartment.

---
Tham khảo `view_fees/PLAN.md`, `request/PLAN.md`, và `request/SPEC.md` để đảm bảo nội dung consistent.
