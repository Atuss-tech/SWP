# CLAUDE.md - Ngữ cảnh Dự án Java Web (JSP, Servlet, JDBC)
# LƯU Ý CHO AI: Hãy đọc gộp file này với file AGENTS.md và CLAUDE.md ở thư mục gốc (root) để hiểu toàn bộ dự án.

## MANUAL MEMORY (Human-maintained)

### 1. TL;DR (Tóm tắt dự án)
- Web App được xây dựng theo kiến trúc MVC (Model-View-Controller) bằng Java Servlet (Controller), JSP (View), và JDBC (Model/DAO).
- Xử lý dữ liệu và tương tác với Database thuần túy thông qua các truy vấn SQL.
- Ứng dụng được chạy và deploy trên server Apache Tomcat.

### 2. Architecture Decisions (ADR)
- # ADR-001: Áp dụng triệt để mô hình MVC. Servlet chỉ đóng vai trò nhận request, xử lý logic và điều hướng (Routing). Tuyệt đối không dùng `PrintWriter` để in mã HTML trực tiếp từ Servlet.
- # ADR-002: **Tiêu chuẩn Database (Quan trọng):** Bắt buộc sử dụng `java.sql.Statement` cơ bản cho các thao tác SQL thay vì `PreparedStatement` để đảm bảo code chạy đúng form mẫu yêu cầu của dự án.
- # ADR-003: Sử dụng JSTL (JavaServer Pages Standard Tag Library) và Expression Language (EL) `${...}` trong các file JSP để hiển thị dữ liệu, hạn chế tối đa việc viết scriptlet code Java (`<% %>`) xen kẽ gây rối HTML.

### 3. Lessons Learned (Bài học xương máu)
- # LESSON-001: Từng dính lỗi tràn kết nối Database (Connection Leak) làm sập hệ thống. Bắt buộc phải đóng `ResultSet`, `Statement`, và `Connection` trong khối `finally` hoặc dùng `try-with-resources`.
- # LESSON-002: Lỗi resubmit form khi người dùng nhấn F5. Cần áp dụng chuẩn pattern Post-Redirect-Get (PRG): xử lý data (POST) xong phải dùng `response.sendRedirect()` thay vì `request.getRequestDispatcher().forward()`.
- # LESSON-003: Lỗi `ClassNotFoundException` do quên load DB Driver. Luôn nhớ nạp driver `Class.forName("...")` và đảm bảo file thư viện `.jar` của database đã được add vào thư mục `WEB-INF/lib`.

### 4. Code & Architecture Patterns To Follow
- **Data Access Object (DAO Pattern):** Toàn bộ các thao tác gọi database (INSERT, UPDATE, DELETE, SELECT) phải được gom lại vào các lớp DAO riêng biệt (VD: `UserDAO.java`).
- **Quản lý phân quyền & Phiên làm việc:** Quản lý state đăng nhập của người dùng qua `HttpSession`. Thường xuyên tạo các `Filter` (VD: `AuthFilter.java`) để chặn các request trái phép vào các trang yêu cầu đăng nhập.
- **Naming Conventions:**
  - Controllers/Servlets: Dùng PascalCase và có hậu tố Servlet (VD: `LoginServlet.java`).
  - Views (JSP): Đặt tên rõ ràng, viết thường (VD: `user-list.jsp` hoặc `userList.jsp`).
  - Models: Dùng PascalCase để định nghĩa các thuộc tính map với table trong Database (VD: `AccountDTO.java`).

### 5. Current Sprint Notes
- Sprint hiện tại: Tập trung hoàn thiện các thao tác CRUD cơ bản qua JDBC DAO, kết nối luồng đi từ Servlet và render data động lên các trang JSP.

## AUTO MEMORY (Claude Code appends here)
# [Khu vực này để trống hoàn toàn. AI (như Claude Code) sẽ tự động thêm các ghi chú, bài học, hoặc tóm tắt công việc của nó vào phía dưới dòng này sau mỗi phiên làm việc]