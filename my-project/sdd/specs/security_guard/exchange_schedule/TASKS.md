# TASKS: Phân nhỏ kế hoạch thành các task < 4 giờ

Ghi chú: mỗi task kèm **mô tả ngắn**, **tiêu chí chấp nhận**, và **estimate** (<= 4h).

1. Thiết lập DB migration / unique constraint
   - Mô tả: Thêm ràng buộc/unique index để ngăn `PENDING` duplicate trên `scheduleId` hoặc migration hỗ trợ check transactional.
   - Tiêu chí: Có migration script, index tồn tại, test DB cho thấy không thể insert 2 PENDING cho cùng `scheduleId`.
   - Estimate: 2h

2. Viết API: Create Shift Exchange Request (backend)
   - Mô tả: Implement endpoint `POST /api/v1/security-guards/me/shift-exchange-requests` với validation: auth, role, ownership, schedule status, duplicate pending, target guard existence & role, conflict check, reason required.
   - Tiêu chí: Unit tests cover success + lỗi mã lỗi (SCHEDULE_OUT_OF_SCOPE, TARGET_GUARD_REQUIRED, REASON_REQUIRED, DUPLICATE_PENDING_REQUEST, TARGET_GUARD_SCHEDULE_CONFLICT). Returns HTTP 201 on success.
   - Estimate: 4h

3. Viết service: Conflict check helper + util
   - Mô tả: Hàm kiểm tra xung đột lịch cho `targetGuardId` (trong thời gian start-end và cùng building nếu cần), tái sử dụng cho create và approve.
   - Tiêu chí: Có unit tests cho các kịch bản conflict / no-conflict.
   - Estimate: 2h

4. Viết API: Admin list & detail
   - Mô tả: `GET /api/v1/admin/shift-exchange-requests` + chi tiết. Paging & filter cơ bản (status).
   - Tiêu chí: Admin-only; trả danh sách; kiểm tra role bảo vệ endpoint.
   - Estimate: 3h

5. Viết API: Admin approve (transactional)
   - Mô tả: `PATCH /api/v1/admin/shift-exchange-requests/{id}/approve` — re-validate, cập nhật `guard_schedules` và `shift_exchange_requests` trong 1 transaction, ghi audit.
   - Tiêu chí: Nếu update `guard_schedules` thành công thì request->APPROVED; nếu thất bại rollback và trả lỗi. Unit/integration test mô phỏng fail + success.
   - Estimate: 4h

6. Viết API: Admin reject
   - Mô tả: `PATCH /api/v1/admin/shift-exchange-requests/{id}/reject` — cập nhật status=REJECTED và lưu `adminNote`.
   - Tiêu chí: Trả 200 và lưu note; đảm bảo không thay đổi `guard_schedules`.
   - Estimate: 2h

7. Audit logging & monitoring
   - Mô tả: Viết middleware/hook để ghi audit cho create/approve/reject và các lỗi ủy quyền/validation nghiêm trọng.
   - Tiêu chí: Audit record chứa acting user, action, target entity/id, result, timestamp, IP, user-agent.
   - Estimate: 3h

8. Frontend: Form Request Shift Exchange (My Duty Schedule)
   - Mô tả: Thêm UI form để chọn `targetGuard`, nhập `reason`, gọi API create; button chỉ hiển thị với ca UPCOMING.
   - Tiêu chí: Form hiển thị thông tin ca, validate client-side reason & target guard; handle success + error responses and show messages.
   - Estimate: 3h

9. Frontend: Admin UI (list + approve/reject)
   - Mô tả: Thêm view quản trị để xem danh sách requests, mở chi tiết, approve/reject với note.
   - Tiêu chí: Admin-only; gọi API approve/reject; cập nhật trạng thái trên UI.
   - Estimate: 4h

10. Tests: Integration tests cho luồng end-to-end (create → approve → schedule updated)
   - Mô tả: Tạo test tích hợp nhỏ dùng DB test để mô phỏng guard tạo request và admin approve.
   - Tiêu chí: Test chứng minh guard schedule được chuyển, request status = APPROVED, và rollback khi cập nhật schedule lỗi.
   - Estimate: 4h

11. Docs: Cập nhật SPEC / README dev
   - Mô tả: Ghi lại API contract, lỗi, và hướng dẫn dev deploy migration.
   - Tiêu chí: SPEC.md hoặc README cập nhật với endpoint và lỗi mã.
   - Estimate: 1.5h

12. Cleanup & Review
   - Mô tả: Code review fixes, refactor nhỏ, chạy lint, và chuẩn hóa responses.
   - Tiêu chí: All tests pass locally; PR sẵn sàng review.
   - Estimate: 2h

---
Ghi chú phân chia: các task backend có thể tiếp tục chia nhỏ hơn nếu cần (ví dụ: tách validation rule thành middleware riêng). Nếu bạn muốn, tôi có thể tạo các ticket chi tiết hơn (PR checklist, test cases cụ thể).
