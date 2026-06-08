# TASKS.md - Structure Management Implementation Tasks

**Status:** Ready for Development  
**Phase:** 3 - Task Breakdown  
**Date:** June 4, 2026

---

## Task Breakdown Overview

This document breaks down the PLAN.md into granular tasks, each designed to be completed in 2-4 hours by a single developer. Tasks are sequenced to maintain dependency order.

---

## Category 1: Database Layer

### Task 1.1: Create Database Schema & Migrations
**Duration:** 3 hours  
**Dependencies:** None  
**Description:**
- Design and create SQL migration scripts for `buildings`, `floors`, `rooms`, `audit_logs` tables
- Add unique constraints: building.code, room.code, floors(building_id, number)
- Add foreign key relationships with RESTRICT policy
- Create indexes for performance optimization

**Deliverables:**
- Migration file: `001_create_structure_tables.sql`
- Index creation script
- Rollback script for safety

**Acceptance Criteria:**
- ✓ All tables created with correct data types
- ✓ Constraints enforced at database level
- ✓ Migration is reversible
- ✓ Indexes created and verified

---

### Task 1.2: Setup Audit Log Table & Migration
**Duration:** 2 hours  
**Dependencies:** Task 1.1 (completed)  
**Description:**
- Create `audit_logs` table with fields: id, entity_type, entity_id, action, changes (JSON), actor_id, timestamp, ip_address
- Add index on (entity_type, entity_id, timestamp)
- Create trigger or stored procedure for automatic audit logging on INSERT/UPDATE/DELETE

**Deliverables:**
- Migration file: `002_create_audit_logs.sql`
- Trigger/stored procedure definitions

**Acceptance Criteria:**
- ✓ Audit table created and indexed
- ✓ Triggers/procedures correctly log changes
- ✓ Performance impact minimal (< 50ms overhead)

---

## Category 2: API Layer Setup

### Task 2.1: Setup API Project Structure & Middleware
**Duration:** 2.5 hours  
**Dependencies:** None (parallel)  
**Description:**
- Create API project structure (controllers, services, repositories, models)
- Setup Express/Spring Boot routing configuration
- Implement authentication middleware (session-based)
- Implement authorization middleware (ADMIN role check)
- Implement error handling middleware
- Setup request/response logging

**Deliverables:**
- API project scaffolding
- Middleware chain configuration
- Error handler utility
- Logger utility

**Acceptance Criteria:**
- ✓ API starts without errors
- ✓ Middleware chain executes in correct order
- ✓ Session validation works
- ✓ ADMIN role verification enforced

---

### Task 2.2: Implement Input Validation & Error Response Mapper
**Duration:** 2 hours  
**Dependencies:** Task 2.1  
**Description:**
- Create validation utility for common rules (non-null, unique code, positive area, etc.)
- Implement error code enum: DUPLICATE_BUILDING_CODE, BUILDING_NOT_FOUND, etc.
- Create response mapper to format errors consistently
- Add input sanitization (prevent SQL injection, XSS)

**Deliverables:**
- Validation utility class/function
- Error code constants
- Response mapper utility
- Unit tests for validators

**Acceptance Criteria:**
- ✓ Validators work correctly for all field types
- ✓ Error responses have standard format
- ✓ All error codes defined
- ✓ Sanitization prevents common attacks

---

## Category 3: Building Management

### Task 3.1: Create Building - API Endpoint & Service
**Duration:** 2.5 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2  
**Description:**
- Implement POST /api/admin/buildings endpoint
- Create BuildingService with business logic
- Implement BuildingRepository (database access)
- Add duplicate code check before insert
- Create audit log entry on successful insert

**Deliverables:**
- BuildingController with POST endpoint
- BuildingService with create() method
- BuildingRepository with insert() method
- Unit & integration tests

**Acceptance Criteria:**
- ✓ Valid building saved to database
- ✓ Duplicate code rejected with DUPLICATE_BUILDING_CODE error
- ✓ Audit log entry created
- ✓ Response time < 100ms
- ✓ API returns correct response format

---

### Task 3.2: Read Buildings - List with Pagination/Search
**Duration:** 3 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2  
**Description:**
- Implement GET /api/admin/buildings endpoint
- Support query parameters: page, limit, search (by code/name), sort, status_filter
- Implement pagination logic (limit max 100 per page)
- Add search capability (LIKE queries with indexes)
- Return: id, code, name, address, floor_count, created_at, updated_at

**Deliverables:**
- BuildingController GET list endpoint
- BuildingRepository paginated query method
- Search/filter logic in service layer
- Integration tests with various filter combinations

**Acceptance Criteria:**
- ✓ Pagination works correctly (offset/limit)
- ✓ Search by code and name works
- ✓ Status filter works
- ✓ Results sorted correctly
- ✓ Response time < 150ms for 100 records
- ✓ Floor count calculated accurately

---

### Task 3.3: Read Building - Single Detail with Floors
**Duration:** 1.5 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2  
**Description:**
- Implement GET /api/admin/buildings/{buildingId} endpoint
- Return building details + list of associated floors
- Include floor count and room summary per floor

**Deliverables:**
- BuildingController GET detail endpoint
- Repository method to fetch building with floors
- Integration tests

**Acceptance Criteria:**
- ✓ Building details returned correctly
- ✓ Floors list included
- ✓ BUILDING_NOT_FOUND error when id invalid
- ✓ Response time < 100ms

---

### Task 3.4: Update Building - Modify Code/Name/Address
**Duration:** 2 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 3.1  
**Description:**
- Implement PUT /api/admin/buildings/{buildingId} endpoint
- Validate new code is not duplicate (excluding current building)
- Update only non-null fields (partial update support)
- Create audit log with before/after values
- Return updated building object

**Deliverables:**
- BuildingController PUT endpoint
- BuildingService update() method
- Audit log logic capturing changes
- Integration tests

**Acceptance Criteria:**
- ✓ Building updated correctly
- ✓ Duplicate code check excludes current building
- ✓ Audit log shows old_values and new_values
- ✓ Response time < 100ms
- ✓ BUILDING_NOT_FOUND error when id invalid

---

### Task 3.5: Delete Building - With Cascade Check & Audit
**Duration:** 2.5 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 3.1  
**Description:**
- Implement DELETE /api/admin/buildings/{buildingId} endpoint
- Check if building has any floors (return BUILDING_IN_USE if yes)
- Check if building referenced in other modules via repository query
- If checks pass, soft delete (set deleted_at timestamp) or archive
- Create audit log with delete action
- Return success message

**Deliverables:**
- BuildingController DELETE endpoint
- BuildingService delete() method with validation
- Cross-module reference checker
- Integration tests

**Acceptance Criteria:**
- ✓ Building with floors cannot be deleted (BUILDING_IN_USE error)
- ✓ Cross-module references detected
- ✓ Soft delete successful when safe
- ✓ Audit log entry created
- ✓ BUILDING_NOT_FOUND error when id invalid

---

## Category 4: Floor Management

### Task 4.1: Create Floor - API Endpoint & Service
**Duration:** 2.5 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 3.1  
**Description:**
- Implement POST /api/admin/buildings/{buildingId}/floors endpoint
- Validate building_id exists
- Check floor number is unique within the building
- Create floor with building_id foreign key reference
- Create audit log entry

**Deliverables:**
- FloorController POST endpoint
- FloorService with create() method
- FloorRepository insert() method
- Unit & integration tests

**Acceptance Criteria:**
- ✓ Floor created successfully with correct building_id
- ✓ Duplicate floor number rejected (DUPLICATE_FLOOR_NUMBER error)
- ✓ Invalid building_id rejected (BUILDING_NOT_FOUND error)
- ✓ Audit log entry created
- ✓ Response time < 100ms

---

### Task 4.2: Read Floors - List for Building with Pagination
**Duration:** 2.5 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 4.1  
**Description:**
- Implement GET /api/admin/buildings/{buildingId}/floors endpoint
- Support pagination (page, limit)
- Return floor details with room count per floor
- Validate building_id exists

**Deliverables:**
- FloorController GET list endpoint
- FloorRepository paginated query by building_id
- Integration tests

**Acceptance Criteria:**
- ✓ Floors listed for specified building only
- ✓ Pagination works correctly
- ✓ Room count per floor accurate
- ✓ BUILDING_NOT_FOUND error when building invalid
- ✓ Response time < 150ms

---

### Task 4.3: Read Floor - Single Detail with Rooms
**Duration:** 1.5 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 4.1  
**Description:**
- Implement GET /api/admin/floors/{floorId} endpoint
- Return floor details + list of rooms in that floor

**Deliverables:**
- FloorController GET detail endpoint
- Repository method to fetch floor with rooms
- Integration tests

**Acceptance Criteria:**
- ✓ Floor details returned with rooms
- ✓ FLOOR_NOT_FOUND error when id invalid
- ✓ Response time < 100ms

---

### Task 4.4: Update Floor - Modify Floor Details
**Duration:** 1.5 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 4.1  
**Description:**
- Implement PUT /api/admin/floors/{floorId} endpoint
- Validate floor number uniqueness within building (exclude current floor)
- Update floor details
- Create audit log

**Deliverables:**
- FloorController PUT endpoint
- FloorService update() method
- Integration tests

**Acceptance Criteria:**
- ✓ Floor updated successfully
- ✓ Duplicate floor number check works
- ✓ Audit log captures changes
- ✓ Response time < 100ms

---

### Task 4.5: Delete Floor - With Cascade Check
**Duration:** 2 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 4.1  
**Description:**
- Implement DELETE /api/admin/floors/{floorId} endpoint
- Check if floor has any rooms (return FLOOR_IN_USE if yes)
- If safe, soft delete floor
- Create audit log

**Deliverables:**
- FloorController DELETE endpoint
- FloorService delete() method
- Integration tests

**Acceptance Criteria:**
- ✓ Floor with rooms cannot be deleted (FLOOR_IN_USE error)
- ✓ Soft delete successful when safe
- ✓ Audit log entry created

---

## Category 5: Room Management

### Task 5.1: Create Room - API Endpoint & Service
**Duration:** 3 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 4.1  
**Description:**
- Implement POST /api/admin/floors/{floorId}/rooms endpoint
- Validate floor_id exists
- Validate room code is unique
- Validate room area: > 0, max 2 decimals
- Create room with foreign key to floor
- Create audit log entry

**Deliverables:**
- RoomController POST endpoint
- RoomService with create() and area validation
- RoomRepository insert() method
- Unit & integration tests

**Acceptance Criteria:**
- ✓ Room created successfully with unique code
- ✓ Duplicate code rejected (DUPLICATE_ROOM_CODE error)
- ✓ Invalid area rejected (INVALID_ROOM_AREA error)
- ✓ Invalid floor_id rejected (FLOOR_NOT_FOUND error)
- ✓ Area stored with exactly 2 decimals
- ✓ Audit log entry created

---

### Task 5.2: Read Rooms - List for Floor with Pagination
**Duration:** 2.5 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 5.1  
**Description:**
- Implement GET /api/admin/floors/{floorId}/rooms endpoint
- Support pagination
- Return room details: code, name, area, type, status
- Validate floor_id exists

**Deliverables:**
- RoomController GET list endpoint
- RoomRepository paginated query by floor_id
- Integration tests

**Acceptance Criteria:**
- ✓ Rooms listed for specified floor only
- ✓ Pagination works correctly
- ✓ FLOOR_NOT_FOUND error when floor invalid
- ✓ Response time < 150ms

---

### Task 5.3: Read Room - Single Detail
**Duration:** 1.5 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 5.1  
**Description:**
- Implement GET /api/admin/rooms/{roomId} endpoint
- Return complete room details including parent floor and building info

**Deliverables:**
- RoomController GET detail endpoint
- Repository method with proper joins
- Integration tests

**Acceptance Criteria:**
- ✓ Room details returned with hierarchy info
- ✓ ROOM_NOT_FOUND error when id invalid
- ✓ Response time < 100ms

---

### Task 5.4: Update Room - Modify Code, Name, Area, Status
**Duration:** 2 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 5.1  
**Description:**
- Implement PUT /api/admin/rooms/{roomId} endpoint
- Validate new room code uniqueness (exclude current room)
- Validate area if provided (> 0, 2 decimals max)
- Update room fields
- Create audit log

**Deliverables:**
- RoomController PUT endpoint
- RoomService update() method
- Integration tests

**Acceptance Criteria:**
- ✓ Room updated successfully
- ✓ Duplicate code check works (excluding current room)
- ✓ Area validation works
- ✓ Audit log captures changes
- ✓ Response time < 100ms

---

### Task 5.5: Delete Room - Cross-Module Reference Check
**Duration:** 3 hours  
**Dependencies:** Task 1.1, Task 2.1, Task 2.2, Task 5.1, Task 2.2  
**Description:**
- Implement DELETE /api/admin/rooms/{roomId} endpoint
- Check if room is referenced in: Residents, ApartmentOwners, ServiceFees, Parking, SupportRequests, ResidenceHistory
- If any references exist, return ROOM_IN_USE error
- If safe, soft delete room
- Create audit log

**Deliverables:**
- RoomController DELETE endpoint
- RoomService delete() with cross-module checks
- Cross-module reference repository queries
- Integration tests

**Acceptance Criteria:**
- ✓ Room with references cannot be deleted (ROOM_IN_USE error)
- ✓ All cross-module references checked
- ✓ Soft delete successful when safe
- ✓ Audit log entry created
- ✓ Clear error message indicating which module has references

---

## Category 6: Advanced Features

### Task 6.1: Implement Rate Limiting Middleware
**Duration:** 2 hours  
**Dependencies:** Task 2.1  
**Description:**
- Implement rate limiting: 100 requests/minute per user
- Burst allowance: 20 requests per 10 seconds
- Return 429 error when limit exceeded
- Track rate limit in session or Redis

**Deliverables:**
- Rate limit middleware
- Rate limit configuration
- Unit tests

**Acceptance Criteria:**
- ✓ Rate limit enforced correctly
- ✓ 429 response returned when exceeded
- ✓ Limits reset after time window
- ✓ Performance impact minimal

---

### Task 6.2: Implement Global Search Across Building/Floor/Room
**Duration:** 2.5 hours  
**Dependencies:** Task 3.2, Task 4.2, Task 5.2  
**Description:**
- Implement GET /api/admin/structure/search endpoint
- Search across building codes/names, floor numbers, room codes
- Return aggregated results with hierarchical information
- Support pagination on results

**Deliverables:**
- Search controller endpoint
- Search service with multi-entity query logic
- Integration tests

**Acceptance Criteria:**
- ✓ Search finds matching entities across all types
- ✓ Results show hierarchy (Building > Floor > Room)
- ✓ Pagination works on aggregated results
- ✓ Response time < 200ms

---

### Task 6.3: Implement Statistics/Summary Endpoint
**Duration:** 1.5 hours  
**Dependencies:** Task 3.1, Task 4.1, Task 5.1  
**Description:**
- Implement GET /api/admin/structure/statistics endpoint
- Return: total buildings, total floors, total rooms, count by status
- Calculate derived statistics (avg rooms per floor, etc.)

**Deliverables:**
- Statistics controller endpoint
- Statistics service
- Unit & integration tests

**Acceptance Criteria:**
- ✓ Statistics calculated correctly
- ✓ All counts accurate
- ✓ Response time < 100ms

---

## Category 7: Testing & Documentation

### Task 7.1: Write Comprehensive Unit Tests
**Duration:** 3 hours  
**Dependencies:** All service/repository tasks  
**Description:**
- Write unit tests for all service methods
- Test edge cases: null inputs, duplicates, boundaries
- Aim for >= 80% code coverage on services/repositories
- Test validation logic thoroughly

**Deliverables:**
- Unit test suite
- Code coverage report

**Acceptance Criteria:**
- ✓ Code coverage >= 80% on core logic
- ✓ All edge cases tested
- ✓ Tests pass successfully
- ✓ Tests run in < 30 seconds total

---

### Task 7.2: Write Integration Tests (API Scenarios)
**Duration:** 4 hours  
**Dependencies:** All API endpoint tasks  
**Description:**
- Write end-to-end integration tests
- Test complete workflows: create building → create floor → create rooms → delete with validations
- Test error scenarios and cascade constraints
- Test with database transactions

**Deliverables:**
- Integration test suite
- Test data setup utilities

**Acceptance Criteria:**
- ✓ All CRUD workflows tested
- ✓ Cascade constraints verified
- ✓ Cross-module reference checks tested
- ✓ Tests pass successfully
- ✓ Integration tests run in < 2 minutes

---

### Task 7.3: Write API Documentation (OpenAPI/Swagger)
**Duration:** 2.5 hours  
**Dependencies:** All API endpoint tasks  
**Description:**
- Document all API endpoints using OpenAPI 3.0
- Include request/response examples
- Document error codes and scenarios
- Include authentication/authorization requirements

**Deliverables:**
- OpenAPI specification file (openapi.yaml)
- Swagger UI integration (if applicable)

**Acceptance Criteria:**
- ✓ All endpoints documented
- ✓ Examples provided for each operation
- ✓ Error responses documented
- ✓ Swagger UI accessible and accurate

---

### Task 7.4: Write Implementation Guide & Edge Case Documentation
**Duration:** 2 hours  
**Dependencies:** All tasks completed  
**Description:**
- Document implementation decisions and design choices
- Explain cascade delete logic and cross-module constraints
- Document edge cases and how they're handled
- Provide troubleshooting guide

**Deliverables:**
- Implementation guide document
- Edge case handling guide
- Troubleshooting documentation

**Acceptance Criteria:**
- ✓ Documentation clear and complete
- ✓ All edge cases explained
- ✓ Diagrams included where helpful

---

## Category 8: Performance & Optimization

### Task 8.1: Performance Testing & Optimization
**Duration:** 3 hours  
**Dependencies:** All API endpoints completed  
**Description:**
- Load test APIs with simulated load (100+ concurrent users)
- Measure response times and identify bottlenecks
- Optimize queries if needed (add indexes, improve joins)
- Verify P95 response time < 500ms

**Deliverables:**
- Performance test results report
- Optimization recommendations implemented
- Load test scripts

**Acceptance Criteria:**
- ✓ P95 response time < 500ms verified
- ✓ System handles 100+ concurrent requests
- ✓ No memory leaks detected
- ✓ Database queries optimized

---

### Task 8.2: Concurrent Update Handling (Optimistic Locking)
**Duration:** 2 hours  
**Dependencies:** Task 1.1, Task 3.4, Task 4.4, Task 5.4  
**Description:**
- Add version field to building, floor, room tables
- Implement optimistic locking in update operations
- Test concurrent update scenarios
- Return conflict error when versions don't match

**Deliverables:**
- Migration to add version fields
- Updated entity models with version
- Updated repository update methods
- Integration tests for concurrency

**Acceptance Criteria:**
- ✓ Version field added to all entities
- ✓ Concurrent updates detected correctly
- ✓ Conflict resolution tested
- ✓ Tests pass successfully

---

## Execution Summary

### Total Estimated Time: ~57 hours
- **Database Layer:** 5 hours
- **API Setup:** 4.5 hours
- **Building Management:** 10 hours
- **Floor Management:** 9.5 hours
- **Room Management:** 13 hours
- **Advanced Features:** 6 hours
- **Testing & Docs:** 11.5 hours
- **Performance & Optimization:** 5 hours

### Recommended Team Distribution
- **1 Backend Developer**: Tasks 1.1-8.2 sequentially (full implementation)
- **Alternative - 2 Developers**: 
  - Dev 1: Categories 1-2, Category 3, Testing
  - Dev 2: Categories 4-5, Category 6-8 (parallel after DB/API setup)

### Milestone Checkpoints
- **Milestone 1 (8 hours)**: Database + API setup + Building CRUD
- **Milestone 2 (16 hours)**: + Floor CRUD
- **Milestone 3 (30 hours)**: + Room CRUD
- **Milestone 4 (45 hours)**: + Advanced features + Basic testing
- **Milestone 5 (57 hours)**: Full testing + documentation + performance optimization

