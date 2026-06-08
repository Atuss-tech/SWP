# TASKS.md - Security Guard Shift Change Request Processing Task Breakdown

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
| Service Layer - Core | 3 | 8 | 2.7 |
| Service Layer - Actions | 3 | 9 | 3 |
| Controller Layer | 1 | 3 | 3 |
| Testing | 6 | 19 | 3.2 |
| **Total** | **20** | **50** | **2.5** |

---

## Phase 1: Database Design & Schema (Hours: 0-2)

### Task 1.1: Create ShiftChangeRequest Table (1 hour)

**Objective:** Design and create ShiftChangeRequest table.

**Acceptance Criteria:**
- ✅ All columns from PLAN section 2.1
- ✅ Primary key on id (auto-increment)
- ✅ Foreign keys on schedule_id, request_guard_id, target_guard_id, building_id
- ✅ Indexes on status, building_id, request_guard_id, target_guard_id, created_at
- ✅ Column comments and defaults

**Sub-tasks:**
1. Create migration: `db/migration/V011__create_shift_change_request_table.sql`
2. Add indexes and foreign keys
3. Test schema

**Testing:**
- Verify table created
- Verify foreign keys work
- Insert sample records

**Dependencies:** Assumes SecuritySchedule, Staff, Building tables exist

---

### Task 1.2: Create ProcessingHistory Table (1 hour)

**Objective:** Create audit/history table for approvals and rejections.

**Acceptance Criteria:**
- ✅ ProcessingHistory table with all columns from PLAN section 2.2
- ✅ Foreign key on request_id
- ✅ Indexes on request_id, action_type, processed_at
- ✅ No update allowed (immutable history)

**Sub-tasks:**
1. Create migration: `db/migration/V012__create_shift_change_processing_history_table.sql`
2. Add indexes

**Testing:**
- Insert sample records
- Verify query by request_id

**Dependencies:** Task 1.1

---

## Phase 2: Backend Models & DTOs (Hours: 2-6)

### Task 2.1: Create ShiftChangeRequest Entity & Enums (1.5 hours)

**Objective:** Create JPA entity for ShiftChangeRequest.

**Acceptance Criteria:**
- ✅ ShiftChangeRequest JPA entity
- ✅ RequestStatus enum: PENDING, APPROVED, REJECTED
- ✅ @Entity, @Table, @Column annotations
- ✅ @ManyToOne relationships to Schedule, Staff
- ✅ @OneToMany for processing history
- ✅ equals() and hashCode() based on id

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/ShiftChangeRequest.java
2. Create RequestStatus enum
3. Add relationships

**Testing:**
- Create objects, verify serialization

**Dependencies:** Task 1.1

---

### Task 2.2: Create ProcessingHistory Entity (1 hour)

**Objective:** Create JPA entity for ProcessingHistory.

**Acceptance Criteria:**
- ✅ ProcessingHistory JPA entity
- ✅ ActionType enum: APPROVE, REJECT
- ✅ @ManyToOne relationship to ShiftChangeRequest
- ✅ @Temporal for processed_at

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/ShiftChangeProcessingHistory.java
2. Create ActionType enum

**Testing:**
- Create objects

**Dependencies:** Task 2.1

---

### Task 2.3: Create DTOs for API Contract (1.5 hours)

**Objective:** Create request/response DTOs.

**Acceptance Criteria:**
- ✅ ShiftChangeRequestDTO for responses
- ✅ ShiftChangeRequestDetailDTO with all info
- ✅ ApproveRequestRequest
- ✅ RejectRequestRequest (with reason)
- ✅ ProcessingHistoryDTO
- ✅ RequestListResponse with pagination
- ✅ Validation annotations

**Sub-tasks:**
1. Create all DTOs in src/main/java/com/apartment/dto/
2. Add @NotNull, @NotBlank annotations

**Testing:**
- Serialize/deserialize

**Dependencies:** Task 2.1, Task 2.2

---

## Phase 3: Repository Layer (Hours: 6-11)

### Task 3.1: Create ShiftChangeRequestRepository (2 hours)

**Objective:** Implement data access for shift change requests.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<ShiftChangeRequest, Long>
- ✅ findByStatus(status): List<ShiftChangeRequest>
- ✅ findByBuildingId(buildingId): List
- ✅ findByRequestGuardId(guardId): List
- ✅ findByTargetGuardId(guardId): List
- ✅ Complex search with @Query (keyword search on guard names, reason)
- ✅ Support pagination and sorting

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/ShiftChangeRequestRepository.java
2. Add custom @Query methods
3. Test queries

**Testing:**
- Test each query method
- Test pagination
- Test keyword search

**Dependencies:** Task 2.1

---

### Task 3.2: Create ProcessingHistoryRepository (1.5 hours)

**Objective:** Query processing history efficiently.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<ProcessingHistory, Long>
- ✅ findByRequestId(requestId): List<ProcessingHistory>
- ✅ findByActionType(actionType): List
- ✅ Sorted by processed_at DESC

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/ProcessingHistoryRepository.java

**Testing:**
- Query history by request
- Test sorting

**Dependencies:** Task 2.2

---

## Phase 4: Service Layer - Core Operations (Hours: 11-19)

### Task 4.1: Implement RequestValidationService (2 hours)

**Objective:** Centralize request validation.

**Acceptance Criteria:**
- ✅ validateRequestExists(requestId): void
- ✅ validateScheduleExists(scheduleId): void
- ✅ validateGuardExists(guardId): void
- ✅ validateGuardStatus(guardId): void (must be ACTIVE)
- ✅ validateRequestStatus(status): void (must be PENDING)
- ✅ validateRejectReason(reason): void (non-empty)
- ✅ Specific error codes

**Error Codes:**
- SHIFT_CHANGE_REQUEST_NOT_FOUND
- SCHEDULE_NOT_FOUND
- REQUEST_GUARD_NOT_FOUND
- TARGET_GUARD_NOT_FOUND
- TARGET_GUARD_NOT_ACTIVE
- REQUEST_STATUS_INVALID
- REJECT_REASON_REQUIRED

**Sub-tasks:**
1. Create ValidationService
2. Implement validators
3. Create exceptions

**Testing:**
- Test all validation rules

**Dependencies:** Task 2.1

---

### Task 4.2: Implement RequestAuthorizationService (1.5 hours)

**Objective:** Enforce permission model.

**Acceptance Criteria:**
- ✅ checkCanViewAll(actor): void (ADMIN/MANAGEMENT only)
- ✅ checkCanApprove(actor): void (ADMIN/MANAGEMENT only)
- ✅ checkCanReject(actor): void (ADMIN/MANAGEMENT only)
- ✅ Throw FORBIDDEN for unauthorized

**Sub-tasks:**
1. Create/extend AuthorizationService
2. Add permission checks

**Testing:**
- Test with ADMIN (allowed)
- Test with GUARD (forbidden)

**Dependencies:** None

---

### Task 4.3: Implement ShiftChangeRequestService - Core (2.5 hours)

**Objective:** Core list, search, and detail operations.

**Acceptance Criteria:**
- ✅ getAllRequests(page, size, sort): Page<ShiftChangeRequest>
- ✅ searchRequests(keyword, filters, page, size): Page
- ✅ getRequestById(id): ShiftChangeRequest (enriched with guard/schedule data)
- ✅ getRequestsByStatus(status): List
- ✅ getRequestsByBuilding(buildingId): List
- ✅ Support fuzzy search (guard names, schedule code, reason)
- ✅ Support filters (status, building)
- ✅ Pagination (default 20, max 100)

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/ShiftChangeRequestService.java
2. Implement search with Specification
3. Implement complex queries
4. Enrich data (join guard/schedule/building)

**Testing:**
- Test list operations
- Test search/filter
- Test pagination

**Dependencies:** Task 3.1, Task 4.1

---

## Phase 5: Service Layer - Action Operations (Hours: 19-28)

### Task 5.1: Implement ScheduleConflictService (2.5 hours)

**Objective:** Detect overlapping schedules for target guard.

**Acceptance Criteria:**
- ✅ detectConflict(targetGuardId, originalScheduleId): boolean
- ✅ Query target guard's other schedules
- ✅ Apply overlap formula: existingStart < newEnd AND newStart < existingEnd
- ✅ Handle overnight shifts
- ✅ Exclude CANCELLED/COMPLETED schedules
- ✅ Return true if conflict exists

**Sub-tasks:**
1. Create ScheduleConflictService
2. Implement overlap detection
3. Test edge cases

**Testing:**
- Test overlapping schedules detected
- Test non-overlapping allowed
- Test overnight shifts
- Test edge cases

**Dependencies:** Task 3.1

---

### Task 5.2: Implement RequestApprovalService (3 hours)

**Objective:** Handle approval with conflict check and schedule update.

**Acceptance Criteria:**
- ✅ approveRequest(requestId, actor): ShiftChangeRequest
- ✅ Validate request exists
- ✅ Validate status == PENDING
- ✅ Check target guard conflict
- ✅ If conflict: throw TARGET_GUARD_SCHEDULE_CONFLICT
- ✅ Update schedule guard_id (transaction)
- ✅ Update request status to APPROVED
- ✅ Log approval in history
- ✅ Prevent double-approval

**Sub-tasks:**
1. Create ApprovalService
2. Implement conflict checking
3. Implement schedule update (atomic)
4. Add transaction management

**Testing:**
- Test approve PENDING request
- Test prevent approve non-PENDING
- Test conflict detection prevents approval
- Test schedule updated correctly

**Dependencies:** Task 4.3, Task 5.1

---

### Task 5.3: Implement RequestRejectionService (2 hours)

**Objective:** Handle rejection with reason.

**Acceptance Criteria:**
- ✅ rejectRequest(requestId, reason, actor): ShiftChangeRequest
- ✅ Validate request exists
- ✅ Validate status == PENDING
- ✅ Validate reason non-empty
- ✅ If reason empty: throw REJECT_REASON_REQUIRED
- ✅ Update status to REJECTED
- ✅ Store reject_reason
- ✅ Log rejection in history

**Sub-tasks:**
1. Create RejectionService
2. Implement reason validation
3. Add history logging

**Testing:**
- Test reject PENDING request
- Test prevent reject non-PENDING
- Test require reason
- Test history logged

**Dependencies:** Task 4.3

---

## Phase 6: Controller Layer (Hours: 28-31)

### Task 6.1: Create ShiftChangeRequestController (3 hours)

**Objective:** Implement all API endpoints.

**Acceptance Criteria:**
- ✅ GET /api/v1/admin/shift-change-requests (list all)
- ✅ GET /api/v1/admin/shift-change-requests/{id} (detail)
- ✅ PATCH /api/v1/admin/shift-change-requests/{id}/approve (approve)
- ✅ PATCH /api/v1/admin/shift-change-requests/{id}/reject (reject with reason)
- ✅ Query params: keyword, status, building, page, size, sort
- ✅ Authorization checks
- ✅ Proper HTTP status codes
- ✅ Response formatting

**Sub-tasks:**
1. Create src/main/java/com/apartment/controller/ShiftChangeRequestController.java
2. Implement all GET endpoints
3. Implement all PATCH endpoints
4. Add error handling

**Testing:**
- Test all endpoints
- Test authorization
- Test error scenarios

**Dependencies:** Task 5.2, Task 5.3, Task 2.3

---

## Phase 7: Testing (Hours: 31-50)

### Task 7.1: Unit Tests for Validation Service (1.5 hours)

**Objective:** Test validation logic.

**Acceptance Criteria:**
- ✅ Test all validators
- ✅ Test error codes correct
- ✅ 100% method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/RequestValidationServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 4.1

---

### Task 7.2: Unit Tests for Conflict Detection (2 hours)

**Objective:** Test overlap detection (CRITICAL).

**Acceptance Criteria:**
- ✅ Test no overlap: allowed
- ✅ Test overlap: rejected
- ✅ Test overnight shift overlaps
- ✅ Test edge cases (same time, touching)

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/ScheduleConflictServiceTest.java

**Testing:**
- Run comprehensive tests

**Dependencies:** Task 5.1

---

### Task 7.3: Unit Tests for Approval Service (2 hours)

**Objective:** Test approval logic.

**Acceptance Criteria:**
- ✅ Test approve PENDING request
- ✅ Test prevent approve non-PENDING
- ✅ Test conflict prevention
- ✅ Test schedule update
- ✅ Test history logged

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/RequestApprovalServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 5.2

---

### Task 7.4: Unit Tests for Rejection Service (1.5 hours)

**Objective:** Test rejection logic.

**Acceptance Criteria:**
- ✅ Test reject PENDING request
- ✅ Test prevent reject non-PENDING
- ✅ Test require reason
- ✅ Test history logged

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/RequestRejectionServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 5.3

---

### Task 7.5: Unit Tests for Request Service (2 hours)

**Objective:** Test list, search, filter operations.

**Acceptance Criteria:**
- ✅ Test list operations
- ✅ Test search/filter
- ✅ Test pagination
- ✅ 80%+ method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/ShiftChangeRequestServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 4.3

---

### Task 7.6: Integration Tests & E2E Workflow (3 hours)

**Objective:** Test full workflow with real Spring context.

**Acceptance Criteria:**
- ✅ Test all endpoints with different scenarios
- ✅ Test error scenarios
- ✅ Test authorization
- ✅ Test workflow: list → detail → approve/reject
- ✅ Verify response times < 500ms
- ✅ 70%+ endpoint coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/controller/ShiftChangeRequestControllerIT.java
2. Create end-to-end test scenarios

**Testing:**
- Run integration tests
- Manual workflow testing

**Dependencies:** Task 6.1

---

### Task 7.7: Performance & Edge Case Testing (2 hours)

**Objective:** Test performance and edge cases.

**Acceptance Criteria:**
- ✅ Test with 10,000+ requests
- ✅ Test pagination limits
- ✅ Test response times
- ✅ Test concurrent approvals
- ✅ Test deduplication

**Sub-tasks:**
1. Create performance tests
2. Test edge cases

**Testing:**
- Run performance tests

**Dependencies:** Task 7.6

---

### Task 7.8: Documentation & Sign-off (1.5 hours)

**Objective:** Document API and prepare for QA.

**Acceptance Criteria:**
- ✅ API documentation complete
- ✅ Test coverage > 80%
- ✅ All critical paths tested
- ✅ Performance verified

**Sub-tasks:**
1. Update API documentation
2. Create test summary
3. Prepare for QA handoff

**Testing:**
- Review documentation
- Verify all scenarios covered

**Dependencies:** Task 7.7

---

## Task Dependency Graph

```
Phase 1: Database
├── Task 1.1: ShiftChangeRequest Table
└── Task 1.2: ProcessingHistory Table (depends on 1.1)

Phase 2: Models
├── Task 2.1: ShiftChangeRequest Entity (depends on 1.1)
├── Task 2.2: ProcessingHistory Entity (depends on 2.1)
└── Task 2.3: DTOs (depends on 2.1, 2.2)

Phase 3: Repository
├── Task 3.1: ShiftChangeRequestRepository (depends on 2.1)
└── Task 3.2: ProcessingHistoryRepository (depends on 2.2)

Phase 4: Service - Core
├── Task 4.1: RequestValidationService (depends on 2.1)
├── Task 4.2: RequestAuthorizationService (independent)
└── Task 4.3: ShiftChangeRequestService (depends on 3.1, 4.1)

Phase 5: Service - Actions
├── Task 5.1: ScheduleConflictService (depends on 3.1)
├── Task 5.2: RequestApprovalService (depends on 4.3, 5.1)
└── Task 5.3: RequestRejectionService (depends on 4.3)

Phase 6: Controller
└── Task 6.1: ShiftChangeRequestController (depends on 5.2, 5.3, 2.3)

Phase 7: Testing
├── Task 7.1: Validation Tests (depends on 4.1)
├── Task 7.2: Conflict Tests (depends on 5.1)
├── Task 7.3: Approval Tests (depends on 5.2)
├── Task 7.4: Rejection Tests (depends on 5.3)
├── Task 7.5: Request Service Tests (depends on 4.3)
├── Task 7.6: Integration Tests (depends on 6.1)
├── Task 7.7: Performance Tests (depends on 7.6)
└── Task 7.8: Documentation (depends on 7.7)
```

---

## Execution Recommendations

### Critical Path (Minimum Time to Complete)
1.1 → 1.2 → 2.1 → 2.3 → 3.1 → 4.1 → 4.3 → 5.1 → 5.2 → 6.1 → 7.6

**Estimated**: ~18-20 hours for basic functionality

### Full Implementation (All Tasks)
Execute in dependency order.

**Estimated**: ~50 hours total (6-8 days with 1 developer)

### Parallel Opportunities
- Task 2.1, 2.2, 2.3 can run partial parallel
- Task 4.1, 4.2 parallel
- Task 5.2, 5.3 parallel (after 4.3)
- All test tasks (7.1-7.8) parallel

### Team Assignment (If 2 Developers)
- **Developer 1**: Database, Models, Repository, Core Service (Tasks 1.1-4.3)
- **Developer 2**: Action Service, Controller, Testing (Tasks 5.1-7.8)

---

## Quality Checkpoints

| Checkpoint | Condition | Go/No-Go |
|-----------|-----------|----------|
| After Phase 2 | Models compile, serialization works | Go if: No errors |
| After Phase 3 | Repository queries tested | Go if: Search/filter correct |
| After Phase 4 | Service layer basic functionality | Go if: 80%+ unit tests pass |
| After Phase 5 | Approval/rejection logic working | Go if: Conflict detection verified |
| After Phase 6 | Controllers callable | Go if: 70%+ endpoints tested |
| After Phase 7 | All tests passing, p95 < 500ms | Go if: E2E workflows pass |

---

## Risk Mitigation Checklist

- ⬜ Test schedule conflict detection (overlap formula)
- ⬜ Test overnight shift overlaps
- ⬜ Test status transition validation (PENDING only)
- ⬜ Test guard status validation (both ACTIVE)
- ⬜ Test rejection reason required (non-empty)
- ⬜ Test schedule update atomic (transaction)
- ⬜ Test double-approval prevention
- ⬜ Test authorization on all endpoints
- ⬜ Test search/filter/pagination with 10,000+ records
- ⬜ Test concurrent approvals (deduplication)
- ⬜ Verify audit logs for all actions
- ⬜ Test performance p95 < 500ms
