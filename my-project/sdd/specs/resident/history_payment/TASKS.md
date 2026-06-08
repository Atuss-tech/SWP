# TASKS: Phân nhỏ PLAN thành các task < 4 giờ

Ghi chú: mỗi task có **mô tả**, **tiêu chí chấp nhận**, và **estimate** (<=4h).

1. Thiết kế API contract cho payment history
   - Mô tả: Định nghĩa endpoint, query params, response structure, status mapping, và error codes.
   - Tiêu chí: Contract rõ ràng, consistent với `view_fees`; bao gồm list và detail.
   - Estimate: 1.5h

2. Implement auth/role/resident ownership middleware
   - Mô tả: Xác thực JWT, kiểm tra role `RESIDENT`, lấy residentId/authorizedApartmentIds.
   - Tiêu chí: Trả 401 khi không auth; 403 khi không đúng role hoặc cố gắng truy cập dữ liệu người khác.
   - Estimate: 2.5h

3. Implement GET payment history list endpoint
   - Mô tả: `GET /api/v1/resident/payments/history` với pagination, sort, filter và resident ownership.
   - Tiêu chí: Trả danh sách payment records chỉ của resident; hỗ trợ page metadata; sort `paymentDate DESC`.
   - Estimate: 3.5h

4. Implement GET payment history detail endpoint
   - Mô tả: `GET /api/v1/resident/payments/history/{paymentId}` trả chi tiết transaction.
   - Tiêu chí: Return only owner data; 403 nếu unauthorized; 404 nếu không tồn tại.
   - Estimate: 3.5h

5. Implement query validation for filters
   - Mô tả: Validate `month`, `year`, `status`, `feeType` và `apartmentId`.
   - Tiêu chí: Trả `INVALID_FILTER_VALUE` khi filter sai định dạng hoặc nằm ngoài range.
   - Estimate: 2h

6. Implement status mapping and display helper
   - Mô tả: Backend map payment statuses `PAID`, `UNPAID`, `PENDING`, `FAILED`, `REFUNDED`.
   - Tiêu chí: Resident-facing status nhất quán với spec; tests cho từng status.
   - Estimate: 2h

7. Optimize database queries
   - Mô tả: Ensure list/detail queries avoid N+1; use parameterized queries; apply recommended indexes.
   - Tiêu chí: Query plan hợp lý; p95 response < 500ms dưới tải thông thường.
   - Estimate: 2.5h

8. Implement access logging for sensitive views
   - Mô tả: Log resident access vào payment history và các trường hợp permission fail.
   - Tiêu chí: Lưu event chứa userId, paymentId, action, result, timestamp.
   - Estimate: 2h

9. Viết backend tests
   - Mô tả: Unit/integration tests cho list, detail, filter validation, forbidden access, và error conditions.
   - Tiêu chí: Bao phủ success case, empty state, invalid filter, 403, 404.
   - Estimate: 4h

10. Frontend: Build payment history list page
    - Mô tả: UI list với pagination, filters tháng/năm/status/fee type, và transaction summary.
    - Tiêu chí: Hiển thị records chỉ của resident; hỗ trợ page navigation và empty state.
    - Estimate: 4h

11. Frontend: Build payment history detail page
    - Mô tả: Show detail transaction including fee type, amount, transaction code, payment date, and status.
    - Tiêu chí: Display resident-facing fields; no edit; clear status presentation.
    - Estimate: 4h

12. Review & đồng bộ docs
    - Mô tả: Cập nhật tài liệu và review để ensure consistency với `view_fees`.
    - Tiêu chí: Tài liệu hoàn chỉnh; chuẩn bị PR.
    - Estimate: 2h

---
Ghi chú: Task 3-4 là core implementation; task 5-6 đảm bảo filter/status hoạt động nhất quán và dễ kiểm tra.