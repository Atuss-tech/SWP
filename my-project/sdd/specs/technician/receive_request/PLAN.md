# PLAN: Thiết kế tính năng "Technician Receives Maintenance Requests"

## Mục tiêu
- Cho phép Technician nhận, xem chi tiết, và cập nhật trạng thái các maintenance request do Admin hoặc Building Management gửi.
- Ghi lại mọi thay đổi trạng thái và technical action vào lịch sử công việc (work history) một cách có thể kiểm tra (auditable).
- Ngăn chặn cập nhật trái quyền, cập nhật sai trạng thái, và bảo đảm tính nhất quán giữa trạng thái request và work history.

## Thiết kế tổng quan

- Frontend Technician UI: danh sách request (`GET /api/v1/technician/maintenance-requests`), chi tiết request (`GET /api/v1/technician/maintenance-requests/{id}`), và cập nhật trạng thái (`PUT /api/v1/technician/maintenance-requests/{id}/status`).
- Backend xác thực JWT và kiểm tra role `TECHNICIAN`; xác định technician scope (building/area) từ tài khoản đăng nhập; KHÔNG tin các trường scope từ client.
- Các thao tác cập nhật trạng thái phải thực hiện trong transaction: cập nhật bảng `maintenance_requests` và chèn bản ghi `work_histories` cùng nhau.
- Quy tắc chuyển trạng thái hợp lệ: PENDING → IN_PROGRESS → COMPLETED. Các chuyển khác bị từ chối.
- Khi chuyển sang `COMPLETED`, `technicalAction` là bắt buộc và độ dài tối đa 2000 ký tự.
- Hạn chế hiển thị dữ liệu cá nhân; API chỉ trả các trường cần thiết.

## Luồng dữ liệu (Data Flow)

1. Technician mở danh sách → Frontend gọi `GET /api/v1/technician/maintenance-requests` với token.
2. Backend xác thực token → xác định technicianId & scope → trả danh sách các request trong phạm vi.
3. Technician mở chi tiết → Frontend gọi `GET /api/v1/technician/maintenance-requests/{id}` → Backend kiểm tra quyền truy cập và trả chi tiết + work history.
4. Technician cập nhật trạng thái → Frontend gọi `PUT /api/v1/technician/maintenance-requests/{id}/status` với payload `{status, technicalAction}`.
5. Backend xác thực role & scope, kiểm tra status hiện tại và transition hợp lệ, kiểm tra requirement (`technicalAction` khi COMPLETED), và bắt đầu transaction:
   - Update `maintenance_requests.status`, `updatedBy`, `updatedAt`.
   - Insert `work_histories` record (status, technicalAction, updatedBy, updatedAt).
   - Commit transaction.
6. Nếu bất kỳ bước nào lỗi → rollback và trả lỗi phù hợp (REQUEST_NOT_FOUND, REQUEST_OUT_OF_SCOPE, INVALID_STATUS, INVALID_STATUS_TRANSITION, TECHNICAL_ACTION_REQUIRED, ...).

## API tóm tắt
- `GET /api/v1/technician/maintenance-requests` — list (filter by status optional)
- `GET /api/v1/technician/maintenance-requests/{id}` — detail + workHistories
- `PUT /api/v1/technician/maintenance-requests/{id}/status` — update status (body: `status`, `technicalAction`)

## Ràng buộc kỹ thuật quan trọng
- Auth: mọi endpoint yêu cầu token; chỉ role `TECHNICIAN` được phép gọi PUT status.
- Scope: list/detail/update chỉ trả/cho phép các request thuộc building/area của technician.
- Validation: description <=1000 chars; technicalAction <=2000 chars.
- Transactionality: update request + insert work history phải trong cùng transaction.
- Response time p95 < 500ms; rate limit 100 req/min/user.
- Audit: ghi audit log cho các hành động quan trọng (update status, unauthorized attempts).

## Đánh giá rủi ro & Giảm thiểu

- Rủi ro: Technician cập nhật request ngoài scope → Kiểm soát: server-side scope check, trả `REQUEST_OUT_OF_SCOPE`.
- Rủi ro: Trạng thái bị cập nhật không hợp lệ (e.g., COMPLETED khi thiếu technicalAction) → Kiểm soát: validation server-side, trả `TECHNICAL_ACTION_REQUIRED` hoặc `INVALID_STATUS_TRANSITION`.
- Rủi ro: Race condition khi nhiều technician thao tác cùng request → Kiểm soát: optimistic locking (version/timestamp) hoặc DB row lock trong transaction.
- Rủi ro: Lỗi khi lưu work history gây inconsistency → Kiểm soát: transaction ACID, rollback khi bất kỳ thao tác nào thất bại.
- Rủi ro: Lộ thông tin cá nhân → Kiểm soát: response fields whitelist, masking khi cần.

## Quyết định kiến trúc / open issues
- Quyết định: lưu work history vào bảng `work_histories` với các trường `{id, requestId, status, technicalAction, updatedBy, updatedAt}`.
- Open: Có cho phép technician reopen completed request hay chuyển request cho technician khác không? (out-of-scope; cần product decision).

---
Tham khảo: `SPEC.md` để đảm bảo acceptance criteria và mã lỗi khớp.
