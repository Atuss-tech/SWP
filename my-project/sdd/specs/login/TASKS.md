# TASKS — Chia nhỏ PLAN thành task

## 1. Thiết kế API và hợp đồng dữ liệu

- [ ] Xác định chi tiết các endpoint: `/api/v1/auth/login`, `/api/v1/auth/verify-2fa`, `/api/v1/auth/refresh`, `/api/v1/auth/logout`.
- [ ] Định nghĩa yêu cầu request/response và schema lỗi chuẩn.
- [ ] Chốt các giá trị `error_code` cần dùng.

## 2. Thiết kế dữ liệu và lưu trữ

- [ ] Thiết kế bảng `users` với `identifier`, `password_hash`, `role`, `status`, `failed_login_attempts`, `lock_until`, `last_login_at`.
- [ ] Thiết kế bảng `refresh_tokens` với `token_hash`, `user_id`, `expires_at`, `revoked`, `device_id`.
- [ ] Thiết kế bảng audit log hoặc login history.
- [ ] Thiết kế cấu trúc role/permission và `assigned_buildings` cho BQL.

## 3. Xây dựng logic xác thực

- [ ] Cài đặt xác thực email/phone + password.
- [ ] Cài đặt rate-limit theo IP và tăng bộ đếm sai mật khẩu.
- [ ] Cài đặt khóa tài khoản tạm thời sau 5 lần sai.
- [ ] Cài đặt xử lý trạng thái tài khoản `INACTIVE`/`DISABLED`.

## 4. Xây dựng 2FA cho Admin

- [ ] Thiết kế luồng 2FA với `temp_token` và TTL 5 phút.
- [ ] Xây dựng endpoint xác minh mã 2FA.
- [ ] Giới hạn số lần thử mã 2FA.
- [ ] Ghi log tất cả lần yêu cầu 2FA.

## 5. Xây dựng token và phiên đăng nhập

- [ ] Phát hành access token JWT TTL 15 phút.
- [ ] Phát hành refresh token và lưu `token_hash`.
- [ ] Cài đặt endpoint refresh token.
- [ ] Cài đặt logout và thu hồi refresh token.
- [ ] Nếu áp dụng, blacklist access token trong Redis/DB.

## 6. Phân quyền RBAC và phạm vi dữ liệu

- [ ] Xác thực role tại middleware/authorization layer.
- [ ] Bảo đảm BQL chỉ xem `assigned_buildings`.
- [ ] Bảo đảm Resident chỉ xem dữ liệu cá nhân của mình.
- [ ] Bảo đảm các role khác không truy cập chức năng ngoài phạm vi.

## 7. Chuẩn hóa lỗi và UX

- [ ] Triển khai middleware lỗi chung trả `error_code` + `message`.
- [ ] Kiểm tra tất cả trường hợp lỗi: `INVALID_CREDENTIALS`, `ACCOUNT_LOCKED`, `ACCOUNT_INACTIVE`, `TOKEN_EXPIRED`, `TOKEN_REVOKED`, `REQUIRES_2FA`.
- [ ] Thử nghiệm message thân thiện với người dùng và đủ kỹ thuật cho frontend.

## 8. Đánh giá rủi ro và kiểm thử

- [ ] Viết test bảo mật cho brute-force và khóa tài khoản.
- [ ] Viết test cho refresh token và reuse detection.
- [ ] Viết test cho 2FA Admin.
- [ ] Viết test RBAC cho mỗi vai trò.
- [ ] Viết test luồng lỗi và schema response chung.

## 9. Tài liệu và bàn giao

- [ ] Cập nhật tài liệu thiết kế với sơ đồ luồng đăng nhập.
- [ ] Ghi rõ các giả định, hạn chế và câu hỏi chưa rõ.
- [ ] Chuẩn bị tài liệu cho QA và frontend về các hợp đồng API.
