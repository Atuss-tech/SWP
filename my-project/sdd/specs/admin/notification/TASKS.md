# TASKS.md - Resident Notification Management Task Breakdown

**Status:** Draft  
**Date:** 2026-06-05  
**Target Audience:** Development Team  

---

## Task Estimation Summary

| Phase | Task Count | Total Hours | Avg per Task |
|-------|-----------|------------|-------------|
| Database Design | 2 | 2 | 1 |
| Backend Models | 2 | 3 | 1.5 |
| Repository Layer | 3 | 5 | 1.7 |
| Service Layer | 5 | 14 | 2.8 |
| Controller Layer | 2 | 5 | 2.5 |
| Testing | 5 | 15 | 3 |
| **Total** | **19** | **44** | **2.3** |

---

## Phase 1: Database Design & Schema (Hours: 0-2)

### Task 1.1: Create Notification Table (1 hour)

**Objective:** Design and create Notification table with indexes.

**Acceptance Criteria:**
- ✅ Notification table with all columns from PLAN section 2.1
- ✅ Primary key on notification_id (auto-increment)
- ✅ Indexes on target_type, priority, created_at, building_id, apartment_id
- ✅ Foreign key on building_id
- ✅ Foreign key on apartment_id
- ✅ Constraints on text length (title 255, content 2000)
- ✅ Column comments for clarity

**Sub-tasks:**
1. Create migration SQL: `db/migration/V005__create_notification_table.sql`
2. Add all indexes
3. Add foreign keys
4. Test schema creation

**Testing:**
- Verify table created
- Verify indexes exist
- Verify constraints work

**Dependencies:** Assumes Building and Apartment tables exist

---

### Task 1.2: Create Notification Target Table (1 hour)

**Objective:** Create efficient mapping table for notifications to residents.

**Acceptance Criteria:**
- ✅ NotificationTarget table with notification_id and resident_id
- ✅ Composite unique key on (notification_id, resident_id)
- ✅ Foreign keys to both tables
- ✅ Indexes on resident_id and notification_id
- ✅ Auto-increment primary key

**Sub-tasks:**
1. Create migration SQL: `db/migration/V006__create_notification_target_table.sql`
2. Add indexes and constraints

**Testing:**
- Insert sample records
- Verify unique constraint works

**Dependencies:** Task 1.1

---

## Phase 2: Backend Models & DTOs (Hours: 2-5)

### Task 2.1: Create Notification Entity & Enums (1.5 hours)

**Objective:** Create JPA entity for Notification with supporting enums.

**Acceptance Criteria:**
- ✅ Notification JPA entity with all fields from table
- ✅ NotificationTargetType enum: ALL, BUILDING, FLOOR, APARTMENT
- ✅ NotificationPriority enum: LOW, NORMAL, HIGH, URGENT
- ✅ @Entity, @Table, @Column annotations
- ✅ @Temporal for created_at
- ✅ equals() and hashCode() based on notification_id
- ✅ toString() method
- ✅ @OneToMany relationship for targets (optional)

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/Notification.java
2. Create src/main/java/com/apartment/enums/NotificationTargetType.java
3. Create src/main/java/com/apartment/enums/NotificationPriority.java
4. Add validation annotations

**Testing:**
- Create Notification object
- Verify enums serialize to JSON

**Dependencies:** Task 1.1

---

### Task 2.2: Create DTOs for API Contract (1.5 hours)

**Objective:** Create DTOs for API requests and responses.

**Acceptance Criteria:**
- ✅ CreateNotificationRequest DTO
- ✅ NotificationResponse DTO
- ✅ NotificationListResponse with pagination
- ✅ NotificationTargetDTO
- ✅ ApiResponse wrapper
- ✅ Validation annotations (@NotNull, @Length)

**Sub-tasks:**
1. Create CreateNotificationRequest DTO
2. Create NotificationResponse DTO
3. Create NotificationListResponse DTO
4. Add validation annotations

**Testing:**
- Serialize/deserialize to JSON
- Verify validation works

**Dependencies:** Task 2.1

---

## Phase 3: Repository Layer (Hours: 5-10)

### Task 3.1: Create NotificationRepository (1.5 hours)

**Objective:** Implement data access for notifications.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<Notification, Long>
- ✅ findByTargetType(type): List<Notification>
- ✅ findByPriority(priority): List<Notification>
- ✅ findByBuildingId(buildingId): List<Notification>
- ✅ findByApartmentId(apartmentId): List<Notification>
- ✅ findAll() sorted by created_at DESC
- ✅ Support pagination and sorting
- ✅ Support search by title/content

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/NotificationRepository.java
2. Add custom @Query methods
3. Test queries

**Testing:**
- Test each query method
- Test pagination
- Test sorting

**Dependencies:** Task 2.1

---

### Task 3.2: Create NotificationTargetRepository (1.5 hours)

**Objective:** Query notification targets efficiently.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<NotificationTarget, Long>
- ✅ findByNotificationId(notificationId): List<NotificationTarget>
- ✅ findByResidentId(residentId): List<NotificationTarget>
- ✅ countByNotificationId(notificationId): Long
- ✅ Batch insert support

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/NotificationTargetRepository.java
2. Add batch methods

**Testing:**
- Test batch insert
- Test query by resident

**Dependencies:** Task 2.1

---

### Task 3.3: Extend Existing Repositories (2 hours)

**Objective:** Add queries to resident/apartment repositories for targeting.

**Acceptance Criteria:**
- ✅ findActiveResidentsInBuilding(buildingId): List<Resident>
- ✅ findActiveResidentsOnFloor(buildingId, floorNumber): List<Resident>
- ✅ findActiveResidentsInApartment(apartmentId): List<Resident>
- ✅ findAllActiveResidents(): List<Resident>
- ✅ Efficient queries (use WHERE clause for ACTIVE status)

**Sub-tasks:**
1. Add methods to ResidentRepository
2. Add methods to ApartmentRepository (if needed)
3. Test targeting queries

**Testing:**
- Test each targeting query returns correct residents
- Test excludes inactive residents
- Test empty results handled

**Dependencies:** Assumes ResidentRepository exists

---

## Phase 4: Service Layer (Hours: 10-24)

### Task 4.1: Implement NotificationValidationService (1.5 hours)

**Objective:** Centralize notification validation logic.

**Acceptance Criteria:**
- ✅ validateCreateNotificationRequest(request): void
- ✅ validateTitle(title): void (required, ≤255)
- ✅ validateContent(content): void (required, ≤2000)
- ✅ validateTargetType(type): void (enum)
- ✅ validatePriority(priority): void (enum)
- ✅ validateBuildingTarget(buildingId): void
- ✅ validateFloorTarget(buildingId, floor): void
- ✅ validateApartmentTarget(apartmentId): void
- ✅ Throw specific validation exceptions

**Error Codes:**
- NOTIFICATION_TITLE_REQUIRED
- NOTIFICATION_CONTENT_REQUIRED
- NOTIFICATION_TARGET_REQUIRED
- NOTIFICATION_TARGET_NOT_FOUND
- INVALID_NOTIFICATION_PRIORITY
- NOTIFICATION_INVALID_DATA

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/NotificationValidationService.java
2. Implement all validators
3. Create custom exceptions

**Testing:**
- Test all validation rules
- Test error codes correct

**Dependencies:** Task 2.1

---

### Task 4.2: Implement AuthorizationService for Notifications (1 hour)

**Objective:** Handle permission checks for notifications.

**Acceptance Criteria:**
- ✅ checkCanCreateNotification(actor): void
- ✅ checkCanViewNotifications(actor): void
- ✅ Only ADMIN and MANAGEMENT can create
- ✅ All authenticated users can view
- ✅ Throw UnauthorizedException or ForbiddenException

**Sub-tasks:**
1. Create/extend NotificationAuthorizationService
2. Integrate with Spring Security

**Testing:**
- Test permission enforcement

**Dependencies:** Task 2.1

---

### Task 4.3: Implement NotificationTargetService (2 hours)

**Objective:** Resolve resident targets based on notification type.

**Acceptance Criteria:**
- ✅ resolveTargets(notification): List<Resident>
- ✅ resolveAllTargets(): all active residents
- ✅ resolveBuildingTargets(buildingId): residents in building
- ✅ resolveFloorTargets(buildingId, floor): residents on floor
- ✅ resolveApartmentTargets(apartmentId): residents in apt
- ✅ All queries exclude inactive residents
- ✅ Return empty list if no matches (not error)

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/NotificationTargetService.java
2. Implement targeting logic for each type
3. Test with edge cases

**Testing:**
- Test each targeting type
- Test empty building/floor/apt
- Test excludes inactive residents
- Test correct resident count

**Dependencies:** Task 3.3, Task 4.1

---

### Task 4.4: Implement NotificationService - Create (2 hours)

**Objective:** Core notification creation with targeting.

**Acceptance Criteria:**
- ✅ createNotification(request): Notification
- ✅ Validate all required fields
- ✅ Resolve target residents
- ✅ Save notification record
- ✅ Save notification targets
- ✅ Trigger audit log
- ✅ Return created notification
- ✅ Handle empty target gracefully

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/NotificationService.java
2. Implement createNotification()
3. Call validation service
4. Call targeting service
5. Save to repository

**Testing:**
- Test create with valid data
- Test with each target type
- Test validation errors
- Test audit log triggered

**Dependencies:** Task 4.1, Task 4.3, Task 3.1, Task 3.2

---

### Task 4.5: Implement NotificationService - View Permissions (2.5 hours)

**Objective:** Query notifications based on resident scope.

**Acceptance Criteria:**
- ✅ getNotificationsForResident(resident): List<Notification>
- ✅ Return notifications applicable to resident scope
- ✅ Include ALL type notifications
- ✅ Include BUILDING notifications for resident's building
- ✅ Include FLOOR notifications for resident's floor
- ✅ Include APARTMENT notifications for resident's apartment
- ✅ Support pagination
- ✅ Default sort by created_at DESC

**Complex Query Logic:**
```
SELECT notifications WHERE:
  targetType = 'ALL'
  OR (targetType = 'BUILDING' AND buildingId = resident.buildingId)
  OR (targetType = 'FLOOR' AND buildingId = resident.buildingId 
                           AND floorNumber = resident.floor)
  OR (targetType = 'APARTMENT' AND apartmentId = resident.apartmentId)
ORDER BY createdAt DESC
LIMIT 20 OFFSET ...
```

**Sub-tasks:**
1. Implement getNotificationsForResident()
2. Build complex query (manual query or Specification)
3. Support filtering by priority, date range
4. Support pagination

**Testing:**
- Test resident sees all applicable notifications
- Test resident doesn't see unrelated notifications
- Test pagination works

**Dependencies:** Task 3.1

---

### Task 4.6: Implement AuditService for Notifications (1 hour)

**Objective:** Log notification operations.

**Acceptance Criteria:**
- ✅ logNotificationCreation(actor, notification, targetCount): void
- ✅ Store action type, actor, timestamp
- ✅ Log target info (type, building/floor/apt)
- ✅ Async logging

**Sub-tasks:**
1. Create/extend AuditService
2. Add notification logging
3. Use async processing

**Testing:**
- Create audit records
- Verify in database

**Dependencies:** Task 4.4

---

## Phase 5: Controller Layer (Hours: 24-29)

### Task 5.1: Create NotificationController - Create Endpoint (2.5 hours)

**Objective:** Implement POST /api/v1/notifications endpoint.

**Acceptance Criteria:**
- ✅ POST /api/v1/notifications creates notification
- ✅ Request validation
- ✅ Authorization check (ADMIN/MANAGEMENT)
- ✅ Return 201 Created with notification data
- ✅ Return appropriate 400 errors
- ✅ Consistent response format

**Sub-tasks:**
1. Create src/main/java/com/apartment/controller/NotificationController.java
2. Implement POST endpoint
3. Add authorization annotation
4. Add @RequestBody validation

**Testing:**
- Test create with valid data returns 201
- Test invalid data returns 400
- Test unauthorized returns 403
- Test error messages correct

**Dependencies:** Task 4.4, Task 2.2, Task 4.2

---

### Task 5.2: Create NotificationController - View Endpoint (2.5 hours)

**Objective:** Implement GET /api/v1/notifications endpoint.

**Acceptance Criteria:**
- ✅ GET /api/v1/notifications returns applicable notifications
- ✅ Get current resident from session
- ✅ Return notifications based on resident scope
- ✅ Support pagination query params
- ✅ Support filtering by priority
- ✅ Sorted by created_at DESC
- ✅ Return 200 with notification list
- ✅ Empty list if no matches

**Sub-tasks:**
1. Implement GET endpoint
2. Extract resident from SecurityContext
3. Call service to get applicable notifications
4. Format response with pagination

**Testing:**
- Test resident sees applicable notifications
- Test pagination works
- Test filtering works
- Test empty result set

**Dependencies:** Task 4.5, Task 5.1

---

## Phase 6: Testing (Hours: 29-44)

### Task 6.1: Unit Tests for ValidationService (2 hours)

**Objective:** Test validation logic.

**Acceptance Criteria:**
- ✅ Test title validation (empty, long, valid)
- ✅ Test content validation (empty, long, valid)
- ✅ Test target type validation
- ✅ Test priority validation
- ✅ Test building validation
- ✅ Test floor validation
- ✅ Test apartment validation
- ✅ 100% method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/NotificationValidationServiceTest.java
2. Test all validation rules

**Testing:**
- Run tests

**Dependencies:** Task 4.1

---

### Task 6.2: Unit Tests for TargetingService (2 hours)

**Objective:** Test resident targeting logic.

**Acceptance Criteria:**
- ✅ Test resolveAllTargets() returns active residents
- ✅ Test resolveBuildingTargets()
- ✅ Test resolveFloorTargets()
- ✅ Test resolveApartmentTargets()
- ✅ Test excludes inactive residents
- ✅ Test empty building/floor/apt
- ✅ 100% method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/NotificationTargetServiceTest.java
2. Mock ResidentRepository
3. Test each targeting type

**Testing:**
- Run tests

**Dependencies:** Task 4.3

---

### Task 6.3: Unit Tests for NotificationService (2.5 hours)

**Objective:** Test notification business logic.

**Acceptance Criteria:**
- ✅ Test create notification
- ✅ Test create with each target type
- ✅ Test validation errors
- ✅ Test get notifications for resident
- ✅ Test resident sees applicable only
- ✅ Test pagination
- ✅ 80%+ method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/NotificationServiceTest.java
2. Mock repositories and services
3. Test all operations

**Testing:**
- Run tests

**Dependencies:** Task 4.4, Task 4.5

---

### Task 6.4: Integration Tests for API Endpoints (3 hours)

**Objective:** Test with real Spring context.

**Acceptance Criteria:**
- ✅ Test POST /api/v1/notifications creates
- ✅ Test GET /api/v1/notifications returns applicable
- ✅ Test error scenarios
- ✅ Test authorization
- ✅ 70%+ endpoint coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/controller/NotificationControllerIT.java
2. Use @SpringBootTest and TestRestTemplate
3. Test API contracts

**Testing:**
- Run integration tests
- Verify API responses match SPEC

**Dependencies:** Task 5.1, Task 5.2

---

### Task 6.5: End-to-End Testing & Performance (3 hours)

**Objective:** Manual E2E and performance testing.

**Acceptance Criteria:**
- ✅ Create notification for each target type
- ✅ Verify residents see applicable notifications
- ✅ Verify other residents don't see notifications
- ✅ Test authorization (Resident cannot create)
- ✅ Test error messages
- ✅ Response times < 500ms
- ✅ Performance with 5000+ residents

**Sub-tasks:**
1. Create test scenarios
2. Execute manual tests
3. Record response times
4. Load test with 5000+ records

**Testing:**
- Run through all user stories
- Verify success criteria

**Dependencies:** Task 6.4

---

## Task Dependency Graph

```
Phase 1: Database
├── Task 1.1: Notification Table
└── Task 1.2: Target Table (depends on 1.1)

Phase 2: Models
├── Task 2.1: Notification Entity (depends on 1.1)
└── Task 2.2: DTOs (depends on 2.1)

Phase 3: Repository
├── Task 3.1: NotificationRepository (depends on 2.1)
├── Task 3.2: NotificationTargetRepository (depends on 2.1)
└── Task 3.3: Existing Repositories (independent)

Phase 4: Service
├── Task 4.1: ValidationService (depends on 2.1)
├── Task 4.2: AuthorizationService (depends on 2.1)
├── Task 4.3: TargetingService (depends on 3.3, 4.1)
├── Task 4.4: NotificationService Create (depends on 4.1, 4.3, 3.1, 3.2)
├── Task 4.5: NotificationService View (depends on 3.1)
└── Task 4.6: AuditService (depends on 4.4)

Phase 5: Controller
├── Task 5.1: Create Endpoint (depends on 4.4, 2.2, 4.2)
└── Task 5.2: View Endpoint (depends on 4.5, 5.1)

Phase 6: Testing
├── Task 6.1: Validation Tests (depends on 4.1)
├── Task 6.2: Targeting Tests (depends on 4.3)
├── Task 6.3: Service Tests (depends on 4.4, 4.5)
├── Task 6.4: Integration Tests (depends on 5.1, 5.2)
└── Task 6.5: E2E Testing (depends on 6.4)
```

---

## Execution Recommendations

### Critical Path (Minimum Time to Complete)
1.1 → 1.2 → 2.1 → 2.2 → 3.1 → 3.2 → 4.1 → 4.4 → 5.1 → 5.2 → 6.4

**Estimated**: ~16-18 hours for basic functionality

### Full Implementation (All Tasks)
Execute in dependency order.

**Estimated**: ~44 hours total (5-6 days with 1 developer)

### Parallel Opportunities
- Task 2.2 parallel with 1.2
- Task 4.1, 4.2 parallel
- Task 4.5 can start early
- All test tasks parallel

### Team Assignment (If Multiple Developers)
- **Developer 1**: Database, Models, Repository (Tasks 1.1-3.3)
- **Developer 2**: Services (Tasks 4.1-4.6)
- **Developer 3**: Controllers, Testing (Tasks 5.1-6.5)

---

## Quality Checkpoints

| Checkpoint | Condition | Go/No-Go |
|-----------|-----------|----------|
| After Phase 3 | Database created, models compile | Go if: No errors |
| After Phase 4 | Services with unit tests | Go if: 80%+ tests pass |
| After Phase 5 | Endpoints callable | Go if: 70%+ endpoints tested |
| After Phase 6 | Integration tests pass, p95 < 500ms | Go if: All tests pass |
| Before Release | E2E complete, targeting verified | Go if: All scenarios pass |

---

## Risk Mitigation Checklist

- ⬜ Test each targeting type (ALL, BUILDING, FLOOR, APARTMENT)
- ⬜ Test residents see only applicable notifications
- ⬜ Test inactive residents excluded
- ⬜ Test title/content length constraints
- ⬜ Test authorization (ADMIN/MANAGEMENT only)
- ⬜ Test empty target sets handled
- ⬜ Test performance with 5000+ residents
- ⬜ Test concurrent notification creation
- ⬜ Verify audit logs for all creates
- ⬜ Test error messages correct and helpful
