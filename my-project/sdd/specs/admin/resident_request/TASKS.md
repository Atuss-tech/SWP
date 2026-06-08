# TASKS.md - Resident Request Management Task Breakdown

**Status:** Draft  
**Date:** 2026-06-05  
**Target Audience:** Development Team  

---

## Task Estimation Summary

| Phase | Task Count | Total Hours | Avg per Task |
|-------|-----------|------------|-------------|
| Database Design | 2 | 2 | 1 |
| Backend Models | 4 | 5 | 1.25 |
| Repository Layer | 3 | 6 | 2 |
| Service Layer - Core | 4 | 12 | 3 |
| Service Layer - Actions | 4 | 12 | 3 |
| Controller Layer | 3 | 8 | 2.7 |
| Testing | 7 | 20 | 2.9 |
| **Total** | **27** | **65** | **2.4** |

---

## Phase 1: Database Design & Schema (Hours: 0-2)

### Task 1.1: Create ResidentRequest Table (1 hour)

**Objective:** Design and create ResidentRequest table.

**Acceptance Criteria:**
- ✅ All columns from PLAN section 2.1
- ✅ Primary key on id (auto-increment)
- ✅ Unique constraint on request_code
- ✅ Foreign keys on resident_id, apartment_id, assigned_staff_id
- ✅ Indexes on request_code, resident_id, status, request_type, priority, created_at
- ✅ Column comments and defaults

**Sub-tasks:**
1. Create migration: `db/migration/V007__create_resident_request_table.sql`
2. Add indexes and constraints
3. Test schema

**Testing:**
- Verify table created
- Verify unique constraint works
- Verify foreign keys work

**Dependencies:** Assumes Resident, Apartment, Staff tables exist

---

### Task 1.2: Create RequestHistory Table (1 hour)

**Objective:** Create audit/history table for status changes.

**Acceptance Criteria:**
- ✅ RequestHistory table with all columns from PLAN section 2.2
- ✅ Foreign key on request_id
- ✅ Indexes on request_id, changed_at, action_type
- ✅ No update allowed (immutable history)

**Sub-tasks:**
1. Create migration: `db/migration/V008__create_request_history_table.sql`
2. Add indexes

**Testing:**
- Insert sample records
- Verify query by request_id

**Dependencies:** Task 1.1

---

## Phase 2: Backend Models & DTOs (Hours: 2-7)

### Task 2.1: Create ResidentRequest Entity & Enums (1.5 hours)

**Objective:** Create JPA entity for ResidentRequest with supporting enums.

**Acceptance Criteria:**
- ✅ ResidentRequest JPA entity
- ✅ RequestType enum: REPAIR, INCIDENT, SERVICE_SUPPORT, COMPLAINT, FEEDBACK, MOVE_IN_OUT, OTHER
- ✅ RequestStatus enum: PENDING, APPROVED, REJECTED, ASSIGNED, IN_PROGRESS, COMPLETED, CANCELLED
- ✅ RequestPriority enum: LOW, NORMAL, HIGH, URGENT
- ✅ @Entity, @Table, @Column annotations
- ✅ @Temporal for date fields
- ✅ @OneToMany for history
- ✅ equals() and hashCode() based on id

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/ResidentRequest.java
2. Create enums
3. Add relationships

**Testing:**
- Create objects, verify serialization

**Dependencies:** Task 1.1

---

### Task 2.2: Create RequestHistory Entity (1 hour)

**Objective:** Create JPA entity for RequestHistory.

**Acceptance Criteria:**
- ✅ RequestHistory JPA entity
- ✅ ActionType enum: APPROVE, REJECT, ASSIGN, UPDATE
- ✅ @ManyToOne relationship to ResidentRequest
- ✅ @Temporal for changed_at

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/RequestHistory.java
2. Create ActionType enum

**Testing:**
- Create objects

**Dependencies:** Task 2.1

---

### Task 2.3: Create DTOs for API Contract (1.5 hours)

**Objective:** Create request/response DTOs.

**Acceptance Criteria:**
- ✅ ResidentRequestDTO for responses
- ✅ ResidentRequestDetailDTO with all info
- ✅ ApproveRequestRequest
- ✅ RejectRequestRequest (with reason)
- ✅ AssignRequestRequest (with staffId, note)
- ✅ RequestHistoryDTO
- ✅ ResidentRequestListResponse with pagination
- ✅ Validation annotations

**Sub-tasks:**
1. Create all DTOs in src/main/java/com/apartment/dto/
2. Add validation annotations

**Testing:**
- Serialize/deserialize

**Dependencies:** Task 2.1, Task 2.2

---

### Task 2.4: Create Support DTOs for Related Data (1 hour)

**Objective:** Create DTOs for resident, staff, apartment info.

**Acceptance Criteria:**
- ✅ ResidentSummaryDTO
- ✅ ApartmentSummaryDTO
- ✅ StaffSummaryDTO
- ✅ Lightweight read-only models

**Sub-tasks:**
1. Create support DTOs
2. Add read-only annotations

**Testing:**
- Serialize to JSON

**Dependencies:** Independent

---

## Phase 3: Repository Layer (Hours: 7-13)

### Task 3.1: Create ResidentRequestRepository (2 hours)

**Objective:** Implement data access for requests.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<ResidentRequest, Long>
- ✅ findByRequestCode(code): Optional<ResidentRequest>
- ✅ findByResidentId(residentId): List<ResidentRequest>
- ✅ findByStatus(status): List<ResidentRequest>
- ✅ findByRequestType(type): List<ResidentRequest>
- ✅ findByAssignedStaffId(staffId): List<ResidentRequest>
- ✅ Complex search with @Query (title, description, apartment code, resident name)
- ✅ Support pagination and sorting
- ✅ Support filtering by multiple criteria

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/ResidentRequestRepository.java
2. Add custom @Query methods
3. Test queries

**Testing:**
- Test each query method
- Test pagination
- Test filtering combinations

**Dependencies:** Task 2.1

---

### Task 3.2: Create RequestHistoryRepository (1.5 hours)

**Objective:** Query request history efficiently.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<RequestHistory, Long>
- ✅ findByRequestId(requestId): List<RequestHistory>
- ✅ findByActionType(actionType): List<RequestHistory>
- ✅ Sorted by changed_at DESC

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/RequestHistoryRepository.java

**Testing:**
- Query history by request
- Test sorting

**Dependencies:** Task 2.2

---

### Task 3.3: Extend Existing Repositories (1.5 hours)

**Objective:** Add queries to resident/staff repositories for validation.

**Acceptance Criteria:**
- ✅ ResidentRepository: findActiveById()
- ✅ StaffRepository: findActiveById()
- ✅ ApartmentRepository: findById()

**Sub-tasks:**
1. Add methods to existing repositories
2. Test queries

**Testing:**
- Test finding active staff/residents

**Dependencies:** Assumes other repositories exist

---

## Phase 4: Service Layer - Core Operations (Hours: 13-25)

### Task 4.1: Implement RequestValidationService (2 hours)

**Objective:** Centralize request validation.

**Acceptance Criteria:**
- ✅ validateCreateRequest(request): void
- ✅ validateTitle(title): void (required, ≤255)
- ✅ validateDescription(description): void (required, ≤2000)
- ✅ validateRequestType(type): void (enum)
- ✅ validatePriority(priority): void (enum)
- ✅ validateResidentExists(residentId): void
- ✅ validateApartmentExists(apartmentId): void
- ✅ Throw specific exceptions with error codes

**Error Codes:**
- REQUIRED_FIELD_MISSING
- INVALID_REQUEST_DATA
- INVALID_REQUEST_TYPE
- INVALID_REQUEST_PRIORITY
- RESIDENT_NOT_FOUND
- APARTMENT_NOT_FOUND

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
- ✅ checkCanViewRequest(actor, request): void
- ✅ checkCanApprove(actor): void (ADMIN/MANAGEMENT only)
- ✅ checkCanReject(actor): void (ADMIN/MANAGEMENT only)
- ✅ checkCanAssign(actor): void (ADMIN/MANAGEMENT only)
- ✅ Admin sees all
- ✅ Resident sees own only
- ✅ Staff sees assigned only

**Sub-tasks:**
1. Create AuthorizationService
2. Implement permission checks

**Testing:**
- Test each role

**Dependencies:** Task 2.1

---

### Task 4.3: Implement ResidentRequestService - CRUD (3 hours)

**Objective:** Core CRUD and query operations.

**Acceptance Criteria:**
- ✅ getAllRequests(page, size, sort): Page<ResidentRequest>
- ✅ searchRequests(keyword, filters, page, size): Page<ResidentRequest>
- ✅ getRequestById(id): ResidentRequest (with all related data)
- ✅ getResidentRequests(residentId): List
- ✅ getStaffRequests(staffId): List (assigned)
- ✅ Support fuzzy search (title, description, code, resident name, apt code)
- ✅ Support filters (status, type, priority, staff, date range)
- ✅ Pagination (default 20, max 100)
- ✅ Consistent sorting

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/ResidentRequestService.java
2. Implement search with Specification
3. Implement complex queries
4. Enrich data (join resident/apartment/staff)

**Testing:**
- Test CRUD operations
- Test search/filter
- Test pagination

**Dependencies:** Task 3.1, Task 4.1

---

### Task 4.4: Implement RequestHistoryService (2 hours)

**Objective:** Track and query request history.

**Acceptance Criteria:**
- ✅ logStatusChange(requestId, oldStatus, newStatus, actor, actionType, note): void
- ✅ getRequestHistory(requestId): List<RequestHistory>
- ✅ Store all status changes immutably
- ✅ Include actor, timestamp, action type

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/RequestHistoryService.java
2. Implement logging logic
3. Implement query logic

**Testing:**
- Create history records
- Query history

**Dependencies:** Task 3.2

---

## Phase 5: Service Layer - Action Operations (Hours: 25-37)

### Task 5.1: Implement RequestApprovalService (2.5 hours)

**Objective:** Handle request approval with validation.

**Acceptance Criteria:**
- ✅ approveRequest(requestId, actor): ResidentRequest
- ✅ Validate status == PENDING
- ✅ If not PENDING: throw REQUEST_STATUS_INVALID
- ✅ Update status to APPROVED
- ✅ Log approval in history
- ✅ Transaction management
- ✅ Prevent duplicate approvals

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/RequestApprovalService.java
2. Implement approval logic
3. Add transaction management

**Testing:**
- Test approve PENDING request
- Test reject non-PENDING
- Test history logged

**Dependencies:** Task 4.3, Task 4.4

---

### Task 5.2: Implement RequestRejectionService (2.5 hours)

**Objective:** Handle request rejection with reason.

**Acceptance Criteria:**
- ✅ rejectRequest(requestId, reason, actor): ResidentRequest
- ✅ Validate status == PENDING
- ✅ Validate reason is not empty
- ✅ If reason empty: throw REJECT_REASON_REQUIRED
- ✅ Update status to REJECTED
- ✅ Store reject_reason
- ✅ Log rejection in history

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/RequestRejectionService.java
2. Implement rejection logic
3. Add reason validation

**Testing:**
- Test reject PENDING request
- Test reject non-PENDING
- Test reject without reason
- Test history logged

**Dependencies:** Task 4.3, Task 4.4

---

### Task 5.3: Implement RequestAssignmentService (3 hours)

**Objective:** Handle staff assignment with validation.

**Acceptance Criteria:**
- ✅ assignRequest(requestId, staffId, note, actor): ResidentRequest
- ✅ Validate status == APPROVED
- ✅ Validate staff exists
- ✅ Validate staff is ACTIVE
- ✅ If staff not found: throw STAFF_NOT_FOUND
- ✅ Update status to ASSIGNED
- ✅ Update assigned_staff_id
- ✅ Log assignment in history
- ✅ Handle reassignment

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/RequestAssignmentService.java
2. Implement assignment logic
3. Implement staff validation
4. Add transaction management

**Testing:**
- Test assign APPROVED request
- Test assign non-APPROVED (reject)
- Test assign non-existent staff
- Test assign inactive staff
- Test reassignment

**Dependencies:** Task 4.3, Task 4.4

---

### Task 5.4: Implement AuditService for Requests (1.5 hours)

**Objective:** Log all operations.

**Acceptance Criteria:**
- ✅ logRequestAction(actor, requestId, actionType, old/new values): void
- ✅ Async logging
- ✅ Store in AuditLog table

**Sub-tasks:**
1. Create/extend AuditService
2. Add request logging
3. Use @Async

**Testing:**
- Create audit records

**Dependencies:** Task 4.3

---

## Phase 6: Controller Layer (Hours: 37-45)

### Task 6.1: Create ResidentRequestController - Admin Endpoints (2.5 hours)

**Objective:** Implement admin-facing request endpoints.

**Acceptance Criteria:**
- ✅ GET /api/v1/admin/resident-requests (list all)
- ✅ GET /api/v1/admin/resident-requests/{id} (detail)
- ✅ Query params: keyword, status, type, priority, page, size, sort
- ✅ Authorization checks
- ✅ Proper HTTP status codes
- ✅ Response formatting

**Sub-tasks:**
1. Create src/main/java/com/apartment/controller/ResidentRequestController.java
2. Implement GET endpoints
3. Add authorization annotations

**Testing:**
- Test list returns paginated
- Test detail returns all info
- Test filters work
- Test 403 for non-admin

**Dependencies:** Task 4.3, Task 2.3, Task 4.2

---

### Task 6.2: Create ResidentRequestController - Action Endpoints (2.5 hours)

**Objective:** Implement action endpoints (approve, reject, assign).

**Acceptance Criteria:**
- ✅ PATCH /api/v1/admin/resident-requests/{id}/approve
- ✅ PATCH /api/v1/admin/resident-requests/{id}/reject (with reason)
- ✅ PATCH /api/v1/admin/resident-requests/{id}/assign (with staffId, note)
- ✅ Request validation
- ✅ Authorization check
- ✅ Proper HTTP status codes
- ✅ Error handling

**Sub-tasks:**
1. Implement PATCH endpoints
2. Add @RequestBody validation
3. Error handling

**Testing:**
- Test approve
- Test reject
- Test assign
- Test errors (status invalid, staff not found, etc)

**Dependencies:** Task 5.1, Task 5.2, Task 5.3

---

### Task 6.3: Create RequestHistoryController & Resident Endpoints (2 hours)

**Objective:** Implement history viewing and resident endpoints.

**Acceptance Criteria:**
- ✅ GET /api/v1/admin/resident-requests/{id}/logs (history)
- ✅ GET /api/v1/resident/my-requests (resident view own)
- ✅ Permission enforcement
- ✅ Response formatting

**Sub-tasks:**
1. Add GET /logs endpoint
2. Add resident endpoints
3. Add permission checks

**Testing:**
- Test history returns chronological
- Test resident only sees own
- Test 403 for unpermitted access

**Dependencies:** Task 4.4, Task 6.1

---

## Phase 7: Testing (Hours: 45-65)

### Task 7.1: Unit Tests for ValidationService (1.5 hours)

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

### Task 7.2: Unit Tests for ApprovalService (2 hours)

**Objective:** Test approval logic.

**Acceptance Criteria:**
- ✅ Test approve PENDING
- ✅ Test reject non-PENDING
- ✅ Test history logged
- ✅ 100% method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/RequestApprovalServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 5.1

---

### Task 7.3: Unit Tests for RejectionService (2 hours)

**Objective:** Test rejection logic.

**Acceptance Criteria:**
- ✅ Test reject PENDING
- ✅ Test reject non-PENDING
- ✅ Test reject without reason
- ✅ Test reason stored

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/RequestRejectionServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 5.2

---

### Task 7.4: Unit Tests for AssignmentService (2 hours)

**Objective:** Test assignment logic.

**Acceptance Criteria:**
- ✅ Test assign APPROVED
- ✅ Test assign non-APPROVED
- ✅ Test staff validation
- ✅ Test inactive staff rejected

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/RequestAssignmentServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 5.3

---

### Task 7.5: Unit Tests for ResidentRequestService (2.5 hours)

**Objective:** Test request CRUD and queries.

**Acceptance Criteria:**
- ✅ Test CRUD operations
- ✅ Test search/filter
- ✅ Test pagination
- ✅ 80%+ method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/ResidentRequestServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 4.3

---

### Task 7.6: Integration Tests for API Endpoints (3 hours)

**Objective:** Test endpoints with real Spring context.

**Acceptance Criteria:**
- ✅ Test all endpoints
- ✅ Test error scenarios
- ✅ Test authorization
- ✅ 70%+ endpoint coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/controller/ResidentRequestControllerIT.java
2. Test API contracts

**Testing:**
- Run integration tests

**Dependencies:** Task 6.1, Task 6.2, Task 6.3

---

### Task 7.7: End-to-End Testing & Status Workflow (2 hours)

**Objective:** Manual E2E testing of full workflow.

**Acceptance Criteria:**
- ✅ Create request
- ✅ Approve PENDING request
- ✅ Reject PENDING request
- ✅ Assign APPROVED request
- ✅ View history
- ✅ Resident sees own only
- ✅ Response times < 500ms

**Sub-tasks:**
1. Create test scenarios
2. Execute manual tests
3. Verify workflow

**Testing:**
- Run through all stories

**Dependencies:** Task 7.6

---

## Task Dependency Graph

```
Phase 1: Database
├── Task 1.1: ResidentRequest Table
└── Task 1.2: RequestHistory Table (depends on 1.1)

Phase 2: Models
├── Task 2.1: ResidentRequest Entity (depends on 1.1)
├── Task 2.2: RequestHistory Entity (depends on 2.1)
├── Task 2.3: DTOs (depends on 2.1, 2.2)
└── Task 2.4: Support DTOs (independent)

Phase 3: Repository
├── Task 3.1: ResidentRequestRepository (depends on 2.1)
├── Task 3.2: RequestHistoryRepository (depends on 2.2)
└── Task 3.3: Existing Repositories (independent)

Phase 4: Service - Core
├── Task 4.1: ValidationService (depends on 2.1)
├── Task 4.2: AuthorizationService (depends on 2.1)
├── Task 4.3: ResidentRequestService (depends on 3.1, 4.1)
└── Task 4.4: RequestHistoryService (depends on 3.2)

Phase 5: Service - Actions
├── Task 5.1: ApprovalService (depends on 4.3, 4.4)
├── Task 5.2: RejectionService (depends on 4.3, 4.4)
├── Task 5.3: AssignmentService (depends on 4.3, 4.4)
└── Task 5.4: AuditService (depends on 4.3)

Phase 6: Controller
├── Task 6.1: Admin Endpoints (depends on 4.3, 2.3, 4.2)
├── Task 6.2: Action Endpoints (depends on 5.1, 5.2, 5.3)
└── Task 6.3: History/Resident Endpoints (depends on 4.4, 6.1)

Phase 7: Testing
├── Task 7.1: Validation Tests (depends on 4.1)
├── Task 7.2: Approval Tests (depends on 5.1)
├── Task 7.3: Rejection Tests (depends on 5.2)
├── Task 7.4: Assignment Tests (depends on 5.3)
├── Task 7.5: Service Tests (depends on 4.3)
├── Task 7.6: Integration Tests (depends on 6.1, 6.2, 6.3)
└── Task 7.7: E2E Testing (depends on 7.6)
```

---

## Execution Recommendations

### Critical Path (Minimum Time to Complete)
1.1 → 1.2 → 2.1 → 2.3 → 3.1 → 4.1 → 4.3 → 4.4 → 5.1 → 5.2 → 5.3 → 6.1 → 6.2 → 7.6

**Estimated**: ~22-25 hours for basic functionality

### Full Implementation (All Tasks)
Execute in dependency order.

**Estimated**: ~65 hours total (8-10 days with 1 developer)

### Parallel Opportunities
- Task 2.2, 2.3, 2.4 can run parallel
- Task 4.1, 4.2 parallel
- Tasks 5.1, 5.2, 5.3 parallel
- All test tasks parallel

### Team Assignment (If 3 Developers)
- **Developer 1**: Database, Models, Repository (Tasks 1.1-3.3)
- **Developer 2**: Services (Tasks 4.1-5.4)
- **Developer 3**: Controllers, Testing (Tasks 6.1-7.7)

---

## Quality Checkpoints

| Checkpoint | Condition | Go/No-Go |
|-----------|-----------|----------|
| After Phase 3 | Database created, models compile | Go if: No errors |
| After Phase 4 | Services with core logic | Go if: Validation tests pass |
| After Phase 5 | Action services implemented | Go if: 80%+ action tests pass |
| After Phase 6 | Controllers callable | Go if: 70%+ endpoints tested |
| After Phase 7 | Integration tests pass, p95 < 500ms | Go if: All tests pass, workflow verified |

---

## Risk Mitigation Checklist

- ⬜ Test each status transition (PENDING→APPROVED, →REJECTED, →ASSIGNED)
- ⬜ Test staff validation (exists, active)
- ⬜ Test permission model (Admin all, Resident own, Staff assigned)
- ⬜ Test rejection requires reason
- ⬜ Test request history immutable
- ⬜ Test search/filter with complex queries
- ⬜ Test pagination with 10,000+ records
- ⬜ Test concurrent approvals (deduplication)
- ⬜ Verify audit logs for all changes
- ⬜ Test performance p95 < 500ms
