# PLAN: Thiết kế tính năng "Resident Receives Notifications"

## Mục tiêu
- Cho phép resident nhận và xem các thông báo quan trọng từ Admin hoặc Building Management.
- Đảm bảo notification chỉ hiển thị cho resident được nhắm tới.
- Hỗ trợ list, detail, unread count, và mark-as-read.
- Bảo mật nội dung thông báo và tuân thủ quyền truy cập resident-first.

## Thiết kế tổng quan

- Frontend resident-facing: notification feed page, notification detail page, unread badge.
- Backend API:
  - `GET /api/v1/resident/notifications` — list notification của resident.
  - `GET /api/v1/resident/notifications/{notificationId}` — notification detail.
  - `PATCH /api/v1/resident/notifications/{notificationId}/read` — đánh dấu notification đã đọc.
  - `GET /api/v1/resident/notifications/unread-count` — số lượng notification chưa đọc.
- Backend xác thực JWT và role `RESIDENT`.
- Notification list luôn filter bằng resident context: apartment complex, building, floor, apartment hoặc toàn bộ resident.
- Notification detail và mark-as-read chỉ cho phép resident owner.
- Notification list hỗ trợ pagination và status filter `all | read | unread`.
- Unread count tính toán theo resident riêng.

## Luồng dữ liệu (Data Flow)

1. Resident mở màn hình notification.
2. Frontend gọi `GET /api/v1/resident/notifications` với token và optional query params.
3. Backend xác thực token → lấy residentId và resident scope.
4. Backend query notification delivery records cho resident, sort `createdAt DESC`, áp dụng pagination và status filter.
5. Backend trả notification list, `totalUnread`, và metadata pagination.
6. Resident mở một notification.
7. Frontend gọi `GET /api/v1/resident/notifications/{notificationId}`.
8. Backend xác thực quyền truy cập; nếu hợp lệ, trả nội dung chi tiết và đánh dấu notification là read.
9. Nếu resident chỉ muốn đánh dấu read mà không mở detail, frontend gọi `PATCH /api/v1/resident/notifications/{notificationId}/read`.
10. Frontend gọi `GET /api/v1/resident/notifications/unread-count` để cập nhật badge.

## API tóm tắt
- `GET /api/v1/resident/notifications`
- `GET /api/v1/resident/notifications/{notificationId}`
- `PATCH /api/v1/resident/notifications/{notificationId}/read`
- `GET /api/v1/resident/notifications/unread-count`

## Ràng buộc kỹ thuật quan trọng
- Auth: token bắt buộc; role phải là `RESIDENT`.
- Ownership: resident chỉ xem được thông báo đã deliver cho họ.
- Permission: không cho resident tạo/update/delete notification.
- Pagination: default `page=0`, `size=10`; supported max page size 50.
- Sort: newest first theo `createdAt DESC`.
- Filter: `status` chỉ nhận `all`, `read`, `unread`.
- Response time: p95 < 500ms.
- Rate limit: 100 requests/phút/user.
- Security: parameterized queries; không leak thông báo của người khác.
- Data model: notification header gồm `title`, `preview`, `senderName`, `senderRole`, `priority`, `createdAt`, `isRead`; detail thêm `content` và liên kết entity nếu cần.
- Error codes: `UNAUTHORIZED`, `NOTIFICATION_ACCESS_DENIED`, `NOTIFICATION_NOT_FOUND`, `INVALID_NOTIFICATION_ID`, `INVALID_FILTER_VALUE`.

## Đánh giá rủi ro & Giảm thiểu

- Rủi ro: resident xem notification không thuộc quyền.
  - Giảm thiểu: ownership check server-side, query filter resident delivery records.
- Rủi ro: notification feed quá chậm khi có nhiều thông báo.
  - Giảm thiểu: pagination, select chỉ các cột cần thiết.
- Rủi ro: thông báo chứa dữ liệu nhạy cảm không đúng resident.
  - Giảm thiểu: chỉ hiển thị nội dung thông báo đã được gắn mục tiêu chính xác; không hiển thị staff note riêng tư.
- Rủi ro: unread count không chính xác.
  - Giảm thiểu: track read/unread state per resident và cập nhật ngay khi mở hoặc mark-as-read.
- Rủi ro: resident tự động thay đổi `notificationId` để truy cập dữ liệu khác.
  - Giảm thiểu: validate ID, trả `INVALID_NOTIFICATION_ID`, `NOTIFICATION_ACCESS_DENIED`, hoặc `NOTIFICATION_NOT_FOUND`.

## Quyết định kiến trúc / Open issues
- Quyết định: dùng namespace `resident` cho endpoint API để rõ scope.
- Quyết định: `GET /api/v1/resident/notifications/unread-count` cung cấp badge count riêng, không phụ thuộc list.
- Quyết định: `PATCH /api/v1/resident/notifications/{notificationId}/read` chỉ cập nhật trạng thái resident-specific, không thay đổi notification chung.
- Open: Có cần hỗ trợ filter theo `type` hoặc `priority` trong tương lai không? Hiện out-of-scope.
- Open: Có cần grouping theo ngày không? Hiện UI chỉ cần sort newest first và empty state.

---
Tham khảo `SPEC.md` để đảm bảo yêu cầu access control, read/unread handling, và error contract.