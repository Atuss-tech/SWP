# TASKS.md - Staff Management Task Breakdown

**Status:** Draft  
**Date:** 2026-06-05  
**Target Audience:** Development Team  

---

## Task Estimation Summary

| Phase | Task Count | Total Hours | Avg per Task |
|-------|-----------|------------|-------------|
| Database Design | 2 | 3 | 1.5 |
| Backend Models | 3 | 4 | 1.3 |
| Repository Layer | 2 | 4 | 2 |
| Service Layer | 6 | 16 | 2.7 |
| Controller Layer | 3 | 7 | 2.3 |
| Testing | 5 | 15 | 3 |
| **Total** | **21** | **49** | **2.3** |

---

## Phase 1: Database Design & Schema (Hours: 0-3)

### Task 1.1: Create Staff Table & Supporting Structures (2 hours)

**Objective:** Design and create the Staff table with proper indexes and constraints.

**Acceptance Criteria:**
- ✅ Staff table created with all columns specified in PLAN section 2.1
- ✅ Primary key on staff_id
- ✅ Unique constraints on email and phone
- ✅ Foreign key constraints on created_by and updated_by (reference staff.staff_id)
- ✅ Indexes created on email, phone, role, status, created_at
- ✅ Table comments documenting each column
- ✅ Default values set (status='ACTIVE', timestamps)

**Sub-tasks:**
1. Create migration SQL file: `src/main/resources/db/migration/V001__create_staff_table.sql`
2. Add indexes and constraints
3. Add table and column comments
4. Test schema creation locally

**Testing:**
- Run SQL script and verify table exists
- Verify unique constraints work (try duplicate email)
- Verify indexes exist

**Dependencies:** None

---

### Task 1.2: Create Audit Log Table (1 hour)

**Objective:** Design and create the AuditLog table to track all staff operations.

**Acceptance Criteria:**
- ✅ AuditLog table created with schema from PLAN section 2.2
- ✅ Composite indexes on entity_type + entity_id
- ✅ Index on action_time for range queries
- ✅ Index on actor_id for tracking who made changes
- ✅ JSON support for old_values and new_values
- ✅ Auto-increment on audit_id

**Sub-tasks:**
1. Create migration SQL file: `src/main/resources/db/migration/V002__create_audit_log_table.sql`
2. Define JSON column handling for MySQL
3. Add indexes

**Testing:**
- Insert sample audit records
- Query using JSON functions
- Verify indexes created

**Dependencies:** Task 1.1

---

## Phase 2: Backend Models & DTOs (Hours: 3-7)

### Task 2.1: Create Staff Entity & Enums (1.5 hours)

**Objective:** Create JPA entity for Staff and enums for roles/statuses.

**Acceptance Criteria:**
- ✅ Staff JPA entity with all fields from table
- ✅ @Entity, @Table, @Column annotations
- ✅ StaffRole enum: ADMIN, MANAGEMENT, FINANCE, TECHNICIAN, SECURITY
- ✅ StaffStatus enum: ACTIVE, INACTIVE
- ✅ Proper getters/setters or Lombok @Data
- ✅ @Temporal for date fields
- ✅ equals() and hashCode() based on staffId
- ✅ toString() method

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/Staff.java
2. Create src/main/java/com/apartment/enums/StaffRole.java
3. Create src/main/java/com/apartment/enums/StaffStatus.java
4. Add validation annotations (@NotNull, @Email)

**Testing:**
- Create Staff object and verify field access
- Verify equals/hashCode work correctly
- Verify enums serialize to JSON properly

**Dependencies:** Task 1.1

---

### Task 2.2: Create DTOs for API Requests/Responses (1.5 hours)

**Objective:** Create data transfer objects for API contract.

**Acceptance Criteria:**
- ✅ StaffDTO for API responses (with staffId, fullName, phone, email, role, status, createdAt, updatedAt)
- ✅ CreateStaffRequest DTO (fullName, phone, email, password, role)
- ✅ UpdateStaffRequest DTO (fullName, phone, email)
- ✅ UpdateStaffRoleRequest DTO (role)
- ✅ UpdateStaffStatusRequest DTO (status)
- ✅ ResetPasswordRequest DTO (newPassword)
- ✅ StaffListResponse DTO with items and pagination
- ✅ ApiResponse wrapper with success, data, error fields
- ✅ ErrorResponse with code and message

**Sub-tasks:**
1. Create src/main/java/com/apartment/dto/StaffDTO.java
2. Create request DTOs in src/main/java/com/apartment/dto/request/
3. Create response DTOs in src/main/java/com/apartment/dto/response/
4. Add validation annotations

**Testing:**
- Serialize/deserialize DTOs to/from JSON
- Verify validation annotations work

**Dependencies:** Task 2.1

---

### Task 2.3: Create AuditLog Entity (1 hour)

**Objective:** Create JPA entity for audit logs.

**Acceptance Criteria:**
- ✅ AuditLog JPA entity
- ✅ Store JSON old_values and new_values as Map<String, Object>
- ✅ ActionType enum for action types
- ✅ Proper timestamps
- ✅ Reference to actor Staff

**Sub-tasks:**
1. Create src/main/java/com/apartment/entity/AuditLog.java
2. Create src/main/java/com/apartment/enums/ActionType.java

**Testing:**
- Create AuditLog with JSON data
- Serialize/deserialize

**Dependencies:** Task 1.2, Task 2.1

---

## Phase 3: Repository Layer (Hours: 7-11)

### Task 3.1: Create StaffRepository (2 hours)

**Objective:** Implement data access methods for Staff entity.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<Staff, String>
- ✅ findByEmail(email): Optional<Staff>
- ✅ findByPhone(phone): Optional<Staff>
- ✅ findByRole(role): List<Staff>
- ✅ findByStatus(status): List<Staff>
- ✅ findByIdAndStatus(id, status): Optional<Staff>
- ✅ countByRoleAndStatus(ADMIN, ACTIVE): Long
- ✅ Custom pagination methods
- ✅ @Query for complex searches (fullName, email, phone matching)
- ✅ Case-insensitive email/phone search

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/StaffRepository.java
2. Add custom @Query methods for fuzzy search
3. Test queries locally

**Testing:**
- Test each query method returns correct data
- Test case-insensitivity
- Test pagination

**Dependencies:** Task 2.1

---

### Task 3.2: Create AuditLogRepository (1 hour)

**Objective:** Implement data access for AuditLog.

**Acceptance Criteria:**
- ✅ Extend JpaRepository<AuditLog, Long>
- ✅ findByEntityTypeAndEntityId(type, id): List<AuditLog>
- ✅ findByActorId(actorId): List<AuditLog>
- ✅ findByActionTimeRange(): List<AuditLog>
- ✅ Sorted by action_time DESC by default

**Sub-tasks:**
1. Create src/main/java/com/apartment/repository/AuditLogRepository.java
2. Add sorting annotations

**Testing:**
- Insert and query audit records
- Verify sorting

**Dependencies:** Task 2.3

---

## Phase 4: Service Layer (Hours: 11-27)

### Task 4.1: Implement PasswordService (2 hours)

**Objective:** Handle password hashing, validation, and comparison.

**Acceptance Criteria:**
- ✅ hashPassword(plainPassword): String using BCrypt strength 12
- ✅ validatePasswordStrength(password): boolean (8+ chars, uppercase, lowercase, number, symbol)
- ✅ matchesPassword(plainPassword, hash): boolean
- ✅ Throw PasswordValidationException if strength invalid
- ✅ No plaintext passwords logged
- ✅ Comprehensive Javadoc

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/PasswordService.java
2. Implement BCrypt using Spring Security's PasswordEncoder
3. Add validation regex

**Testing:**
- Test valid passwords pass validation
- Test invalid passwords fail validation
- Test hash is different each time (BCrypt uses salt)
- Test password matching works

**Dependencies:** Task 2.1

---

### Task 4.2: Implement AuthorizationService (2 hours)

**Objective:** Handle permission checks for staff operations.

**Acceptance Criteria:**
- ✅ checkAdminOnly(actor: Staff): boolean
- ✅ checkCannotDeactivateSelf(actor, target): boolean
- ✅ checkLastAdminProtection(target, newRole): boolean
- ✅ Throw UnauthorizedException or ForbiddenException as appropriate
- ✅ Get current user from SecurityContext
- ✅ Handle null current user gracefully

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/AuthorizationService.java
2. Integrate with Spring Security
3. Add custom exceptions

**Testing:**
- Test admin-only enforcement
- Test self-deactivation prevention
- Test last-admin protection

**Dependencies:** Task 2.1, Task 3.1

---

### Task 4.3: Implement AuditService (2 hours)

**Objective:** Log all staff operations.

**Acceptance Criteria:**
- ✅ logAction(actor, entityType, entityId, actionType, oldValues, newValues): void
- ✅ Store actor ID, actor name, timestamp, IP address
- ✅ Capture old and new values as JSON
- ✅ Async logging (non-blocking)
- ✅ Handle JSON serialization

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/AuditService.java
2. Use Jackson for JSON serialization
3. Use @Async for non-blocking logging
4. Handle serialization errors gracefully

**Testing:**
- Create audit records and verify in database
- Test async execution doesn't block main thread

**Dependencies:** Task 2.3, Task 3.2

---

### Task 4.4: Implement StaffService - CRUD Operations (3 hours)

**Objective:** Core CRUD operations for staff accounts.

**Acceptance Criteria:**
- ✅ getAllStaff(page, size, sort): Page<Staff>
- ✅ searchStaff(keyword, role, status, page, size, sort): Page<Staff>
- ✅ getStaffById(id): Staff (throw STAFF_NOT_FOUND if missing)
- ✅ getStaffByEmail(email): Staff (throw EMAIL_NOT_FOUND if missing)
- ✅ createStaff(request): Staff (with validation)
- ✅ updateStaff(id, request): Staff (with validation)
- ✅ Fuzzy search by fullName, email, phone
- ✅ Pagination with default 20, max 100
- ✅ Sorting support on all fields
- ✅ Trigger audit log on create/update

**Sub-tasks:**
1. Create src/main/java/com/apartment/service/StaffService.java
2. Implement search with Specification or QueryDSL
3. Add pagination logic
4. Add error handling

**Validation Rules:**
- Check required fields present
- Check email format
- Check phone format (Vietnamese)
- Check email uniqueness (case-insensitive)
- Check phone uniqueness
- Check role is valid
- Check password strength on create

**Testing:**
- Test CRUD operations
- Test search filters work
- Test pagination works
- Test validation errors

**Dependencies:** Task 3.1, Task 4.1, Task 4.3

---

### Task 4.5: Implement StaffService - Role & Status Management (2.5 hours)

**Objective:** Handle role changes and account activation/deactivation.

**Acceptance Criteria:**
- ✅ updateStaffRole(staffId, newRole, actor): Staff
- ✅ deactivateStaff(staffId, actor): Staff
- ✅ reactivateStaff(staffId, actor): Staff
- ✅ resetPassword(staffId, newPassword, actor): void
- ✅ Last-admin protection (prevent deactivating/changing role of last ADMIN)
- ✅ Cannot deactivate self
- ✅ Audit log all changes
- ✅ Throw appropriate exceptions

**Sub-tasks:**
1. Implement updateStaffRole() with last-admin check
2. Implement deactivateStaff() with self-check
3. Implement reactivateStaff()
4. Implement resetPassword()
5. Add transaction management

**Business Rules:**
- If target is ADMIN and ACTIVE and it's the last one -> throw LAST_ADMIN_PROTECTED
- If actor == target and trying to deactivate -> throw CANNOT_DEACTIVATE_SELF
- Password must pass validation before reset
- Role must be valid enum value

**Testing:**
- Test last-admin protection works
- Test self-deactivation blocked
- Test role changes recorded
- Test password changes don't break login

**Dependencies:** Task 4.4, Task 4.1, Task 4.2

---

### Task 4.6: Implement StaffService - Validation & Business Logic (2 hours)

**Objective:** Centralize validation and business rules.

**Acceptance Criteria:**
- ✅ validateCreateStaffRequest(request): void
- ✅ validateUpdateStaffRequest(request): void
- ✅ validateEmail(email): void
- ✅ validatePhone(phone): void
- ✅ validateRole(role): void
- ✅ validatePasswordStrength(password): void
- ✅ checkEmailUniqueness(email, excludeId): void
- ✅ checkPhoneUniqueness(phone, excludeId): void
- ✅ Clear error messages with proper error codes

**Error Codes:**
- REQUIRED_FIELD_MISSING
- EMAIL_ALREADY_EXISTS
- PHONE_ALREADY_EXISTS
- INVALID_EMAIL
- INVALID_PHONE
- INVALID_ROLE
- INVALID_PASSWORD
- STAFF_NOT_FOUND

**Sub-tasks:**
1. Create validation methods
2. Create custom exceptions (BusinessException hierarchy)
3. Map exceptions to error codes

**Testing:**
- Test all validation rules
- Test proper exceptions thrown
- Test error messages clear

**Dependencies:** Task 4.4

---

## Phase 5: Controller Layer (Hours: 27-34)

### Task 5.1: Create StaffController - Read Operations (1.5 hours)

**Objective:** Implement GET endpoints for viewing staff.

**Acceptance Criteria:**
- ✅ GET /api/v1/staff (list with filters and pagination)
- ✅ GET /api/v1/staff/{id} (view details)
- ✅ Request parameter validation
- ✅ Authorization check on every endpoint
- ✅ Proper HTTP status codes (200, 400, 401, 403, 404)
- ✅ JSON serialization of responses
- ✅ Support for search keyword, role filter, status filter

**Sub-tasks:**
1. Create src/main/java/com/apartment/controller/StaffController.java
2. Add GET /api/v1/staff endpoint with query parameters
3. Add GET /api/v1/staff/{id} endpoint
4. Add authorization interceptor/annotation

**Testing:**
- Test list returns paginated results
- Test filtering works
- Test detail endpoint returns correct staff
- Test 404 when staff not found
- Test 403 when not admin

**Dependencies:** Task 4.4, Task 2.2, Task 4.2

---

### Task 5.2: Create StaffController - Write Operations (2 hours)

**Objective:** Implement POST, PUT, PATCH endpoints for staff management.

**Acceptance Criteria:**
- ✅ POST /api/v1/staff (create)
- ✅ PUT /api/v1/staff/{id} (update info)
- ✅ PATCH /api/v1/staff/{id}/role (update role)
- ✅ PATCH /api/v1/staff/{id}/status (activate/deactivate)
- ✅ PATCH /api/v1/staff/{id}/reset-password (reset password)
- ✅ Request validation
- ✅ Authorization check
- ✅ Proper HTTP status codes (201, 200, 400, 401, 403, 404)
- ✅ Error handling with error codes

**Sub-tasks:**
1. Add POST /api/v1/staff endpoint
2. Add PUT /api/v1/staff/{id} endpoint
3. Add PATCH /api/v1/staff/{id}/role endpoint
4. Add PATCH /api/v1/staff/{id}/status endpoint
5. Add PATCH /api/v1/staff/{id}/reset-password endpoint
6. Add @RequestBody validation

**Testing:**
- Test create returns 201
- Test duplicate email returns 400
- Test valid updates return 200
- Test invalid data returns 400
- Test unauthorized returns 403

**Dependencies:** Task 4.5, Task 5.1

---

### Task 5.3: Create Global Exception Handler (1.5 hours)

**Objective:** Centralize error handling and response formatting.

**Acceptance Criteria:**
- ✅ @ControllerAdvice exception handler
- ✅ Map all custom exceptions to error responses
- ✅ Consistent error response format
- ✅ Log exceptions appropriately
- ✅ Return proper HTTP status codes
- ✅ Include error code and message in response

**Sub-tasks:**
1. Create src/main/java/com/apartment/exception/GlobalExceptionHandler.java
2. Create custom exception classes
3. Map exceptions to error codes

**Testing:**
- Test various exceptions return correct format
- Test status codes correct
- Test messages helpful

**Dependencies:** Task 5.1, Task 5.2

---

## Phase 6: Testing (Hours: 34-49)

### Task 6.1: Unit Tests for PasswordService (2 hours)

**Objective:** Test password hashing and validation.

**Acceptance Criteria:**
- ✅ Test password hashing creates different hashes
- ✅ Test password validation accepts valid passwords
- ✅ Test password validation rejects weak passwords
- ✅ Test password matching works correctly
- ✅ 100% method coverage
- ✅ Use JUnit 5 and Mockito

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/PasswordServiceTest.java
2. Test BCrypt hashing
3. Test validation logic

**Testing:**
- Run tests and verify all pass

**Dependencies:** Task 4.1

---

### Task 6.2: Unit Tests for AuthorizationService (2 hours)

**Objective:** Test authorization checks.

**Acceptance Criteria:**
- ✅ Test admin-only check works
- ✅ Test self-deactivation prevention
- ✅ Test last-admin protection
- ✅ Test exception throwing
- ✅ 100% method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/AuthorizationServiceTest.java
2. Mock Staff and SecurityContext
3. Test all permission checks

**Testing:**
- Run tests and verify all pass

**Dependencies:** Task 4.2

---

### Task 6.3: Unit Tests for StaffService (3 hours)

**Objective:** Test business logic and CRUD operations.

**Acceptance Criteria:**
- ✅ Test create staff with valid data
- ✅ Test create with duplicate email/phone fails
- ✅ Test update staff information
- ✅ Test update role with last-admin protection
- ✅ Test deactivate/reactivate
- ✅ Test reset password
- ✅ Test search and pagination
- ✅ 80%+ method coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/service/StaffServiceTest.java
2. Mock StaffRepository, PasswordService, AuditService
3. Test all business logic

**Testing:**
- Run tests and verify all pass

**Dependencies:** Task 4.4, Task 4.5, Task 4.6

---

### Task 6.4: Integration Tests for API Endpoints (3 hours)

**Objective:** Test API endpoints with real Spring context.

**Acceptance Criteria:**
- ✅ Test GET /api/v1/staff returns list
- ✅ Test GET /api/v1/staff/{id} returns details
- ✅ Test POST /api/v1/staff creates staff
- ✅ Test PUT /api/v1/staff/{id} updates staff
- ✅ Test PATCH endpoints
- ✅ Test error responses
- ✅ Test authorization enforcement
- ✅ 70%+ endpoint coverage

**Sub-tasks:**
1. Create src/test/java/com/apartment/controller/StaffControllerIT.java
2. Use @SpringBootTest and TestRestTemplate
3. Test API contracts match SPEC

**Testing:**
- Run integration tests
- Verify API responses match SPEC

**Dependencies:** Task 5.1, Task 5.2, Task 5.3

---

### Task 6.5: End-to-End Testing Checklist (3 hours)

**Objective:** Manual E2E testing and documentation.

**Acceptance Criteria:**
- ✅ Create staff and verify in database
- ✅ Search/filter staff works
- ✅ Update staff information
- ✅ Change staff role
- ✅ Deactivate/reactivate staff
- ✅ Reset password
- ✅ Last-admin protection works
- ✅ Error messages clear
- ✅ Response times < 500ms
- ✅ Audit logs recorded
- ✅ Performance test with 1000 staff records

**Sub-tasks:**
1. Create test scenarios document
2. Execute manual tests
3. Record response times
4. Verify audit logs
5. Document any issues found

**Testing:**
- Run through all user stories
- Verify acceptance criteria met

**Dependencies:** Task 6.4

---

## Phase 7: Documentation & Cleanup (Hours: 49+)

### Task 7.1: Create API Documentation (1 hour)

**Objective:** Document API endpoints and usage.

**Deliverables:**
- ✅ Swagger/OpenAPI documentation
- ✅ Request/response examples
- ✅ Error code reference
- ✅ Authentication requirements

**Sub-tasks:**
1. Add Springdoc OpenAPI dependency
2. Add @Operation and @ApiResponse annotations
3. Generate Swagger UI

**Dependencies:** Task 5.1, Task 5.2

---

### Task 7.2: Create Developer Guide (1 hour)

**Objective:** Document development setup and guidelines.

**Deliverables:**
- ✅ How to run locally
- ✅ Database setup
- ✅ Test execution
- ✅ Code style guide
- ✅ Git workflow

**Sub-tasks:**
1. Document in README or DEVELOPMENT.md
2. Include setup steps
3. Include common commands

**Dependencies:** All tasks

---

## Task Dependency Graph

```
Phase 1: Database
├── Task 1.1: Staff Table
└── Task 1.2: Audit Log Table (depends on 1.1)

Phase 2: Models
├── Task 2.1: Staff Entity (depends on 1.1)
├── Task 2.2: DTOs (depends on 2.1)
└── Task 2.3: AuditLog Entity (depends on 1.2, 2.1)

Phase 3: Repository
├── Task 3.1: StaffRepository (depends on 2.1)
└── Task 3.2: AuditLogRepository (depends on 2.3)

Phase 4: Service
├── Task 4.1: PasswordService (depends on 2.1)
├── Task 4.2: AuthorizationService (depends on 2.1, 3.1)
├── Task 4.3: AuditService (depends on 2.3, 3.2)
├── Task 4.4: StaffService CRUD (depends on 3.1, 4.1, 4.3)
├── Task 4.5: StaffService Roles (depends on 4.4, 4.1, 4.2)
└── Task 4.6: StaffService Validation (depends on 4.4)

Phase 5: Controller
├── Task 5.1: Read Endpoints (depends on 4.4, 2.2, 4.2)
├── Task 5.2: Write Endpoints (depends on 4.5, 5.1)
└── Task 5.3: Exception Handler (depends on 5.1, 5.2)

Phase 6: Testing
├── Task 6.1: PasswordService Tests (depends on 4.1)
├── Task 6.2: AuthorizationService Tests (depends on 4.2)
├── Task 6.3: StaffService Tests (depends on 4.4, 4.5, 4.6)
├── Task 6.4: Integration Tests (depends on 5.1, 5.2, 5.3)
└── Task 6.5: E2E Testing (depends on 6.4)

Phase 7: Documentation
├── Task 7.1: API Docs (depends on 5.1, 5.2)
└── Task 7.2: Developer Guide (depends on all)
```

---

## Execution Recommendations

### Critical Path (Minimum Time to Complete)
1.1 → 1.2 → 2.1 → 2.2 → 3.1 → 4.1 → 4.4 → 5.1 → 6.4

**Estimated**: ~18-20 hours for basic functionality

### Full Implementation (All Tasks)
Execute in dependency order as shown in the graph.

**Estimated**: ~49 hours total (5-7 days with 1 developer)

### Parallel Opportunities
- Task 2.2 can run parallel with Task 1.2 (after 1.1)
- Task 4.2 can run parallel with Task 4.1 (after 2.1)
- Task 5.3 can run parallel with Task 5.1 and 5.2
- All test tasks (6.1-6.5) can run parallel

### Team Assignment (If Multiple Developers)
- **Developer 1**: Database, Models, Repository (Tasks 1.1-3.2)
- **Developer 2**: Services (Tasks 4.1-4.6)
- **Developer 3**: Controllers, Testing (Tasks 5.1-6.5)

---

## Quality Checkpoints

| Checkpoint | Condition | Go/No-Go |
|-----------|-----------|----------|
| After Phase 3 | Database and models compile, schema created | Go if: No compilation errors |
| After Phase 4 | Services implemented with unit tests passing | Go if: 80%+ tests pass |
| After Phase 5 | All endpoints callable and error handling works | Go if: 70%+ endpoints tested |
| After Phase 6 | Integration tests passing, response times < 500ms | Go if: All tests pass, p95 < 500ms |
| Before Production | E2E testing complete, audit logs working | Go if: All scenarios pass |

---

## Risk Mitigation Checklist

- ⬜ Code review all service layer implementation
- ⬜ Test password hashing with various inputs
- ⬜ Test last-admin protection edge cases
- ⬜ Test concurrent requests (duplicate handling)
- ⬜ Performance test with 10,000+ staff records
- ⬜ Security review of authorization logic
- ⬜ Verify audit logs store all information
- ⬜ Test email/phone uniqueness at database level
- ⬜ Test transaction rollback on errors
- ⬜ Document database backup/recovery procedures
