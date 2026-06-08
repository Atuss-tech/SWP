# PLAN: Thiết kế tính năng Yêu cầu Đổi Ca (Exchange Schedule)

## Mục tiêu
- Cho phép Security Guard (SG) gửi yêu cầu đổi ca cho một ca thuộc quyền quản lý của họ.
- Admin duyệt (approve/reject) yêu cầu; cập nhật `guard_schedules` chỉ sau khi Admin approve.
- Ngăn chặn yêu cầu không hợp lệ, trùng lặp, hoặc gây xung đột lịch.

## Thiết kế tổng quan

- Frontend (My Duty Schedule) hiển thị ca của SG; nút "Request Shift Exchange" chỉ hiện với ca `UPCOMING` và ca thuộc SG đang đăng nhập.
- Khi mở form, frontend gửi `scheduleId` và `targetGuardId` cùng `reason` tới API tạo: `POST /api/v1/security-guards/me/shift-exchange-requests`.
- Backend xác thực JWT và role; lấy `requestingGuardId` từ token — KHÔNG tin `guardId` từ client.
- Backend kiểm tra các điều kiện business (sở hữu ca, trạng thái `UPCOMING`, không có `PENDING` tồn tại, target guard tồn tại & role = `SECURITY_GUARD`, không xung đột lịch, reason không rỗng).
- Nếu hợp lệ, tạo bản ghi `shift_exchange_requests` với `status = PENDING` và trả HTTP 201.
- Admin dùng UI quản trị để xem danh sách `GET /api/v1/admin/shift-exchange-requests` và approve/reject bằng `PATCH /api/v1/admin/shift-exchange-requests/{id}/approve|reject`.
- Khi Admin approve: thực hiện transaction gồm (1) cập nhật `guard_schedules` (transfer guardId → targetGuardId hoặc tạo record mới theo quy tắc lưu lịch) và (2) cập nhật `shift_exchange_requests.status = APPROVED` cùng `approvedBy`, `approvedAt`.
- Ghi log/audit cho mọi hành động (create, approve, reject, failed attempts) với thông tin: acting user, action, target entity, result, timestamp, IP, user-agent.

## Luồng dữ liệu (Data Flow)

1. Security Guard (client) → UI chọn ca → mở form → gửi POST với `scheduleId`, `targetGuardId`, `reason`.
2. API Gateway / Backend authenticates JWT → lấy `requestingGuardId`.
3. Service xử lý validation (ownership, status, duplicate pending, target guard role, schedule conflict, reason).
4. Nếu valid → lưu `shift_exchange_requests(status=PENDING)` → notify Admin (out-of-scope: chỉ ghi sự kiện vào bảng `notifications` nếu có).
5. Admin xem danh sách → chọn approve → Backend bắt đầu transaction:
   - Kiểm tra lại tính hợp lệ (status vẫn PENDING, ca vẫn UPCOMING, target guard không xung đột).
   - Cập nhật `guard_schedules` để chuyển ca sang target guard hoặc ghi lịch thay đổi theo quy tắc lịch sử.
   - Cập nhật `shift_exchange_requests` (status=APPROVED, approvedBy, approvedAt) trong cùng transaction.
6. Nếu transaction thành công → trả 200 và cập nhật caches/personal schedule API.
7. Nếu transaction lỗi → rollback và trả lỗi (không đổi status request).

## Các API chính (tóm tắt)
- `POST /api/v1/security-guards/me/shift-exchange-requests` — create (201 / lỗi 400,401,403)
- `GET /api/v1/security-guards/me/shift-exchange-requests` — list của guard
- `GET /api/v1/admin/shift-exchange-requests` — list cho Admin
- `PATCH /api/v1/admin/shift-exchange-requests/{id}/approve` — approve (transactional)
- `PATCH /api/v1/admin/shift-exchange-requests/{id}/reject` — reject

## Ràng buộc quan trọng (technical)
- `requestingGuardId` phải lấy từ token, không chấp nhận `guardId` của client.
- Kiểm tra `scheduleId` thuộc guard đang đăng nhập.
- Chỉ cho phép ca `UPCOMING` tạo request.
- Một `scheduleId` chỉ có tối đa một `PENDING` request.
- Approve phải thực hiện trong cùng một transaction khi cập nhật `guard_schedules` và `shift_exchange_requests`.
- Thời gian hệ thống dùng timezone dự kiến `Asia/Ho_Chi_Minh`.
- Response time p95 < 500ms; rate limit 100 req/min/user.

## Đánh giá rủi ro & Biện pháp giảm thiểu

- Rủi ro: Yêu cầu được tạo cho ca không thuộc quyền guard → Kiểm soát: kiểm tra ownership server-side, trả `SCHEDULE_OUT_OF_SCOPE`.
- Rủi ro: Tấn công impersonation (forged token) → Kiểm soát: bắt buộc auth JWT + xác minh role và token signature.
- Rủi ro: Nhiều request đồng thời gây race-condition (duplicate PENDING) → Kiểm soát: khóa ở DB / unique index trên (`scheduleId`, `status=PENDING`) hoặc transactional check + optimistic lock.
- Rủi ro: Approve cập nhật `guard_schedules` thất bại gây inconsistency → Kiểm soát: transaction ACID, rollback khi lỗi, ghi audit và alert.
- Rủi ro: target guard có conflict schedule sau khi tạo request nhưng trước khi approve → Kiểm soát: re-validate conflict tại thời điểm approve; nếu conflict → trả `REQUEST_NO_LONGER_VALID` hoặc `TARGET_GUARD_SCHEDULE_CONFLICT`.
- Rủi ro: lộ thông tin cá nhân → Kiểm soát: response chỉ trả trường cần thiết; tránh trả thông tin nhạy cảm.

## Quyết định kiến trúc / open issues
- Quyết định tạm thời: khi approve sẽ **update record hiện tại** trong `guard_schedules` (thay đổi `guardId`) và thêm bản ghi lịch sử (`schedule_history`) nếu cần.
- Open question cần quyết định trước dev: có cho target guard confirm trước khi Admin duyệt không? (hiện để out-of-scope theo SPEC).

---
Tài liệu liên quan: [SPEC.md](SPEC.md) — tham khảo acceptance criteria và API contract.
