# TASKS.md - Security Guard Shift Scheduling Task Breakdown

**Status:** Draft  
**Date:** 2026-06-05  
**Target Audience:** Development Team  

---

## Task Estimation Summary

| Phase | Task Count | Total Hours | Avg per Task |
|-------|-----------|------------|-------------|
| Database Design | 2 | 2 | 1 |
| Backend Models | 3 | 4 | 1.3 |
| Repository Layer | 2 | 5 | 2.5 |
| Service Layer - Shifts | 3 | 8 | 2.7 |
| Service Layer - Schedules | 5 | 13 | 2.6 |
| Service Layer - Special | 2 | 5 | 2.5 |
| Controller Layer | 2 | 6 | 3 |
| Testing | 7 | 22 | 3.1 |
| **Total** | **26** | **65** | **2.5** |

---

## Phase 1: Database Design & Schema (Hours: 0-2)

### Task 1.1: Create SecurityShift Table (1 hour)

**Objective:** Design and create SecurityShift table for managing work shifts.

**Acceptance Criteria:**
- ✅ All columns from PLAN section 2.1
- ✅ Primary key on id (auto-increment)
- ✅ Unique constraint on shift_name
- ✅ Index on status
- ✅ Column comments and defaults

**Sub-tasks:**
1. Create migration: `db/migration/V009__create_security_shift_table.sql`
2. Add indexes and unique constraint
3. Test schema

**Testing:**
- Verify table created
- Verify unique constraint works
- Insert sample shifts

**Dependencies:** None

---

### Task 1.2: Create SecuritySchedule Table (1 hour)

**Objective:** Design and create SecuritySchedule table.

**Acceptance Criteria:**
- ✅ All columns from PLAN section 2.2
- ✅ Foreign keys on building_id, guard_id, shift_id
- ✅ Composite index on guard_id + start_date_time + end_date_time (for overlap detection)
- ✅ Indexes on all query fields
- ✅ Calculated datetime columns (start_date_time, end_date_time)

**Sub-tasks:**
1. Create migration: `db/migration/V010__create_security_schedule_table.sql`
2. Add composite index for overlap detection

**Testing:**
- Insert sample schedules
- Test overlap query

**Dependencies:** Task 1.1

---

## Phase 2: Backend Models & DTOs (Hours: 2-6)

### Task 2.1: Create SecurityShift Entity & Enums (1.5 hours)

**Objective:** Create JPA entity for SecurityShift.

**Acceptance Criteria:**
- ✅ SecurityShift JPA entity
- ✅ ShiftStatus enum: ACTIVE, INACTIVE
- ✅ @Entity, @Table, @Column annotations
- ✅ @Temporal for time fields
- ✅ isOvernight calculated (end_time <= start_time)
- ✅ @OneToMany relationship to schedules

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/SecurityShift.java
2. Create ShiftStatus enum
3. Add relationships

**Testing:**
- Create objects, verify serialization
- Test overnight detection

**Dependencies:** Task 1.1

---

### Task 2.2: Create SecuritySchedule Entity (1.5 hours)

**Objective:** Create JPA entity for SecuritySchedule.

**Acceptance Criteria:**
- ✅ SecuritySchedule JPA entity
- ✅ ScheduleStatus enum: ASSIGNED, IN_PROGRESS, COMPLETED, CANCELLED
- ✅ @ManyToOne relationships to SecurityShift, Staff, Building
- ✅ @Temporal for datetime fields
- ✅ startDateTime and endDateTime fields

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/SecuritySchedule.java
2. Create ScheduleStatus enum

**Testing:**
- Create objects
- Test relationships

**Dependencies:** Task 2.1

---

### Task 2.3: Create DTOs for API Contract (1 hour)

**Objective:** Create request/response DTOs.

**Acceptance Criteria:**
- ✅ SecurityShiftDTO for responses
- ✅ CreateShiftRequest
- ✅ SecurityScheduleDTO for responses
- ✅ CreateScheduleRequest
- ✅ UpdateScheduleRequest
- ✅ ScheduleListResponse with filters

**Sub-tasks:**
1. Create all DTOs in src/main/java/com/apartment/dto/
2. Add validation annotations

**Testing:**
- Serialize/deserialize

**Dependencies:** Task 2.1, Task 2.2

---

## Phase 3: Repository Layer (Hours: 6-11)

### Task 3.1: Create SecurityShiftRepository (1.5 hours)

**Objective:** Implement data access for shifts.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<SecurityShift, Long>
- ✅ findByShiftName(name): Optional<SecurityShift>
- ✅ findByStatus(status): List<SecurityShift>
- ✅ findActiveShifts(): List (status = ACTIVE)
- ✅ findAll with pagination

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/SecurityShiftRepository.java
2. Add custom methods

**Testing:**
- Test each method
- Test ACTIVE filter

**Dependencies:** Task 2.1

---

### Task 3.2: Create SecurityScheduleRepository with Conflict Detection (3.5 hours)

**Objective:** Implement complex schedule queries including overlap detection.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<SecuritySchedule, Long>
- ✅ findByBuildingId(buildingId): List
- ✅ findByGuardId(guardId): List
- ✅ findByWorkDate(date): List
- ✅ findConflictingSchedules(guardId, startDateTime, endDateTime): List
  - Query: WHERE guard_id = ? AND status NOT IN CANCELLED AND
  - (start_date_time < ? AND end_date_time > ?)
- ✅ Support complex filtering (building, guard, date range, status)
- ✅ Support sorting and pagination

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/SecurityScheduleRepository.java
2. Implement overlap detection query (critical for conflict checking)
3. Add pagination support
4. Test complex queries

**Testing:**
- Test overlap detection with various scenarios
- Test overnight shift overlaps
- Test date range queries
- Test pagination

**Dependencies:** Task 2.2

---

## Phase 4: Service Layer - Shift Operations (Hours: 11-19)

### Task 4.1: Implement SecurityShiftService - CRUD (2.5 hours)

**Objective:** Core CRUD and query operations for shifts.

**Acceptance Criteria:**
- ✅ createShift(shiftName, startTime, endTime, actor): SecurityShift
- ✅ getShiftById(id): SecurityShift
- ✅ getAllShifts(): List<SecurityShift>
- ✅ getActiveShifts(): List (filter status = ACTIVE)
- ✅ updateShift(id, updates): SecurityShift
- ✅ deactivateShift(id): SecurityShift
- ✅ activateShift(id): SecurityShift

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/SecurityShiftService.java
2. Implement CRUD logic

**Testing:**
- Test CRUD operations
- Test activate/deactivate
- Test query filtering

**Dependencies:** Task 3.1

---

### Task 4.2: Implement ShiftValidationService (2 hours)

**Objective:** Centralize shift validation.

**Acceptance Criteria:**
- ✅ validateShiftName(name): void (required, non-empty)
- ✅ validateShiftTime(startTime, endTime): void (HH:MM format)
- ✅ checkDuplicateShiftName(name): void
- ✅ validateShiftActive(shiftId): void
- ✅ Specific error codes

**Error Codes:**
- REQUIRED_FIELD_MISSING
- INVALID_SHIFT_TIME
- DUPLICATE_SHIFT_NAME
- SHIFT_NOT_FOUND
- SHIFT_NOT_ACTIVE

**Sub-tasks:**
1. Create ValidationService
2. Add @Pattern for time format
3. Create exceptions

**Testing:**
- Test all validation rules
- Test error messages

**Dependencies:** Task 4.1

---

### Task 4.3: Implement SecurityShiftController (2.5 hours)

**Objective:** Implement shift management endpoints.

**Acceptance Criteria:**
- ✅ POST /api/v1/security-shifts (create shift)
- ✅ GET /api/v1/security-shifts (list all shifts)
- ✅ Authorization check (ADMIN/MANAGEMENT)
- ✅ Response formatting

**Sub-tasks:**
1. Create src/main/java/com/apartment/controller/SecurityShiftController.java
2. Implement endpoints
3. Add error handling

**Testing:**
- Test create shift
- Test list shifts
- Test 403 for unauthorized

**Dependencies:** Task 4.1, Task 4.2, Task 2.3

---

## Phase 5: Service Layer - Schedule Operations (Hours: 19-32)

### Task 5.1: Implement ScheduleValidationService (2 hours)

**Objective:** Validate schedule assignment data.

**Acceptance Criteria:**
- ✅ validateBuildingExists(buildingId): void
- ✅ validateGuardExists(guardId): void
- ✅ validateGuardStatus(guardId): void (not INACTIVE, RESIGNED, SUSPENDED)
- ✅ validateShiftExists(shiftId): void
- ✅ validateWorkDate(workDate): void
- ✅ Specific error codes

**Error Codes:**
- BUILDING_NOT_FOUND
- SECURITY_GUARD_NOT_FOUND
- GUARD_NOT_ACTIVE
- SHIFT_NOT_FOUND
- SHIFT_NOT_ACTIVE
- INVALID_WORK_DATE

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/ScheduleValidationService.java
2. Add guard status checks

**Testing:**
- Test all validation rules
- Test guard statuses

**Dependencies:** Task 2.2

---

### Task 5.2: Implement ScheduleConflictService (3 hours)

**Objective:** Detect overlapping schedules (CRITICAL).

**Acceptance Criteria:**
- ✅ detectConflict(guardId, startDateTime, endDateTime): boolean
- ✅ Calculate startDateTime and endDateTime from workDate + shift times
- ✅ Handle overnight shifts (endDateTime = next day if needed)
- ✅ Overlap formula: existingStart < newEnd AND newStart < existingEnd
- ✅ Exclude CANCELLED schedules
- ✅ Exclude current schedule when updating

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/ScheduleConflictService.java
2. Implement datetime calculation logic
3. Implement overlap detection formula
4. Test edge cases

**Testing:**
- Test normal shift overlaps
- Test overnight shift overlaps
- Test non-overlapping schedules
- Test edge cases (same start, same end, touching times)
- Test cancelled schedules ignored

**Dependencies:** Task 3.2, Task 5.1

---

### Task 5.3: Implement SecurityScheduleService - CRUD & Search (3.5 hours)

**Objective:** Core CRUD and complex search operations.

**Acceptance Criteria:**
- ✅ assignSchedule(buildingId, guardId, workDate, shiftId, actor): SecuritySchedule
- ✅ getScheduleById(id): SecuritySchedule
- ✅ getAllSchedules(page, size): Page<SecuritySchedule>
- ✅ getSchedulesByBuilding(buildingId): List
- ✅ getSchedulesByGuard(guardId): List
- ✅ getSchedulesByDate(date): List
- ✅ getSchedulesByDateRange(startDate, endDate): List
- ✅ searchByViewType(date, viewType): List (DAY/WEEK/MONTH)
- ✅ Support sorting and pagination

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/SecurityScheduleService.java
2. Implement date range logic for viewType
3. Implement complex queries
4. Enrich data with building/shift/guard info

**Testing:**
- Test CRUD operations
- Test view by date/week/month
- Test pagination
- Test filtering

**Dependencies:** Task 3.2

---

### Task 5.4: Implement ScheduleUpdateService (2 hours)

**Objective:** Handle schedule updates with validation.

**Acceptance Criteria:**
- ✅ updateSchedule(id, buildingId, guardId, shiftId, workDate, actor): SecuritySchedule
- ✅ Check status NOT COMPLETED
- ✅ Revalidate all fields
- ✅ Check conflict excluding current schedule
- ✅ Update datetime calculations
- ✅ Log changes

**Sub-tasks:**
1. Create update logic in SecurityScheduleService
2. Add completed schedule protection

**Testing:**
- Test update ASSIGNED schedule
- Test reject COMPLETED update
- Test conflict after update

**Dependencies:** Task 5.3, Task 5.2

---

### Task 5.5: Implement ScheduleCancelService (1.5 hours)

**Objective:** Handle schedule cancellation.

**Acceptance Criteria:**
- ✅ cancelSchedule(id, actor): SecuritySchedule
- ✅ Check status NOT COMPLETED
- ✅ Set status = CANCELLED
- ✅ Log cancellation

**Sub-tasks:**
1. Create cancel logic
2. Add audit logging

**Testing:**
- Test cancel ASSIGNED schedule
- Test reject COMPLETED cancel

**Dependencies:** Task 5.3

---

### Task 5.6: Implement AuthorizationService for Schedules (1 hour)

**Objective:** Enforce permission model.

**Acceptance Criteria:**
- ✅ checkCanManageSchedules(actor): void (ADMIN/MANAGEMENT only)
- ✅ checkCanViewSchedules(actor): void
- ✅ Throw FORBIDDEN for unauthorized

**Sub-tasks:**
1. Create/extend AuthorizationService
2. Add schedule permission checks

**Testing:**
- Test ADMIN allowed
- Test RESIDENT forbidden

**Dependencies:** None

---

## Phase 6: Controller Layer (Hours: 32-38)

### Task 6.1: Create SecurityScheduleController - Read Endpoints (2 hours)

**Objective:** Implement schedule viewing endpoints.

**Acceptance Criteria:**
- ✅ GET /api/v1/security-schedules (list all with filters)
- ✅ GET /api/v1/security-schedules/{id} (get detail)
- ✅ Query params: buildingId, guardId, date, viewType, page, size, sort
- ✅ Support viewType: DAY, WEEK, MONTH
- ✅ Authorization checks
- ✅ Response formatting

**Sub-tasks:**
1. Create src/main/java/com/apartment/controller/SecurityScheduleController.java
2. Implement GET endpoints
3. Add validation

**Testing:**
- Test list with filters
- Test get detail
- Test viewType validation

**Dependencies:** Task 5.3, Task 2.3

---

### Task 6.2: Create SecurityScheduleController - Write Endpoints (2 hours)

**Objective:** Implement schedule modification endpoints.

**Acceptance Criteria:**
- ✅ POST /api/v1/security-schedules (assign schedule)
- ✅ PUT /api/v1/security-schedules/{id} (update schedule)
- ✅ PUT /api/v1/security-schedules/{id}/cancel (cancel schedule)
- ✅ Authorization check
- ✅ Error handling
- ✅ Audit logging

**Sub-tasks:**
1. Implement POST endpoint
2. Implement PUT endpoints
3. Add request validation

**Testing:**
- Test create schedule
- Test update schedule
- Test cancel schedule
- Test error scenarios

**Dependencies:** Task 5.3, Task 5.4, Task 5.5, Task 5.6

---

## Phase 7: Testing (Hours: 38-60)

### Task 7.1: Unit Tests for Datetime & Overnight Shift Calculation (2 hours)

**Objective:** Test critical datetime logic.

**Acceptance Criteria:**
- ✅ Normal shift: startDateTime = workDate + startTime
- ✅ Overnight shift: endDateTime = workDate + 1 day + endTime
- ✅ Test multiple overnight scenarios
- ✅ Test date boundaries

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/DateTimeCalculationTest.java

**Testing:**
- Test overnight calculation
- Test date transitions

**Dependencies:** Task 5.2

---

### Task 7.2: Unit Tests for Conflict Detection (2.5 hours)

**Objective:** Test overlap detection logic (CRITICAL).

**Acceptance Criteria:**
- ✅ No overlap: schedules don't intersect
- ✅ Overlap detected: same time period
- ✅ Overlap detected: partial overlap
- ✅ No overlap: cancelled schedules ignored
- ✅ Edge cases: touching times, same start/end

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/ScheduleConflictServiceTest.java

**Testing:**
- Run comprehensive overlap tests

**Dependencies:** Task 5.2

---

### Task 7.3: Unit Tests for Shift Validation (1.5 hours)

**Objective:** Test shift validation.

**Acceptance Criteria:**
- ✅ Test all validators
- ✅ Test duplicate detection
- ✅ Test error codes

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/ShiftValidationServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 4.2

---

### Task 7.4: Unit Tests for Schedule Validation (2 hours)

**Objective:** Test schedule validation.

**Acceptance Criteria:**
- ✅ Test building validation
- ✅ Test guard validation
- ✅ Test guard status filtering
- ✅ Test shift validation

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/ScheduleValidationServiceTest.java

**Testing:**
- Test all validation rules

**Dependencies:** Task 5.1

---

### Task 7.5: Unit Tests for Schedule CRUD Service (2 hours)

**Objective:** Test schedule CRUD.

**Acceptance Criteria:**
- ✅ Test create schedule
- ✅ Test read operations
- ✅ Test search/filter
- ✅ 80%+ method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/SecurityScheduleServiceTest.java

**Testing:**
- Test all CRUD operations

**Dependencies:** Task 5.3

---

### Task 7.6: Unit Tests for Update & Cancel (1.5 hours)

**Objective:** Test update and cancel logic.

**Acceptance Criteria:**
- ✅ Test update validation
- ✅ Test update conflict check
- ✅ Test COMPLETED protection
- ✅ Test cancel COMPLETED rejection

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/ScheduleUpdateCancelTest.java

**Testing:**
- Test all scenarios

**Dependencies:** Task 5.4, Task 5.5

---

### Task 7.7: Integration Tests for API Endpoints (3 hours)

**Objective:** Test endpoints with real Spring context.

**Acceptance Criteria:**
- ✅ Test all endpoints
- ✅ Test error scenarios
- ✅ Test authorization
- ✅ Test response formats
- ✅ 70%+ endpoint coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/controller/SecurityScheduleControllerIT.java
2. Test API contracts

**Testing:**
- Run integration tests

**Dependencies:** Task 6.1, Task 6.2

---

### Task 7.8: End-to-End Testing & Workflow Verification (2.5 hours)

**Objective:** Manual E2E testing of full feature.

**Acceptance Criteria:**
- ✅ Create security shifts
- ✅ Assign guards to schedules
- ✅ Detect and prevent conflicts
- ✅ View schedules by day/week/month
- ✅ Update valid schedules
- ✅ Cancel valid schedules
- ✅ Prevent updates to completed
- ✅ Response times < 500ms

**Sub-tasks:**
1. Create test scenarios
2. Execute manual tests
3. Verify workflow

**Testing:**
- Run through all user stories

**Dependencies:** Task 7.7

---

## Task Dependency Graph

```
Phase 1: Database
├── Task 1.1: SecurityShift Table
└── Task 1.2: SecuritySchedule Table (depends on 1.1)

Phase 2: Models
├── Task 2.1: SecurityShift Entity (depends on 1.1)
├── Task 2.2: SecuritySchedule Entity (depends on 2.1)
└── Task 2.3: DTOs (depends on 2.1, 2.2)

Phase 3: Repository
├── Task 3.1: SecurityShiftRepository (depends on 2.1)
└── Task 3.2: SecurityScheduleRepository (depends on 2.2)

Phase 4: Shift Service
├── Task 4.1: SecurityShiftService (depends on 3.1)
├── Task 4.2: ShiftValidationService (depends on 4.1)
└── Task 4.3: SecurityShiftController (depends on 4.1, 4.2, 2.3)

Phase 5: Schedule Service
├── Task 5.1: ScheduleValidationService (depends on 2.2)
├── Task 5.2: ScheduleConflictService (depends on 3.2, 5.1)
├── Task 5.3: SecurityScheduleService (depends on 3.2)
├── Task 5.4: ScheduleUpdateService (depends on 5.3, 5.2)
├── Task 5.5: ScheduleCancelService (depends on 5.3)
└── Task 5.6: AuthorizationService (independent)

Phase 6: Controller
├── Task 6.1: Read Endpoints (depends on 5.3, 2.3)
└── Task 6.2: Write Endpoints (depends on 5.3, 5.4, 5.5, 5.6)

Phase 7: Testing
├── Task 7.1: Datetime Tests (depends on 5.2)
├── Task 7.2: Conflict Tests (depends on 5.2)
├── Task 7.3: Shift Validation Tests (depends on 4.2)
├── Task 7.4: Schedule Validation Tests (depends on 5.1)
├── Task 7.5: CRUD Tests (depends on 5.3)
├── Task 7.6: Update/Cancel Tests (depends on 5.4, 5.5)
├── Task 7.7: Integration Tests (depends on 6.1, 6.2)
└── Task 7.8: E2E Testing (depends on 7.7)
```

---

## Execution Recommendations

### Critical Path (Minimum Time to Complete)
1.1 → 1.2 → 2.1 → 2.3 → 3.1 → 3.2 → 4.1 → 5.3 → 5.2 → 6.2 → 7.7

**Estimated**: ~20-23 hours for basic functionality

### Full Implementation (All Tasks)
Execute in dependency order.

**Estimated**: ~65 hours total (8-10 days with 1 developer)

### Parallel Opportunities
- Task 2.1, 2.2, 2.3 can run partial parallel
- Task 4.1, 4.2 parallel (shift service)
- Task 5.1, 5.2, 5.3 parallel (after 5.1)
- Task 6.1, 6.2 parallel (controllers)
- All test tasks (7.1-7.8) parallel

### Team Assignment (If 3 Developers)
- **Developer 1**: Database, Models, Repository (Tasks 1.1-3.2)
- **Developer 2**: Shift Service, Schedule Service (Tasks 4.1-5.6)
- **Developer 3**: Controllers, Testing (Tasks 6.1-7.8)

---

## Quality Checkpoints

| Checkpoint | Condition | Go/No-Go |
|-----------|-----------|----------|
| After Phase 2 | Models compile, serialization works | Go if: No errors |
| After Phase 3 | Repository tests pass | Go if: Overlap detection query correct |
| After Phase 4 | Shift service tests pass | Go if: 80%+ tests pass |
| After Phase 5 | Schedule service tests pass | Go if: Conflict detection verified |
| After Phase 6 | Controllers callable | Go if: 70%+ endpoints tested |
| After Phase 7 | Integration tests pass, p95 < 500ms | Go if: All E2E scenarios pass |

---

## Risk Mitigation Checklist

- ⬜ Test overnight shift calculations (endDateTime on next day)
- ⬜ Test conflict detection with all scenarios
- ⬜ Test guard status validation (INACTIVE/RESIGNED/SUSPENDED)
- ⬜ Test COMPLETED schedule protection (no update/cancel)
- ⬜ Test cancelled schedules ignored in conflict check
- ⬜ Test date range queries (DAY/WEEK/MONTH)
- ⬜ Test pagination with 10,000+ records
- ⬜ Test concurrent schedule assignments (deduplication)
- ⬜ Test edge cases (midnight boundary, same time, touching times)
- ⬜ Verify audit logs for all operations
- ⬜ Test performance p95 < 500ms
- ⬜ Test authorization on all endpoints
