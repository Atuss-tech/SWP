# PLAN.md - Resident Management Implementation Plan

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
│  ResidentController - GET/POST/PUT/PATCH/DELETE endpoints       │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Business Logic Layer                           │
│  ResidentService - CRUD, search, filter, validation             │
│  ApartmentService - validate apartment existence                 │
│  AuthorizationService - permission checks (ADMIN, MANAGEMENT)   │
│  AuditService - audit log recording                             │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                  Persistence Layer (DAO/Repository)             │
│  ResidentRepository - database CRUD                              │
│  ApartmentMemberRepository - family member relationships         │
│  ApartmentRepository - apartment data                            │
│  AuditLogRepository - audit log storage                          │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Database Layer                              │
│  Resident Table, ApartmentMember Table, AuditLog Table          │
└─────────────────────────────────────────────────────────────────┘
```

### 1.2 Key Components

| Component | Responsibility |
|-----------|-----------------|
| **ResidentController** | HTTP request routing, parameter validation, response formatting |
| **ResidentService** | Resident CRUD, search/filter/pagination, soft delete, owner protection |
| **ApartmentService** | Validate apartment existence, fetch apartment details |
| **AuthorizationService** | Permission checking (ADMIN/MANAGEMENT only), access control |
| **AuditService** | Log all resident operations for audit trail |
| **ResidentRepository** | Database operations (find, save, update, delete) |
| **ApartmentMemberRepository** | Manage family member relationships |
| **DataValidationUtil** | Validate email, phone, resident type, status |

---

## 2. Data Model & Database Design

### 2.1 Resident Table Schema

```sql
CREATE TABLE resident (
    resident_id VARCHAR(20) PRIMARY KEY COMMENT 'Unique resident identifier (RES001, RES002, ...)',
    full_name VARCHAR(255) NOT NULL COMMENT 'Full name of resident',
    phone VARCHAR(20) NOT NULL UNIQUE COMMENT 'Phone number - unique',
    email VARCHAR(255) UNIQUE COMMENT 'Email address - optional, unique if provided',
    date_of_birth DATE COMMENT 'Date of birth - optional',
    gender VARCHAR(10) COMMENT 'MALE, FEMALE, OTHER',
    resident_type VARCHAR(50) NOT NULL COMMENT 'OWNER or FAMILY_MEMBER',
    apartment_id VARCHAR(20) NOT NULL COMMENT 'Foreign key to apartment',
    related_owner_id VARCHAR(20) COMMENT 'For FAMILY_MEMBER: reference to owner resident_id',
    relationship VARCHAR(100) COMMENT 'Relationship to owner (Wife, Child, Parent, etc.)',
    residence_status VARCHAR(50) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE, MOVED_OUT, INACTIVE',
    move_in_date DATE COMMENT 'When resident moved in',
    move_out_date DATE COMMENT 'When resident moved out',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    created_by VARCHAR(20) COMMENT 'Admin who created record',
    updated_by VARCHAR(20) COMMENT 'Admin who last updated record',
    
    KEY idx_email (email),
    KEY idx_phone (phone),
    KEY idx_apartment_id (apartment_id),
    KEY idx_resident_type (resident_type),
    KEY idx_residence_status (residence_status),
    KEY idx_created_at (created_at),
    KEY idx_related_owner (related_owner_id),
    
    FOREIGN KEY (apartment_id) REFERENCES apartment(apartment_id),
    FOREIGN KEY (related_owner_id) REFERENCES resident(resident_id)
);
```

### 2.2 Audit Log Table Extension

```sql
-- Same AuditLog table as Staff Management
-- Used for tracking resident CRUD operations
```

### 2.3 Data Constraints

- Resident ID: Auto-generated format `RES` + 3-digit number (RES001, RES002, ...)
- Email: Valid email format, globally unique, optional
- Phone: Valid Vietnamese phone format, globally unique
- Resident Type: OWNER or FAMILY_MEMBER only
- Residence Status: ACTIVE, MOVED_OUT, or INACTIVE
- Apartment must exist (foreign key constraint)
- For FAMILY_MEMBER: related_owner_id or apartment_id must be set
- Move-out date only valid when status = MOVED_OUT

---

## 3. Data Flow Diagrams

### 3.1 View Resident List with Search/Filter Flow

```
┌─────────────┐
│   Admin     │
│  Search:    │
│  keyword    │
│  filters    │
└──────┬──────┘
       │ GET /api/v1/residents?keyword=...&residentType=...&
       │     buildingId=...&residenceStatus=...&page=1&size=20
       ▼
┌──────────────────────────────────────────┐
│  ResidentController.listResidents()      │
│  - Validate parameters                   │
│  - Check ADMIN/MANAGEMENT authorization  │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│  ResidentService.searchResidents()       │
│  - Apply text search (name, phone, etc)  │
│  - Apply residentType filter             │
│  - Apply location filters (building, etc)│
│  - Apply residenceStatus filter          │
│  - Exclude INACTIVE (soft-deleted)       │
│  - Apply pagination & sorting            │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│  ResidentRepository.findWithFilters()    │
│  - Execute SQL with WHERE clauses        │
│  - Join with apartment/building/floor    │
│  - Return paginated results              │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│  Enrich Data Layer                       │
│  - Join building/floor/room details      │
│  - Format for response                   │
└──────┬───────────────────────────────────┘
       │
       ▼
┌─────────────┐
│  Admin      │
│  sees list  │
│  with       │
│  details    │
└─────────────┘
```

### 3.2 Create New Resident (Owner) Flow

```
┌─────────────┐
│   Admin     │
│  fills form │
│  for OWNER  │
└──────┬──────┘
       │ POST /api/v1/residents
       │ {fullName, phone, email, residentType=OWNER,
       │  apartmentId, residenceStatus=ACTIVE}
       ▼
┌──────────────────────────────────────────┐
│ ResidentController.createResident()      │
│ - Validate request format                │
│ - Check ADMIN/MANAGEMENT authorization   │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ ResidentService.createResident()         │
│ - Check phone uniqueness (case sensitive)│
│ - Check email uniqueness if provided     │
│ - Validate resident type (OWNER)         │
│ - Validate residence status              │
│ - Check apartment exists                 │
│ - Validate date of birth if provided     │
└──────┬───────────────────────────────────┘
       │ (All validations pass?)
       ├─ NO ──→ Return error (400/409/404)
       │
       ▼ YES
┌──────────────────────────────────────────┐
│ ApartmentService.validateApartment()     │
│ - Verify apartmentId exists              │
│ - Verify apartment is active             │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ ResidentRepository.save()                │
│ - Insert new resident record             │
│ - Generate resident_id (RES###)          │
│ - Set timestamps                         │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ AuditService.log()                       │
│ - CREATE action                          │
│ - Log new resident values                │
│ - Log actor (Admin) info                 │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ Return 201 Created                       │
│ {success: true, data: {...}}             │
│ message: "Resident added successfully"   │
└──────┬───────────────────────────────────┘
       │
       ▼
┌─────────────┐
│   Admin     │
│  sees new   │
│ resident ID │
│  (RES###)   │
└─────────────┘
```

### 3.3 Add Family Member Flow

```
┌─────────────┐
│   Admin     │
│  adds       │
│ FAMILY_     │
│ MEMBER      │
└──────┬──────┘
       │ POST /api/v1/residents
       │ {fullName, phone, email, 
       │  residentType=FAMILY_MEMBER,
       │  apartmentId, related_owner_id,
       │  relationship="Wife"}
       ▼
┌──────────────────────────────────────────┐
│ ResidentService.createResident()         │
│ - Validate family member type            │
│ - Check related_owner_id exists          │
│ - Validate relationship value            │
│ - Check apartment match                  │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ ResidentRepository.save()                │
│ - Insert with FAMILY_MEMBER type         │
│ - Link to owner via related_owner_id     │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ AuditService.log()                       │
│ - CREATE action for family member        │
└──────┬───────────────────────────────────┘
       │
       ▼
┌─────────────┐
│ Return 201  │
│ New family  │
│ member ID   │
└─────────────┘
```

### 3.4 Delete Owner with Active Family Member Protection

```
┌─────────────┐
│  Admin      │
│  deletes    │
│  owner      │
└──────┬──────┘
       │ DELETE /api/v1/residents/{ownerId}
       ▼
┌──────────────────────────────────────────┐
│ ResidentService.deleteResident()         │
│ - Find resident by ID                    │
│ - Check if OWNER type                    │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ Check: Has active family members?        │
│ SELECT COUNT(*) FROM resident            │
│  WHERE related_owner_id = {ownerId}      │
│  AND resident_type = 'FAMILY_MEMBER'     │
│  AND residence_status = 'ACTIVE'         │
└──────┬───────────────────────────────────┘
       │
       ├─ COUNT > 0?
       │       │
       │       ▼
       │  ╔════════════════════════════════╗
       │  ║ REJECT - return 409            ║
       │  ║ OWNER_HAS_ACTIVE_MEMBERS       ║
       │  ║ Cannot delete owner with       ║
       │  ║ active family members          ║
       │  ╚════════════════════════════════╝
       │
       └─ COUNT = 0
              │
              ▼
         ╔════════════════════════════════╗
         ║ SOFT DELETE                    ║
         ║ Update residenceStatus=INACTIVE║
         ║ Log DELETE action              ║
         ║ Return 200 OK                  ║
         ╚════════════════════════════════╝
```

### 3.5 Move Out (Change Status to MOVED_OUT) Flow

```
┌─────────────┐
│  Admin      │
│  marks      │
│  resident   │
│  moved out  │
└──────┬──────┘
       │ PATCH /api/v1/residents/{id}/status
       │ {residenceStatus: "MOVED_OUT",
       │  moveOutDate: "2026-05-31"}
       ▼
┌──────────────────────────────────────────┐
│ ResidentService.updateStatus()           │
│ - Validate new status (MOVED_OUT, etc)   │
│ - Find resident by ID                    │
│ - If MOVED_OUT: validate moveOutDate     │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ ResidentRepository.update()              │
│ - Update residenceStatus                 │
│ - Update moveOutDate if provided         │
│ - Update updated_at timestamp            │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ AuditService.log()                       │
│ - Status change action                   │
│ - Log old status and new status          │
└──────┬───────────────────────────────────┘
       │
       ▼
┌─────────────┐
│ Return 200  │
│ Status      │
│ updated     │
└─────────────┘
```

---

## 4. API Design & Response Structure

### 4.1 Success Response Format

```json
{
  "success": true,
  "data": {
    "residentId": "RES001",
    "fullName": "Nguyễn Văn A",
    "phone": "0912345678",
    "email": "nguyenvana@example.com",
    "residentType": "OWNER",
    "buildingId": "BLD001",
    "building": "A",
    "floor": "10",
    "room": "1001",
    "apartmentId": "APT001",
    "residenceStatus": "ACTIVE",
    "moveInDate": "2026-05-31",
    "moveOutDate": null,
    "createdAt": "2026-05-31T10:00:00Z"
  }
}
```

### 4.2 Error Response Format

```json
{
  "success": false,
  "error": {
    "code": "RESIDENT_DUPLICATED",
    "message": "Phone number or email already exists in the system"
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
| GET | /api/v1/residents | List residents with filters | ADMIN, MANAGEMENT |
| GET | /api/v1/residents/owners/{id} | View owner with family members | ADMIN, MANAGEMENT |
| POST | /api/v1/residents | Create resident | ADMIN, MANAGEMENT |
| PUT | /api/v1/residents/{id} | Update resident info | ADMIN, MANAGEMENT |
| PATCH | /api/v1/residents/{id}/status | Change status (move out, etc) | ADMIN, MANAGEMENT |
| DELETE | /api/v1/residents/{id} | Soft delete resident | ADMIN, MANAGEMENT |

---

## 5. Risk Assessment

### 5.1 High-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Owner with Active Family Member Deletion** | High | Critical | - Comprehensive unit tests<br/>- Integration tests with real DB<br/>- Query active members before delete<br/>- Return clear error message |
| **Soft Delete/INACTIVE Status Confusion** | Medium | High | - Exclude INACTIVE by default from lists<br/>- Test filtering by INACTIVE explicitly<br/>- Document soft delete behavior<br/>- Audit log all deletions |
| **Duplicate Phone/Email Detection Failure** | Medium | High | - Database unique constraints<br/>- Case-insensitive validation<br/>- Trim whitespace before check<br/>- Test with special characters |
| **Data Relationship Integrity** | Medium | Medium | - Validate apartment exists before create<br/>- Validate owner exists when creating family member<br/>- Use database foreign keys<br/>- Test with invalid references |

### 5.2 Medium-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Race Condition on Concurrent Family Member Delete** | Low | Medium | - Use database transactions<br/>- Add optimistic locking with version<br/>- Test concurrent operations |
| **Complex Search Performance** | Medium | Medium | - Database indexes on all search fields<br/>- Query optimization<br/>- Pagination enforced (max 100)<br/>- Test with 10,000+ residents |
| **Wrong Family Member Linked to Owner** | Low | Medium | - Validate related_owner_id exists<br/>- Verify owner in same apartment<br/>- Test relationship constraints |
| **Audit Log Completeness** | Low | Medium | - Log all write operations<br/>- Include old/new values<br/>- Log failed operations too |

### 5.3 Low-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Missing Required Fields** | Low | Low | - @NotNull validation<br/>- Clear error messages |
| **Invalid Resident Type** | Low | Low | - Enum validation<br/>- Return INVALID_RESIDENT_DATA |
| **Authorization Bypass** | Low | Critical | - Check role on every endpoint<br/>- Unit test all permission checks<br/>- Use interceptors/AOP |

### 5.4 Risk Mitigation Strategy

1. **Testing**: 80%+ code coverage, unit + integration tests
2. **Database Constraints**: Enforce uniqueness at DB level
3. **Data Validation**: Validate at multiple layers
4. **Comprehensive Logging**: Full audit trail
5. **Code Review**: All changes reviewed before merge

---

## 6. Implementation Strategy

### 6.1 Development Phases

**Phase 1: Backend Core**
- Database schema design
- Entities and DTOs
- Repositories
- Core CRUD operations
- Basic validation

**Phase 2: Search & Advanced Features**
- Search/filter implementation
- Complex queries with joins
- Soft delete logic
- Owner protection
- Status management

**Phase 3: Audit & Refinement**
- Audit logging
- Error handling
- Response formatting
- Authorization enforcement
- Pagination optimization

**Phase 4: Testing & Deployment**
- Unit testing
- Integration testing
- Performance testing
- Security testing

### 6.2 Technology Stack

- **Backend**: Spring Boot, Spring Data JPA, Spring Security
- **Database**: MySQL 8.0+
- **Frontend**: JSP, Bootstrap, JavaScript/jQuery
- **Testing**: JUnit 5, Mockito, Spring Test
- **Build**: Maven

---

## 7. Security Considerations

### 7.1 Access Control
- Only ADMIN and MANAGEMENT roles can access
- Enforce on every endpoint
- Check authorization before business logic

### 7.2 Data Protection
- Phone/email uniqueness (database constraints)
- Soft delete instead of hard delete
- Rate limiting (100 req/min per user)
- Sanitize user inputs

### 7.3 Audit Trail
- Log all create/update/delete operations
- Record actor, timestamp, old/new values
- No plaintext sensitive data in logs

---

## 8. Performance Targets

- **Response Time**: ≤ 500ms at p95
- **List API**: Support 10,000+ residents
- **Search**: Fuzzy matching with indexes
- **Pagination**: Default 20, max 100 items
- **Rate Limit**: 100 requests/minute/user

### 8.1 Optimization Strategy
- Database indexes on search/filter fields
- Pagination enforced
- Query optimization (select needed fields)
- Consistent sorting for pagination

---

## 9. Success Criteria

✅ All API endpoints respond within 500ms  
✅ 80%+ unit test coverage  
✅ No duplicate residents by phone/email  
✅ Owner protection prevents deletion with active family members  
✅ Soft delete (INACTIVE status) works correctly  
✅ Soft-deleted residents don't appear in default list  
✅ Search/filter/pagination working correctly  
✅ Authorization enforced on every endpoint  
✅ Family member relationships validated  
✅ Audit logging for all operations  

---

## 10. Assumptions

1. Resident ID auto-generated using sequence
2. Apartment data exists and is valid
3. Email/phone remain unique during updates
4. All residents linked to valid apartments
5. Family members require owner relationship
6. Soft delete = set status to INACTIVE
7. Database supports transaction isolation
8. Building/floor/room data available via apartment reference
9. No concurrent admin delete conflicts
10. ACTIVE status is default for new residents
