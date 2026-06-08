# TASKS: Phân nhỏ PLAN thành các task < 4 giờ

Ghi chú: mỗi task có **mô tả**, **tiêu chí chấp nhận**, và **estimate** (<=4h).

1. Thiết kế API contract cho request list, detail và history
   - Mô tả: Định nghĩa endpoint, query params, response structure, status mapping và error codes.
   - Tiêu chí: Contract rõ ràng, đồng bộ với `view_fees` về định dạng JSON và bảo mật resident-first.
   - Estimate: 1.5h

2. Xây dựng middleware auth/role/resident ownership
   - Mô tả: Implement auth layer để xác thực JWT, kiểm tra role `RESIDENT`, và lấy `residentId` kèm apartment scope.
   - Tiêu chí: Trả 401 khi không auth; 403 khi role sai; resident only data.
   - Estimate: 2.5h

3. Implement GET request list endpoint
   - Mô tả: `GET /api/v1/resident/maintenance-requests` với pagination, default sort, filter và search.
   - Tiêu chí: Trả request summary chỉ của resident; sort `createdAt DESC`; page metadata.
   - Estimate: 3.5h

4. Implement GET request detail endpoint
   - Mô tả: `GET /api/v1/resident/maintenance-requests/{id}` trả detail request, attachments và status display.
   - Tiêu chí: Trả data owner-only; 403 nếu unauthorized; 404 nếu không tồn tại.
   - Estimate: 3.5h

5. Implement GET request history endpoint
   - Mô tả: `GET /api/v1/resident/maintenance-requests/{id}/history` trả lịch sử xử lý resident-facing.
   - Tiêu chí: Trả history list; ownership check; displayStatus mapping.
   - Estimate: 3h

6. Implement attachment access security helper
   - Mô tả: Kiểm tra request ownership khi resident tải attachment hoặc preview.
   - Tiêu chí: Attachment chỉ truy cập được bởi owner hoặc authorized users; không public.
   - Estimate: 3h

7. Optimize DB query performance
   - Mô tả: Ensure list/detail/history queries avoid N+1 and use recommended indexes.
   - Tiêu chí: Query plan ổn; p95 response <500ms; parameterized queries.
   - Estimate: 2.5h

8. Viết tests backend
   - Mô tả: Unit/integration tests cho list, detail, history, filter/search, permission checks.
   - Tiêu chí: Cover success path, 403, 404, invalid search/filter behavior.
   - Estimate: 4h

9. Frontend: Request list UI
   - Mô tả: Build list page with pagination, filters (status/category/priority), and search.
   - Tiêu chí: Display resident-only requests correctly; support page navigation and filters.
   - Estimate: 4h

10. Frontend: Request detail & history UI
    - Mô tả: Build detail page showing description, apartment info, attachments, status, and processing history.
    - Tiêu chí: Display resident-facing fields; attachments fetched with auth; history shown clearly.
    - Estimate: 4h

11. Docs và đồng bộ với view_fees
    - Mô tả: Cập nhật docs/spec để match style và conventions của `view_fees`.
    - Tiêu chí: Contract và error codes consistent; docs ready for review.
    - Estimate: 1.5h

12. Review & cleanup
    - Mô tả: Chạy lint, refactor, complete tests, prepare PR.
    - Tiêu chí: All tests pass; spec consistent với `view_fees`.
    - Estimate: 2h

---
Ghi chú: Task 3-5 là core; task 6 đảm bảo attachment access tương thích với toàn bộ resident flow.
