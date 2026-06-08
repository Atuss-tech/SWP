# TASKS: Phân nhỏ PLAN thành các task < 4 giờ

Ghi chú: mỗi task có **mô tả**, **tiêu chí chấp nhận**, và **estimate** (<=4h).

1. Xác định API contract cho monthly fee list và detail
   - Mô tả: Định nghĩa endpoint, query params, response structure, status display và error codes.
   - Tiêu chí: Contract rõ ràng, đồng bộ với spec, có status mapping resident-facing.
   - Estimate: 1.5h

2. Implement auth + resident apartment access middleware
   - Mô tả: Xác thực JWT, kiểm tra role `RESIDENT`, lấy authorized apartment IDs cho resident.
   - Tiêu chí: Trả 401 khi không auth; 403 khi role sai hoặc apartment không thuộc quyền.
   - Estimate: 2.5h

3. Implement GET monthly fee list
   - Mô tả: `GET /api/v1/resident/monthly-fees` với pagination, default sort, filters `month`, `year`, `status`, `apartmentId`.
   - Tiêu chí: Trả list chỉ thuộc resident; sort `year DESC, month DESC`; support page metadata.
   - Estimate: 3.5h

4. Implement GET monthly fee detail
   - Mô tả: `GET /api/v1/resident/monthly-fees/{monthlyFeeId}` trả fee summary và fee item breakdown.
   - Tiêu chí: Return only owner data; 403 nếu không authorized; 404 nếu không tồn tại.
   - Estimate: 3.5h

5. Implement status calculation helper
   - Mô tả: Backend helper tính status theo paidAmount/totalAmount/dueDate và `remainingAmount`.
   - Tiêu chí: Unit tests cho `UNPAID`, `PARTIALLY_PAID`, `PAID`, `OVERDUE`.
   - Estimate: 2h

6. Implement query validation for month/year filters
   - Mô tả: Validate month 1-12, valid year, invalid return appropriate error codes.
   - Tiêu chí: Trả `INVALID_MONTH` hoặc `INVALID_YEAR` cho param không hợp lệ.
   - Estimate: 2h

7. Optimize DB query performance
   - Mô tả: Ensure list/detail queries avoid N+1; add necessary indexes; use parameterized queries.
   - Tiêu chí: Query plan ổn; p95 response < 500ms.
   - Estimate: 2.5h

8. Implement audit or access logging for sensitive fee views
   - Mô tả: Record resident access to fee data và failed permission checks.
   - Tiêu chí: Access logs lưu action user, feeId, result, timestamp.
   - Estimate: 2h

9. Tests backend
   - Mô tả: Viết unit và integration tests cho list, detail, filter validation, permission checks.
   - Tiêu chí: Cover success case, 403, 404, invalid filter, ownership.
   - Estimate: 4h

10. Frontend: Build monthly fee list UI
    - Mô tả: UI list với pagination, filter by month/year/status/apartment, show summary data.
    - Tiêu chí: Display correct resident-only data, support page navigation.
    - Estimate: 4h

11. Frontend: Build monthly fee detail UI
    - Mô tả: Show fee items, breakdown, due date, remain amount, status, and apartment info.
    - Tiêu chí: Display full detail per spec; no edit capability.
    - Estimate: 4h

12. Docs và review
    - Mô tả: Cập nhật docs/spec, validate consistency với `view_fees` spec, review code và hoàn tất.
    - Tiêu chí: Tài liệu hoàn chỉnh; PR ready.
    - Estimate: 2h

---
Ghi chú: task 3 và 4 là core implementations; có thể tách rõ hơn nếu cần support thêm search hoặc apartment grouping.
