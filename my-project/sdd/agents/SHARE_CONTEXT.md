# SHARED CONTEXT - BẢN THIẾT KẾ MVC (Hệ thống Java Servlet + JSP)

## LAST UPDATED: 2026-06-08
## Architecture: Model - View - Controller (Server-Side Rendering)

---

## 1. LUỒNG XỬ LÝ (Controller & View Mapping)
Quy định luồng đi của dữ liệu từ trang giao diện tới Servlet xử lý.

**Chức năng: Xuất báo cáo (Export Report)**
* **Trang nhập liệu (View):** `report-form.jsp` (Chứa `<form action="exportReport" method="POST">`)
* **Controller hứng Request:** `ExportReportServlet.java` (Mapping `@WebServlet("/exportReport")`)
* **Trang kết quả (View):** `export-result.jsp` hoặc `error.jsp`
* **Status:** IN PROGRESS

---

## 2. DATA TRANSFER (Dữ liệu truyền nhận)
Định nghĩa các tham số được gửi từ Form HTML lên Servlet và các Attribute được Servlet đẩy về lại JSP.

**Request Parameters (Form Data từ JSP -> Servlet):**
* `reportType` (String) - VD: "sales", "inventory"
* `startDate` (String - Format: YYYY-MM-DD)
* `endDate` (String - Format: YYYY-MM-DD)
* *Cách lấy:* `request.getParameter("reportType")`

**Response Attributes (Servlet -> JSP kết quả):**
* `isSuccess` (Boolean) - Xác định xuất thành công hay không.
* `message` (String) - Câu thông báo cho người dùng.
* `reportData` (List<Object> / DTO) - Dữ liệu thực tế để trang JSP dùng vòng lặp JSTL `<c:forEach>` in ra bảng.
* *Cách gán:* `request.setAttribute("message", "Xuất báo cáo thành công!");`

---

## 3. SERVLET & JSP CONVENTIONS (Quy ước lập trình)
* **Xử lý Request:** Lấy dữ liệu bằng `request.getParameter()`. Nhớ kiểm tra `null` hoặc chuỗi rỗng (`""`) trước khi xử lý logic để tránh `NullPointerException`.
* **Xử lý Chuyển hướng (Navigation):** * Nếu xử lý thành công và cần hiển thị dữ liệu: Dùng `request.getRequestDispatcher("export-result.jsp").forward(request, response);`
    * Nếu là thao tác Insert/Update/Delete làm thay đổi DB: Nên dùng `response.sendRedirect()` để tránh lỗi submit lại form khi user F5 (Post/Redirect/Get pattern).
* **Hiển thị dữ liệu (JSP):** Khuyến khích dùng **JSTL** (như `<c:if>`, `<c:forEach>`) và **EL** (`${message}`) thay vì viết code scriptlet Java `<% ... %>` trực tiếp vào file JSP.

---

## 4. ENVIRONMENT & INFRASTRUCTURE
* **Web Server:** Apache Tomcat
* **Local Development URL:** `http://localhost:8080/my-app`
* **Database Driver:** JDBC