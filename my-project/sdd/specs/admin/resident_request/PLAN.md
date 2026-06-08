# PLAN.md - Resident Request Management Implementation Plan

**Status:** Draft  
**Date:** 2026-06-05  
**Phase:** Design & Planning  

---

## 1. Design Architecture Overview

### 1.1 System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client Layer                             │
│  (Admin/BQL/Resident UI - JSP / Web Interface)                   │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      API Controller Layer                         │
│  ResidentRequestController - GET/PATCH endpoints                 │
│  RequestHistoryController - GET history/logs                     │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Business Logic Layer                           │
│  ResidentRequestService - CRUD, search, filter                   │
│  RequestApprovalService - approve logic, validation              │
│  RequestRejectionService - reject logic                          │
│  RequestAssignmentService - assign staff logic                   │
│  RequestHistoryService - track status changes                    │
│  AuthorizationService - permission enforcement                   │
│  AuditService - audit logging                                    │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                  Persistence Layer (DAO/Repository)             │
│  ResidentRequestRepository - request CRUD                        │
│  RequestHistoryRepository - history/audit                        │
│  ResidentRepository - resident data for validation               │
│  StaffRepository - staff data for assignment                     │
│  ApartmentRepository - apartment data for linking                │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Database Layer                              │
│  ResidentRequest Table, RequestHistory Table                     │
└─────────────────────────────────────────────────────────────────┘
```

### 1.2 Key Components

| Component | Responsibility |
|-----------|-----------------|
| **ResidentRequestController** | HTTP routing, authorization checks, response formatting |
| **ResidentRequestService** | Request CRUD, search, filter, pagination, validation |
| **RequestApprovalService** | Approve logic, validate PENDING status, trigger history |
| **RequestRejectionService** | Reject logic, validate reason, trigger history |
| **RequestAssignmentService** | Assign staff, validate staff exists/active, update status |
| **RequestHistoryService** | Track status changes, store old/new status, actor, timestamp |
| **AuthorizationService** | Enforce permissions (ADMIN/BQL create/manage, Resident view own) |
| **AuditService** | Log all operations |
| **ResidentRequestRepository** | Database CRUD for requests |
| **RequestHistoryRepository** | Database CRUD for history |

---

## 2. Data Model & Database Design

### 2.1 ResidentRequest Table Schema

```sql
CREATE TABLE resident_request (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT 'Unique request ID',
    request_code VARCHAR(50) NOT NULL UNIQUE COMMENT 'REQ001, REQ002, ...',
    title VARCHAR(255) NOT NULL COMMENT 'Request title',
    description TEXT NOT NULL COMMENT 'Detailed description',
    request_type VARCHAR(50) NOT NULL COMMENT 'REPAIR, INCIDENT, SERVICE_SUPPORT, COMPLAINT, FEEDBACK, MOVE_IN_OUT, OTHER',
    resident_id VARCHAR(20) NOT NULL COMMENT 'Foreign key to resident',
    apartment_id VARCHAR(20) NOT NULL COMMENT 'Foreign key to apartment',
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING, APPROVED, REJECTED, ASSIGNED, IN_PROGRESS, COMPLETED, CANCELLED',
    priority VARCHAR(50) NOT NULL DEFAULT 'NORMAL' COMMENT 'LOW, NORMAL, HIGH, URGENT',
    assigned_staff_id VARCHAR(20) COMMENT 'Foreign key to staff',
    reject_reason VARCHAR(500) COMMENT 'Reason for rejection',
    processing_notes TEXT COMMENT 'Notes during processing',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(20) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by VARCHAR(20),
    
    KEY idx_request_code (request_code),
    KEY idx_resident_id (resident_id),
    KEY idx_apartment_id (apartment_id),
    KEY idx_status (status),
    KEY idx_request_type (request_type),
    KEY idx_priority (priority),
    KEY idx_assigned_staff_id (assigned_staff_id),
    KEY idx_created_at (created_at),
    KEY idx_updated_at (updated_at),
    
    FOREIGN KEY (resident_id) REFERENCES resident(resident_id),
    FOREIGN KEY (apartment_id) REFERENCES apartment(apartment_id),
    FOREIGN KEY (assigned_staff_id) REFERENCES staff(staff_id)
);
```

### 2.2 RequestHistory Table Schema

```sql
CREATE TABLE request_history (
    history_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    request_id BIGINT NOT NULL COMMENT 'Reference to resident_request',
    old_status VARCHAR(50) COMMENT 'Status before change',
    new_status VARCHAR(50) NOT NULL COMMENT 'Status after change',
    changed_by VARCHAR(20) NOT NULL COMMENT 'Who made the change',
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'When change occurred',
    action_type VARCHAR(50) NOT NULL COMMENT 'APPROVE, REJECT, ASSIGN, UPDATE, etc.',
    note TEXT COMMENT 'Notes about the change',
    
    KEY idx_request_id (request_id),
    KEY idx_changed_at (changed_at),
    KEY idx_action_type (action_type),
    
    FOREIGN KEY (request_id) REFERENCES resident_request(id)
);
```

### 2.3 Data Constraints

- Request Code: Auto-generated unique (REQ + incremental number)
- Title: Required, max 255 chars
- Description: Required, max 2000 chars
- Request Type: Required enum (REPAIR, INCIDENT, SERVICE_SUPPORT, COMPLAINT, FEEDBACK, MOVE_IN_OUT, OTHER)
- Resident: Must exist and be valid
- Apartment: Must exist and be valid
- Status: Required enum (PENDING, APPROVED, REJECTED, ASSIGNED, IN_PROGRESS, COMPLETED, CANCELLED)
- Priority: Required enum (LOW, NORMAL, HIGH, URGENT)
- Assigned Staff: Optional until status = ASSIGNED
- Reject Reason: Required when status = REJECTED
- Status Transitions:
  - PENDING → APPROVED or REJECTED
  - APPROVED → ASSIGNED (when staff assigned)
  - ASSIGNED → IN_PROGRESS → COMPLETED or CANCELLED

---

## 3. Data Flow Diagrams

### 3.1 Admin Views All Requests with Search/Filter/Sort

```
┌─────────────┐
│   Admin     │
│  searches   │
│  requests   │
└──────┬──────┘
       │ GET /api/v1/admin/resident-requests?
       │     keyword=...&status=PENDING&page=1&size=20
       ▼
┌──────────────────────────────────────────────┐
│ ResidentRequestController.listRequests()     │
│ - Check ADMIN/MANAGEMENT role                │
│ - Validate pagination params                 │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ ResidentRequestService.searchRequests()      │
│ - Apply keyword search (title, description)  │
│ - Apply status filter                        │
│ - Apply request type filter                  │
│ - Apply priority filter                      │
│ - Apply date range filter                    │
│ - Apply pagination & sorting                 │
│ - Join with resident/apartment/staff         │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ ResidentRequestRepository.findWithFilters()  │
│ - Execute complex query with JOINs           │
│ - Return paginated results                   │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ Return 200 with paginated results            │
│ {success: true, data: {items, pagination}}   │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌─────────────┐
│   Admin     │
│  sees list  │
│  with all   │
│  metadata   │
└─────────────┘
```

### 3.2 Admin Approves Request

```
┌─────────────┐
│   Admin     │
│  approves   │
│  PENDING    │
│  request    │
└──────┬──────┘
       │ PATCH /api/v1/admin/resident-requests/{id}/approve
       ▼
┌──────────────────────────────────────────────┐
│ ResidentRequestController.approveRequest()   │
│ - Check ADMIN/MANAGEMENT role                │
│ - Check request exists                       │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ RequestApprovalService.approveRequest()      │
│ - Validate status == PENDING                 │
│ - If not PENDING: throw REQUEST_STATUS_INVALID
└──────┬───────────────────────────────────────┘
       │ (Status check pass?)
       ├─ NO ──→ Return error
       │
       ▼ YES
┌──────────────────────────────────────────────┐
│ ResidentRequestRepository.updateStatus()     │
│ - Update status = APPROVED                   │
│ - Update updated_at, updated_by              │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ RequestHistoryService.logStatusChange()      │
│ - Store: old=PENDING, new=APPROVED           │
│ - Store: changed_by (Admin), changed_at      │
│ - Store: action_type=APPROVE, note           │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ Return 200 OK                                │
│ {success: true, data: {id, status, ...}}     │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌─────────────┐
│   Admin     │
│  sees       │
│  status     │
│  updated    │
└─────────────┘
```

### 3.3 Admin Rejects Request

```
┌─────────────┐
│   Admin     │
│  rejects    │
│  request    │
│  with reason│
└──────┬──────┘
       │ PATCH /api/v1/admin/resident-requests/{id}/reject
       │ {reason: "Information incomplete"}
       ▼
┌──────────────────────────────────────────────┐
│ RequestRejectionService.rejectRequest()      │
│ - Validate status == PENDING                 │
│ - Validate rejection reason not empty        │
└──────┬───────────────────────────────────────┘
       │
       ├─ Missing reason? ──→ Return REJECT_REASON_REQUIRED
       │
       └─ Validation pass
              │
              ▼
         ┌─────────────────────────────┐
         │ Update status = REJECTED     │
         │ Store reject_reason          │
         │ Log in RequestHistory        │
         │ Return 200 OK               │
         └─────────────────────────────┘
```

### 3.4 Admin Assigns Request to Staff

```
┌─────────────┐
│   Admin     │
│  assigns    │
│  APPROVED   │
│  request    │
│  to staff   │
└──────┬──────┘
       │ PATCH /api/v1/admin/resident-requests/{id}/assign
       │ {staffId: 5, note: "Assign to morning shift"}
       ▼
┌──────────────────────────────────────────────┐
│ RequestAssignmentService.assignRequest()     │
│ - Validate status == APPROVED                │
│ - Validate staff exists                      │
│ - Validate staff is ACTIVE                   │
└──────┬───────────────────────────────────────┘
       │
       ├─ Status not APPROVED? 
       │        │
       │        ▼
       │   ╔════════════════════╗
       │   ║ REQUEST_STATUS_    ║
       │   ║ INVALID            ║
       │   ╚════════════════════╝
       │
       ├─ Staff not found?
       │        │
       │        ▼
       │   ╔════════════════════╗
       │   ║ STAFF_NOT_FOUND    ║
       │   ╚════════════════════╝
       │
       └─ Validation pass
              │
              ▼
         ┌─────────────────────────────┐
         │ Update status = ASSIGNED     │
         │ Update assigned_staff_id     │
         │ Log in RequestHistory        │
         │ Return 200 OK               │
         └─────────────────────────────┘
```

### 3.5 Resident Views Own Requests Only

```
┌─────────────┐
│  Resident   │
│  views own  │
│  requests   │
└──────┬──────┘
       │ GET /api/v1/resident/my-requests
       │ (authenticated, role = RESIDENT)
       ▼
┌──────────────────────────────────────────────┐
│ ResidentRequestController.getMyRequests()    │
│ - Get current resident from session          │
│ - Get resident_id from resident             │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ ResidentRequestService.getResidentRequests() │
│ WHERE resident_id = current_resident        │
│ - Support pagination                         │
│ - Support filtering by status                │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ ResidentRequestRepository.findByResidentId() │
│ - Execute query with resident_id filter      │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ Return 200 with resident's requests only     │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌─────────────┐
│  Resident   │
│  sees own   │
│  requests   │
│  only       │
└─────────────┘
```

---

## 4. API Design & Response Structure

### 4.1 Request List Response

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "requestCode": "REQ001",
        "title": "Register move-in",
        "requestType": "MOVE_IN_OUT",
        "residentName": "Nguyen Van A",
        "apartmentCode": "A1001",
        "status": "PENDING",
        "priority": "NORMAL",
        "assignedStaffName": null,
        "createdAt": "2026-05-31T10:00:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "size": 20,
      "totalItems": 150,
      "totalPages": 8
    }
  }
}
```

### 4.2 Request Detail Response

```json
{
  "success": true,
  "data": {
    "id": 1,
    "requestCode": "REQ001",
    "title": "Register move-in",
    "description": "Need to move belongings",
    "requestType": "MOVE_IN_OUT",
    "residentName": "Nguyen Van A",
    "apartmentCode": "A1001",
    "status": "PENDING",
    "priority": "NORMAL",
    "assignedStaffId": null,
    "createdAt": "2026-05-31T10:00:00Z",
    "moveInfo": {
      "moveType": "MOVE_IN",
      "moveDate": "2026-06-05",
      "vehiclePlate": "30A-12345"
    }
  }
}
```

### 4.3 Request History Response

```json
{
  "success": true,
  "data": [
    {
      "historyId": 1,
      "oldStatus": "PENDING",
      "newStatus": "APPROVED",
      "changedBy": "Admin",
      "changedAt": "2026-05-31T10:10:00Z",
      "actionType": "APPROVE",
      "note": "Request is valid"
    }
  ]
}
```

### 4.4 API Endpoints Summary

| Method | Endpoint | Purpose | Auth | Role |
|--------|----------|---------|------|------|
| GET | /api/v1/admin/resident-requests | List all | Required | ADMIN, MANAGEMENT |
| GET | /api/v1/resident/my-requests | My requests | Required | RESIDENT |
| GET | /api/v1/admin/resident-requests/{id} | Detail | Required | ADMIN, MANAGEMENT |
| PATCH | /api/v1/admin/resident-requests/{id}/approve | Approve | Required | ADMIN, MANAGEMENT |
| PATCH | /api/v1/admin/resident-requests/{id}/reject | Reject | Required | ADMIN, MANAGEMENT |
| PATCH | /api/v1/admin/resident-requests/{id}/assign | Assign staff | Required | ADMIN, MANAGEMENT |
| GET | /api/v1/admin/resident-requests/{id}/logs | History | Required | ADMIN, MANAGEMENT |

---

## 5. Risk Assessment

### 5.1 High-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Invalid Status Transitions** | High | Critical | - Comprehensive status validation<br/>- Unit tests for each transition<br/>- Enforce only PENDING can approve/reject<br/>- Enforce only APPROVED can assign |
| **Invalid Staff Assignment** | Medium | High | - Verify staff exists<br/>- Check staff is ACTIVE<br/>- Test with non-existent staff<br/>- Unit tests for validation |
| **Duplicate Actions** | Low | Medium | - Request deduplication<br/>- Idempotency checks<br/>- Prevent concurrent approvals |
| **Rejection Reason Not Required** | Low | Medium | - Mandatory validation<br/>- Return error if missing<br/>- Test error handling |

### 5.2 Medium-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Complex Permission Model** | Medium | High | - Test each role separately<br/>- Admin sees all<br/>- Resident sees own only<br/>- Staff sees assigned only |
| **Search/Filter Performance** | Medium | Medium | - Database indexes on search fields<br/>- Test with 10,000+ records<br/>- Pagination enforced |
| **History Log Completeness** | Low | Medium | - Log all status changes<br/>- Store old and new values<br/>- Test history accuracy |

### 5.3 Low-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Request Code Generation** | Low | Low | - Auto-increment from DB<br/>- Test uniqueness |
| **Required Fields Validation** | Low | Low | - @NotNull annotations<br/>- Clear error messages |

---

## 6. Implementation Strategy

### 6.1 Development Phases

**Phase 1: Database & Models**
- Schema design
- Entities and enums
- DTOs

**Phase 2: Repository Layer**
- CRUD repositories
- Complex queries

**Phase 3: Core Services**
- CRUD operations
- Search/filter logic
- Validation

**Phase 4: Action Services**
- Approve logic
- Reject logic
- Assignment logic
- History tracking

**Phase 5: Controller Layer**
- API endpoints
- Authorization
- Response formatting

**Phase 6: Testing**
- Unit tests
- Integration tests
- E2E tests

---

## 7. Security & Performance

### 7.1 Security
- Authorization on every endpoint
- ADMIN/MANAGEMENT enforce for create/manage
- Resident can only see own requests
- Staff can only see assigned requests
- Rate limiting (100 req/min per user)
- Audit logging for all changes

### 7.2 Performance
- Response time ≤ 500ms p95
- Database indexes on all search/filter fields
- Pagination enforced (max 100 items)
- Query optimization (select needed fields)

---

## 8. Success Criteria

✅ All endpoints respond within 500ms  
✅ 80%+ test coverage  
✅ Valid status transitions enforced  
✅ Staff validation works  
✅ Authorization enforced  
✅ Search/filter/sort working  
✅ Request history complete  
✅ Admin sees all, Resident sees own  
✅ Rejection reasons required  
✅ Audit logging for all operations  

---

## 9. Assumptions

1. Request ID auto-generated by database
2. Staff must exist before assignment
3. Resident and Apartment data valid
4. Status transitions follow predefined rules
5. Only PENDING can be approved/rejected
6. Only APPROVED can be assigned
7. No concurrent conflicts with transactions
8. Request code generated with format REQ + incremental
9. History immutable (no updates)
10. Building/Floor/Room data from Apartment module
