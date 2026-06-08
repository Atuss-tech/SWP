# TASKS.md - Resident Management Task Breakdown

**Status:** Draft  
**Date:** 2026-06-05  
**Target Audience:** Development Team  

---

## Task Estimation Summary

| Phase | Task Count | Total Hours | Avg per Task |
|-------|-----------|------------|-------------|
| Database Design | 2 | 3 | 1.5 |
| Backend Models | 3 | 4 | 1.3 |
| Repository Layer | 3 | 6 | 2 |
| Service Layer | 7 | 20 | 2.9 |
| Controller Layer | 3 | 7 | 2.3 |
| Testing | 6 | 18 | 3 |
| **Total** | **24** | **58** | **2.4** |

---

## Phase 1: Database Design & Schema (Hours: 0-3)

### Task 1.1: Create Resident Table (1.5 hours)

**Objective:** Design and create the Resident table with proper constraints and indexes.

**Acceptance Criteria:**
- ✅ Resident table created with all columns from PLAN section 2.1
- ✅ Primary key on resident_id
- ✅ Unique constraints on phone and email (email optional)
- ✅ Foreign key on apartment_id
- ✅ Foreign key on related_owner_id (self-referencing)
- ✅ Indexes on phone, email, apartment_id, resident_type, residence_status
- ✅ Composite index on (apartment_id, resident_type)
- ✅ Index on created_at for sorting
- ✅ Column comments and defaults

**Sub-tasks:**
1. Create migration SQL: `db/migration/V003__create_resident_table.sql`
2. Add all indexes
3. Add foreign key constraints
4. Test schema creation

**Testing:**
- Verify table created
- Verify unique constraints work (duplicate phone/email)
- Verify foreign key constraints work
- Verify all indexes exist

**Dependencies:** Task 1.1 (assumes apartment table exists)

---

### Task 1.2: Create Audit Log Extension (1 hour)

**Objective:** Extend audit log capability for resident operations.

**Acceptance Criteria:**
- ✅ Audit log table can store resident operations
- ✅ Store RESIDENT entity type
- ✅ Store resident_id in entity_id field
- ✅ Store action types: CREATE, UPDATE, MOVE_OUT, DELETE
- ✅ Support JSON for old/new values
- ✅ Index on entity_type + entity_id

**Sub-tasks:**
1. Create migration: `db/migration/V004__enhance_audit_log.sql`
2. Add any additional indexes needed

**Testing:**
- Insert audit records for residents
- Query by resident ID

**Dependencies:** Task 1.1 (assumes AuditLog table exists from Staff Management)

---

## Phase 2: Backend Models & DTOs (Hours: 3-7)

### Task 2.1: Create Resident Entity & Enums (1.5 hours)

**Objective:** Create JPA entity for Resident with supporting enums.

**Acceptance Criteria:**
- ✅ Resident JPA entity with all fields from table
- ✅ ResidentType enum: OWNER, FAMILY_MEMBER
- ✅ ResidenceStatus enum: ACTIVE, MOVED_OUT, INACTIVE
- ✅ Gender enum: MALE, FEMALE, OTHER (optional)
- ✅ @Entity, @Table, @Column annotations
- ✅ @Temporal for date fields
- ✅ @OneToMany relationship for family members (if owner)
- ✅ equals() and hashCode() based on resident_id
- ✅ toString() method

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/Resident.java
2. Create src/main/java/com/apartment/enums/ResidentType.java
3. Create src/main/java/com/apartment/enums/ResidenceStatus.java
4. Create src/main/java/com/apartment/enums/Gender.java (optional)
5. Add @Temporal and validation annotations

**Testing:**
- Create Resident object
- Verify relationships work
- Verify enums serialize correctly

**Dependencies:** Task 1.1

---

### Task 2.2: Create DTOs for API Requests/Responses (1.5 hours)

**Objective:** Create DTOs for API contract compliance.

**Acceptance Criteria:**
- ✅ ResidentDTO for API responses
- ✅ CreateResidentRequest DTO
- ✅ UpdateResidentRequest DTO
- ✅ UpdateResidentStatusRequest DTO
- ✅ ResidentListResponse with pagination
- ✅ OwnerDetailResponse with family members list
- ✅ FamilyMemberDTO
- ✅ ApiResponse wrapper
- ✅ Validation annotations

**Sub-tasks:**
1. Create DTOs in src/main/java/com/apartment/dto/
2. Create request DTOs
3. Create response DTOs
4. Add validation annotations

**Testing:**
- Serialize/deserialize to JSON
- Verify validation works

**Dependencies:** Task 2.1

---

### Task 2.3: Create ApartmentDTO & Related Models (1 hour)

**Objective:** Create models for apartment and location data.

**Acceptance Criteria:**
- ✅ ApartmentDTO with building, floor, room info
- ✅ BuildingDTO with code and name
- ✅ FloorDTO with number
- ✅ RoomDTO with code and area
- ✅ Lightweight read-only models

**Sub-tasks:**
1. Create apartment-related DTOs
2. Add read-only annotations

**Testing:**
- Serialize to JSON

**Dependencies:** None (independent)

---

## Phase 3: Repository Layer (Hours: 7-13)

### Task 3.1: Create ResidentRepository (2 hours)

**Objective:** Implement data access methods for Resident.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<Resident, String>
- ✅ findByPhone(phone): Optional<Resident>
- ✅ findByEmail(email): Optional<Resident>
- ✅ findByApartmentIdAndResidentType(apt, type): List<Resident>
- ✅ findByResidenceStatus(status): List<Resident>
- ✅ findByRelatedOwnerId(ownerId): List<Resident>
- ✅ Complex search with @Query (fullName, phone, email, apartment code)
- ✅ Exclude INACTIVE by default
- ✅ Support pagination and sorting
- ✅ Filter by building, floor, room via joins

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/ResidentRepository.java
2. Add custom @Query methods for search
3. Add @Query methods for complex filters
4. Test queries

**Testing:**
- Test each query method
- Test case-insensitivity
- Test pagination
- Test joins with apartment/building data

**Dependencies:** Task 2.1

---

### Task 3.2: Create ApartmentRepository Extension (1.5 hours)

**Objective:** Add methods to query apartment data for resident management.

**Acceptance Criteria:**
- ✅ findById(apartmentId): Optional<Apartment>
- ✅ findWithBuildingFloorRoom(apartmentId): Optional with joins
- ✅ Fetch apartment with related building/floor/room
- ✅ Efficient query with minimal N+1 issues

**Sub-tasks:**
1. Add methods to existing ApartmentRepository
2. Use @EntityGraph for efficient loading
3. Test queries

**Testing:**
- Query apartment with full details

**Dependencies:** Assumes ApartmentRepository exists

---

### Task 3.3: Create ApartmentMemberRepository (1.5 hours)

**Objective:** Query family member relationships.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<Resident, String>
- ✅ findByRelatedOwnerIdAndResidenceStatus(): List
- ✅ countActiveByOwnerId(): Long
- ✅ Find active family members for owner

**Sub-tasks:**
1. Create or reuse ResidentRepository methods
2. Add specific family member queries

**Testing:**
- Query family members of owner
- Count active members

**Dependencies:** Task 3.1

---

## Phase 4: Service Layer (Hours: 13-33)

### Task 4.1: Implement ResidentValidationService (2 hours)

**Objective:** Centralize validation logic for residents.

**Acceptance Criteria:**
- ✅ validateCreateResidentRequest(request): void
- ✅ validateUpdateResidentRequest(request): void
- ✅ validatePhone(phone): void
- ✅ validateEmail(email): void (optional field)
- ✅ validateResidentType(type): void
- ✅ validateResidenceStatus(status): void
- ✅ validateApartmentReference(apartmentId): void
- ✅ checkPhoneUniqueness(phone, excludeId): void
- ✅ checkEmailUniqueness(email, excludeId): void
- ✅ Throw validation exceptions with error codes

**Error Codes:**
- REQUIRED_FIELD_MISSING
- INVALID_RESIDENT_DATA
- INVALID_RESIDENCE_STATUS
- RESIDENT_DUPLICATED (phone/email exists)
- APARTMENT_NOT_FOUND

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/ResidentValidationService.java
2. Implement all validators
3. Create custom exceptions

**Testing:**
- Test all validation rules
- Test error codes correct
- Test error messages helpful

**Dependencies:** Task 2.1, Task 3.1

---

### Task 4.2: Implement AuthorizationService for Residents (1.5 hours)

**Objective:** Handle permission checks specific to resident operations.

**Acceptance Criteria:**
- ✅ checkCanAccessResidents(actor): void
- ✅ checkCanCreateResident(actor): void
- ✅ checkCanUpdateResident(actor): void
- ✅ checkCanDeleteResident(actor): void
- ✅ checkCanUpdateStatus(actor): void
- ✅ Only ADMIN and MANAGEMENT roles allowed
- ✅ Throw UnauthorizedException or ForbiddenException

**Sub-tasks:**
1. Create/extend ResidentAuthorizationService
2. Integrate with Spring Security
3. Add custom exceptions

**Testing:**
- Test role enforcement
- Test permission checks

**Dependencies:** Task 2.1

---

### Task 4.3: Implement AuditService for Residents (1.5 hours)

**Objective:** Log resident operations.

**Acceptance Criteria:**
- ✅ logResidentAction(actor, residentId, actionType, oldValues, newValues): void
- ✅ Store actor, timestamp, IP address
- ✅ Capture old and new values as JSON
- ✅ Support CREATE, UPDATE, MOVE_OUT, DELETE actions
- ✅ Async logging (non-blocking)

**Sub-tasks:**
1. Create/extend AuditService for residents
2. Add async processing
3. Handle JSON serialization

**Testing:**
- Create audit records
- Verify in database

**Dependencies:** Task 1.2, Task 3.2 (AuditLogRepository)

---

### Task 4.4: Implement ResidentService - CRUD Operations (3 hours)

**Objective:** Core CRUD operations with validation.

**Acceptance Criteria:**
- ✅ getAllResidents(page, size, sort): Page<Resident>
- ✅ searchResidents(keyword, filters, page, size, sort): Page<Resident>
- ✅ getResidentById(id): Resident
- ✅ getOwnerWithFamilyMembers(ownerId): OwnerDetailResponse
- ✅ createResident(request): Resident
- ✅ updateResident(id, request): Resident
- ✅ Exclude INACTIVE from default list
- ✅ Support fuzzy search (fullName, phone, email, apartment code)
- ✅ Support filters (residentType, building, floor, room, status)
- ✅ Pagination (default 20, max 100)
- ✅ Consistent sorting
- ✅ Trigger audit log

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/ResidentService.java
2. Implement search with Specification or QueryDSL
3. Implement pagination logic
4. Implement apartment/building joins

**Validation:**
- Required fields present
- Phone format valid
- Email format valid
- Apartment exists
- No duplicate phone/email

**Testing:**
- Test CRUD operations
- Test search/filter
- Test pagination
- Test soft delete exclusion

**Dependencies:** Task 3.1, Task 4.1, Task 4.3

---

### Task 4.5: Implement ResidentService - Status & Owner Management (3 hours)

**Objective:** Handle status changes and owner protection.

**Acceptance Criteria:**
- ✅ updateResidenceStatus(residentId, newStatus, moveOutDate): Resident
- ✅ softDeleteResident(residentId): void (set to INACTIVE)
- ✅ checkOwnerHasActiveMembers(ownerId): boolean
- ✅ Prevention: Cannot delete owner with active family members
- ✅ Move-out: Update status to MOVED_OUT, store moveOutDate
- ✅ Audit all status changes
- ✅ Validate status transition rules

**Sub-tasks:**
1. Implement updateResidenceStatus()
2. Implement softDeleteResident()
3. Implement family member validation
4. Add transaction management

**Business Rules:**
- If deleting OWNER and has active FAMILY_MEMBER -> throw OWNER_HAS_ACTIVE_MEMBERS
- If status = MOVED_OUT, moveOutDate is required
- Only allow ACTIVE, MOVED_OUT, INACTIVE statuses

**Testing:**
- Test owner protection works
- Test move-out date handling
- Test status transitions

**Dependencies:** Task 4.4, Task 3.3

---

### Task 4.6: Implement ResidentService - Family Member Management (2.5 hours)

**Objective:** Handle family member creation and relationships.

**Acceptance Criteria:**
- ✅ createFamilyMember(request): Resident
- ✅ updateFamilyMember(id, request): Resident
- ✅ validateOwnerExists(ownerId): void
- ✅ validateFamilyMemberRelationship(relationship): void
- ✅ Link family member to owner
- ✅ Audit operations

**Sub-tasks:**
1. Implement family member operations
2. Validate owner exists
3. Store relationship info

**Testing:**
- Create family member
- Verify linked to owner
- Verify relationship stored

**Dependencies:** Task 4.4

---

### Task 4.7: Implement ResidentService - Search & Filtering (2 hours)

**Objective:** Complex search and filter logic.

**Acceptance Criteria:**
- ✅ searchByKeyword(keyword): fuzzy match fullName, phone, email, apt code
- ✅ filterByType(residentType): OWNER or FAMILY_MEMBER
- ✅ filterByBuilding(buildingId): residents in building
- ✅ filterByFloor(floor): residents on floor
- ✅ filterByRoom(room): residents in room
- ✅ filterByStatus(residenceStatus): ACTIVE, MOVED_OUT, INACTIVE
- ✅ Combine multiple filters
- ✅ Exclude INACTIVE by default
- ✅ Efficient joins with apartment/building data

**Sub-tasks:**
1. Implement search methods
2. Implement filter methods
3. Combine filters in repository query

**Testing:**
- Test each filter works
- Test multiple filters combined
- Test soft-deleted exclusion

**Dependencies:** Task 3.1, Task 4.4

---

## Phase 5: Controller Layer (Hours: 33-40)

### Task 5.1: Create ResidentController - Read Operations (1.5 hours)

**Objective:** Implement GET endpoints.

**Acceptance Criteria:**
- ✅ GET /api/v1/residents (list with filters)
- ✅ GET /api/v1/residents/owners/{ownerId} (owner details)
- ✅ Query parameter validation
- ✅ Authorization check
- ✅ Proper HTTP status codes
- ✅ Response formatting

**Sub-tasks:**
1. Create src/main/java/com/apartment/controller/ResidentController.java
2. Add GET /api/v1/residents endpoint
3. Add GET /api/v1/residents/owners/{ownerId} endpoint
4. Add authorization annotations

**Testing:**
- Test list returns paginated results
- Test owner details include family members
- Test filters work
- Test 404 when not found
- Test 403 when not authorized

**Dependencies:** Task 4.4, Task 4.7, Task 2.2, Task 4.2

---

### Task 5.2: Create ResidentController - Write Operations (2 hours)

**Objective:** Implement POST, PUT, PATCH, DELETE endpoints.

**Acceptance Criteria:**
- ✅ POST /api/v1/residents (create)
- ✅ PUT /api/v1/residents/{id} (update)
- ✅ PATCH /api/v1/residents/{id}/status (move out)
- ✅ DELETE /api/v1/residents/{id} (soft delete)
- ✅ Request validation
- ✅ Authorization check
- ✅ Proper status codes (201, 200, 400, 409, 404)
- ✅ Error handling

**Sub-tasks:**
1. Add POST endpoint
2. Add PUT endpoint
3. Add PATCH status endpoint
4. Add DELETE endpoint
5. Add @RequestBody validation

**Testing:**
- Test create returns 201
- Test duplicate phone/email returns 409
- Test valid updates return 200
- Test owner protection returns 409
- Test unauthorized returns 403

**Dependencies:** Task 4.5, Task 4.6, Task 5.1

---

### Task 5.3: Create Global Exception Handler (1.5 hours)

**Objective:** Centralize error handling.

**Acceptance Criteria:**
- ✅ @ControllerAdvice exception handler
- ✅ Map all exceptions to error responses
- ✅ Consistent error response format
- ✅ Log exceptions appropriately
- ✅ Proper HTTP status codes
- ✅ Include error code and message

**Sub-tasks:**
1. Create src/main/java/com/apartment/exception/ResidentExceptionHandler.java
2. Create exception classes
3. Map exceptions to error codes

**Testing:**
- Test various exceptions
- Test status codes
- Test error messages

**Dependencies:** Task 5.1, Task 5.2

---

## Phase 6: Testing (Hours: 40-58)

### Task 6.1: Unit Tests for ResidentValidationService (2 hours)

**Objective:** Test validation logic.

**Acceptance Criteria:**
- ✅ Test phone validation
- ✅ Test email validation (optional)
- ✅ Test resident type validation
- ✅ Test status validation
- ✅ Test apartment reference validation
- ✅ 100% method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/ResidentValidationServiceTest.java
2. Test all validation rules

**Testing:**
- Run tests

**Dependencies:** Task 4.1

---

### Task 6.2: Unit Tests for ResidentService (3 hours)

**Objective:** Test business logic.

**Acceptance Criteria:**
- ✅ Test create resident
- ✅ Test update resident
- ✅ Test soft delete
- ✅ Test owner protection
- ✅ Test family member creation
- ✅ Test search/filter
- ✅ 80%+ method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/ResidentServiceTest.java
2. Mock repositories
3. Test all operations

**Testing:**
- Run tests

**Dependencies:** Task 4.4, Task 4.5, Task 4.6, Task 4.7

---

### Task 6.3: Unit Tests for ResidentController (2 hours)

**Objective:** Test controller layer.

**Acceptance Criteria:**
- ✅ Test endpoint parameter handling
- ✅ Test error response formatting
- ✅ Test authorization enforcement
- ✅ 70%+ coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/controller/ResidentControllerTest.java
2. Test parameter validation
3. Test authorization

**Testing:**
- Run tests

**Dependencies:** Task 5.1, Task 5.2, Task 5.3

---

### Task 6.4: Integration Tests for API Endpoints (3 hours)

**Objective:** Test with real Spring context.

**Acceptance Criteria:**
- ✅ Test GET /api/v1/residents
- ✅ Test GET /api/v1/residents/owners/{id}
- ✅ Test POST /api/v1/residents
- ✅ Test PUT /api/v1/residents/{id}
- ✅ Test PATCH /api/v1/residents/{id}/status
- ✅ Test DELETE /api/v1/residents/{id}
- ✅ Test error scenarios
- ✅ 70%+ endpoint coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/controller/ResidentControllerIT.java
2. Use @SpringBootTest and TestRestTemplate
3. Test API contracts

**Testing:**
- Run integration tests
- Verify API responses match SPEC

**Dependencies:** Task 5.1, Task 5.2, Task 5.3

---

### Task 6.5: Test Owner Protection & Family Member Logic (2 hours)

**Objective:** Comprehensive testing of owner/family member scenarios.

**Acceptance Criteria:**
- ✅ Cannot delete owner with active family members
- ✅ Can delete owner with no family members
- ✅ Can delete owner if all family members INACTIVE/MOVED_OUT
- ✅ Family members linked to correct owner
- ✅ Relationship validated
- ✅ Status transitions valid

**Sub-tasks:**
1. Create comprehensive test scenarios
2. Test edge cases
3. Test error messages

**Testing:**
- Run test scenarios

**Dependencies:** Task 4.5, Task 4.6

---

### Task 6.6: End-to-End Testing & Performance Verification (3 hours)

**Objective:** Manual E2E and performance testing.

**Acceptance Criteria:**
- ✅ Create owner and family members
- ✅ Search/filter works
- ✅ Move out updates status
- ✅ Soft delete (INACTIVE) works
- ✅ INACTIVE filtered from list by default
- ✅ Response times < 500ms
- ✅ Audit logs recorded
- ✅ Performance with 5000+ residents

**Sub-tasks:**
1. Create test scenarios document
2. Execute manual tests
3. Record response times
4. Verify audit logs
5. Load test with 5000+ records

**Testing:**
- Run through all user stories
- Verify success criteria met

**Dependencies:** Task 6.4

---

## Phase 7: Documentation (Hours: 58+)

### Task 7.1: Create API Documentation (1 hour)

**Objective:** Document endpoints.

**Deliverables:**
- ✅ Swagger/OpenAPI docs
- ✅ Request/response examples
- ✅ Error code reference
- ✅ Auth requirements

**Sub-tasks:**
1. Add Springdoc OpenAPI dependency
2. Add @Operation annotations
3. Generate Swagger UI

**Dependencies:** Task 5.1, Task 5.2

---

### Task 7.2: Create Developer Guide (1 hour)

**Objective:** Document development setup.

**Deliverables:**
- ✅ Setup instructions
- ✅ Test execution
- ✅ Code style guide
- ✅ Git workflow

**Dependencies:** All tasks

---

## Task Dependency Graph

```
Phase 1: Database
├── Task 1.1: Resident Table
└── Task 1.2: Audit Log Extension (depends on 1.1)

Phase 2: Models
├── Task 2.1: Resident Entity (depends on 1.1)
├── Task 2.2: DTOs (depends on 2.1)
└── Task 2.3: Apartment Models (independent)

Phase 3: Repository
├── Task 3.1: ResidentRepository (depends on 2.1)
├── Task 3.2: ApartmentRepository (independent)
└── Task 3.3: FamilyMember Repository (depends on 3.1)

Phase 4: Service
├── Task 4.1: ValidationService (depends on 2.1, 3.1)
├── Task 4.2: AuthorizationService (depends on 2.1)
├── Task 4.3: AuditService (depends on 1.2, 3.2)
├── Task 4.4: CRUD Operations (depends on 3.1, 4.1, 4.3)
├── Task 4.5: Status & Owner (depends on 4.4, 3.3)
├── Task 4.6: Family Member (depends on 4.4)
└── Task 4.7: Search & Filter (depends on 3.1, 4.4)

Phase 5: Controller
├── Task 5.1: Read Endpoints (depends on 4.4, 4.7, 2.2, 4.2)
├── Task 5.2: Write Endpoints (depends on 4.5, 4.6, 5.1)
└── Task 5.3: Exception Handler (depends on 5.1, 5.2)

Phase 6: Testing
├── Task 6.1: Validation Tests (depends on 4.1)
├── Task 6.2: Service Tests (depends on 4.4, 4.5, 4.6, 4.7)
├── Task 6.3: Controller Tests (depends on 5.1, 5.2, 5.3)
├── Task 6.4: Integration Tests (depends on 5.1, 5.2, 5.3)
├── Task 6.5: Owner Protection Tests (depends on 4.5, 4.6)
└── Task 6.6: E2E Testing (depends on 6.4)

Phase 7: Documentation
├── Task 7.1: API Docs (depends on 5.1, 5.2)
└── Task 7.2: Developer Guide (depends on all)
```

---

## Execution Recommendations

### Critical Path (Minimum Time to Complete)
1.1 → 1.2 → 2.1 → 2.2 → 3.1 → 4.1 → 4.4 → 4.5 → 5.1 → 5.2 → 6.4

**Estimated**: ~20-22 hours for basic functionality

### Full Implementation (All Tasks)
Execute in dependency order as shown in the graph.

**Estimated**: ~58 hours total (7-9 days with 1 developer)

### Parallel Opportunities
- Task 2.3 runs parallel with 2.1, 2.2
- Task 3.2 can run early
- Task 4.1, 4.2, 4.3 can run in parallel
- All test tasks can run parallel

### Team Assignment (If Multiple Developers)
- **Developer 1**: Database, Models, Repository (Tasks 1.1-3.3)
- **Developer 2**: Services (Tasks 4.1-4.7)
- **Developer 3**: Controllers, Testing (Tasks 5.1-6.6)

---

## Quality Checkpoints

| Checkpoint | Condition | Go/No-Go |
|-----------|-----------|----------|
| After Phase 3 | Database created, models compile | Go if: No errors |
| After Phase 4 | Services with unit tests passing | Go if: 80%+ tests pass |
| After Phase 5 | All endpoints callable | Go if: 70%+ endpoints tested |
| After Phase 6 | Integration tests passing, p95 < 500ms | Go if: All tests pass |
| Before Release | E2E complete, owner protection verified | Go if: All scenarios pass |

---

## Risk Mitigation Checklist

- ⬜ Test owner protection with active family members
- ⬜ Test soft delete (INACTIVE status) works
- ⬜ Test INACTIVE excluded from default list
- ⬜ Test phone/email uniqueness at DB level
- ⬜ Test concurrent requests (duplicate handling)
- ⬜ Test search with 5000+ records (p95 < 500ms)
- ⬜ Test all filter combinations
- ⬜ Test family member relationships
- ⬜ Test move-out date handling
- ⬜ Verify audit logs for all operations
