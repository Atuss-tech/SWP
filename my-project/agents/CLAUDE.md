# CLAUDE.md — Apartment Management System v1.0

## TL;DR — Read First in 60 Seconds

A comprehensive apartment management system for managing residents, apartments, buildings, service fees, technical issues, work schedules, internal notifications, and role-based user management.

**Backend:** Java 17 + Jakarta Servlet 6.0 + JDBC
**Frontend:** JSP + JSTL + Bootstrap 5
**Database:** SQL Server 2019
**Authentication:** Session-Based Authentication + bcrypt
**Server:** Apache Tomcat 10.1

---

## Async Processing

Use `ExecutorService` for:

* Sending OTP emails
* Sending internal notifications
* Writing audit logs when needed

Use schedulers for:

* Generating monthly invoices
* Scanning overdue debts
* Cleaning expired OTP records
* Reminding work schedules / unresolved issues

---

## Realtime

Realtime is not required in Sprint 1.

If realtime features are needed in later phases, WebSocket can be considered for:

* Internal notifications
* Technical issue status updates
* Payment notifications

---

## Session

* Use `HttpSession` from Jakarta Servlet.
* Do not use JWT unless the team officially agrees.
* Do not use Redis for session storage in the current phase.

---

## CI/CD

The current phase prioritizes building a WAR file and deploying it to Apache Tomcat.

Possible future upgrades:

* GitHub Actions
* Docker
* VPS / Cloud Server
* Kubernetes only if the system truly requires large-scale deployment

---

# SYSTEM ARCHITECTURE

## Main Modules

| Module                  | URL Prefix                              | Description                                            | Package                    |
| ----------------------- | --------------------------------------- | ------------------------------------------------------ | -------------------------- |
| Auth Module             | `/login`, `/logout`, `/forgot-password` | Login, logout, OTP, role-based authorization           | `/controller/auth`         |
| User Management Module  | `/admin/users`                          | Manage Admin, BQL, residents, technicians, guards      | `/controller/user`         |
| Notification Module     | `/notifications`                        | Send and view scoped notifications                     | `/controller/notification` |
| Request / Ticket Module | `/tickets`                              | Repair requests, incidents, resident feedback          | `/controller/ticket`       |
| Schedule Module         | `/schedules`                            | Guard shifts and technician schedules                  | `/controller/schedule`     |
| Finance Module          | `/finance`                              | Invoices, debts, fee reports                           | `/controller/finance`      |
| Payment Module          | `/payments`                             | Payment records and payment history                    | `/controller/payment`      |
| Building Module         | `/buildings`                            | Buildings, floors, apartments, residents in apartments | `/controller/building`     |
| Technical Module        | `/technical`                            | Receive and update technical issue status              | `/controller/technical`    |

---

## Standard Architecture

```txt
Browser
   ↓
Servlet
   ↓
Service
   ↓
DAO
   ↓
SQL Server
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

## Mandatory Principles

* Servlet only handles request and response.
* Service handles business logic.
* DAO handles all SQL operations.
* JSP only displays data.
* Do not write SQL inside JSP.
* Do not call DAO directly from JSP.
* Do not write complex business logic inside Servlet.
* Use `PreparedStatement` for every query that contains user input.
* Do not use Hibernate/JPA.
* Do not use Spring Boot if the project has been finalized as a pure Jakarta Servlet project.

---

# AUTHENTICATION AND AUTHORIZATION FLOW

## Login Flow

User enters credentials.

```txt
LoginServlet (POST /login)
    -> UserDAO: SELECT user WHERE username = ?
    -> PasswordUtil: verify bcrypt password
```

If login fails:

```txt
Failed attempts >= 5
    -> UserDAO: UPDATE users SET locked = 1
    -> forward back to login.jsp with a proper message
```

---

## Forgot Password Flow

```txt
ForgotPasswordServlet (GET /forgot-password)
ForgotPasswordServlet (POST /forgot-password)
    -> generate OTP
    -> store OTP with expiration time
    -> send OTP via email if email configuration is available
```

---

## OTP Verification Flow

```txt
OtpServlet (POST /verify-otp)
    -> OTPDAO: verify OTP
    -> UserDAO: UPDATE password_hash
```

---

## Successful Login

```java
HttpSession session = request.getSession();
session.setAttribute("currentUser", userSessionDTO);
```

---

## Role-Based Redirect

```txt
ADMIN       -> /admin/dashboard
BQL         -> /bql/dashboard
RESIDENT    -> /resident/dashboard
TECHNICIAN  -> /technical/dashboard
GUARD       -> /guard/dashboard
```

Pages that require login must go through:

```txt
AuthenticationFilter
```

Pages that require authorization must go through:

```txt
RoleFilter
```

---

## Do Not Use

Do not use the following unless the team officially changes the architecture:

```txt
JWT
Refresh Token
JwtFilter
JwtUtil
SecurityContextHolder
Spring Security
API Gateway
```

---

# MONTHLY SERVICE FEE FLOW

The scheduler runs on the first day of every month.

```txt
MonthlyInvoiceScheduler
    -> FinanceService.generateMonthlyInvoices()
    -> InvoiceDAO: INSERT invoice for each apartment
```

An invoice may include:

* Management fee
* Service fee
* Electricity fee
* Water fee
* Parking fee
* Repair fee if applicable
* Previous month debt if applicable

After invoices are generated:

```txt
NotificationService
    -> NotificationDAO: INSERT notification
    -> residents receive new invoice notifications
```

---

## Payment Flow

Resident opens:

```txt
/payments
```

Then:

```txt
PaymentServlet
    -> display unpaid invoices
```

When a resident makes a payment:

```txt
PaymentServlet (POST /payments/pay)
    -> PaymentService
    -> PaymentDAO: INSERT payment
    -> InvoiceDAO: UPDATE invoice SET status = PAID if fully paid
    -> NotificationDAO: INSERT successful payment notification
```

In Sprint 1:

* Prioritize manual payment recording.
* VNPay/MoMo integration is not required.
* If VNPay/MoMo is integrated later, a separate payment callback design and idempotency check are required.

---

# RESIDENT REQUEST FLOW

Residents submit repair, maintenance, or incident feedback requests.

```txt
TicketServlet (POST /tickets/create)
    -> TicketService.createTicket()
    -> TicketDAO: INSERT ticket
    -> TicketAttachmentDAO: INSERT attachment if images exist
    -> NotificationDAO: notify BQL
```

BQL receives and assigns the ticket:

```txt
BQLTicketServlet (POST /tickets/assign)
    -> TicketService.assignTicket()
    -> TicketDAO: UPDATE assigned_to, status = ASSIGNED
    -> NotificationDAO: notify technician
```

Technician handles the ticket:

```txt
TechnicalServlet (POST /technical/tickets/update)
    -> TicketService.updateStatus()
    -> TicketDAO: UPDATE status = IN_PROGRESS / DONE
    -> NotificationDAO: notify BQL and resident
```

If the request is related to moving items:

```txt
MovingRequestServlet
    -> MovingScheduleDAO or TicketDAO depending on DB design
    -> notify guard
```

---

## Ticket Access Rules

* Residents can only view tickets related to their own apartment.
* BQL can only view tickets in the building they manage.
* Technicians can only view tickets assigned to them.
* Guards can only view security-related or moving-related requests if authorized.

---

# DEBT AND OVERDUE DEBT WARNING FLOW

The scheduler runs daily at 08:00.

```txt
DebtScheduler
    -> FinanceService.checkOverdueInvoices()
    -> InvoiceDAO: SELECT invoice WHERE status = UNPAID AND due_date < current_date
```

If overdue debts exist:

```txt
NotificationService
    -> NotificationDAO: INSERT overdue debt reminder notification
```

BQL views debts:

```txt
FinanceServlet (GET /finance/debts)
    -> FinanceService.getDebtSummaryByBuilding()
    -> InvoiceDAO: SELECT total debt by building / apartment
    -> forward finance/debts.jsp
```

Financial reports:

```txt
FinanceServlet (GET /finance/reports)
    -> FinanceService.getMonthlyReport()
    -> InvoiceDAO / PaymentDAO: SELECT total revenue, total debt, payment rate
```

Audit log if needed:

```txt
AuditDAO: INSERT audit_log
```

Kafka is not required in the current phase.

---

# NOTIFICATION FLOW FROM BUILDING MANAGEMENT

BQL creates a notification:

```txt
NotificationServlet (GET /notifications/create)
    -> display notification creation form
```

Send notification:

```txt
NotificationServlet (POST /notifications/create)
    -> NotificationService.createNotification()
    -> resolve target
    -> NotificationDAO: INSERT notification
```

Available targets:

```txt
ALL
BUILDING
APARTMENT
USER
STAFF
```

Residents / staff read notifications:

```txt
NotificationServlet (GET /notifications)
    -> NotificationService.getNotificationsForCurrentUser()
    -> NotificationDAO: SELECT notifications by user / role / building
```

Mark as read:

```txt
NotificationServlet (POST /notifications/read)
    -> NotificationDAO: UPDATE notification SET is_read = 1, read_at = current_timestamp
```

---

## Notification Rules

* Do not hardcode `userId`.
* Get `currentUser` from `HttpSession`.
* Do not let JSP query notifications directly.
* Do not allow residents to read notifications from another apartment or building.

---

# RESIDENT AND APARTMENT MANAGEMENT FLOW

BQL manages residents:

```txt
ResidentServlet (GET /residents)
    -> ResidentService.getResidentsByBuilding()
    -> forward residents/list.jsp
```

Create / update resident:

```txt
ResidentServlet (POST /residents/create)
    -> ResidentService.createResident()
    -> UserDAO: INSERT users if the resident needs a login account
    -> ApartmentMemberDAO: INSERT apartment_members
```

Assign resident to apartment:

```txt
ApartmentMemberDAO
    -> INSERT apartment_members
    -> update is_owner, is_primary_contact if needed
```

Update apartment status:

```txt
ApartmentDAO
    -> UPDATE apartments SET status = OCCUPIED / VACANT / MAINTENANCE
```

Store residence history if a separate table exists:

```txt
ResidenceHistoryDAO
    -> INSERT residence_history
```

If the database should remain compact:

* Prefer using `apartment_members` to manage people living in an apartment.
* Do not create a separate `resident` table if `users + apartment_members` is enough.
* Do not duplicate resident information across multiple tables.

---

## Account Rules

* Each apartment may have one primary representative account for login.
* Family members can be stored in `apartment_members` but do not necessarily need login accounts.
* The primary contact is the main contact person of the apartment.

---

# TECHNICAL ISSUE FLOW

BQL creates or receives an issue:

```txt
TicketServlet / TechnicalServlet
    -> TicketService.createOrAssignTicket()
    -> TicketDAO: INSERT or UPDATE ticket
```

Technician accepts the task:

```txt
TechnicalServlet (POST /technical/tickets/accept)
    -> TicketDAO: UPDATE status = IN_PROGRESS, received_at = current_timestamp
```

Technician updates the result:

```txt
TechnicalServlet (POST /technical/tickets/update)
    -> TicketLogDAO: INSERT ticket_log if available
    -> TicketDAO: UPDATE status = DONE / CANCELLED
```

Send result notification:

```txt
NotificationService
    -> NotificationDAO: INSERT notification for BQL and resident
```

---

## Technical Issue Rules

* Technicians can only view assigned tasks.
* Residents are not allowed to change ticket status.
* Do not delete tickets directly without confirmation.
* If a ticket needs to be canceled, use `status = CANCELLED` instead of `DELETE`.

---

# GUARD WORK SCHEDULE FLOW

BQL assigns work shifts:

```txt
WorkScheduleServlet (POST /schedules/create)
    -> WorkScheduleService.assignShift()
    -> WorkScheduleDAO: INSERT work_schedules
```

Guard views schedule:

```txt
GuardScheduleServlet (GET /guard/schedules)
    -> WorkScheduleService.getScheduleForGuard()
    -> WorkScheduleDAO: SELECT shifts WHERE user_id = currentUser.id
```

Guard acknowledges shift:

```txt
GuardScheduleServlet (POST /guard/schedules/ack)
    -> WorkScheduleDAO: UPDATE ack = 1
```

Moving request:

```txt
MovingRequestServlet
    -> TicketDAO or MovingRequestDAO
    -> BQL approves
    -> Guard receives notification
```

---

## Guard Schedule Rules

* Guards can only view their own schedules.
* BQL can only assign schedules to staff in their managed building.
* ADMIN can view all schedules.

---

# RBAC — ROLE-BASED ACCESS CONTROL

| Role       | Description                                                                 |
| ---------- | --------------------------------------------------------------------------- |
| ADMIN      | System administrator, full access to all data                               |
| BQL        | Building management, manages only the assigned building                     |
| RESIDENT   | Resident, views own apartment information, submits requests, views invoices |
| TECHNICIAN | Technician, views and handles assigned issues                               |
| GUARD      | Guard, views shifts and security-related requests                           |

---

## Authorization Rules

### ADMIN

* Manage all users.
* Manage all buildings.
* Assign BQL to buildings.
* View all reports.
* Configure the system.

### BQL

* Manage only the assigned building.
* Manage apartments in their building.
* Manage residents in their building.
* Receive and assign tickets.
* Create notifications for residents / staff in their building.
* View financial reports of their building.

### RESIDENT

* View their own apartment information.
* View invoices of their own apartment.
* Submit repair requests / incident reports.
* View notifications related to themselves or their apartment.
* Cannot view data from other apartments.

### TECHNICIAN

* View assigned tickets.
* Update ticket status.
* Cannot view financial reports.
* Cannot manage residents.

### GUARD

* View own work schedule.
* View moving / security requests if assigned.
* Cannot view financial data.
* Cannot modify resident information.

---

## Auth Flow

* Use Session-Based Authentication.
* Do not use JWT in the current architecture.
* RBAC checks are handled by `RoleFilter` and the Service layer.
* JSP may show or hide buttons based on role, but JSP must not be the main place for security decisions.

---

## Important Business Rules

* Each BQL is assigned by the Admin to manage exactly one building.
* BQL cannot view or modify data from another building.
* Residents can only access data related to their own apartment.
* Do not hardcode roles or user IDs in Servlet/JSP.

---

# IMPORTANT ARCHITECTURE DECISIONS — ADR

## ADR-001: Do Not Use Kafka in the Current Phase

### Reason

The current project is a Java Servlet + JDBC + JSP application running on Tomcat. Kafka increases deployment, operation, and debugging complexity.

### Decision

* Do not use Kafka in Sprint 1.
* Tasks such as notifications, audit logs, and OTP emails can be handled by Service or `ExecutorService`.
* If the system grows and has many payment / notification / audit events, Kafka or RabbitMQ can be considered later.

### Trade-off

* Simpler and easier to implement correctly.
* Not optimized for a large event-driven system yet.

---

## ADR-002: Do Not Split into Microservices in the Current Phase

### Reason

The current project fits a monolithic web application model:

```txt
Servlet + Service + DAO + JSP
```

Splitting into services such as `fee-service`, `resident-service`, and `payment-service` would add unnecessary complexity.

### Decision

* Keep one Maven Web Application project.
* Divide modules by package.
* Do not split into multiple independent services.
* Do not use an API Gateway.

### Trade-off

* Easier to develop, debug, and deploy.
* The system can be split into modules or services later if needed.

---

## ADR-003: Use JDBC PreparedStatement for Database Access

### Reason

The project has finalized Plain JDBC and does not use Hibernate/JPA.

### Decision

* Place all database queries inside DAO.
* Use `PreparedStatement`.
* Do not concatenate SQL strings from user input.
* Aggregated SQL for financial reports is allowed, but it must still be placed inside DAO.

### Trade-off

* Better SQL control.
* More code than ORM.
* Must be careful when mapping `ResultSet` to Model/DTO.

---

## ADR-004: Realtime Is Not Required in Sprint 1

### Reason

WebSocket can be useful for realtime notifications, but it is not necessary in the foundation phase.

### Decision

* Sprint 1 uses database-stored notifications.
* Users can view notifications when entering the page or refreshing.
* Simple polling can be used if needed.
* WebSocket is reserved for later phases.

### Trade-off

* Easier to implement.
* Not fully realtime.
* Reduces system risk.

---

## ADR-005: Store Uploaded Images / Documents Safely

### Reason

Tickets may include issue images, resident documents, or attachments.

### Decision

* Do not store files directly in the database unless necessary.
* Store files in a configured `uploads` or storage directory.
* The database only stores metadata:

  * filename
  * path
  * mime_type
  * size
  * uploaded_by
* Do not delete files in `/data` or `/uploads` without confirmation.

### Trade-off

* Easier to implement than MinIO/S3.
* The uploads folder must be backed up.
* MinIO/S3 can be added later for larger production deployments.

---

# PATTERNS USED

## DAO Pattern

All database access goes through DAO.

The Service layer must not write SQL directly.

Example:

```txt
UserService
    -> UserDAO

ApartmentService
    -> ApartmentDAO

TicketService
    -> TicketDAO

NotificationService
    -> NotificationDAO
```

Do not use Repository Pattern if the project has agreed to use DAO with JDBC.

---

## Error Handling

Use centralized error handling.

Possible options:

```txt
BaseServlet
ErrorHandler
Custom Exception
web.xml error-page
error.jsp
```

Do not display raw exceptions in the UI.

Wrong:

```java
request.setAttribute("error", e.getMessage());
```

Correct:

```java
logger.error("Error while processing request", e);
request.setAttribute("error", "An error occurred. Please try again later.");
```

Error codes should be clear:

```txt
400 Bad Request
401 Unauthorized
403 Forbidden
404 Not Found
409 Conflict
500 Internal Server Error
```

---

## Service Layer Pattern

Service handles business logic.

Service is allowed to:

* Check business rules
* Check authorization at the business level
* Call DAO
* Handle transactions
* Call `NotificationService` if needed

Service must not:

* Receive `HttpServletRequest` directly
* Receive `HttpServletResponse` directly
* Forward to JSP
* Write SQL directly unless absolutely necessary

---

## Filter Pattern

Use Filter for authentication and authorization.

Common filters:

```txt
AuthenticationFilter
RoleFilter
EncodingFilter
```

`AuthenticationFilter`:

* Checks session
* Redirects to `/login` if the user is not logged in

`RoleFilter`:

* Checks role
* Forwards to `/WEB-INF/views/error/403.jsp` if the user does not have permission

---

## Transaction Pattern

Multi-step business operations must use transactions.

Examples:

* Create apartment + add apartment members
* Create invoice + invoice details
* Create payment + update invoice status
* Create ticket + save attachments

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

---

## Idempotency

Apply idempotency to operations that may be submitted multiple times.

Examples:

* Payment
* OTP sending
* Monthly invoice generation
* Payment gateway callback if integrated later

Principles:

* Do not create duplicate invoices for the same apartment and month.
* Do not update payment multiple times for the same transaction code.
* Check invoice status before changing it to `PAID`.
* Add unique constraints if needed.

---

# FILE STRUCTURE

```txt
project-root/
│
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/quanlychungcu/
│   │   │
│   │   │       ├── controller/          # Servlet handling request/response
│   │   │       │   ├── AuthServlet.java
│   │   │       │   ├── UserServlet.java
│   │   │       │   ├── BuildingServlet.java
│   │   │       │   ├── ApartmentServlet.java
│   │   │       │   ├── TicketServlet.java
│   │   │       │   ├── NotificationServlet.java
│   │   │       │   ├── FinanceServlet.java
│   │   │       │   └── ScheduleServlet.java
│   │   │       │
│   │   │       ├── service/             # Service interfaces
│   │   │       │   ├── AuthService.java
│   │   │       │   ├── UserService.java
│   │   │       │   ├── BuildingService.java
│   │   │       │   ├── ApartmentService.java
│   │   │       │   ├── TicketService.java
│   │   │       │   ├── NotificationService.java
│   │   │       │   ├── FinanceService.java
│   │   │       │   └── ScheduleService.java
│   │   │       │
│   │   │       ├── service/impl/        # Service implementations
│   │   │       │   ├── AuthServiceImpl.java
│   │   │       │   ├── UserServiceImpl.java
│   │   │       │   ├── BuildingServiceImpl.java
│   │   │       │   ├── ApartmentServiceImpl.java
│   │   │       │   ├── TicketServiceImpl.java
│   │   │       │   ├── NotificationServiceImpl.java
│   │   │       │   ├── FinanceServiceImpl.java
│   │   │       │   └── ScheduleServiceImpl.java
│   │   │       │
│   │   │       ├── dao/                 # JDBC database access
│   │   │       │   ├── UserDAO.java
│   │   │       │   ├── BuildingDAO.java
│   │   │       │   ├── ApartmentDAO.java
│   │   │       │   ├── ApartmentMemberDAO.java
│   │   │       │   ├── TicketDAO.java
│   │   │       │   ├── TicketAttachmentDAO.java
│   │   │       │   ├── NotificationDAO.java
│   │   │       │   ├── InvoiceDAO.java
│   │   │       │   ├── PaymentDAO.java
│   │   │       │   └── WorkScheduleDAO.java
│   │   │       │
│   │   │       ├── model/               # JavaBean / entity model
│   │   │       │   ├── User.java
│   │   │       │   ├── Building.java
│   │   │       │   ├── Apartment.java
│   │   │       │   ├── ApartmentMember.java
│   │   │       │   ├── Ticket.java
│   │   │       │   ├── TicketAttachment.java
│   │   │       │   ├── Notification.java
│   │   │       │   ├── Invoice.java
│   │   │       │   ├── Payment.java
│   │   │       │   └── WorkSchedule.java
│   │   │       │
│   │   │       ├── dto/                 # Request/Response DTO if needed
│   │   │       │   ├── UserSessionDTO.java
│   │   │       │   ├── LoginRequestDTO.java
│   │   │       │   ├── LoginResponseDTO.java
│   │   │       │   ├── ApartmentDTO.java
│   │   │       │   └── TicketDTO.java
│   │   │       │
│   │   │       ├── filter/              # Servlet filters
│   │   │       │   ├── AuthenticationFilter.java
│   │   │       │   ├── RoleFilter.java
│   │   │       │   └── EncodingFilter.java
│   │   │       │
│   │   │       ├── util/                # Helper classes
│   │   │       │   ├── DBConnectionUtil.java
│   │   │       │   ├── PasswordUtil.java
│   │   │       │   ├── DateUtil.java
│   │   │       │   ├── ValidationUtil.java
│   │   │       │   └── FileUploadUtil.java
│   │   │       │
│   │   │       ├── exception/           # Custom exceptions
│   │   │       │   ├── AppException.java
│   │   │       │   ├── ValidationException.java
│   │   │       │   ├── UnauthorizedException.java
│   │   │       │   └── ForbiddenException.java
│   │   │       │
│   │   │       ├── constant/            # Constants
│   │   │       │   ├── RoleConstant.java
│   │   │       │   ├── StatusConstant.java
│   │   │       │   └── ErrorMessageConstant.java
│   │   │       │
│   │   │       └── scheduler/           # Scheduled jobs if needed
│   │   │           ├── MonthlyInvoiceScheduler.java
│   │   │           ├── DebtReminderScheduler.java
│   │   │           └── OtpCleanupScheduler.java
│   │   │
│   │   ├── resources/
│   │   │   └── logback.xml or log4j.properties
│   │   │
│   │   └── webapp/
│   │       ├── WEB-INF/
│   │       │   ├── views/
│   │       │   │   ├── layout/
│   │       │   │   │   ├── header.jsp
│   │       │   │   │   ├── sidebar.jsp
│   │       │   │   │   └── footer.jsp
│   │       │   │   ├── auth/
│   │       │   │   │   └── login.jsp
│   │       │   │   ├── dashboard/
│   │       │   │   │   └── index.jsp
│   │       │   │   ├── users/
│   │       │   │   ├── buildings/
│   │       │   │   ├── apartments/
│   │       │   │   ├── tickets/
│   │       │   │   ├── notifications/
│   │       │   │   ├── finance/
│   │       │   │   ├── schedules/
│   │       │   │   └── error/
│   │       │   │       ├── 403.jsp
│   │       │   │       ├── 404.jsp
│   │       │   │       └── 500.jsp
│   │       │   │
│   │       │   └── web.xml
│   │       │
│   │       ├── assets/
│   │       │   ├── css/
│   │       │   ├── js/
│   │       │   ├── images/
│   │       │   └── vendor/
│   │       │
│   │       └── index.jsp
│   │
│   └── test/
│       ├── java/
│       │   └── com/quanlychungcu/
│       │       ├── service/
│       │       ├── dao/
│       │       └── util/
│       │
│       └── resources/
│
├── database/
│   ├── schema.sql
│   ├── seed.sql
│   └── migration/
│
├── docs/
│   └── specs/
│       ├── auth.spec.md
│       ├── db-schema.spec.md
│       ├── role-permission.spec.md
│       └── ticket-flow.spec.md
│
├── uploads/
│   └── .gitkeep
│
├── pom.xml
├── README.md
├── AGENTS.md
└── CLAUDE.md
```
