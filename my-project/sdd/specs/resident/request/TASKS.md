# TASKS: Phân nhỏ PLAN thành các task < 4 giờ

Ghi chú: mỗi task có **mô tả**, **tiêu chí chấp nhận**, và **estimate** (<=4h).

1. Thiết kế schema/DB migration cho maintenance_requests và attachments
   - Mô tả: Xác thực cấu trúc bảng request và bảng attachments, bao gồm requestCode, status, displayStatus, attachment mapping, và unique constraints.
   - Tiêu chí: Migration script hoàn chỉnh; schema hỗ trợ request code unique và attachment linking; chạy được trên môi trường dev.
   - Estimate: 2.5h

2. Xây dựng endpoint upload attachment
   - Mô tả: Implement `POST /api/v1/maintenance-requests/attachments` với validation JPG/PNG/PDF và file size <=10MB.
   - Tiêu chí: Trả 201 với `attachmentId`; reject 415/413 khi file không hợp lệ; lưu metadata an toàn.
   - Estimate: 3.5h

3. Xây dựng middleware auth/role/resident ownership
   - Mô tả: Implement middleware để xác thực token, kiểm tra role `RESIDENT`, và gắn `residentId` vào request context.
   - Tiêu chí: Trả 401 nếu không auth; 403 nếu role không đúng.
   - Estimate: 2h

4. Xây dựng helper validate request payload
   - Mô tả: Implement các rule validation cho title, category, description, apartmentId, priority, attachmentIds.
   - Tiêu chí: Trả `VALIDATION_ERROR` với details cho missing/blank fields; `INVALID_CATEGORY` cho category không hợp lệ.
   - Estimate: 2.5h

5. Xây dựng apartment ownership check
   - Mô tả: Implement logic backend kiểm tra apartmentId có thuộc resident hiện tại hay không.
   - Tiêu chí: Trả 403 `FORBIDDEN_APARTMENT_ACCESS` nếu không hợp lệ; pass nếu apartment thuộc quyền.
   - Estimate: 2h

6. Xây dựng endpoint create request
   - Mô tả: Implement `POST /api/v1/maintenance-requests` với transaction tạo request, generate requestCode, liên kết attachments, set status/displayStatus.
   - Tiêu chí: Trả 201 với request data; rollback khi attachment linking hoặc create fail.
   - Estimate: 4h

7. Xây dựng helper generate unique request code
   - Mô tả: Implement logic tạo mã `MR-YYYYMM-XXXX` bằng sequence or DB counter.
   - Tiêu chí: Mã không trùng và đúng định dạng; test cover edge cases chuyển tháng.
   - Estimate: 2.5h

8. Ghi audit logs cho request creation
   - Mô tả: Ghi audit event với requestId, residentId, apartmentId, action type, status, timestamp, IP, user-agent.
   - Tiêu chí: Audit record lưu được cho success và failure; trace action rõ ràng.
   - Estimate: 2h

9. Xây dựng frontend form submit + attachment UX
   - Mô tả: Hiển thị form title/category/description/apartment/priority; upload preview và xóa attachment.
   - Tiêu chí: Resident có thể upload file, preview, remove, submit; UI hiển thị validation messages.
   - Estimate: 4h

10. Xây dựng frontend error handling và attachment rules
    - Mô tả: Client-side validate file type, size, số lượng; handle API errors 415/413/400/403.
    - Tiêu chí: Block unsupported uploads; hiển thị lỗi rõ ràng; không gửi quá 10 attachments.
    - Estimate: 3.5h

11. Tests backend
    - Mô tả: Viết unit/integration tests cho attachment upload, request creation, validation, apartment ownership, requestCode generation.
    - Tiêu chí: Cover success path và key failure cases; run pass.
    - Estimate: 4h

12. Docs và review
    - Mô tả: Cập nhật docs/specs với endpoints, request/response và attachment flow; review code.
    - Tiêu chí: Docs rõ ràng, spec match implementation; PR ready.
    - Estimate: 2h

---
Ghi chú: Nếu cần, task 6 có thể tách thêm thành validation + create logic + attachment linking.
