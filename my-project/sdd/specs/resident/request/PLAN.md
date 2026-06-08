# PLAN: Thiết kế tính năng "Resident Submits Repair / Maintenance Request"

## Mục tiêu
- Cung cấp kênh chính thức cho Resident gửi yêu cầu sửa chữa/bảo trì.
- Đảm bảo Resident chỉ có thể tạo yêu cầu cho căn hộ liên kết với tài khoản của họ.
- Xử lý upload attachment an toàn với giới hạn file type, kích thước và số lượng.
- Tạo request với mã duy nhất, trạng thái `PENDING`, và display status `Waiting for Reception`.
- Giảm manual communication giữa Resident và Building Management Board.

## Thiết kế tổng quan

- Frontend request form cho phép Resident nhập: `title`, `category`, `description`, `apartmentId`, optional `priority` và upload attachments.
- File upload được thực hiện qua endpoint riêng `POST /api/v1/maintenance-requests/attachments`, trả `attachmentId` và URL tạm thời.
- Khi Resident submit form, frontend gọi `POST /api/v1/maintenance-requests` với body chứa `title`, `category`, `description`, `apartmentId`, optional `priority`, và `attachmentIds`.
- Backend xác thực JWT, kiểm tra role `RESIDENT`, và lấy residentId từ token.
- Backend validate tất cả request fields: required fields, category supported, apartment ownership, trimmed input, attachment count, file type, file size.
- Backend tạo request trong transaction, tạo unique request code theo định dạng `MR-YYYYMM-XXXX`, lưu `status = PENDING`, `displayStatus = Waiting for Reception`.
- Nếu attachment linking thất bại, rollback toàn bộ request để tránh trạng thái không nhất quán.
- Trả response 201 với thông tin request đã tạo.
- Ghi audit log cho action `CREATE_REQUEST`.

## Luồng dữ liệu (Data Flow)

1. Resident mở màn tạo request → frontend load danh sách căn hộ liên kết.
2. Resident điền form, upload attachments, preview và xóa trước khi submit.
3. Frontend gửi file lên `POST /api/v1/maintenance-requests/attachments` từng file, nhận `attachmentId`.
4. Resident submit form → frontend gọi `POST /api/v1/maintenance-requests`.
5. Backend:
   - Xác thực token và role.
   - Validate body và kiểm tra apartmentId thuộc resident.
   - Validate attachmentIds tồn tại, không vượt quá 10, và thuộc resident/session.
   - Tạo request và liên kết attachment trong transaction.
   - Ghi audit log.
6. Backend trả HTTP 201 với `requestCode`, `status`, `displayStatus`, và `createdAt`.
7. Nếu xảy ra lỗi validation hoặc xử lý attachment, rollback và trả lỗi thích hợp.

## API tóm tắt
- `POST /api/v1/maintenance-requests/attachments` — upload file JPG/PNG/PDF, trả `attachmentId`.
- `POST /api/v1/maintenance-requests` — tạo maintenance request, trả HTTP 201.

## Ràng buộc kỹ thuật quan trọng
- Auth: token bắt buộc, role `RESIDENT`.
- Ownership: backend lấy residentId từ token, không chấp nhận apartment ownership từ frontend.
- Required fields: `title`, `category`, `description`, `apartmentId`.
- Supported categories: `REPAIR`, `MAINTENANCE`, `ELECTRICAL`, `WATER`, `AIR_CONDITIONER`, `ELEVATOR`, `COMMON_AREA`, `OTHER`.
- Attachment limits: max 10 attachments, 10MB/file, JPG/PNG/PDF.
- Display status: luôn trả `Waiting for Reception` cho Resident.
- Request code: unique, định dạng `MR-YYYYMM-XXXX`.
- Transactionality: request creation và attachment linking phải commit hoặc rollback cùng nhau.
- Rate limit: 50 requests/phút/user.
- Response format: nhất quán JSON `{success, data}` hoặc `{success, error}`.

## Đánh giá rủi ro & Giảm thiểu

- Rủi ro: Resident tạo request cho căn hộ không thuộc tài khoản của họ.
  - Giảm thiểu: validate ownership backend, trả `FORBIDDEN_APARTMENT_ACCESS`.
- Rủi ro: Resident upload file type/size không hợp lệ.
  - Giảm thiểu: reject file upload sớm với `UNSUPPORTED_FILE_TYPE` hoặc `FILE_SIZE_EXCEEDED`.
- Rủi ro: Attachment count vượt quá giới hạn.
  - Giảm thiểu: check trước khi create request và trong attachment service, trả `ATTACHMENT_LIMIT_EXCEEDED`.
- Rủi ro: request code duplicate.
  - Giảm thiểu: generate code với sequence riêng theo tháng và unique constraint DB.
- Rủi ro: request được tạo một phần nếu một bước fail.
  - Giảm thiểu: transaction toàn vẹn, rollback nếu bất kỳ thao tác nào lỗi.
- Rủi ro: URL attachment public.
  - Giảm thiểu: lưu URL bảo mật, kiểm tra quyền truy cập khi tải xuống.
- Rủi ro: SQL injection.
  - Giảm thiểu: Parameterized Queries / prepared statements.

## Quyết định kiến trúc / open issues
- Quyết định: upload file phải qua endpoint trước, sau đó create request bằng danh sách `attachmentIds`.
- Quyết định: `COMMON_AREA` category có thể dùng cùng `apartmentId` cho căn hộ liên kết hoặc nếu cần mở rộng, xử lý theo product decision sau.
- Open: Có cần cho phép submit request common area mà không cần `apartmentId`? Hiện spec yêu cầu `apartmentId` nên xử lý bắt buộc.
- Open: Attachment URLs phải cấp quyền bảo mật; không trả URL công khai.

---
Tham khảo: `SPEC.md` cho acceptance criteria, response codes và attachment rules.
