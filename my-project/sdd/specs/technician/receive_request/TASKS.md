# TASKS: Phân nhỏ PLAN thành các task < 4 giờ

Ghi chú: mỗi task có **mô tả**, **tiêu chí chấp nhận**, và **estimate** (<=4h).

1. DB Migration: Tạo bảng `work_histories` & ràng buộc transaction
   - Mô tả: Tạo migration để thêm `work_histories(requestId, status, technicalAction, updatedBy, updatedAt)` và index cần thiết.
   - Tiêu chí: Migration chạy được, bảng tồn tại, test chèn bản ghi work history.
   - Estimate: 2h

2. Middleware: Auth & Role check cho Technician endpoints
   - Mô tả: Implement middleware kiểm tra token, role `TECHNICIAN`, và xác định `technicianId` + scope.
   - Tiêu chí: Endpoint trả 401 khi không auth, 403 khi không có role.
   - Estimate: 2h

3. API: GET list maintenance requests
   - Mô tả: Implement `GET /api/v1/technician/maintenance-requests` trả các request trong scope technician.
   - Tiêu chí: Trả danh sách, filter theo status optional, bảo vệ bằng role.
   - Estimate: 3h

4. API: GET request detail + work history
   - Mô tả: Implement `GET /api/v1/technician/maintenance-requests/{id}` trả chi tiết và `workHistories`.
   - Tiêu chí: Trả 200 cho request trong scope; 404 nếu không tồn tại; 403 nếu out_of_scope.
   - Estimate: 3h

5. Validation helper: status transition & length checks
   - Mô tả: Hàm validate chuyển trạng thái hợp lệ và kiểm tra độ dài `description`/`technicalAction`.
   - Tiêu chí: Unit tests cho các transition và lỗi (INVALID_STATUS_TRANSITION, TECHNICAL_ACTION_REQUIRED, ...).
   - Estimate: 2h

6. API: PUT update status (transactional)
   - Mô tả: Implement `PUT /api/v1/technician/maintenance-requests/{id}/status` thực hiện update status + insert work history trong 1 transaction, dùng optimistic lock hoặc DB lock để tránh race.
   - Tiêu chí: Thành công chuyển trạng thái theo rules; rollback khi insert work history lỗi; trả các mã lỗi phù hợp.
   - Estimate: 4h

7. Audit logging
   - Mô tả: Ghi audit cho các hành động update status, unauthorized attempts.
   - Tiêu chí: Audit record có acting user, action, target requestId, result, timestamp, IP, user-agent.
   - Estimate: 2.5h

8. Tests unit & integration cho backend
   - Mô tả: Viết unit tests cho validation helper; integration tests nhỏ cho luồng PENDING→IN_PROGRESS→COMPLETED.
   - Tiêu chí: Tests cover success + key failure cases.
   - Estimate: 4h

9. Frontend (Technician): List & Detail UI
   - Mô tả: Thêm màn list và detail, show work history, and actions to change status; client-side validation of `technicalAction` length.
   - Tiêu chí: UI hiển thị dữ liệu đúng, gọi API tương ứng, handle lỗi 400/403/401.
   - Estimate: 4h

10. Frontend (Technician): Status update UX
   - Mô tả: Modal/inline form cho cập nhật status; require `technicalAction` khi COMPLETED.
   - Tiêu chí: UX ngăn submit khi thiếu technicalAction; hiển thị success/toast/error.
   - Estimate: 3h

11. Docs: API contract + triển khai migration notes
   - Mô tả: Cập nhật SPEC/README dev với endpoints, payload, lỗi, và hướng dẫn chạy migration.
   - Tiêu chí: Tài liệu rõ ràng cho dev và QA.
   - Estimate: 1.5h

12. Cleanup & Review
   - Mô tả: Chạy lint, refactor nhỏ, finalize tests, prep PR.
   - Tiêu chí: All tests pass, PR ready.
   - Estimate: 2h

---
Nếu bạn muốn, tôi có thể bắt đầu implement task thứ 6 (`PUT update status`) trước để đảm bảo transaction và work_history hoạt động chính xác.
