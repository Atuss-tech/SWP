# PLAN.md - Security Guard Shift Change Request Processing Implementation Plan

**Status:** Draft  
**Date:** 2026-06-05  
**Phase:** Design & Planning  

---

## 1. Design Architecture Overview

### 1.1 System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client Layer                             │
│  (Admin/BQL UI - JSP / Web Interface)                            │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      API Controller Layer                         │
│  ShiftChangeRequestController - GET/PATCH endpoints              │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Business Logic Layer                           │
│  ShiftChangeRequestService - list, search, filter               │
│  RequestApprovalService - approve logic with conflict check     │
│  RequestRejectionService - reject logic with reason             │
│  ScheduleConflictService - detect overlapping shifts            │
│  RequestValidationService - validate request & guard data       │
│  AuthorizationService - permission enforcement                  │
│  AuditService - audit logging                                   │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                  Persistence Layer (DAO/Repository)             │
│  ShiftChangeRequestRepository - request CRUD & queries          │
│  ProcessingHistoryRepository - approval/rejection audit         │
│  SecurityScheduleRepository - schedule queries & updates        │
│  StaffRepository - guard data for validation                    │
│  BuildingRepository - building data for linking                 │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Database Layer                              │
│  ShiftChangeRequest Table, ProcessingHistory Table              │
└─────────────────────────────────────────────────────────────────┘
```

### 1.2 Key Components

| Component | Responsibility |
|-----------|-----------------|
| **ShiftChangeRequestController** | HTTP routing, authorization checks, response formatting |
| **ShiftChangeRequestService** | List, search, filter, pagination operations |
| **RequestApprovalService** | Approve logic, conflict check, schedule update |
| **RequestRejectionService** | Reject logic, require reason, history logging |
| **ScheduleConflictService** | Detect target guard overlaps, handle overnight shifts |
| **RequestValidationService** | Validate request, guard, schedule existence & status |
| **AuthorizationService** | Enforce ADMIN/MANAGEMENT-only permissions |
| **AuditService** | Log all approvals and rejections |
| **ShiftChangeRequestRepository** | Database CRUD for requests |
| **ProcessingHistoryRepository** | Database CRUD for history |

---

## 2. Data Model & Database Design

### 2.1 ShiftChangeRequest Table Schema

```sql
CREATE TABLE shift_change_request (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT 'Unique request ID',
    schedule_id BIGINT NOT NULL COMMENT 'Foreign key to security_schedule',
    request_guard_id VARCHAR(20) NOT NULL COMMENT 'Guard who requested change',
    target_guard_id VARCHAR(20) NOT NULL COMMENT 'Guard to replace',
    building_id VARCHAR(20) NOT NULL COMMENT 'Building for faster filtering',
    reason TEXT NOT NULL COMMENT 'Reason for shift change',
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING' COMMENT 'PENDING, APPROVED, REJECTED',
    reject_reason VARCHAR(500) COMMENT 'Reason for rejection',
    processed_at TIMESTAMP COMMENT 'When request was processed',
    processed_by VARCHAR(20) COMMENT 'Who processed the request',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(20) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by VARCHAR(20),
    
    KEY idx_status (status),
    KEY idx_building_id (building_id),
    KEY idx_request_guard_id (request_guard_id),
    KEY idx_target_guard_id (target_guard_id),
    KEY idx_schedule_id (schedule_id),
    KEY idx_created_at (created_at),
    KEY idx_processed_at (processed_at),
    
    FOREIGN KEY (schedule_id) REFERENCES security_schedule(id),
    FOREIGN KEY (request_guard_id) REFERENCES staff(staff_id),
    FOREIGN KEY (target_guard_id) REFERENCES staff(staff_id),
    FOREIGN KEY (building_id) REFERENCES building(building_id)
);
```

### 2.2 ProcessingHistory Table Schema

```sql
CREATE TABLE shift_change_processing_history (
    history_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    request_id BIGINT NOT NULL COMMENT 'Reference to shift_change_request',
    old_status VARCHAR(50) COMMENT 'Status before change (PENDING)',
    new_status VARCHAR(50) NOT NULL COMMENT 'Status after change (APPROVED/REJECTED)',
    action_type VARCHAR(50) NOT NULL COMMENT 'APPROVE or REJECT',
    processed_by VARCHAR(20) NOT NULL COMMENT 'Who performed the action',
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    note TEXT COMMENT 'Additional notes (rejection reason or approval notes)',
    
    KEY idx_request_id (request_id),
    KEY idx_action_type (action_type),
    KEY idx_processed_at (processed_at),
    
    FOREIGN KEY (request_id) REFERENCES shift_change_request(id)
);
```

### 2.3 Data Constraints & Rules

**ShiftChangeRequest Constraints:**
- schedule_id: Must exist and be valid
- request_guard_id: Must exist and be ACTIVE
- target_guard_id: Must exist and be ACTIVE
- building_id: Must match schedule's building
- reason: Required, text
- status: PENDING, APPROVED, REJECTED
- reject_reason: Required if status = REJECTED

**Business Rules:**
- Only PENDING can be approved or rejected
- Cannot approve if target guard has overlapping schedule
- Must update schedule guard_id when approved
- Must store processing history for all actions
- Guard status must be ACTIVE for both guards
- Only ADMIN/MANAGEMENT can approve/reject
- Rejection reason required and non-empty

---

## 3. Data Flow Diagrams

### 3.1 Admin Views All Shift Change Requests with Search/Filter

```
┌─────────────┐
│   Admin     │
│  searches   │
│  requests   │
│  with filter│
└──────┬──────┘
       │ GET /api/v1/admin/shift-change-requests?
       │     keyword=...&status=PENDING&page=1&size=20
       ▼
┌──────────────────────────────────────────────────┐
│ Controller.listRequests()                        │
│ - Check ADMIN/MANAGEMENT role                    │
│ - Validate pagination params                     │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ ShiftChangeRequestService.searchRequests()       │
│ - Apply keyword search (guard names, reason)     │
│ - Apply status filter (PENDING/APPROVED/REJECTED)│
│ - Apply building filter                          │
│ - Apply pagination & sorting                     │
│ - Join guard/building/schedule data              │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ Repository.findWithFilters()                     │
│ - Execute complex query with JOINs               │
│ - Return paginated results                       │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ Return 200 with paginated list                   │
│ {success: true, data: {items, pagination}}       │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌─────────────┐
│   Admin     │
│  sees list  │
│  of pending │
│  requests   │
└─────────────┘
```

### 3.2 Admin Approves Shift Change Request

```
┌─────────────┐
│   Admin     │
│  approves   │
│  PENDING    │
│  request    │
└──────┬──────┘
       │ PATCH /api/v1/admin/shift-change-requests/{id}/approve
       ▼
┌──────────────────────────────────────────────────┐
│ RequestApprovalService.approveRequest()          │
│ - Check request exists                           │
│ - Check status == PENDING                        │
│ - Validate target guard exists & active          │
└──────┬───────────────────────────────────────────┘
       │
       ├─ Request not found? ──→ SHIFT_CHANGE_REQUEST_NOT_FOUND
       ├─ Status != PENDING? ──→ REQUEST_STATUS_INVALID
       │
       └─ Validation pass
              │
              ▼
         ┌──────────────────────────────┐
         │ ScheduleConflictService      │
         │ checkConflict()              │
         │ Query existing schedules for │
         │ target guard in same time    │
         │ overlap formula check        │
         └──────────────────────────────┘
              │
              ├─ Conflict found? ──→ TARGET_GUARD_SCHEDULE_CONFLICT
              │
              └─ No conflict
                     │
                     ▼
                ┌──────────────────────────────┐
                │ SecurityScheduleRepository   │
                │ updateGuard()                │
                │ WHERE schedule_id = ?        │
                │ SET guard_id = target_guard  │
                │ (within transaction)         │
                └──────────────────────────────┘
                     │
                     ▼
                ┌──────────────────────────────┐
                │ Update request status        │
                │ status = APPROVED            │
                │ processed_at, processed_by   │
                └──────────────────────────────┘
                     │
                     ▼
                ┌──────────────────────────────┐
                │ ProcessingHistoryService     │
                │ Log: old=PENDING, new=APP    │
                │ action=APPROVE               │
                └──────────────────────────────┘
                     │
                     ▼
                ┌──────────────────────────────┐
                │ Return 200 with approval     │
                │ {schedule updated, status}   │
                └──────────────────────────────┘
```

### 3.3 Admin Rejects Shift Change Request

```
┌─────────────┐
│   Admin     │
│  rejects    │
│  PENDING    │
│  request    │
│  with reason│
└──────┬──────┘
       │ PATCH /api/v1/admin/shift-change-requests/{id}/reject
       │ {reason: "Not enough staff coverage"}
       ▼
┌──────────────────────────────────────────────────┐
│ RequestRejectionService.rejectRequest()          │
│ - Check request exists                           │
│ - Check status == PENDING                        │
│ - Validate rejection reason not empty            │
└──────┬───────────────────────────────────────────┘
       │
       ├─ Status != PENDING? ──→ REQUEST_STATUS_INVALID
       ├─ Reason empty? ──→ REJECT_REASON_REQUIRED
       │
       └─ Validation pass
              │
              ▼
         ┌──────────────────────────────┐
         │ Update request status        │
         │ status = REJECTED             │
         │ reject_reason = provided      │
         │ processed_at, processed_by    │
         └──────────────────────────────┘
              │
              ▼
         ┌──────────────────────────────┐
         │ ProcessingHistoryService     │
         │ Log: old=PENDING, new=REJ    │
         │ action=REJECT, note=reason   │
         └──────────────────────────────┘
              │
              ▼
         ┌──────────────────────────────┐
         │ Return 200 with rejection    │
         │ {status, reject_reason}      │
         └──────────────────────────────┘
```

### 3.4 Admin Views Request Detail

```
┌─────────────┐
│   Admin     │
│  views      │
│  request    │
│  detail     │
└──────┬──────┘
       │ GET /api/v1/admin/shift-change-requests/{id}
       ▼
┌──────────────────────────────────────────────────┐
│ Controller.getDetail()                           │
│ - Check authorization                           │
│ - Validate request ID                           │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ ShiftChangeRequestService.getRequestById()       │
│ - Fetch request                                 │
│ - Join guard names, building, schedule info      │
│ - Return enriched data                           │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ Return 200 with full details                     │
│ {request guard, target guard, schedule, reason}  │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌─────────────┐
│   Admin     │
│  sees full  │
│  request    │
│  details    │
└─────────────┘
```

---

## 4. API Design & Response Structure

### 4.1 List Requests Response

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "scheduleId": 12,
        "requestGuardName": "Nguyen Van A",
        "targetGuardName": "Nguyen Van B",
        "buildingName": "Building A",
        "shiftDate": "2026-06-05",
        "shiftTime": "18:00 - 22:00",
        "reason": "Family matter",
        "status": "PENDING",
        "createdAt": "2026-05-31T10:00:00Z"
      }
    ],
    "page": 1,
    "size": 20,
    "totalItems": 50,
    "totalPages": 3
  }
}
```

### 4.2 Request Detail Response

```json
{
  "success": true,
  "data": {
    "id": 1,
    "scheduleId": 12,
    "requestGuardId": 5,
    "requestGuardName": "Nguyen Van A",
    "targetGuardId": 8,
    "targetGuardName": "Nguyen Van B",
    "buildingName": "Building A",
    "shiftDate": "2026-06-05",
    "shiftTime": "18:00 - 22:00",
    "reason": "Family matter",
    "status": "PENDING",
    "rejectReason": null,
    "createdAt": "2026-05-31T10:00:00Z"
  }
}
```

### 4.3 Approve Request Response

```json
{
  "success": true,
  "data": {
    "id": 1,
    "scheduleId": 12,
    "oldGuardId": 5,
    "newGuardId": 8,
    "status": "APPROVED",
    "updatedAt": "2026-05-31T10:20:00Z"
  }
}
```

### 4.4 API Endpoints Summary

| Method | Endpoint | Purpose | Auth | Role |
|--------|----------|---------|------|------|
| GET | /api/v1/admin/shift-change-requests | List all | Required | ADMIN, MANAGEMENT |
| GET | /api/v1/admin/shift-change-requests/{id} | Detail | Required | ADMIN, MANAGEMENT |
| PATCH | /api/v1/admin/shift-change-requests/{id}/approve | Approve | Required | ADMIN, MANAGEMENT |
| PATCH | /api/v1/admin/shift-change-requests/{id}/reject | Reject | Required | ADMIN, MANAGEMENT |

---

## 5. Risk Assessment

### 5.1 High-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Schedule Conflict Detection** | High | Critical | - Test overlap formula: existingStart < newEnd AND newStart < existingEnd<br/>- Test overnight vs normal shifts<br/>- Unit tests for all scenarios<br/>- Verify conflict prevents approval |
| **Double-Approval Prevention** | Medium | High | - Check status = PENDING before approve<br/>- Return REQUEST_STATUS_INVALID<br/>- Test with non-PENDING status |
| **Schedule Update Atomicity** | Medium | High | - Use database transactions<br/>- Verify schedule updated correctly<br/>- Test with concurrent approvals |
| **Guard Status Validation** | Low | High | - Verify both guards are ACTIVE<br/>- Reject if INACTIVE/RESIGNED/SUSPENDED<br/>- Test all status types |

### 5.2 Medium-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Complex Query Performance** | Medium | Medium | - Index on status, building, created_at<br/>- Test with 10,000+ requests<br/>- Pagination enforced |
| **Authorization Enforcement** | Low | High | - Check ADMIN/MANAGEMENT on every endpoint<br/>- Verify 403 for GUARD role<br/>- Test with multiple roles |
| **Rejection Reason Validation** | Low | Medium | - Require non-empty reason<br/>- Return REJECT_REASON_REQUIRED<br/>- Test with empty/null values |

### 5.3 Low-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Request Not Found** | Low | Low | - Verify request exists before action<br/>- Return 404 SHIFT_CHANGE_REQUEST_NOT_FOUND |
| **Invalid Pagination** | Low | Low | - Validate page/size params<br/>- Default to safe values |

---

## 6. Implementation Strategy

### 6.1 Development Phases

**Phase 1: Database & Models**
- Schema design and creation
- Entities and enums
- DTOs

**Phase 2: Repository Layer**
- CRUD repositories
- Complex search queries

**Phase 3: Core Services**
- List and search operations
- Validation service

**Phase 4: Action Services**
- Approval logic with conflict check
- Rejection logic with reason
- Audit logging

**Phase 5: Controller Layer**
- API endpoints
- Authorization checks

**Phase 6: Testing**
- Unit tests
- Integration tests
- E2E tests

---

## 7. Security & Performance

### 7.1 Security
- Authorization enforced on all endpoints (ADMIN/MANAGEMENT only)
- Guard status validation (both guards must be ACTIVE)
- Conflict detection prevents invalid approvals
- Audit logging for all operations
- Rate limiting (100 req/min per user)

### 7.2 Performance
- Response time ≤ 500ms p95
- Database indexes on search/filter fields
- Pagination support (max 100 items)
- Query optimization (select needed fields)

---

## 8. Success Criteria

✅ All endpoints respond within 500ms  
✅ 80%+ test coverage  
✅ Conflict detection working  
✅ Status transitions enforced  
✅ Guard status validation working  
✅ Schedule updates atomic  
✅ Rejection reasons required  
✅ Authorization enforced  
✅ Processing history logged  
✅ Search/filter/pagination working  

---

## 9. Assumptions

1. Request/target guard IDs already exist
2. Schedule ID references valid security_schedule
3. Only ADMIN/MANAGEMENT can approve/reject
4. Approval requires conflict check
5. Rejection requires reason
6. Schedule guard update is atomic
7. Both guards must be ACTIVE
8. Status transitions: PENDING→APPROVED or REJECTED
9. No concurrent conflicts with transactions
10. Audit log immutable (no updates)

