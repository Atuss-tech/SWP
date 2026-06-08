# TASKS.md - Building Management View & Manage Implementation Task Breakdown

**Status:** Draft  
**Date:** 2026-06-05  
**Target Audience:** Development Team  

---

## Task Estimation Summary

| Phase | Task Count | Total Hours | Avg per Task |
|-------|-----------|------------|-------------|
| Foundation & Authorization | 4 | 5 | 1.25 |
| Building Operations | 2 | 3 | 1.5 |
| Floor Operations | 3 | 8 | 2.7 |
| Room Operations | 4 | 11 | 2.75 |
| Audit & Logging | 1 | 2 | 2 |
| Testing | 7 | 26 | 3.7 |
| **Total** | **21** | **55** | **2.6** |

---

## Phase 1: Foundation & Authorization (Hours: 0-5)

### Task 1.1: Create DTOs & Request/Response Objects (1.5 hours)

**Objective:** Create all data transfer objects for API contracts.

**Acceptance Criteria:**
- ✅ BuildingDTO (buildingId, buildingCode, buildingName, address, floorCount, roomCount)
- ✅ FloorDTO (floorId, floorNumber, buildingId, buildingName, roomCount)
- ✅ RoomDTO (roomId, roomCode, roomType, area, status, floorId, floorNumber, buildingId, buildingName)
- ✅ CreateFloorRequest (floorNumber)
- ✅ UpdateFloorRequest (floorNumber)
- ✅ CreateRoomRequest (roomCode, roomType, area, status, floorId)
- ✅ UpdateRoomRequest (roomCode, roomType, area, status, floorId)
- ✅ PaginatedResponse wrapper
- ✅ Validation annotations

**Sub-tasks:**
1. Create src/main/java/com/apartment/dto/ DTOs
2. Add @NotNull, @NotBlank, @Positive annotations

**Testing:**
- Verify serialization/deserialization

**Dependencies:** None

---

### Task 1.2: Implement AuthorizationService for MANAGEMENT Role (1 hour)

**Objective:** Centralized authorization checks.

**Acceptance Criteria:**
- ✅ checkManagementRole(actor): void
- ✅ Throw PERMISSION_DENIED if not MANAGEMENT
- ✅ Extract role from authentication context

**Sub-tasks:**
1. Create/extend AuthorizationService
2. Add role check method

**Testing:**
- Test with MANAGEMENT (pass)
- Test with ADMIN, GUARD (forbidden)

**Dependencies:** None

---

### Task 1.3: Implement BuildingScopeEnforcementService (1.5 hours)

**Objective:** Verify all operations within assigned building scope.

**Acceptance Criteria:**
- ✅ getAssignedBuildingId(actor): String
- ✅ Return assigned building from logged-in user's staff record
- ✅ Never trust buildingId from frontend
- ✅ verifyBuildingAccess(actor): String (returns verified building ID)
- ✅ verifyFloorBelongsToBuilding(floorId, assignedBuildingId): void
- ✅ verifyRoomBelongsToBuilding(roomId, assignedBuildingId): void
- ✅ Throw ACCESS_DENIED_BUILDING if not matched

**Sub-tasks:**
1. Create BuildingScopeEnforcementService
2. Implement scope verification methods
3. Query staff.assigned_building_id from database

**Testing:**
- Test valid floor/room in same building (pass)
- Test floor/room from different building (reject)
- Test NULL assigned building

**Dependencies:** Task 1.1

---

### Task 1.4: Create Error Codes & Exception Classes (1 hour)

**Objective:** Define error responses.

**Acceptance Criteria:**
- ✅ BQL_NOT_ASSIGNED_BUILDING: User has no assigned building
- ✅ ACCESS_DENIED_BUILDING: User cannot access this building's data
- ✅ PERMISSION_DENIED: User role not permitted
- ✅ FLOOR_ALREADY_EXISTS: Floor number duplicate
- ✅ ROOM_ALREADY_EXISTS: Room code duplicate
- ✅ INVALID_FILTER_VALUE: Invalid filter parameters
- ✅ BuildingManagementException class
- ✅ Proper HTTP status codes (403, 400, 404)

**Sub-tasks:**
1. Create ErrorCode enum
2. Create custom exceptions

**Testing:**
- Verify error response format

**Dependencies:** None

---

## Phase 2: Building Operations (Hours: 5-8)

### Task 2.1: Create BuildingRepository Query Methods (1 hour)

**Objective:** Query building data.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<Building, String>
- ✅ findById(buildingId): Building
- ✅ findAll(): List<Building>
- ✅ Query to get floor_count and room_count

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/BuildingRepository.java

**Testing:**
- Test queries

**Dependencies:** None

---

### Task 2.2: Implement BuildingManagementService (2 hours)

**Objective:** Business logic for building operations.

**Acceptance Criteria:**
- ✅ getAssignedBuilding(actor): BuildingDTO
- ✅ Query logged-in user's assigned building from staff record
- ✅ If NULL: throw BQL_NOT_ASSIGNED_BUILDING
- ✅ Return enriched building info (floor_count, room_count)
- ✅ Handle not found cases

**Sub-tasks:**
1. Create BuildingManagementService
2. Implement service methods
3. Query staff table for assignment
4. Query building table for details

**Testing:**
- Test with assigned building (success)
- Test with unassigned user (BQL_NOT_ASSIGNED_BUILDING error)
- Test building not found

**Dependencies:** Task 2.1, Task 1.3

---

## Phase 3: Floor Operations (Hours: 8-16)

### Task 3.1: Create FloorRepository with Query Methods (1.5 hours)

**Objective:** Database access for floor data.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<Floor, Long>
- ✅ findByBuildingId(buildingId): List<Floor>
- ✅ findByBuildingIdAndFloorNumber(buildingId, floorNumber): Floor
- ✅ Support ordering by floor_number

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/FloorRepository.java

**Testing:**
- Test each query method

**Dependencies:** None

---

### Task 3.2: Implement FloorManagementService - Core Operations (2.5 hours)

**Objective:** Core floor CRUD logic.

**Acceptance Criteria:**
- ✅ listFloors(assignedBuildingId): List<FloorDTO>
- ✅ getFloorById(floorId, assignedBuildingId): FloorDTO
- ✅ Verify floor belongs to assigned building
- ✅ Throw ACCESS_DENIED_BUILDING if not matched
- ✅ Enrich with room_count

**Sub-tasks:**
1. Create FloorManagementService
2. Implement list and detail methods
3. Add scope verification

**Testing:**
- Test list floors (pass)
- Test get floor detail (pass)
- Test access from different building (reject)

**Dependencies:** Task 3.1, Task 1.3

---

### Task 3.3: Implement Floor Create & Update Logic (2.5 hours)

**Objective:** Create and update floor with validation.

**Acceptance Criteria:**
- ✅ createFloor(floorNumber, assignedBuildingId, actor): FloorDTO
- ✅ Validate floorNumber not exists in building
- ✅ If exists: throw FLOOR_ALREADY_EXISTS
- ✅ Create with created_by = actor
- ✅ updateFloor(floorId, floorNumber, assignedBuildingId, actor): FloorDTO
- ✅ Verify floor belongs to assigned building
- ✅ Validate new floorNumber not duplicate (excluding self)
- ✅ Update with updated_by = actor
- ✅ Return updated FloorDTO

**Sub-tasks:**
1. Implement createFloor in service
2. Implement updateFloor in service
3. Add validation checks
4. Test edge cases

**Testing:**
- Test create floor (success)
- Test create duplicate floor (FLOOR_ALREADY_EXISTS)
- Test update floor (success)
- Test update to duplicate number (FLOOR_ALREADY_EXISTS)
- Test update floor from different building (ACCESS_DENIED_BUILDING)

**Dependencies:** Task 3.2, Task 1.3, Task 1.4

---

## Phase 4: Room Operations (Hours: 16-27)

### Task 4.1: Create RoomRepository with Search Queries (2 hours)

**Objective:** Database access for room data with search.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<Room, Long>
- ✅ findByBuildingId(buildingId): List<Room>
- ✅ findById(roomId): Room
- ✅ findByBuildingIdAndFloorId(buildingId, floorId): List<Room>
- ✅ Complex search with @Query (keyword search, filter by status)
- ✅ Support pagination and sorting

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/RoomRepository.java
2. Add custom @Query methods for search
3. Test complex queries

**Testing:**
- Test each query method
- Test search/filter combinations
- Test pagination

**Dependencies:** None

---

### Task 4.2: Implement RoomManagementService - List & Search (2.5 hours)

**Objective:** List, search, and filter rooms.

**Acceptance Criteria:**
- ✅ listRooms(assignedBuildingId, filters, page, size): Page<RoomDTO>
- ✅ Support filters: floorId, status, keyword (room_code)
- ✅ Support pagination (default 20, max 100)
- ✅ Support sorting (by room_code, created_at)
- ✅ If floorId provided: verify belongs to assigned building
- ✅ Throw ACCESS_DENIED_BUILDING if floor from different building
- ✅ Validate filter values (status, etc)
- ✅ getRoomById(roomId, assignedBuildingId): RoomDTO
- ✅ Verify room belongs to assigned building

**Sub-tasks:**
1. Create RoomManagementService
2. Implement listRooms with Specification
3. Implement getRoomById
4. Add validation and scope checks

**Testing:**
- Test list rooms (success)
- Test search by keyword (success)
- Test filter by floor (success)
- Test filter by status (success)
- Test pagination (success)
- Test invalid filter value (INVALID_FILTER_VALUE)
- Test floor from different building (ACCESS_DENIED_BUILDING)

**Dependencies:** Task 4.1, Task 1.3

---

### Task 4.3: Implement Room Create Logic (2.5 hours)

**Objective:** Create room with validation.

**Acceptance Criteria:**
- ✅ createRoom(roomCode, roomType, area, status, floorId, assignedBuildingId, actor): RoomDTO
- ✅ Verify floorId belongs to assigned building
- ✅ If not: throw ACCESS_DENIED_BUILDING
- ✅ Validate roomCode not exists in building
- ✅ If exists: throw ROOM_ALREADY_EXISTS
- ✅ Create with building_id = assigned building
- ✅ Create with created_by = actor
- ✅ Return RoomDTO with all details

**Sub-tasks:**
1. Implement createRoom in service
2. Add floor and room code validation
3. Test edge cases

**Testing:**
- Test create room (success)
- Test create room with floor from different building (ACCESS_DENIED_BUILDING)
- Test create room with duplicate code (ROOM_ALREADY_EXISTS)
- Test create room with invalid data

**Dependencies:** Task 4.2, Task 3.1, Task 1.3, Task 1.4

---

### Task 4.4: Implement Room Update Logic (2 hours)

**Objective:** Update room with floor reassignment validation.

**Acceptance Criteria:**
- ✅ updateRoom(roomId, roomCode, roomType, area, status, floorId, assignedBuildingId, actor): RoomDTO
- ✅ Verify room belongs to assigned building
- ✅ If floorId changed: verify new floor in assigned building
- ✅ Throw ACCESS_DENIED_BUILDING if floor from different building
- ✅ Validate roomCode not duplicate (excluding self)
- ✅ If duplicate: throw ROOM_ALREADY_EXISTS
- ✅ Update with updated_by = actor
- ✅ Return updated RoomDTO

**Sub-tasks:**
1. Implement updateRoom in service
2. Add floor reassignment validation
3. Test room code uniqueness across buildings

**Testing:**
- Test update room (success)
- Test update room from different building (ACCESS_DENIED_BUILDING)
- Test reassign to floor in different building (ACCESS_DENIED_BUILDING)
- Test update to duplicate room code (ROOM_ALREADY_EXISTS)

**Dependencies:** Task 4.2, Task 1.3, Task 1.4

---

## Phase 5: Audit & Logging (Hours: 27-29)

### Task 5.1: Implement AuditService for Create/Update Logging (2 hours)

**Objective:** Log all create and update operations.

**Acceptance Criteria:**
- ✅ logFloorCreation(floorId, floorData, actor): void
- ✅ logFloorUpdate(floorId, oldData, newData, actor): void
- ✅ logRoomCreation(roomId, roomData, actor): void
- ✅ logRoomUpdate(roomId, oldData, newData, actor): void
- ✅ Entries include: entity_type, entity_id, action_type, actor, old/new values
- ✅ Audit log immutable (no updates)

**Sub-tasks:**
1. Create/extend AuditService
2. Add logging methods
3. Test audit entries

**Testing:**
- Verify audit logs created for all operations
- Test log contains correct information

**Dependencies:** Task 3.3, Task 4.3, Task 4.4

---

## Phase 6: Controller Layer & Endpoints (Hours: 29-36)

### Task 6.1: Implement BuildingManagementController (2 hours)

**Objective:** API endpoints for building operations.

**Acceptance Criteria:**
- ✅ GET /api/v1/bql/my-building
- ✅ Authorization checks
- ✅ Handle BQL_NOT_ASSIGNED_BUILDING error (403)
- ✅ Return proper response format
- ✅ Log requests

**Sub-tasks:**
1. Create src/main/java/com/apartment/controller/BuildingManagementController.java
2. Implement getAssignedBuilding endpoint

**Testing:**
- Test endpoint (success)
- Test with unassigned user (403 error)

**Dependencies:** Task 2.2

---

### Task 6.2: Implement FloorManagementController (2 hours)

**Objective:** API endpoints for floor operations.

**Acceptance Criteria:**
- ✅ GET /api/v1/bql/floors (list)
- ✅ GET /api/v1/bql/floors/{floorId} (detail)
- ✅ POST /api/v1/bql/floors (create)
- ✅ PUT /api/v1/bql/floors/{floorId} (update)
- ✅ Authorization checks
- ✅ Handle error cases (403, 400)
- ✅ Return proper response format

**Sub-tasks:**
1. Add floor endpoints to controller
2. Implement all 4 methods

**Testing:**
- Test all endpoints

**Dependencies:** Task 3.3, Task 1.2

---

### Task 6.3: Implement RoomManagementController (3 hours)

**Objective:** API endpoints for room operations.

**Acceptance Criteria:**
- ✅ GET /api/v1/bql/rooms (list with search/filter)
- ✅ GET /api/v1/bql/rooms/{roomId} (detail)
- ✅ POST /api/v1/bql/rooms (create)
- ✅ PUT /api/v1/bql/rooms/{roomId} (update)
- ✅ Query params: page, size, floorId, status, keyword
- ✅ Authorization checks
- ✅ Handle error cases (403, 400, 404)
- ✅ Pagination support
- ✅ Return proper response format

**Sub-tasks:**
1. Add room endpoints to controller
2. Implement all 4 methods
3. Handle pagination params

**Testing:**
- Test all endpoints
- Test pagination
- Test search/filter

**Dependencies:** Task 4.4, Task 1.2

---

## Phase 7: Testing (Hours: 36-62)

### Task 7.1: Unit Tests for Authorization Service (1.5 hours)

**Objective:** Test authorization logic.

**Acceptance Criteria:**
- ✅ Test checkManagementRole with MANAGEMENT (pass)
- ✅ Test checkManagementRole with ADMIN (fail)
- ✅ Test checkManagementRole with GUARD (fail)
- ✅ 100% method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/AuthorizationServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 1.2

---

### Task 7.2: Unit Tests for Scope Enforcement Service (2 hours)

**Objective:** Test scope verification.

**Acceptance Criteria:**
- ✅ Test verifyFloorBelongsToBuilding (pass if match, fail if mismatch)
- ✅ Test verifyRoomBelongsToBuilding (pass if match, fail if mismatch)
- ✅ Test with NULL assigned building (BQL_NOT_ASSIGNED_BUILDING)
- ✅ 100% method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/BuildingScopeEnforcementServiceTest.java

**Testing:**
- Run comprehensive tests

**Dependencies:** Task 1.3

---

### Task 7.3: Unit Tests for Floor Service (2.5 hours)

**Objective:** Test floor operations.

**Acceptance Criteria:**
- ✅ Test listFloors (correct data returned)
- ✅ Test getFloorById (success and failure)
- ✅ Test createFloor (success and duplicate error)
- ✅ Test updateFloor (success and duplicate error)
- ✅ Test scope enforcement (cross-building rejected)
- ✅ 80%+ method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/FloorManagementServiceTest.java

**Testing:**
- Run tests

**Dependencies:** Task 3.3

---

### Task 7.4: Unit Tests for Room Service (3 hours)

**Objective:** Test room operations.

**Acceptance Criteria:**
- ✅ Test listRooms (with various filters)
- ✅ Test searchRooms (keyword search)
- ✅ Test getRoomById (success and failure)
- ✅ Test createRoom (success and errors)
- ✅ Test updateRoom (success and errors)
- ✅ Test floor reassignment validation
- ✅ Test scope enforcement (cross-building rejected)
- ✅ 80%+ method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/RoomManagementServiceTest.java

**Testing:**
- Run comprehensive tests

**Dependencies:** Task 4.4

---

### Task 7.5: Integration Tests - Building & Floor (2 hours)

**Objective:** Test endpoints with real Spring context.

**Acceptance Criteria:**
- ✅ Test all building endpoint scenarios
- ✅ Test all floor endpoint scenarios
- ✅ Test authorization (403 for unauthorized)
- ✅ Test error responses
- ✅ Verify response times < 500ms

**Sub-tasks:**
1. Create src/test/java/com/apartment/controller/BuildingManagementControllerIT.java
2. Create floor integration test scenarios

**Testing:**
- Run integration tests

**Dependencies:** Task 6.2

---

### Task 7.6: Integration Tests - Room Operations (3 hours)

**Objective:** Test room endpoints with real context.

**Acceptance Criteria:**
- ✅ Test create room scenarios
- ✅ Test update room scenarios
- ✅ Test list/search/filter rooms
- ✅ Test pagination
- ✅ Test cross-building rejection
- ✅ Test scope enforcement
- ✅ Verify error responses
- ✅ Verify response times < 500ms

**Sub-tasks:**
1. Create src/test/java/com/apartment/controller/RoomManagementControllerIT.java

**Testing:**
- Run integration tests

**Dependencies:** Task 6.3

---

### Task 7.7: E2E Workflow Tests (2.5 hours)

**Objective:** Test complete user workflows.

**Acceptance Criteria:**
- ✅ Workflow: View building → view floors → view rooms
- ✅ Workflow: Create floor → create room in floor
- ✅ Workflow: Update floor → update room
- ✅ Workflow: Cross-building rejection at each step
- ✅ Workflow: Pagination through 100+ rooms
- ✅ Test with unassigned user at each step

**Sub-tasks:**
1. Create end-to-end test scenarios

**Testing:**
- Run E2E tests
- Manual workflow testing

**Dependencies:** Task 7.6

---

### Task 7.8: Performance & Edge Case Testing (2 hours)

**Objective:** Test performance and edge cases.

**Acceptance Criteria:**
- ✅ Test with 10,000+ rooms
- ✅ Test search performance
- ✅ Test pagination with large datasets
- ✅ Test response times p95 < 500ms
- ✅ Test edge cases (NULL values, empty results)
- ✅ Test duplicate room codes in different buildings (should be allowed)

**Sub-tasks:**
1. Create performance tests
2. Test edge cases

**Testing:**
- Run performance tests

**Dependencies:** Task 7.7

---

### Task 7.9: Audit Logging Tests (1.5 hours)

**Objective:** Verify audit logs are created.

**Acceptance Criteria:**
- ✅ Test audit log created for floor creation
- ✅ Test audit log created for floor update
- ✅ Test audit log created for room creation
- ✅ Test audit log created for room update
- ✅ Verify log contains: entity type, ID, action, actor, values

**Sub-tasks:**
1. Create audit logging tests

**Testing:**
- Run tests
- Verify logs in database

**Dependencies:** Task 5.1

---

### Task 7.10: Documentation & Handoff (1.5 hours)

**Objective:** Document and prepare for QA.

**Acceptance Criteria:**
- ✅ API documentation complete
- ✅ Test coverage > 80%
- ✅ All critical scenarios tested
- ✅ Performance verified

**Sub-tasks:**
1. Update API documentation
2. Create test summary
3. Prepare for QA handoff

**Testing:**
- Review documentation

**Dependencies:** Task 7.9

---

## Task Dependency Graph

```
Phase 1: Foundation
├── Task 1.1: DTOs (independent)
├── Task 1.2: AuthorizationService (independent)
├── Task 1.3: BuildingScopeEnforcement (depends on 1.1)
└── Task 1.4: Error Codes (independent)

Phase 2: Building
├── Task 2.1: BuildingRepository (independent)
└── Task 2.2: BuildingManagementService (depends on 2.1, 1.3)

Phase 3: Floor
├── Task 3.1: FloorRepository (independent)
├── Task 3.2: Floor Core Service (depends on 3.1, 1.3)
└── Task 3.3: Floor Create/Update (depends on 3.2, 1.3, 1.4)

Phase 4: Room
├── Task 4.1: RoomRepository (independent)
├── Task 4.2: Room List/Search (depends on 4.1, 1.3)
├── Task 4.3: Room Create (depends on 4.2, 3.1, 1.3, 1.4)
└── Task 4.4: Room Update (depends on 4.2, 1.3, 1.4)

Phase 5: Audit
└── Task 5.1: AuditService (depends on 3.3, 4.3, 4.4)

Phase 6: Controllers
├── Task 6.1: Building Controller (depends on 2.2)
├── Task 6.2: Floor Controller (depends on 3.3, 1.2)
└── Task 6.3: Room Controller (depends on 4.4, 1.2)

Phase 7: Testing
├── Task 7.1: Authorization Tests (depends on 1.2)
├── Task 7.2: Scope Tests (depends on 1.3)
├── Task 7.3: Floor Service Tests (depends on 3.3)
├── Task 7.4: Room Service Tests (depends on 4.4)
├── Task 7.5: Building Integration Tests (depends on 6.2)
├── Task 7.6: Room Integration Tests (depends on 6.3)
├── Task 7.7: E2E Tests (depends on 7.6)
├── Task 7.8: Performance Tests (depends on 7.7)
├── Task 7.9: Audit Tests (depends on 5.1)
└── Task 7.10: Documentation (depends on 7.9)
```

---

## Execution Recommendations

### Critical Path (Minimum Time to Complete)
1.1 → 1.2 → 1.3 → 1.4 → 2.1 → 2.2 → 3.1 → 3.2 → 3.3 → 4.1 → 4.2 → 4.3 → 4.4 → 6.1 → 6.2 → 6.3 → 7.6

**Estimated**: ~22-24 hours for basic functionality

### Full Implementation (All Tasks)
Execute in dependency order.

**Estimated**: ~55 hours total (8-10 days with 1 developer)

### Parallel Opportunities
- Task 1.1, 1.2, 1.4 can run in parallel
- Task 2.1, 3.1, 4.1 can run in parallel
- Task 2.2, 3.2, 4.2 can run in parallel (after repos)
- Task 3.3, 4.3, 4.4 parallel (after core services)
- Task 6.1, 6.2, 6.3 partial parallel
- All test tasks (7.1-7.10) can run in parallel

### Team Assignment (If 2 Developers)
- **Developer 1**: Foundation, Building, Floor (Tasks 1.1-3.3)
- **Developer 2**: Room Operations, Controllers, Testing (Tasks 4.1-7.10)

---

## Quality Checkpoints

| Checkpoint | Condition | Go/No-Go |
|-----------|-----------|----------|
| After Phase 1 | DTOs compile, authorization works | Go if: No errors |
| After Phase 2 | Building queries work | Go if: Service returns correct data |
| After Phase 3 | Floor CRUD works | Go if: Scope enforcement verified |
| After Phase 4 | Room CRUD works | Go if: Floor verification enforced |
| After Phase 5 | Audit logs created | Go if: Entries recorded correctly |
| After Phase 6 | Controllers callable | Go if: 70%+ endpoints tested |
| After Phase 7 | All tests passing, p95 < 500ms | Go if: E2E workflows pass |

---

## Risk Mitigation Checklist

- ⬜ Test cross-building access prevention (CRITICAL)
- ⬜ Test floor belongs to building validation
- ⬜ Test room belongs to floor validation
- ⬜ Test room belongs to building validation
- ⬜ Test floor number uniqueness per building
- ⬜ Test room code uniqueness per building
- ⬜ Test unassigned building returns correct error
- ⬜ Test authorization on all endpoints (MANAGEMENT only)
- ⬜ Test search/filter with 10,000+ records
- ⬜ Test pagination (default 20, max 100)
- ⬜ Verify backend ignores frontend buildingId
- ⬜ Test concurrent operations don't cause issues
- ⬜ Verify audit logs for all operations
- ⬜ Test performance p95 < 500ms
- ⬜ Test error response codes correct
- ⬜ Test field validation (floorNumber positive, area positive)

