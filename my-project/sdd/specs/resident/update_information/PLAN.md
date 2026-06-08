# PLAN: Thiết kế tính năng "Update Resident Personal Information"

## Mục tiêu
- Cho phép Resident đã đăng nhập cập nhật các thông tin cá nhân cơ bản (fullName, dateOfBirth, gender, phoneNumber, email, contactAddress).
- Đảm bảo Resident chỉ có thể cập nhật profile của chính mình; KHÔNG tin `residentId` từ client.
- Validate toàn bộ dữ liệu trước lưu; kiểm tra uniqueness của email/phone; ngăn cập nhật các trường bị khóa (residentCode, apartmentId, role, ...).

## Thiết kế tổng quan

- Frontend: UI form chỉnh sửa profile (My Profile/Personal Information screen). Khi resident submit, gọi `PUT /api/v1/residents/me/profile` với body `{fullName, dateOfBirth, gender, phoneNumber, email, contactAddress}`.
- Backend xác thực JWT, kiểm tra role `RESIDENT`; lấy `residentId` từ token — KHÔNG dùng `residentId` từ request body.
- Service validation: check fullName không rỗng (2-100 chars), dateOfBirth không trong tương lai, gender ∈ {MALE, FEMALE, OTHER}, phoneNumber format hợp lệ + unique (trừ resident hiện tại), email format hợp lệ + unique (trừ resident hiện tại), contactAddress ≤255 chars.
- Nếu request body chứa các trường bị khóa (residentCode, apartmentId, buildingId, role, accountStatus, residenceStatus), backend từ chối và trả `RESTRICTED_FIELD_NOT_ALLOWED`.
- Nếu validation thành công, cập nhật `residents` table và set `updatedAt` timestamp trong cùng transaction.
- Trả 200 với profile đã cập nhật (không trả sensitive fields như password).
- Ghi audit log: acting user, action (UPDATE_PROFILE), result, timestamp, IP, user-agent.

## Luồng dữ liệu (Data Flow)

1. Resident xem profile → Frontend hiển thị form với dữ liệu hiện tại (call `GET /api/v1/residents/me/profile` nếu cần).
2. Resident chỉnh sửa form → client-side validate độ dài, format email/phone cơ bản.
3. Submit → Frontend gọi `PUT /api/v1/residents/me/profile` với token + body.
4. Backend:
   - Xác thực JWT → lấy `residentId`
   - Kiểm tra role `RESIDENT` → nếu không, trả 403
   - Kiểm tra resident profile tồn tại → nếu không, trả 404 (RESIDENT_PROFILE_NOT_FOUND)
   - Kiểm tra restricted fields trong body → nếu có, trả 400 (RESTRICTED_FIELD_NOT_ALLOWED)
   - Validate từng field (fullName, dateOfBirth, gender, phoneNumber, email, contactAddress) → nếu lỗi, trả mã lỗi tương ứng (400)
   - Check uniqueness của phoneNumber & email (exclude resident hiện tại) → nếu duplicate, trả 409 (PHONE_NUMBER_ALREADY_EXISTS / EMAIL_ALREADY_EXISTS)
   - Bắt đầu transaction: update `residents.{fullName, dateOfBirth, gender, phoneNumber, email, contactAddress, updatedAt}`
   - Commit transaction
   - Ghi audit log
   - Trả 200 + profile cập nhật
5. Nếu bất kỳ bước nào fail → rollback, trả error tương ứng.

## API tóm tắt
- `PUT /api/v1/residents/me/profile` — update profile (200 / 400 / 401 / 409)
- `GET /api/v1/residents/me/profile` — view profile (optional, để frontend hiển thị form)

## Ràng buộc kỹ thuật quan trọng
- Auth: mọi endpoint yêu cầu bearer token; role = RESIDENT.
- Ownership: backend lấy residentId từ token, không chấp nhận từ request.
- Field validation: fullName 2-100 chars, dateOfBirth ≤ today, gender ∈ {MALE, FEMALE, OTHER}, phoneNumber format VN + unique, email format + unique, contactAddress ≤255 chars.
- Transactionality: update resident profile + audit log trong cùng transaction; nếu fail rollback.
- Response time p95 < 500ms; rate limit 100 req/min/resident.

## Đánh giá rủi ro & Giảm thiểu

- Rủi ro: Resident cập nhật profile khác → Kiểm soát: lấy residentId từ token, không chấp nhận từ body.
- Rủi ro: Resident thay đổi trường bị khóa (role, apartmentId, ...) → Kiểm soát: backend explicitly ignore hoặc reject restricted fields.
- Rủi ro: Email/phone duplicate gây conflict → Kiểm soát: unique constraint DB + validation query exclude resident hiện tại.
- Rủi ro: Invalid data được save → Kiểm soát: validation server-side bắt buộc; rollback nếu lỗi.
- Rủi ro: Race condition (update từ 2 client đồng thời) → Kiểm soát: DB transaction + optimistic lock nếu cần (update ... where version = X).
- Rủi ro: Lộ sensitive data → Kiểm soát: response fields whitelist; tránh trả password/token/sensitive fields.

## Quyết định kiến trúc / open issues
- Quyết định: chỉ cho phép update các trường được listed; reject request nếu có trường không được phép.
- Quyết định: email & phoneNumber unique across residents; nếu cần hỗ trợ soft-delete resident, cần handle logic unique constraint riêng.
- Open: có cần OTP verify email/phone sau update không? (hiện out-of-scope).

---
Tham khảo: `SPEC.md` để đảm bảo validation rules và response codes khớp.
