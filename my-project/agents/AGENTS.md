# AGENTS.md — Quanlychungcu

> Version: 1.0  
> Updated: 2026-05  
> Sprint: 1

---

# 1. PROJECT OVERVIEW

## Project Information

- **Project:** Quanlychungcu — HomeX
- **Type:** Web Application
- **Phase:** In development (Sprint 1)

## AI Role

Senior Full-Stack Engineer, specialized in Java.

## Scope Limitations

- NEVER automatically execute `DROP`, `DELETE`, or `TRUNCATE` on any database without human confirmation.
- NEVER commit or push directly to the `main` or `master` branch.
- NEVER edit the `.env` file or embed secrets into the source code.

---

# 2. TECH STACK (STRICT — MUST NOT BE CHANGED)

| Layer | Technology |
|---|---|
| Backend | Java 17 + Jakarta Servlet 6.0 |
| Frontend | JSP + JSTL + Bootstrap 5 |
| Database | SQL Server 2019 |
| ORM / DB | Plain JDBC (DO NOT use Hibernate/JPA) |
| Authentication | Session-Based Authentication + bcrypt |
| BE Testing |Mockito for HttpServletRequest/HttpServletResponse, or integration test on Tomcat |
| FE Testing |  Manual UI Testing + Selenium/WebDriver optional |
| Server | Apache Tomcat 10.1 |
| Documentation | Swagger / OpenAPI 3.0 |

---

# 3. ARCHITECTURE PRINCIPLES

## Request Routing

The project uses the following architecture model:

```txt
JSP + Jakarta Servlet + Service + DAO + JDBC
```

Servlets are responsible for:

- Receiving requests from the client.
- Reading data from the request.
- Performing basic validation.
- Calling the Service layer.
- Forwarding to JSP or redirecting to another URL.

JSP is only responsible for rendering the user interface.

- NEVER write business logic in JSP.
- NEVER call DAO directly from JSP.

## URL Mapping

All Servlets MUST use clear and understandable URLs.

Examples:

```txt
/login
/logout
/dashboard
/users
/users/create
/users/edit
/apartments
/apartments/create
/tickets
/tickets/create
```

For administration functions, the following prefix should be used:

```txt
/admin/users
/admin/buildings
/admin/apartments
/admin/reports
```

Only JSON APIs should use this pattern:

```txt
/api/v1/{resource}
```

Examples:

```txt
/api/v1/users
/api/v1/apartments
/api/v1/tickets
```

## Response

For requests that render UI pages, Servlets MUST use:

```java
request.getRequestDispatcher("/WEB-INF/views/page.jsp").forward(request, response);
```

Or:

```java
response.sendRedirect(request.getContextPath() + "/dashboard");
```

For JSON APIs, the response should follow this structure:

```json
{
  "success": true,
  "data": {},
  "error": null,
  "meta": {}
}
```

Not every Servlet is required to return JSON.

- JSP pages return HTML.
- Only API endpoints return JSON.

## Error Handling

ALL errors must be handled in a centralized way. Raw exceptions must not be shown to users.

Errors can be handled using one of the following approaches:

- `BaseServlet`
- `ErrorHandler`
- `error.jsp`
- Error page configuration in `web.xml`

Example in `web.xml`:

```xml
<error-page>
    <exception-type>java.lang.Exception</exception-type>
    <location>/WEB-INF/views/error/500.jsp</location>
</error-page>

<error-page>
    <error-code>404</error-code>
    <location>/WEB-INF/views/error/404.jsp</location>
</error-page>
```

NEVER use `System.out.println()` to debug errors.

SLF4J Logger MUST be used to log errors.

Example:

```java
private static final Logger logger = LoggerFactory.getLogger(UserServlet.class);
```

NEVER return raw exception messages to the UI.

Wrong:

```java
request.setAttribute("error", e.getMessage());
```

Correct:

```java
logger.error("Error while processing user request", e);
request.setAttribute("error", "An error occurred. Please try again later.");
```

## Authentication

The project uses Session-Based Authentication.

- NEVER use JWT unless the team has agreed on it.
- NEVER use `SecurityContextHolder`.
- NEVER hardcode `userId`.

After a successful login, user information must be stored in `HttpSession`.

Example:

```java
HttpSession session = request.getSession();
session.setAttribute("currentUser", user);
```

When retrieving the currently logged-in user:

```java
HttpSession session = request.getSession(false);

if (session == null || session.getAttribute("currentUser") == null) {
    response.sendRedirect(request.getContextPath() + "/login");
    return;
}

User currentUser = (User) session.getAttribute("currentUser");
```

Pages that require login MUST go through:

```txt
AuthenticationFilter.java
```

Pages that require authorization MUST go through:

```txt
RoleFilter.java
```

## Authorization

The user's role must be retrieved from the session.

Example:

```java
User currentUser = (User) session.getAttribute("currentUser");
String role = currentUser.getRole();
```

- NEVER hardcode permissions in JSP.
- Permission checks should be placed in a Filter or Service.

If the user is not logged in, redirect to:

```txt
/login
```

If the user does not have permission, forward to:

```txt
/WEB-INF/views/error/403.jsp
```

## Database

ALL database queries MUST go through the DAO layer.

- NEVER write SQL directly in Servlet.
- NEVER write SQL directly in JSP.
- NEVER write SQL directly in Service unless absolutely necessary.

DAO uses plain JDBC with:

- `Connection`
- `PreparedStatement`
- `ResultSet`

Example:

```java
String sql = "SELECT * FROM users WHERE email = ?";

try (
    Connection conn = DBConnectionUtil.getConnection();
    PreparedStatement ps = conn.prepareStatement(sql)
) {
    ps.setString(1, email);

    try (ResultSet rs = ps.executeQuery()) {
        if (rs.next()) {
            // map ResultSet to User object
        }
    }
}
```

`PreparedStatement` MUST be used.

NEVER concatenate SQL strings directly from user input.

Wrong:

```java
String sql = "SELECT * FROM users WHERE email = '" + email + "'";
```

Correct:

```java
String sql = "SELECT * FROM users WHERE email = ?";
PreparedStatement ps = conn.prepareStatement(sql);
ps.setString(1, email);
```

## Transaction

Business operations involving multiple related database operations must use transactions.

Examples:

- Create invoice + create invoice details.
- Create apartment + create apartment members.
- Create repair ticket + create attachment files.

Principle:

```java
conn.setAutoCommit(false);

try {
    // operation 1
    // operation 2
    conn.commit();
} catch (Exception e) {
    conn.rollback();
    throw e;
}
```

## Migration / Database Scripts

NEVER automatically run scripts containing:

```txt
DROP
DELETE
TRUNCATE
ALTER
migration scripts that change table structures
```

unless approved by the Tech Lead or the person responsible for the database.

Database scripts must be stored in:

```txt
database/
├── schema.sql
├── seed.sql
└── migration/
```

## Layering Rules

- Servlet only handles request/response.
- Service handles business logic.
- DAO handles database queries.
- Model represents data.
- JSP only renders the UI.

Standard flow:

```txt
Browser
   ↓
Servlet
   ↓
Service
   ↓
DAO
   ↓
Database
   ↓
DAO
   ↓
Service
   ↓
Servlet
   ↓
JSP
   ↓
Browser
```

---

# 4. FILE NAMING RULES & STRUCTURE

## Backend Java — Jakarta Servlet + JDBC

```txt
src/main/java/com/quanlychungcu/
├── controller/        # Servlets handling requests: {Resource}Servlet.java
├── service/           # Business logic: {Resource}Service.java
├── service/impl/      # Service implementations: {Resource}ServiceImpl.java
├── dao/               # Database queries using JDBC: {Resource}DAO.java
├── model/             # Entity / JavaBean: {Resource}.java
├── dto/               # DTO if needed: {Resource}DTO.java
├── filter/            # AuthenticationFilter.java, RoleFilter.java
├── util/              # DBConnectionUtil.java, PasswordUtil.java, ValidationUtil.java
├── exception/         # Custom exceptions: AppException.java, ValidationException.java
└── constant/          # Constants: RoleConstant.java, StatusConstant.java
```

## Frontend JSP

```txt
src/main/webapp/
├── WEB-INF/
│   ├── views/
│   │   ├── layout/
│   │   │   ├── header.jsp
│   │   │   ├── sidebar.jsp
│   │   │   └── footer.jsp
│   │   ├── auth/
│   │   │   └── login.jsp
│   │   ├── dashboard/
│   │   │   └── index.jsp
│   │   ├── users/
│   │   │   ├── list.jsp
│   │   │   ├── create.jsp
│   │   │   ├── edit.jsp
│   │   │   └── detail.jsp
│   │   ├── buildings/
│   │   │   ├── list.jsp
│   │   │   ├── create.jsp
│   │   │   ├── edit.jsp
│   │   │   └── detail.jsp
│   │   ├── apartments/
│   │   │   ├── list.jsp
│   │   │   ├── create.jsp
│   │   │   ├── edit.jsp
│   │   │   └── detail.jsp
│   │   ├── tickets/
│   │   │   ├── list.jsp
│   │   │   ├── create.jsp
│   │   │   ├── edit.jsp
│   │   │   └── detail.jsp
│   │   └── error/
│   │       ├── 403.jsp
│   │       ├── 404.jsp
│   │       └── 500.jsp
│   └── web.xml        # If XML configuration is used instead of annotations
│
├── assets/
│   ├── css/
│   ├── js/
│   ├── images/
│   └── vendor/
│
└── index.jsp
```

## Database Scripts

```txt
database/
├── schema.sql         # Table creation script
├── seed.sql           # Sample data
└── migration/         # Database change scripts by version
```

## Java Naming Rules

Servlets must follow this format:

```txt
{Resource}Servlet.java
```

Services must follow this format:

```txt
{Resource}Service.java
{Resource}ServiceImpl.java
```

DAOs must follow this format:

```txt
{Resource}DAO.java
```

Models must follow this format:

```txt
{Resource}.java
```

Filters must follow this format:

```txt
{Name}Filter.java
```

Utils must follow this format:

```txt
{Name}Util.java
```

## JSP Naming Rules

JSP file names must be lowercase.

If a name has multiple words, use hyphens (`-`).

Correct examples:

```txt
login.jsp
list.jsp
create.jsp
edit.jsp
detail.jsp
change-password.jsp
access-denied.jsp
```

Avoid:

```txt
UserList.jsp
CreateUser.jsp
user_list.jsp
```

## JSP Rules

JSP files must be placed inside:

```txt
/WEB-INF/views/
```

Users must not be able to access JSP files directly via URL.

Servlets must forward to JSP files.

Example:

```java
request.getRequestDispatcher("/WEB-INF/views/users/list.jsp").forward(request, response);
```

JSP is only used to display data.

- NEVER write SQL in JSP.
- NEVER call DAO in JSP.
- Minimize scriptlets `<% %>`.
- Prefer JSTL and EL.

Correct example:

```jsp
<c:forEach var="user" items="${users}">
    <tr>
        <td>${user.fullName}</td>
        <td>${user.email}</td>
        <td>${user.role}</td>
    </tr>
</c:forEach>
```

---

# 5. FORBIDDEN PATTERNS

## JSP / Frontend

NEVER use React in this project if the finalized stack is JSP + Jakarta Servlet.

NEVER use React folders such as:

```txt
components/
pages/
hooks/
types/
```

NEVER use TypeScript files such as:

```txt
.ts
.tsx
```

NEVER write complex Java code in JSP.

Minimize scriptlets:

```jsp
<% %>
```

Prefer JSTL and Expression Language.

Correct:

```jsp
<c:forEach var="user" items="${users}">
    <tr>
        <td>${user.fullName}</td>
        <td>${user.email}</td>
        <td>${user.role}</td>
    </tr>
</c:forEach>
```

Wrong:

```jsp
<%
    List<User> users = userDAO.findAll();
    for (User user : users) {
        out.println(user.getFullName());
    }
%>
```

- NEVER call DAO directly from JSP.
- NEVER write SQL in JSP.
- NEVER handle login in JSP.
- NEVER handle authorization in JSP.
- NEVER place business logic in JSP.

JSP must only be used to display data passed from the Servlet.

## Java / Backend

NEVER use:

```java
System.out.println()
```

SLF4J Logger MUST be used.

Example:

```java
private static final Logger logger = LoggerFactory.getLogger(UserServlet.class);
```

NEVER return raw exception messages to the UI or client.

Wrong:

```java
request.setAttribute("error", e.getMessage());
```

Correct:

```java
logger.error("Error while processing request", e);
request.setAttribute("error", "An error occurred. Please try again later.");
```

NEVER place business logic in Servlet.

Servlets are only allowed to:

- Receive request.
- Read parameters.
- Perform basic validation.
- Call Service.
- Forward to JSP or redirect.

Business logic MUST be placed in the Service layer.

SQL MUST be placed in the DAO layer.

## Servlet

- NEVER write SQL in Servlet.
- NEVER handle complex business logic in Servlet.
- NEVER hardcode `userId` in Servlet.
- NEVER repeatedly check authorization in multiple Servlets if it can be handled by Filter.

Wrong:

```java
int userId = 1;
```

Correct:

```java
HttpSession session = request.getSession(false);
User currentUser = (User) session.getAttribute("currentUser");
```

Servlets that require login MUST be protected by:

```txt
AuthenticationFilter.java
```

Servlets that require authorization MUST be protected by:

```txt
RoleFilter.java
```

## Service

- NEVER write SQL directly in Service.
- Service only handles business logic and calls DAO.
- NEVER directly receive `HttpServletRequest` or `HttpServletResponse` in Service.
- NEVER let Service depend on JSP.

Wrong:

```java
public List<User> getUsers(HttpServletRequest request) {
    // handle request inside service
}
```

Correct:

```java
public List<User> getUsers() {
    return userDAO.findAll();
}
```

## DAO / JDBC

ALL database queries MUST be placed in DAO.

NEVER concatenate SQL strings directly from user input.

`PreparedStatement` MUST be used.

Wrong:

```java
String sql = "SELECT * FROM users WHERE email = '" + email + "'";
```

Correct:

```java
String sql = "SELECT * FROM users WHERE email = ?";
PreparedStatement ps = conn.prepareStatement(sql);
ps.setString(1, email);
```

NEVER forget to close:

- `Connection`
- `PreparedStatement`
- `ResultSet`

Prefer try-with-resources.

Correct:

```java
try (
    Connection conn = DBConnectionUtil.getConnection();
    PreparedStatement ps = conn.prepareStatement(sql);
    ResultSet rs = ps.executeQuery()
) {
    while (rs.next()) {
        // map result set
    }
}
```

## Authentication and Authorization

The project uses Session-Based Authentication.

NEVER use JWT unless the team has agreed on it.

NEVER use:

```txt
SecurityContextHolder
JwtAuthFilter
JwtConfig.java
SecurityConfig.java
```

if the project is plain Jakarta Servlet.

NEVER store sensitive information in session, such as:

- password
- passwordHash
- token
- OTP code

Only necessary information should be stored in session:

```java
session.setAttribute("currentUser", user);
```

Or preferably, store a reduced object:

```java
session.setAttribute("currentUser", userSessionDTO);
```

When logging out, the session MUST be invalidated:

```java
session.invalidate();
```

## Security

NEVER hardcode:

- database username
- database password
- database connection string
- API key
- secret key

Sensitive information MUST be loaded from environment variables or configuration files that are not committed to Git.

Example:

```env
DB_URL=jdbc:sqlserver://localhost:1433;databaseName=QuanLyChungCu
DB_USERNAME=sa
DB_PASSWORD=your_password
```

NEVER commit files containing real secrets to Git.

NEVER log sensitive fields:

- password
- passwordHash
- token
- OTP
- Citizen ID / National ID if unnecessary
- sensitive personal information

Wrong:

```java
logger.info("Login password: " + password);
```

Correct:

```java
logger.info("User login attempt with email: {}", email);
```

## Database

NEVER automatically run dangerous commands without confirmation:

```sql
DROP TABLE
DELETE FROM
TRUNCATE TABLE
ALTER TABLE
```

NEVER run migration scripts without approval from the Tech Lead or the database owner.

NEVER directly modify the production database without backup.

Database scripts must be stored in:

```txt
database/
├── schema.sql
├── seed.sql
└── migration/
```

## Files / Classes Not Used in This Structure

Do NOT use:

```txt
SecurityConfig.java
JwtConfig.java
GlobalExceptionHandler.java
```

if the project is plain Jakarta Servlet.

Do NOT use:

```txt
Repository
JDBC Template
Hibernate
JPA
Spring Security
```

if the project has been finalized as JSP + Servlet + plain JDBC.

With plain JDBC, use:

```txt
DAO
PreparedStatement
DBConnectionUtil
AuthenticationFilter
RoleFilter
HttpSession
```

---

# 6. DEFINITION OF DONE (DoD)

Before reporting that the work is done, the following checklist MUST be reviewed.

## Backend — Jakarta Servlet + JDBC

- Servlet handles the request/response flow correctly.
- Servlet does not contain complex business logic.
- Servlet does not write SQL directly.
- Service handles the business logic correctly.
- DAO contains all database queries.
- DAO uses `PreparedStatement` and does not concatenate SQL from user input.
- `Connection`, `PreparedStatement`, and `ResultSet` are properly closed using try-with-resources.
- Multi-step business operations use transactions when needed.
- No `System.out.println()` remains in the code.
- SLF4J Logger is used for error logging.

## Frontend — JSP/JSTL

- JSP correctly displays data passed from Servlet.
- JSP does not directly call DAO.
- JSP does not write SQL.
- JSP does not contain business logic.
- Scriptlets `<% %>` are minimized.
- JSTL and Expression Language are preferred.
- Important JSP files are placed inside:

```txt
/WEB-INF/views/
```

- The UI works correctly with Bootstrap 5.

## Authentication / Authorization

- Session-based login works correctly.
- After login, the user is stored in `HttpSession`.
- `userId` is not hardcoded.
- Password, passwordHash, token, and OTP are not stored in session.
- Logout calls `session.invalidate()`.
- `AuthenticationFilter` blocks pages that require login.
- `RoleFilter` blocks pages that do not match the user's role.
- Users without permission are forwarded to `403.jsp`.
- Users who are not logged in are redirected to `/login`.

## Database

- Database schema runs successfully on SQL Server 2019.
- Table creation script is stored in:

```txt
database/schema.sql
```

- Sample data script is stored in:

```txt
database/seed.sql
```

- `DROP`, `DELETE`, `TRUNCATE`, and `ALTER` are not automatically executed without confirmation.
- Primary keys, foreign keys, unique constraints, and check constraints have been reviewed.
- Sample data is sufficient to test the main screens.

## Testing

- Unit tests have been written for important Service methods using JUnit 5 + Mockito.
- DAO has been tested for at least the main cases.
- Login tests cover the following cases:
  - correct login
  - wrong password
  - account does not exist
  - account is locked
- Authorization tests cover all roles:
  - ADMIN
  - BQL
  - RESIDENT
  - TECHNICIAN
  - GUARD
- Main CRUD functions have been tested:
  - Users
  - Buildings
  - Apartments
  - Apartment Members
  - Tickets
  - Notifications
- `mvn test` runs successfully with no errors.
- The `.war` file builds successfully.
- The application deploys successfully to Apache Tomcat 10.x.

## Code Quality

- No `TODO` / `FIXME` comments remain in the submitted code.
- No serious duplicated code.
- No real secrets in the source code.
- No `.env` file or file containing real passwords is committed.
- Sensitive information is not logged:
  - password
  - passwordHash
  - token
  - OTP
  - sensitive personal information
- Package, class, and method names are clear and follow conventions.
- Code has been formatted before commit.

## Git / Pull Request

- Code is committed to a separate branch.
- PR targets the `develop` branch.
- NEVER target `main`, `master`, or `production`.
- Commit messages follow Conventional Commits.
- Do not combine multiple unrelated features in one commit.
- PR description clearly explains:
  - what was done
  - what was tested
  - remaining limitations, if any

---

# 7. GIT CONVENTIONS

## Branch Naming

Branch names must follow this structure:

```txt
<type>/<ticket-id>-short-description
```

Valid branch types:

```txt
feature/
bugfix/
hotfix/
refactor/
docs/
test/
chore/
```

Examples:

```txt
feature/HOMEX-42-add-session-login
bugfix/HOMEX-55-fix-bql-authorization-error
refactor/HOMEX-61-split-user-dao
docs/HOMEX-70-update-db-schema
test/HOMEX-73-add-user-service-test
```

## Commit Message

Commit messages must follow Conventional Commits:

```txt
<type>(<scope>): <description>
```

Valid commit types:

```txt
feat
fix
refactor
test
docs
chore
style
```

Correct examples:

```txt
feat(auth): add session-based login
fix(user): prevent duplicate email when creating account
refactor(apartment): move processing logic to service
test(ticket): add unit tests for ticket service
docs(db): update apartment management schema
chore(config): update tomcat configuration
style(jsp): format login UI
```

Avoid:

```txt
update code
fix bug
done
sua loi
commit lan 1
```

## Commit Rules

- NEVER commit directly to `main` or `master`.
- NEVER commit secrets, passwords, or `.env` files.
- NEVER combine multiple unrelated features in one commit.
- Each commit should represent one clear change.
- ALL commits should reference the ticket ID in the scope or body if available.

Before committing, run:

```bash
mvn test
```

If there are database changes, clearly mention them in the commit or PR.

## Pull Request

All PRs must target:

```txt
develop
```

NEVER create PRs directly to:

```txt
main
master
production
```

PRs must include a clear description:

```md
## What was done
- ...

## What was tested
- ...

## Screenshots, if any
- ...

## Notes
- ...
```

---

# 8. CURRENT SPRINT CONTEXT (SPRINT 1)

| Field | Value |
|---|---|
| Sprint | Sprint 1 — Foundation |
| Focus | Setup project structure, Session Auth, Role Filter, DB schema |
| Tech Stack | JSP + Jakarta Servlet + JDBC + SQL Server |
| Server | Apache Tomcat 10.x |
| Active specs | `docs/specs/auth.spec.md`, `docs/specs/db-schema.spec.md` |
| Blocked | Need to finalize role details and authorization flows for ADMIN, BQL, RESIDENT, TECHNICIAN, GUARD |

## Sprint 1 Goals

- Set up the Maven Web Application project.
- Configure the application to run on Apache Tomcat 10.x.
- Create the standard package structure:

```txt
controller/
service/
service/impl/
dao/
model/
dto/
filter/
util/
exception/
constant/
```

- Create the standard JSP structure:

```txt
src/main/webapp/WEB-INF/views/
```

- Create the initial database schema for:
  - users
  - buildings
  - apartments
  - apartment_members
  - user_buildings
  - work_schedules
  - notifications
  - tickets
  - ticket_attachments
- Implement Session-Based login.
- Implement logout.
- Implement `AuthenticationFilter`.
- Implement `RoleFilter`.
- Create error pages:
  - `403.jsp`
  - `404.jsp`
  - `500.jsp`
- Create a basic role-based dashboard.
- Create sample data for testing.

## Sprint Notes

This sprint does not prioritize a fully polished UI.

This sprint prioritizes:

- correct architecture
- stable login/logout
- correct authorization
- correct database relationships
- working basic CRUD
- no JWT unless agreed by the team
- no Spring Boot if the finalized stack is plain Jakarta Servlet
- no React if the finalized frontend is JSP/JSTL

Update this section at the beginning of each sprint.
