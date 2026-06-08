# PLAN.md - Staff Management Implementation Plan

**Status:** Draft  
**Date:** 2026-06-05  
**Phase:** Design & Planning  

---

## 1. Design Architecture Overview

### 1.1 System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client Layer                             │
│  (Admin Dashboard - JSP UI / Web Interface)                      │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      API Controller Layer                         │
│  StaffController (GET/POST/PUT/PATCH endpoints)                 │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Business Logic Layer                           │
│  StaffService - CRUD operations, validation, business rules     │
│  PasswordService - encryption, reset logic                      │
│  AuthorizationService - permission checks                       │
│  AuditService - audit log recording                             │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                  Persistence Layer (DAO/Repository)             │
│  StaffRepository - database CRUD                                 │
│  AuditLogRepository - audit log storage                         │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Database Layer                              │
│  Staff Table, AuditLog Table, Session Management               │
└─────────────────────────────────────────────────────────────────┘
```

### 1.2 Key Components

| Component | Responsibility |
|-----------|-----------------|
| **StaffController** | HTTP request routing, parameter validation, response formatting |
| **StaffService** | Staff CRUD, role management, account status control, business rule enforcement |
| **PasswordService** | Password encryption/hashing, validation, reset logic |
| **AuthorizationService** | Permission checking, admin-only operation enforcement, last-admin protection |
| **AuditService** | Recording all staff operations for audit trail |
| **StaffRepository** | Database operations (find, save, update, delete) |
| **PasswordUtil** | Password hashing (BCrypt), validation regex |

---

## 2. Data Model & Database Design

### 2.1 Staff Table Schema

```sql
CREATE TABLE staff (
    staff_id VARCHAR(20) PRIMARY KEY COMMENT 'Unique staff identifier (STF001, STF002, ...)',
    full_name VARCHAR(255) NOT NULL COMMENT 'Full name of staff member',
    phone VARCHAR(20) NOT NULL UNIQUE COMMENT 'Phone number - unique',
    email VARCHAR(255) NOT NULL UNIQUE COMMENT 'Email address - unique',
    password_hash VARCHAR(255) NOT NULL COMMENT 'BCrypt hashed password',
    role VARCHAR(50) NOT NULL COMMENT 'Role: ADMIN, MANAGEMENT, FINANCE, TECHNICIAN, SECURITY',
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE or INACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Account creation time',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Last update time',
    created_by VARCHAR(20) COMMENT 'Admin who created this account',
    updated_by VARCHAR(20) COMMENT 'Admin who last updated this account',
    
    KEY idx_email (email),
    KEY idx_phone (phone),
    KEY idx_role (role),
    KEY idx_status (status),
    KEY idx_created_at (created_at)
);
```

### 2.2 Audit Log Table

```sql
CREATE TABLE audit_log (
    audit_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    entity_type VARCHAR(50) NOT NULL COMMENT 'STAFF',
    entity_id VARCHAR(20) NOT NULL COMMENT 'staff_id',
    action_type VARCHAR(50) NOT NULL COMMENT 'CREATE, UPDATE, DELETE, DEACTIVATE, REACTIVATE, RESET_PASSWORD, CHANGE_ROLE',
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    actor_id VARCHAR(20) NOT NULL COMMENT 'Admin who performed action',
    actor_name VARCHAR(255),
    old_values JSON COMMENT 'Previous values (for UPDATE)',
    new_values JSON COMMENT 'New values (for UPDATE/CREATE)',
    reason VARCHAR(500) COMMENT 'Reason for action',
    ip_address VARCHAR(45) COMMENT 'IP address of requester',
    
    KEY idx_entity (entity_type, entity_id),
    KEY idx_action_time (action_time),
    KEY idx_actor (actor_id)
);
```

### 2.3 Data Constraints

- Staff ID: Auto-generated format `STF` + 3-digit number (STF001, STF002, ...)
- Email: Must be valid email format, globally unique
- Phone: Must be valid Vietnamese phone format, globally unique
- Role: Must be one of predefined values
- Status: ACTIVE or INACTIVE only
- Password: 8+ chars, uppercase, lowercase, number, special character

---

## 3. Data Flow Diagrams

### 3.1 View Staff List Flow

```
┌─────────────┐
│   Admin     │
│  Browser    │
└──────┬──────┘
       │ GET /api/v1/staff?keyword=...&role=...&page=1&size=20
       ▼
┌──────────────────────────────┐
│  StaffController.getAll()    │
│  - Validate parameters       │
│  - Check Admin authorization │
└──────┬───────────────────────┘
       │
       ▼
┌──────────────────────────────┐
│  StaffService.searchStaff()  │
│  - Apply filters             │
│  - Apply search criteria     │
│  - Apply pagination          │
│  - Sort by specified field   │
└──────┬───────────────────────┘
       │
       ▼
┌──────────────────────────────┐
│  StaffRepository.findAll()   │
│  - Execute SQL query         │
│  - Return paginated results  │
└──────┬───────────────────────┘
       │
       ▼
┌──────────────────────────────┐
│  Build Response              │
│  - success: true             │
│  - data: {items, pagination} │
└──────┬───────────────────────┘
       │
       ▼
┌─────────────┐
│  Admin      │
│  receives   │
│  JSON       │
└─────────────┘
```

### 3.2 Create Staff Account Flow

```
┌─────────────┐
│   Admin     │
│  fills form │
└──────┬──────┘
       │ POST /api/v1/staff
       │ {fullName, phone, email, password, role}
       ▼
┌──────────────────────────────┐
│ StaffController.create()     │
│ - Validate request format    │
│ - Check Admin authorization  │
└──────┬───────────────────────┘
       │
       ▼
┌──────────────────────────────┐
│ StaffService.createStaff()   │
│ - Check email uniqueness     │
│ - Check phone uniqueness     │
│ - Validate password strength │
│ - Validate role value        │
└──────┬───────────────────────┘
       │ (All validations pass?)
       ├─ NO ──→ Return error
       │
       ▼ YES
┌──────────────────────────────┐
│ PasswordService.hashPassword()
│ - Hash using BCrypt         │
└──────┬───────────────────────┘
       │
       ▼
┌──────────────────────────────┐
│ StaffRepository.save()       │
│ - Insert new staff record    │
│ - Generate staff_id (STF###) │
└──────┬───────────────────────┘
       │
       ▼
┌──────────────────────────────┐
│ AuditService.log()           │
│ - CREATE action              │
│ - Log created values         │
│ - Log actor info             │
└──────┬───────────────────────┘
       │
       ▼
┌──────────────────────────────┐
│ Return 201 Created           │
│ {success: true, data: {...}} │
└──────┬───────────────────────┘
       │
       ▼
┌─────────────┐
│   Admin     │
│  sees new   │
│ staff ID    │
└─────────────┘
```

### 3.3 Update Staff Role with Last-Admin Protection

```
┌─────────────────────┐
│  Admin changes      │
│  staff role         │
└──────┬──────────────┘
       │ PATCH /api/v1/staff/{id}/role
       │ {role: "FINANCE"}
       ▼
┌────────────────────────────────┐
│ AuthorizationService.check()   │
│ - Is actor ADMIN?              │
│ - Is target staff found?       │
└──────┬─────────────────────────┘
       │
       ▼
┌────────────────────────────────┐
│ StaffService.updateRole()      │
│ - Is target ADMIN and ACTIVE?  │
└──────┬─────────────────────────┘
       │
       ▼
┌────────────────────────────────┐
│ Check if Last Active ADMIN     │
│ SELECT COUNT(*) WHERE          │
│   role='ADMIN' AND status='A'  │
└──────┬─────────────────────────┘
       │
       ├─ COUNT = 1 AND            │
       │   target = current staff  │
       │        │
       │        ▼
       │   ╔════════════════════════╗
       │   ║ REJECT - return 400    ║
       │   ║ LAST_ADMIN_PROTECTED   ║
       │   ╚════════════════════════╝
       │
       └─ COUNT >= 2 OR others
              │
              ▼
         ╔════════════════════════╗
         ║ ALLOW update           ║
         ║ Change role in DB      ║
         ║ Log action             ║
         ║ Return 200 OK          ║
         ╚════════════════════════╝
```

### 3.4 Deactivate Account with Protection

```
┌─────────────┐
│  Admin      │
│  deactivate │
│  staff      │
└──────┬──────┘
       │ PATCH /api/v1/staff/{id}/status
       │ {status: "INACTIVE"}
       ▼
┌─────────────────────────────┐
│ Check: Is self-deactivate?  │
│ actor_id == target_id?      │
└──────┬──────────────────────┘
       │
       ├─ YES ──→ ╔══════════════════════╗
       │          ║ REJECT - 400         ║
       │          ║ CANNOT_DEACTIVATE... ║
       │          ╚══════════════════════╝
       │
       └─ NO
              │
              ▼
       ┌─────────────────────────────┐
       │ Check: Last Active ADMIN?   │
       │ SELECT COUNT(*) WHERE       │
       │   role='ADMIN' AND status.. │
       └──────┬──────────────────────┘
              │
              ├─ COUNT=1 AND target=ADMIN?
              │       │
              │       ▼
              │  ╔════════════════════════╗
              │  ║ REJECT - 400           ║
              │  ║ LAST_ADMIN_PROTECTED   ║
              │  ╚════════════════════════╝
              │
              └─ Otherwise
                     │
                     ▼
                ╔════════════════════════╗
                ║ ALLOW deactivate       ║
                ║ Update status=INACTIVE ║
                ║ Log action             ║
                ║ Return 200 OK          ║
                ╚════════════════════════╝
```

---

## 4. API Design & Response Structure

### 4.1 Success Response Format

```json
{
  "success": true,
  "data": {
    "staffId": "STF001",
    "fullName": "Nguyen Van A",
    "phone": "0912345678",
    "email": "nguyenvana@example.com",
    "role": "MANAGEMENT",
    "status": "ACTIVE",
    "createdAt": "2026-05-31T10:00:00Z",
    "updatedAt": "2026-05-31T12:00:00Z"
  }
}
```

### 4.2 Error Response Format

```json
{
  "success": false,
  "error": {
    "code": "EMAIL_ALREADY_EXISTS",
    "message": "Email address already exists in the system",
    "statusCode": 400
  }
}
```

### 4.3 Pagination Response Format

```json
{
  "success": true,
  "data": {
    "items": [{...}, {...}],
    "pagination": {
      "page": 1,
      "size": 20,
      "totalItems": 150,
      "totalPages": 8
    }
  }
}
```

### 4.4 API Endpoints Summary

| Method | Endpoint | Purpose | Auth |
|--------|----------|---------|------|
| GET | /api/v1/staff | List staff with filters | ADMIN |
| GET | /api/v1/staff/{id} | View staff details | ADMIN |
| POST | /api/v1/staff | Create staff account | ADMIN |
| PUT | /api/v1/staff/{id} | Update staff info | ADMIN |
| PATCH | /api/v1/staff/{id}/role | Change role | ADMIN |
| PATCH | /api/v1/staff/{id}/status | Activate/Deactivate | ADMIN |
| PATCH | /api/v1/staff/{id}/reset-password | Reset password | ADMIN |

---

## 5. Risk Assessment

### 5.1 High-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Last Admin Account Protection Failure** | High | Critical | - Comprehensive unit tests for edge cases<br/>- Integration tests with real database<br/>- Enforce status check AND role check |
| **Duplicate Request Handling** | Medium | High | - Implement request deduplication (token-based)<br/>- Add processing flags in database<br/>- Return cached response if duplicate detected |
| **Password Security** | Medium | Critical | - Use strong BCrypt hashing (strength 12)<br/>- Never return password in responses<br/>- Implement password strength validation<br/>- Force password change on first login (Phase 2) |
| **Data Integrity - Cascading Deletes** | Low | Medium | - No soft delete implemented in Phase 1<br/>- Prevent deletion through business logic<br/>- Document deletion policy clearly |

### 5.2 Medium-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Email/Phone Uniqueness** | Medium | Medium | - Database unique constraints<br/>- Case-insensitive email check<br/>- Trim whitespace before validation |
| **Race Condition on Role Change** | Low | Medium | - Use database transactions<br/>- Add optimistic locking with version field<br/>- Handle constraint violations gracefully |
| **Audit Log Completeness** | Medium | Medium | - Log all write operations<br/>- Log failed operations too<br/>- Include old values and new values in UPDATE |
| **Role Validation** | Low | Medium | - Maintain enum of valid roles<br/>- Validate role against whitelist<br/>- Return clear error if invalid |

### 5.3 Low-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Missing Fields Validation** | Low | Low | - Basic @NotNull validation<br/>- Return REQUIRED_FIELD_MISSING error |
| **Performance - Large Staff Lists** | Low | Medium | - Database indexes on search fields<br/>- Pagination (max 100 records)<br/>- Query optimization |
| **Authorization Bypass** | Low | Critical | - Enforce authentication on every endpoint<br/>- Check authorization before business logic<br/>- Unit test all permission checks |

### 5.4 Risk Mitigation Strategy

1. **Testing**: 80%+ code coverage with unit and integration tests
2. **Code Review**: All changes reviewed before merge
3. **Database Design**: Constraints at DB level, not just application level
4. **Logging & Monitoring**: Comprehensive audit trail for debugging
5. **Documentation**: Clear business rules and edge cases documented

---

## 6. Implementation Strategy

### 6.1 Development Phases

**Phase 1: Backend API (Core CRUD)**
- Create data models and database schema
- Implement StaffService with CRUD operations
- Implement API endpoints (GET, POST, PUT)
- Add authorization checks
- Create unit tests

**Phase 2: Advanced Features**
- Role management (PATCH /role)
- Account activation/deactivation (PATCH /status)
- Password reset (PATCH /reset-password)
- Last-admin protection
- Audit logging

**Phase 3: Frontend & UI**
- Create JSP pages for staff management
- Implement search, filter, pagination UI
- Add form validation on client side
- Wire API calls

**Phase 4: Testing & QA**
- Integration testing
- End-to-end testing
- Performance testing
- Security testing

### 6.2 Technology Stack

- **Backend**: Spring Boot, Spring Data JPA, Spring Security
- **Database**: MySQL 8.0+
- **Password Hashing**: BCrypt (Spring Security)
- **Frontend**: JSP, Bootstrap CSS, JavaScript/jQuery
- **Testing**: JUnit 5, Mockito, Spring Test
- **Logging**: SLF4J + Logback
- **Build**: Maven

---

## 7. Security Considerations

### 7.1 Password Management
- Hash passwords with BCrypt (strength 12+)
- Never store plaintext passwords
- Never return password in API responses
- Require strong passwords (8+ chars, mixed case, numbers, symbols)
- Force password change on first login (Phase 2)

### 7.2 Authentication & Authorization
- Session-based authentication (no JWT per project constraint)
- Check authorization before every action
- Enforce ADMIN role for all staff management operations
- Protect last-admin account from deactivation/role change

### 7.3 Data Protection
- Use database unique constraints for email/phone
- Implement rate limiting (100 req/min per user)
- Log all operations in audit trail
- Sanitize user inputs
- Use parameterized queries (prevent SQL injection)

### 7.4 Audit Trail
- Record who created/updated each staff account
- Record all role changes
- Record all password resets
- Record activation/deactivation events
- Store old and new values in audit log

---

## 8. Performance Targets

- **Response Time**: ≤ 500ms at p95 (target p99 < 1s)
- **List API**: Support 10,000+ staff records
- **Search**: Fuzzy matching with database indexes
- **Pagination**: Default 20 items, max 100
- **Rate Limit**: 100 requests/minute/user

### 8.1 Optimization Strategy
- Database indexes on email, phone, role, status, created_at
- Pagination to avoid loading entire dataset
- Cache frequently accessed roles/statuses
- Query optimization (select only needed fields)

---

## 9. Out of Scope (Phase 1)

- Payroll management
- Attendance tracking
- Shift scheduling
- Employee contracts
- Performance evaluation
- Multi-factor authentication
- Single Sign-On (SSO)
- External system integration
- Staff login history viewing (admin-facing)
- Role-based UI (Phase 1 = Admin role only)

---

## 10. Success Criteria

✅ All API endpoints respond within 500ms  
✅ 80%+ unit test coverage  
✅ No duplicate staff records by email/phone  
✅ Last-admin protection prevents account deletion  
✅ All write operations logged in audit trail  
✅ Password validation enforced on create/reset  
✅ Role change/deactivation prevented for last admin  
✅ Search/filter/pagination working correctly  
✅ Authorization check on every endpoint  
✅ Clear error messages with proper error codes  

---

## 11. Assumptions

1. Staff ID auto-generation uses sequence or counter
2. System maintains at least one ACTIVE ADMIN at all times
3. Email/phone must remain unique during and after updates
4. Passwords should not be importable from other systems (Phase 1)
5. All staff accounts created by Admin (no self-registration)
6. No concurrent admin actions conflict (transaction isolation)
7. Database supports JSON type for audit log storage
