# PLAN — Thiết kế, luồng dữ liệu và đánh giá rủi ro

## 1. Tổng quan thiết kế

- Mục tiêu: Xây dựng chức năng đăng nhập an toàn, rõ ràng, phân quyền đúng vai trò và hỗ trợ 2FA với Admin.
- Phạm vi: Đăng nhập bằng email hoặc số điện thoại + mật khẩu; xác thực 2FA cho Admin; phát hành access token và refresh token; xử lý lỗi thống nhất; bảo mật chống brute-force và khóa tài khoản.
- Thành phần chính:
  - Frontend: màn hình login, thông báo lỗi, điều hướng theo vai trò.
  - Backend: API xác thực, token JWT, refresh token, lưu audit log và bộ đếm thất bại.
  - Cơ sở dữ liệu: bảng người dùng, token đã thu hồi, lịch sử login, quyền và phạm vi tòa nhà.
  - Hạ tầng: Redis/DB để blacklist token, hạn chế tốc độ theo IP, giám sát bất thường.

## 2. Luồng dữ liệu

1. User gửi POST `/api/v1/auth/login` với `identifier`, `password`, `device_id`.
2. Backend xác thực input, gán rate-limit theo IP.
3. Backend tìm user theo email hoặc số điện thoại:
   - Nếu không tìm thấy hoặc mật khẩu sai: tăng `failed_login_attempts` và trả về `401 INVALID_CREDENTIALS`.
   - Nếu tài khoản bị khóa/hủy kích hoạt: trả về `423 ACCOUNT_LOCKED` hoặc `403 ACCOUNT_INACTIVE`.
4. Nếu user là Admin và mật khẩu đúng:
   - Ghi nhận thành công bước 1.
   - Trả về `requires_2fa: true` và `temp_token` tạm thời.
   - Lưu `temp_token` mã hóa, TTL 5 phút.
5. Admin gửi mã 2FA tới endpoint `/api/v1/auth/verify-2fa` cùng `temp_token`.
   - Nếu mã đúng: phát hành access token + refresh token.
6. Đối với user không phải Admin và mật khẩu đúng:
   - Phát hành `access_token` JWT TTL 15 phút.
   - Phát hành `refresh_token` TTL dài hơn, lưu `token_hash` trong DB.
7. Trả về thông tin user, role và phạm vi dữ liệu cần thiết (ví dụ `assigned_buildings` cho BQL).
8. Khi token hết hạn, frontend gọi `/api/v1/auth/refresh` để đổi token.
9. Khi logout, backend thu hồi refresh token và nếu cần, blacklist access token.

## 3. Kiến trúc phân quyền

- RBAC đóng vai trò trung tâm: mỗi user chỉ được cấp quyền theo role.
- Admin: toàn quyền, 2FA bắt buộc, audit log chi tiết.
- BQL: chỉ truy cập dữ liệu tòa nhà được giao, không xem cấu hình hệ thống.
- Technician: chỉ truy cập công việc bảo trì và sửa chữa.
- Security Guard: chỉ truy cập chức năng bảo mật/checkpoint.
- Finance Officer: chỉ truy cập tài chính/báo cáo, không truy cập profile cư dân.
- Resident: chỉ truy cập dữ liệu cá nhân và căn hộ của mình.

## 4. Quy ước lỗi và chuẩn hóa API

- Mọi lỗi trả về schema chung:
  ```json
  { "error_code": "...", "message": "..." }
  ```
- Lỗi xác thực chung: `INVALID_CREDENTIALS`, `ACCOUNT_LOCKED`, `ACCOUNT_INACTIVE`, `TOKEN_EXPIRED`, `TOKEN_REVOKED`, `REQUIRES_2FA`.
- Không tiết lộ thông tin nhạy cảm qua message.
- Các endpoint login/refresh/logout đều phải trả mã và message nhất quán cho frontend.

## 5. Đánh giá rủi ro và biện pháp giảm thiểu

### 5.1 Rủi ro bảo mật

- Rủi ro 1: Tấn công brute-force.
  - Biện pháp: giới hạn số lần đăng nhập theo IP và theo tài khoản; khóa tạm thời sau 5 lần sai.
- Rủi ro 2: Lộ refresh token.
  - Biện pháp: không lưu refresh token plaintext; sử dụng hash trong DB; hỗ trợ thu hồi và phát hiện tái sử dụng.
- Rủi ro 3: Mã 2FA bị đoán/giao dịch lại.
  - Biện pháp: 2FA có TTL ngắn; chỉ sử dụng cho Admin; giới hạn số lần nhập.
- Rủi ro 4: Cross-site token theft.
  - Biện pháp: token JWT chỉ dùng header Authorization; tránh lưu token trong localStorage nếu có thể; khuyến nghị secure cookie nếu áp dụng.

### 5.2 Rủi ro vận hành

- Rủi ro 5: Session cũ vẫn có quyền sau khi thay đổi vai trò/phạm vi.
  - Biện pháp: áp dụng kiểm tra quyền tại mỗi request; refresh policy để cập nhật phạm vi.
- Rủi ro 6: Hệ thống không nhất quán lỗi.
  - Biện pháp: dùng middleware kiểm soát lỗi chung và schema response chuẩn.
- Rủi ro 7: Truy cập dữ liệu sai role.
  - Biện pháp: kiểm tra `role` và `assigned_buildings` ở backend; test RBAC toàn diện.

### 5.3 Rủi ro trải nghiệm người dùng

- Rủi ro 8: Thông báo lỗi không rõ ràng.
  - Biện pháp: chuẩn hóa message cho từng tình huống và không lộ thông tin nhạy cảm.
- Rủi ro 9: Quá nhiều friction cho Security Guard.
  - Biện pháp: chỉ yêu cầu mật khẩu, thiết kế login nhanh và duy trì phiên ổn định.

## 6. Kiểm tra chính

- Kiểm tra thành công login với email/phone cho mỗi role.
- Kiểm tra bắt buộc 2FA cho Admin.
- Kiểm tra khóa tài khoản, reset bộ đếm khi login thành công.
- Kiểm tra refresh token và logout.
- Kiểm tra RBAC theo role và assigned_buildings.
- Kiểm tra response lỗi theo schema chung.
