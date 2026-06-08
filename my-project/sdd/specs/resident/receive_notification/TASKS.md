# TASKS: Phân nhỏ PLAN thành các task < 4 giờ

Ghi chú: mỗi task có **mô tả**, **tiêu chí chấp nhận**, và **estimate** (<=4h).

1. Thiết kế API contract cho notification resident
   - Mô tả: Xác định endpoint, query params, response structure, status filter, and error codes.
   - Tiêu chí: Contract rõ ràng; bao gồm list, detail, mark-as-read, và unread count.
   - Estimate: 1.5h

2. Implement auth + resident notification ownership
   - Mô tả: Xác thực JWT, kiểm tra role `RESIDENT`, lấy residentId và phạm vi apartment.
   - Tiêu chí: Trả 401 khi không auth; 403 khi resident truy cập notification không thuộc quyền.
   - Estimate: 2.5h

3. Implement `GET /api/v1/resident/notifications`
   - Mô tả: Node/resident API trả danh sách notification với pagination và status filter.
   - Tiêu chí: Trả `totalUnread`, `notifications`, pagination metadata; filter `all|read|unread`; sort newest first.
   - Estimate: 3.5h

4. Implement `GET /api/v1/resident/notifications/{notificationId}`
   - Mô tả: Trả chi tiết notification và validate ownership.
   - Tiêu chí: Return only resident-owned notification; 403 hoặc 404 khi sai quyền/không tồn tại.
   - Estimate: 3.5h

5. Implement `PATCH /api/v1/resident/notifications/{notificationId}/read`
   - Mô tả: Mark notification read cho resident.
   - Tiêu chí: Update resident notification state; trả `isRead = true` và `readAt`.
   - Estimate: 3h

6. Implement `GET /api/v1/resident/notifications/unread-count`
   - Mô tả: Trả số lượng notification unread của resident.
   - Tiêu chí: `totalUnread` chính xác, nhanh, và bảo mật.
   - Estimate: 2h

7. Validate notification ID and filters
   - Mô tả: Validate `notificationId`, `status`, `page`, `size`.
   - Tiêu chí: Trả `INVALID_NOTIFICATION_ID` hoặc `INVALID_FILTER_VALUE` khi tham số không hợp lệ.
   - Estimate: 2h

8. Optimize notification queries
   - Mô tả: Ensure list query avoids unnecessary joins; use indexes; retrieve only needed fields.
   - Tiêu chí: p95 < 500ms; query plan hợp lý.
   - Estimate: 2h

9. Implement access logging for notification views
   - Mô tả: Log resident read/access attempts và permission failures.
   - Tiêu chí: Log userId, notificationId, action, result, timestamp.
   - Estimate: 2h

10. Write backend tests
    - Mô tả: Unit/integration tests cho notification list, detail, mark-as-read, unread count, permission checks.
    - Tiêu chí: Cover success cases, empty list, invalid IDs, 403, and 404.
    - Estimate: 4h

11. Frontend: Build notification list UI
    - Mô tả: UI hiển thị notification list với unread badge, status filter và empty state.
    - Tiêu chí: Only resident notifications; clear read/unread state; paging hoạt động.
    - Estimate: 4h

12. Frontend: Build notification detail page
    - Mô tả: Hiển thị nội dung notification chi tiết, sender, priority, createdAt, và mark-as-read behavior.
    - Tiêu chí: Full detail rõ ràng; detail call cập nhật `isRead`.
    - Estimate: 4h

13. Review & tài liệu
    - Mô tả: Cập nhật docs/spec, review code và đồng bộ với feature design.
    - Tiêu chí: Tài liệu hoàn chỉnh; ready for review.
    - Estimate: 2h

---
Ghi chú: Task 3-5 là core backend, task 6 giúp badge count chính xác; task 9 tăng tính audit và security.