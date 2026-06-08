# TASKS: Phân nhỏ PLAN thành các task < 4 giờ

Ghi chú: mỗi task có **mô tả**, **tiêu chí chấp nhận**, và **estimate** (<=4h).

1. Setup validators helper: Email, Phone, FullName
   - Mô tả: Tạo utility functions để validate email format, Vietnamese phone number format, fullName length/charset.
   - Tiêu chí: Unit tests cho các regex patterns và hàm validate; test pass cho valid/invalid data.
   - Estimate: 2h

2. Setup unique check helper: Email & Phone
   - Mô tả: Tạo query helper để kiểm tra email/phone uniqueness trong DB (exclude resident ID hiện tại).
   - Tiêu chí: Unit tests với mock DB; verify exclude logic chính xác.
   - Estimate: 2h

3. Middleware: Auth & Role check (RESIDENT)
   - Mô tả: Implement middleware kiểm tra JWT token, role `RESIDENT`, lấy residentId từ token.
   - Tiêu chí: Trả 401 khi no token, 403 khi không có role RESIDENT.
   - Estimate: 2h

4. API: GET /api/v1/residents/me/profile (optional)
   - Mô tả: Implement endpoint trả profile hiện tại của resident (để frontend pre-fill form).
   - Tiêu chí: Trả profile data, exclude sensitive fields (password, token, ...).
   - Estimate: 2h

5. Validator: Restricted fields check & rejection
   - Mô tả: Tạo middleware/service để kiểm tra request body có chứa restricted fields (residentCode, apartmentId, role, ...) và reject với `RESTRICTED_FIELD_NOT_ALLOWED`.
   - Tiêu chí: Unit tests; nếu có restricted field → reject; nếu không → pass through.
   - Estimate: 1.5h

6. API: PUT /api/v1/residents/me/profile (validation + update)
   - Mô tả: Implement endpoint kiểm tra mọi field, kiểm tra uniqueness, update transaction, ghi audit.
   - Tiêu chí: Thành công trả 200 + profile; validation lỗi trả 400 với mã lỗi; duplicate trả 409. Unit + integration test.
   - Estimate: 4h

7. Audit logging middleware
   - Mô tả: Ghi audit log cho update profile (acting user, action, result, timestamp, IP, user-agent).
   - Tiêu chí: Log record được lưu cho thành công và thất bại; có thể trace lại action.
   - Estimate: 2.5h

8. Frontend: Profile UI (view + edit form)
   - Mô tả: Thêm màn hình My Profile hoặc Personal Information với form chỉnh sửa các field.
   - Tiêu chí: Form pre-fill dữ liệu hiện tại, client-side validate (length, email format), gọi API.
   - Estimate: 4h

9. Frontend: Form validation & error handling
   - Mô tả: Client-side validate fullName length (2-100), dateOfBirth format, gender select, email/phone format; display error toast/modal.
   - Tiêu chí: UX block submit khi invalid; hiển thị error message rõ ràng; handle API 409 duplicate.
   - Estimate: 3h

10. Tests: Unit & integration tests cho backend
    - Mô tả: Viết unit tests cho validators, unique check; integration tests cho luồng update success/fail.
    - Tiêu chí: Tests cover success case + các error scenarios (INVALID_FULL_NAME, EMAIL_ALREADY_EXISTS, RESTRICTED_FIELD_NOT_ALLOWED, ...).
    - Estimate: 4h

11. Docs: API contract + deployment notes
    - Mô tả: Cập nhật SPEC/README dev với API endpoints, request/response, validation rules, deployment steps.
    - Tiêu chí: Docs rõ ràng cho dev và QA; mã lỗi tương ứng với SPEC.
    - Estimate: 1.5h

12. Cleanup & Review
    - Mô tả: Code review, lint, refactor nhỏ, chạy full test suite, prep PR.
    - Tiêu chí: All tests pass locally; PR ready.
    - Estimate: 2h

---
Ghi chú phân chia: Task 6 là core logic; có thể tách thành 2-3 task nếu cần (separate validation, DB update, audit).
