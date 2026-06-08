# PLAN.md - Security Guard Shift Scheduling Implementation Plan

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
│  SecurityShiftController - GET/POST endpoints                    │
│  SecurityScheduleController - GET/POST/PUT endpoints             │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Business Logic Layer                           │
│  SecurityShiftService - CRUD, list shifts                        │
│  SecurityScheduleService - CRUD, search, filter                  │
│  ScheduleConflictService - detect overlapping shifts             │
│  ScheduleValidationService - guard/building/shift validation     │
│  AuthorizationService - permission enforcement                   │
│  AuditService - audit logging                                    │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                  Persistence Layer (DAO/Repository)             │
│  SecurityShiftRepository - shift CRUD                            │
│  SecurityScheduleRepository - schedule CRUD & queries            │
│  StaffRepository - guard data for validation                     │
│  BuildingRepository - building data for linking                  │
│  AuditRepository - audit logging                                 │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Database Layer                              │
│  SecurityShift Table, SecuritySchedule Table, AuditLog           │
└─────────────────────────────────────────────────────────────────┘
```

### 1.2 Key Components

| Component | Responsibility |
|-----------|-----------------|
| **SecurityShiftController** | HTTP routing for shift endpoints, authorization checks |
| **SecurityScheduleController** | HTTP routing for schedule endpoints, request validation |
| **SecurityShiftService** | Create/update/list shifts, activate/deactivate |
| **SecurityScheduleService** | CRUD schedules, search, filter, pagination, view by date/week/month |
| **ScheduleConflictService** | Detect overlapping schedules, handle overnight shifts |
| **ScheduleValidationService** | Validate guard status, building, shift existence |
| **AuthorizationService** | Enforce ADMIN/MANAGEMENT-only permissions |
| **AuditService** | Log all create/update/cancel operations |
| **SecurityShiftRepository** | Database CRUD for shifts |
| **SecurityScheduleRepository** | Database CRUD for schedules, complex queries |

---

## 2. Data Model & Database Design

### 2.1 SecurityShift Table Schema

```sql
CREATE TABLE security_shift (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT 'Unique shift ID',
    shift_name VARCHAR(255) NOT NULL COMMENT 'Morning Shift, Night Shift, etc',
    start_time TIME NOT NULL COMMENT 'HH:MM format, e.g., 06:00',
    end_time TIME NOT NULL COMMENT 'HH:MM format, e.g., 14:00',
    is_overnight BOOLEAN NOT NULL DEFAULT FALSE COMMENT 'true if end_time < start_time',
    status VARCHAR(50) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE or INACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(20) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by VARCHAR(20),
    
    UNIQUE KEY uk_shift_name (shift_name),
    KEY idx_status (status),
    KEY idx_created_at (created_at),
    
    CONSTRAINT check_time_format CHECK (
        start_time IS NOT NULL AND end_time IS NOT NULL
    )
);
```

### 2.2 SecuritySchedule Table Schema

```sql
CREATE TABLE security_schedule (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT 'Unique schedule ID',
    building_id VARCHAR(20) NOT NULL COMMENT 'Foreign key to building',
    guard_id VARCHAR(20) NOT NULL COMMENT 'Foreign key to staff (security guard)',
    shift_id BIGINT NOT NULL COMMENT 'Foreign key to security_shift',
    work_date DATE NOT NULL COMMENT 'Working date',
    start_time TIME NOT NULL COMMENT 'Shift start time, copied from shift',
    end_time TIME NOT NULL COMMENT 'Shift end time, copied from shift',
    start_date_time DATETIME NOT NULL COMMENT 'Calculated start datetime (work_date + start_time)',
    end_date_time DATETIME NOT NULL COMMENT 'Calculated end datetime (work_date + end_time, or next day if overnight)',
    is_overnight BOOLEAN NOT NULL DEFAULT FALSE COMMENT 'True if shift is overnight',
    status VARCHAR(50) NOT NULL DEFAULT 'ASSIGNED' COMMENT 'ASSIGNED, IN_PROGRESS, COMPLETED, CANCELLED',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(20) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by VARCHAR(20),
    
    KEY idx_building_id (building_id),
    KEY idx_guard_id (guard_id),
    KEY idx_shift_id (shift_id),
    KEY idx_work_date (work_date),
    KEY idx_status (status),
    KEY idx_start_date_time (start_date_time),
    KEY idx_end_date_time (end_date_time),
    KEY idx_guard_date_time (guard_id, start_date_time, end_date_time),
    KEY idx_created_at (created_at),
    
    FOREIGN KEY (building_id) REFERENCES building(building_id),
    FOREIGN KEY (guard_id) REFERENCES staff(staff_id),
    FOREIGN KEY (shift_id) REFERENCES security_shift(id)
);
```

### 2.3 Data Constraints & Rules

**SecurityShift Constraints:**
- shift_name: Required, unique, max 255 chars
- start_time: Required, HH:MM format
- end_time: Required, HH:MM format
- is_overnight: Auto-calculated (true if end_time ≤ start_time)
- status: ACTIVE or INACTIVE

**SecuritySchedule Constraints:**
- building_id: Must exist in building table
- guard_id: Must exist in staff table
- shift_id: Must exist in security_shift table
- work_date: Must be valid date
- status: ASSIGNED, IN_PROGRESS, COMPLETED, CANCELLED
- startDateTime, endDateTime: Auto-calculated from work_date, shift times
- For overnight shifts: endDateTime = work_date + 1 day + end_time

**Business Rules:**
- Only ACTIVE shifts can be assigned
- Cannot assign guards with status: INACTIVE, RESIGNED, SUSPENDED
- Cannot overlap: existingStart < newEnd AND newStart < existingEnd
- Completed schedules cannot be updated/cancelled
- Cancelled schedules not treated as active

---

## 3. Data Flow Diagrams

### 3.1 Admin Creates Security Shift

```
┌─────────────┐
│   Admin     │
│  creates    │
│  shift      │
│  form       │
└──────┬──────┘
       │ POST /api/v1/security-shifts
       │ {shiftName, startTime, endTime}
       ▼
┌──────────────────────────────────────────────┐
│ SecurityShiftController.createShift()        │
│ - Check ADMIN/MANAGEMENT role                │
│ - Validate request body                      │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ SecurityShiftService.createShift()           │
│ - Validate shift_name not empty              │
│ - Validate start_time, end_time format       │
│ - Calculate is_overnight (end_time <= start) │
│ - Check shift_name not duplicate             │
└──────┬───────────────────────────────────────┘
       │
       ├─ Duplicate name? ──→ Return DUPLICATE_SHIFT_NAME
       │
       └─ Validation pass
              │
              ▼
         ┌─────────────────────────────┐
         │ SecurityShiftRepository      │
         │ save(shift)                  │
         │ - Insert new shift           │
         │ - status = ACTIVE by default │
         └─────────────────────────────┘
              │
              ▼
         ┌─────────────────────────────┐
         │ AuditService.log()          │
         │ CREATE action for shift     │
         └─────────────────────────────┘
              │
              ▼
         ┌─────────────────────────────┐
         │ Return 201 with shift data  │
         └─────────────────────────────┘
```

### 3.2 Admin Assigns Guard Schedule

```
┌─────────────┐
│   Admin     │
│  assigns    │
│  guard to   │
│  schedule   │
└──────┬──────┘
       │ POST /api/v1/security-schedules
       │ {buildingId, guardId, workDate, shiftId}
       ▼
┌──────────────────────────────────────────────┐
│ SecurityScheduleController.assignSchedule() │
│ - Check ADMIN/MANAGEMENT role                │
│ - Validate request body                      │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ ScheduleValidationService.validate()        │
│ - Check building exists                      │
│ - Check guard exists                         │
│ - Check shift exists & ACTIVE                │
│ - Check guard status (not INACTIVE, etc)     │
│ - Check guard belongs to building            │
│ - Check work_date is valid                   │
└──────┬───────────────────────────────────────┘
       │
       ├─ Building not found? ──→ BUILDING_NOT_FOUND
       ├─ Guard not found? ──→ SECURITY_GUARD_NOT_FOUND
       ├─ Guard not active? ──→ GUARD_NOT_ACTIVE
       ├─ Shift not found? ──→ SHIFT_NOT_FOUND
       ├─ Shift not active? ──→ SHIFT_NOT_ACTIVE
       │
       └─ Validation pass
              │
              ▼
         ┌─────────────────────────────┐
         │ Calculate datetime          │
         │ if endTime <= startTime:    │
         │   endDateTime = workDate+1  │
         └─────────────────────────────┘
              │
              ▼
         ┌─────────────────────────────┐
         │ ScheduleConflictService     │
         │ checkConflict()             │
         │ Query: WHERE guard_id AND   │
         │ existingStart < newEnd AND  │
         │ newStart < existingEnd      │
         └─────────────────────────────┘
              │
              ├─ Conflict found? ──→ SHIFT_CONFLICT
              │
              └─ No conflict
                     │
                     ▼
                ┌──────────────────────┐
                │ Create schedule      │
                │ status = ASSIGNED    │
                │ Log audit            │
                │ Return 201           │
                └──────────────────────┘
```

### 3.3 Admin Views Schedules by Date

```
┌─────────────┐
│   Admin     │
│  views      │
│  schedules  │
│  for date   │
└──────┬──────┘
       │ GET /api/v1/security-schedules?
       │     date=2026-06-01&viewType=DAY
       ▼
┌──────────────────────────────────────────────┐
│ SecurityScheduleController.listSchedules()  │
│ - Check authorization                       │
│ - Validate viewType (DAY/WEEK/MONTH)        │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ SecurityScheduleService.searchSchedules()   │
│ - Parse viewType → date range                │
│   DAY: start = date, end = date             │
│   WEEK: start = date - weekday, end = date  │
│   MONTH: start = 1st, end = last day        │
│ - Apply filters (building, guard, status)   │
│ - Join shift data for display               │
│ - Pagination                                │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ SecurityScheduleRepository.findSchedules()  │
│ WHERE work_date BETWEEN start AND end       │
│   AND (building_id = ? OR null)             │
│   AND status IN [selected filters]          │
│ JOIN shift, building, staff info            │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────┐
│ Return 200 with schedule list               │
│ with guard names, building, shift times     │
└──────┬───────────────────────────────────────┘
       │
       ▼
┌─────────────┐
│   Admin     │
│  sees       │
│  schedules  │
│  by date    │
└─────────────┘
```

### 3.4 Admin Updates Schedule

```
┌─────────────┐
│   Admin     │
│  updates    │
│  guard or   │
│  shift for  │
│  schedule   │
└──────┬──────┘
       │ PUT /api/v1/security-schedules/{id}
       │ {buildingId, guardId, shiftId, workDate}
       ▼
┌──────────────────────────────────────────────┐
│ SecurityScheduleService.updateSchedule()    │
│ - Check schedule exists                      │
│ - Check status NOT COMPLETED                 │
│ - Validate new data                          │
│ - Check new conflict (excluding current)     │
└──────┬───────────────────────────────────────┘
       │
       ├─ Status = COMPLETED? ──→ SCHEDULE_ALREADY_COMPLETED
       │
       └─ Validation & conflict check
              │
              ▼
         ┌──────────────────────────┐
         │ Update schedule record   │
         │ Log audit (old→new vals) │
         │ Return 200               │
         └──────────────────────────┘
```

### 3.5 Admin Cancels Schedule

```
┌─────────────┐
│   Admin     │
│  cancels    │
│  schedule   │
└──────┬──────┘
       │ PUT /api/v1/security-schedules/{id}/cancel
       ▼
┌──────────────────────────────────────────────┐
│ SecurityScheduleService.cancelSchedule()    │
│ - Check schedule exists                      │
│ - Check status NOT COMPLETED                 │
│ - Set status = CANCELLED                     │
└──────┬───────────────────────────────────────┘
       │
       ├─ Status = COMPLETED? ──→ SCHEDULE_ALREADY_COMPLETED
       │
       └─ Validation pass
              │
              ▼
         ┌──────────────────────────┐
         │ Update status to         │
         │ CANCELLED               │
         │ Log audit               │
         │ Return 200              │
         └──────────────────────────┘
```

---

## 4. API Design & Response Structure

### 4.1 Create Shift Request/Response

```json
POST /api/v1/security-shifts
{
  "shiftName": "Night Shift",
  "startTime": "22:00",
  "endTime": "06:00"
}

Response 201:
{
  "success": true,
  "data": {
    "id": 1,
    "shiftName": "Night Shift",
    "startTime": "22:00",
    "endTime": "06:00",
    "isOvernight": true,
    "status": "ACTIVE"
  }
}
```

### 4.2 List Shifts Response

```json
GET /api/v1/security-shifts

Response 200:
{
  "success": true,
  "data": [
    {
      "id": 1,
      "shiftName": "Morning Shift",
      "startTime": "06:00",
      "endTime": "14:00",
      "isOvernight": false,
      "status": "ACTIVE"
    }
  ]
}
```

### 4.3 Create Schedule Request/Response

```json
POST /api/v1/security-schedules
{
  "buildingId": 1,
  "guardId": 5,
  "workDate": "2026-06-01",
  "shiftId": 2
}

Response 201:
{
  "success": true,
  "data": {
    "id": 10,
    "buildingId": 1,
    "guardId": 5,
    "workDate": "2026-06-01",
    "shiftId": 2,
    "startDateTime": "2026-06-01T22:00:00",
    "endDateTime": "2026-06-02T06:00:00",
    "status": "ASSIGNED"
  }
}
```

### 4.4 List Schedules Response

```json
GET /api/v1/security-schedules?date=2026-06-01&viewType=DAY

Response 200:
{
  "success": true,
  "data": [
    {
      "id": 10,
      "buildingId": 1,
      "buildingName": "Building A",
      "guardId": 5,
      "guardName": "Nguyen Van A",
      "workDate": "2026-06-01",
      "shiftId": 2,
      "shiftName": "Night Shift",
      "startTime": "22:00",
      "endTime": "06:00",
      "startDateTime": "2026-06-01T22:00:00",
      "endDateTime": "2026-06-02T06:00:00",
      "status": "ASSIGNED"
    }
  ]
}
```

---

## 5. Risk Assessment

### 5.1 High-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Overnight Shift DateTime Calculation** | High | Critical | - Test overnight shifts extensively<br/>- Verify endDateTime = work_date + 1 day + end_time<br/>- Unit tests for date transitions<br/>- Test across midnight boundary |
| **Schedule Conflict Detection** | High | Critical | - Test overlap formula: existingStart < newEnd AND newStart < existingEnd<br/>- Test edge cases (same time, touching times)<br/>- Test overnight vs normal shifts<br/>- Test concurrent updates |
| **Guard Status Validation** | Medium | High | - Verify guard status before assignment<br/>- Block INACTIVE, RESIGNED, SUSPENDED<br/>- Test with each status type<br/>- Handle status changes gracefully |

### 5.2 Medium-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Complex Query Performance** | Medium | Medium | - Index on guard_id, start_date_time, end_date_time<br/>- Test with 10,000+ schedules<br/>- Query optimization for date ranges<br/>- Pagination enforced |
| **Completed Schedule Protection** | Low | High | - Verify status = COMPLETED<br/>- Prevent all updates/cancellations<br/>- Test update rejection<br/>- Test cancel rejection |
| **Permission Enforcement** | Low | High | - Check ADMIN/MANAGEMENT on every endpoint<br/>- Test with RESIDENT role<br/>- Verify 403 returned |

### 5.3 Low-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Duplicate Shift Names** | Low | Low | - Unique constraint on shift_name<br/>- Test duplicate creation |
| **Invalid Time Formats** | Low | Low | - @Pattern validation for HH:MM<br/>- Clear error messages |

---

## 6. Implementation Strategy

### 6.1 Development Phases

**Phase 1: Database & Models**
- Schema design and creation
- Entities and enums
- DTOs

**Phase 2: Repository Layer**
- CRUD repositories
- Complex queries for schedule searches

**Phase 3: Core Services**
- Shift CRUD
- Schedule CRUD
- Search/filter logic

**Phase 4: Specialized Services**
- Conflict detection
- Validation service
- Authorization checks

**Phase 5: Controller Layer**
- API endpoints
- Request/response handling

**Phase 6: Testing**
- Unit tests for datetime calculations
- Integration tests
- E2E tests

---

## 7. Security & Performance

### 7.1 Security
- Authorization enforced on all endpoints (ADMIN/MANAGEMENT only)
- Guard status validation (no INACTIVE/RESIGNED/SUSPENDED)
- Audit logging for all operations
- Rate limiting (100 req/min per user)

### 7.2 Performance
- Response time ≤ 500ms p95
- Database indexes on frequent queries
- Pagination support
- DateTime calculation efficiency

---

## 8. Success Criteria

✅ Overnight shifts calculated correctly (endDateTime on next day)  
✅ Shift conflict detection working  
✅ Guard status validation enforced  
✅ All endpoints respond within 500ms  
✅ 80%+ test coverage  
✅ Admin sees all schedules  
✅ Completed schedules locked  
✅ View by date/week/month working  
✅ Audit logging for all operations  
✅ Authorization enforced  

---

## 9. Assumptions

1. Guard/Building data already exist
2. Overnight shifts end on next day
3. Only ADMIN/MANAGEMENT can modify schedules
4. No real-time updates needed
5. Manual status transitions (ASSIGNED→IN_PROGRESS→COMPLETED)
6. Soft delete for schedules (CANCELLED status)
7. Shift names globally unique
8. No concurrent conflicts with transactions
9. Date formats: YYYY-MM-DD, time formats: HH:MM
10. Guard cannot work overlapping shifts

