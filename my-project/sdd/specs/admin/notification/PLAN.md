# PLAN.md - Resident Notification Management Implementation Plan

**Status:** Draft  
**Date:** 2026-06-05  
**Phase:** Design & Planning  

---

## 1. Design Architecture Overview

### 1.1 System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client Layer                             │
│  (Admin/Resident UI - JSP / Web Interface)                       │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      API Controller Layer                         │
│  NotificationController - POST (create), GET (view) endpoints    │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Business Logic Layer                           │
│  NotificationService - CRUD, targeting, permission checks        │
│  NotificationTargetService - resident targeting logic            │
│  AuthorizationService - permission enforcement                   │
│  AuditService - notification action logging                      │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                  Persistence Layer (DAO/Repository)             │
│  NotificationRepository - notification CRUD                      │
│  NotificationTargetRepository - notification→resident mapping    │
│  ResidentRepository - read resident data for targeting           │
│  AuditLogRepository - audit trail                               │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Database Layer                              │
│  Notification Table, NotificationTarget Table, AuditLog Table   │
└─────────────────────────────────────────────────────────────────┘
```

### 1.2 Key Components

| Component | Responsibility |
|-----------|-----------------|
| **NotificationController** | HTTP request routing, authorization checks, response formatting |
| **NotificationService** | Notification CRUD, targeting logic, validation |
| **NotificationTargetService** | Query residents by scope (building/floor/apt), build target list |
| **AuthorizationService** | Permission enforcement (ADMIN/MANAGEMENT only for create) |
| **AuditService** | Log all notification operations |
| **NotificationRepository** | Database operations for notifications |
| **NotificationTargetRepository** | Map notifications to target residents |
| **ResidentRepository** | Query resident data for targeting |
| **ValidationService** | Validate title, content, target type, length constraints |

---

## 2. Data Model & Database Design

### 2.1 Notification Table Schema

```sql
CREATE TABLE notification (
    notification_id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT 'Unique notification ID',
    title VARCHAR(255) NOT NULL COMMENT 'Notification title - max 255 chars',
    content VARCHAR(2000) NOT NULL COMMENT 'Notification content - max 2000 chars',
    target_type VARCHAR(50) NOT NULL COMMENT 'ALL, BUILDING, FLOOR, APARTMENT',
    building_id VARCHAR(20) COMMENT 'For BUILDING and FLOOR targets',
    floor_number INT COMMENT 'For FLOOR target',
    apartment_id VARCHAR(20) COMMENT 'For APARTMENT target',
    priority VARCHAR(50) NOT NULL DEFAULT 'NORMAL' COMMENT 'LOW, NORMAL, HIGH, URGENT',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT 'Creation time',
    created_by VARCHAR(20) NOT NULL COMMENT 'Admin who created',
    sent_count INT DEFAULT 0 COMMENT 'Number of residents this was sent to',
    
    KEY idx_target_type (target_type),
    KEY idx_priority (priority),
    KEY idx_created_at (created_at),
    KEY idx_building_id (building_id),
    KEY idx_apartment_id (apartment_id),
    FOREIGN KEY (building_id) REFERENCES building(building_id),
    FOREIGN KEY (apartment_id) REFERENCES apartment(apartment_id)
);
```

### 2.2 Notification Target Table (for efficient querying)

```sql
CREATE TABLE notification_target (
    notification_target_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    notification_id BIGINT NOT NULL COMMENT 'Reference to notification',
    resident_id VARCHAR(20) NOT NULL COMMENT 'Target resident',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE KEY uk_notification_resident (notification_id, resident_id),
    KEY idx_resident_id (resident_id),
    KEY idx_notification_id (notification_id),
    FOREIGN KEY (notification_id) REFERENCES notification(notification_id),
    FOREIGN KEY (resident_id) REFERENCES resident(resident_id)
);
```

### 2.3 Audit Log Extension

```sql
-- Use existing AuditLog table with:
-- entity_type = 'NOTIFICATION'
-- entity_id = notification_id
-- action_type = 'CREATE', 'DELETE'
```

### 2.4 Data Constraints

- Title: Required, max 255 characters
- Content: Required, max 2000 characters
- Target Type: Required, must be ALL/BUILDING/FLOOR/APARTMENT
- BUILDING target: Must have valid building_id
- FLOOR target: Must have valid building_id and floor_number
- APARTMENT target: Must have valid apartment_id
- Priority: One of LOW/NORMAL/HIGH/URGENT
- createdBy: Reference to staff user
- Only active residents (residence_status = ACTIVE) receive notifications

---

## 3. Data Flow Diagrams

### 3.1 Create and Send Notification Flow (Admin)

```
┌─────────────┐
│   Admin     │
│  fills form │
│  to send    │
│ notification│
└──────┬──────┘
       │ POST /api/v1/notifications
       │ {title, content, targetType, buildingId?, priority}
       ▼
┌──────────────────────────────────────────┐
│ NotificationController.createNotification│
│ - Check authentication (not null)         │
│ - Check ADMIN/MANAGEMENT role             │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ NotificationService.createNotification() │
│ - Validate title (not empty, ≤255 chars) │
│ - Validate content (not empty, ≤2000)    │
│ - Validate targetType (enum)             │
│ - Validate priority (enum)               │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ NotificationTargetService.resolveTarget()│
│ - If ALL: fetch all ACTIVE residents     │
│ - If BUILDING: validate building exists  │
│            fetch residents in building   │
│ - If FLOOR: validate floor exists        │
│            fetch residents on floor      │
│ - If APARTMENT: validate apartment exists│
│              fetch residents in apt      │
└──────┬───────────────────────────────────┘
       │
       ├─ No residents found?
       │        │
       │        ▼
       │   ╔════════════════════╗
       │   ║ Still create, but  ║
       │   ║ sent_count = 0     ║
       │   ╚════════════════════╝
       │
       ▼
┌──────────────────────────────────────────┐
│ NotificationRepository.save()            │
│ - Insert notification record             │
│ - Store title, content, target info      │
│ - Set sent_count = residents found       │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ NotificationTargetRepository.saveAll()   │
│ - Insert (notification_id, resident_id)  │
│   for each target resident               │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ AuditService.logNotificationCreation()   │
│ - Store CREATE action                    │
│ - Log creator (admin)                    │
│ - Log target info                        │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ Return 201 Created                       │
│ {success: true, data: {id, title, ...}}  │
└──────┬───────────────────────────────────┘
       │
       ▼
┌─────────────┐
│   Admin     │
│  sees new   │
│notification │
│  ID         │
└─────────────┘
```

### 3.2 View Applicable Notifications (Resident)

```
┌─────────────┐
│  Resident   │
│  requests   │
│notifications│
└──────┬──────┘
       │ GET /api/v1/notifications
       │ (authenticated, role = RESIDENT)
       ▼
┌──────────────────────────────────────────┐
│ NotificationController.getNotifications()│
│ - Get current resident from session      │
│ - Get resident's apartment info          │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ NotificationService.getNotificationsFor()│
│ Build query for applicable notifications │
│ WHERE:                                   │
│   targetType = ALL                       │
│   OR (targetType = BUILDING AND          │
│       buildingId = resident.buildingId)  │
│   OR (targetType = FLOOR AND             │
│       buildingId = resident.buildingId   │
│       AND floorNumber = resident.floor)  │
│   OR (targetType = APARTMENT AND         │
│       apartmentId = resident.apartmentId)│
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ Execute query with JOINS                 │
│ SELECT notifications WHERE               │
│   resident in target list OR targetType  │
│   matches resident location              │
└──────┬───────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────┐
│ Return 200 OK                            │
│ {success: true, data: [{id, title, ...}]}
└──────┬───────────────────────────────────┘
       │
       ▼
┌─────────────┐
│  Resident   │
│  sees       │
│applicable   │
│notifications│
└─────────────┘
```

### 3.3 Targeting Logic by Type

```
IF targetType = ALL:
  Query: SELECT residents WHERE residence_status = 'ACTIVE'
  Result: All active residents in system

IF targetType = BUILDING:
  Validate: building_id exists in Building table
  Query: SELECT residents WHERE apartment.building_id = ? 
         AND residence_status = 'ACTIVE'
  Result: All active residents in that building

IF targetType = FLOOR:
  Validate: building_id exists AND floor exists in that building
  Query: SELECT residents WHERE apartment.building_id = ? 
         AND apartment.floor = ? AND residence_status = 'ACTIVE'
  Result: All active residents on that floor

IF targetType = APARTMENT:
  Validate: apartment_id exists
  Query: SELECT residents WHERE apartment_id = ? 
         AND residence_status = 'ACTIVE'
  Result: All active residents in that apartment
```

---

## 4. API Design & Response Structure

### 4.1 Create Notification Request

```json
{
  "title": "Elevator maintenance notice",
  "content": "Elevator in Building A will be maintained from 8:00-10:00 AM tomorrow",
  "targetType": "BUILDING",
  "buildingId": "BLD001",
  "priority": "HIGH"
}
```

### 4.2 Create Notification Response (201)

```json
{
  "success": true,
  "data": {
    "notificationId": 1,
    "title": "Elevator maintenance notice",
    "targetType": "BUILDING",
    "priority": "HIGH",
    "sentCount": 45,
    "createdAt": "2026-05-31T10:00:00Z"
  }
}
```

### 4.3 View Notifications Response (200)

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "notificationId": 1,
        "title": "Elevator maintenance notice",
        "content": "Elevator in Building A will be maintained...",
        "priority": "HIGH",
        "createdAt": "2026-05-31T10:00:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "size": 20,
      "totalItems": 50,
      "totalPages": 3
    }
  }
}
```

### 4.4 Error Response Formats

```json
{
  "success": false,
  "error": {
    "code": "NOTIFICATION_TITLE_REQUIRED",
    "message": "Notification title is required"
  }
}
```

### 4.5 API Endpoints Summary

| Method | Endpoint | Purpose | Auth | Role |
|--------|----------|---------|------|------|
| POST | /api/v1/notifications | Create notification | Required | ADMIN, MANAGEMENT |
| GET | /api/v1/notifications | View applicable notifications | Required | All |
| GET | /api/v1/notifications?filter | View with filters | Required | All |

---

## 5. Risk Assessment

### 5.1 High-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Wrong Residents Targeted** | High | Critical | - Comprehensive validation of target parameters<br/>- Unit tests for each target type (ALL, BUILDING, FLOOR, APT)<br/>- Integration tests with real resident data<br/>- Test boundary cases (empty building, etc) |
| **Soft Delete Residents Still Get Notifications** | Medium | High | - Always query residence_status = ACTIVE<br/>- Test doesn't include moved-out or inactive<br/>- Review all resident queries |
| **Resident Sees Notifications Not for Them** | Medium | Critical | - Comprehensive permission logic tests<br/>- Test resident in different buildings<br/>- Test resident moved to different apt<br/>- Test unrelated residents |
| **Building/Floor/Apartment Validation Missing** | Medium | High | - Validate existence before creating<br/>- Return error if not found<br/>- Test invalid IDs |

### 5.2 Medium-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Title/Content Length Not Enforced** | Low | Medium | - Database constraints (255, 2000)<br/>- @Length validation on DTO<br/>- Test at boundary (255, 256 chars) |
| **Performance: Large Resident Count** | Medium | Medium | - Database indexes on building_id, apartment_id, floor<br/>- Batch insert for NotificationTarget<br/>- Test with 10,000+ residents |
| **Duplicate Notification Creation** | Low | Medium | - Request deduplication<br/>- Idempotency check<br/>- Test concurrent requests |
| **Authorization Bypass** | Low | Critical | - Enforce role check on every endpoint<br/>- Unit test permission checks<br/>- Test Resident cannot create |

### 5.3 Low-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Priority Not Recognized** | Low | Low | - Enum validation<br/>- Test invalid priority |
| **Empty Result Set** | Low | Low | - Return empty list, not error<br/>- Test empty building |

### 5.4 Risk Mitigation Strategy

1. **Testing**: 80%+ code coverage with targeting logic heavily tested
2. **Database Constraints**: Enforce length at DB level
3. **Query Validation**: Test each targeting type separately
4. **Code Review**: Critical targeting logic reviewed
5. **Comprehensive Logging**: Audit all send operations

---

## 6. Implementation Strategy

### 6.1 Development Phases

**Phase 1: Database & Models**
- Schema design
- Entities and DTOs
- Repositories

**Phase 2: Core Create Logic**
- Notification creation
- Target type validation
- Resident targeting
- Save to database

**Phase 3: View Logic**
- Resident querying
- Permission-based filtering
- Response formatting

**Phase 4: Testing & Refinement**
- Unit testing
- Integration testing
- Security testing
- Performance testing

### 6.2 Technology Stack

- **Backend**: Spring Boot, Spring Data JPA, Spring Security
- **Database**: MySQL 8.0+
- **Frontend**: JSP, Bootstrap, JavaScript
- **Testing**: JUnit 5, Mockito, Spring Test
- **Build**: Maven

---

## 7. Security Considerations

### 7.1 Access Control
- Only ADMIN and MANAGEMENT can create
- RESIDENT can only view own notifications
- Enforce on every endpoint

### 7.2 Data Protection
- Validate resident can only see applicable notifications
- No exposure of resident details in responses
- Rate limiting (100 req/min per user)

### 7.3 Input Validation
- Title length ≤ 255
- Content length ≤ 2000
- Target parameters validated
- Priority is enum

### 7.4 Audit Trail
- Log all create operations
- Record actor, timestamp, target info
- Store in AuditLog table

---

## 8. Performance Targets

- **Response Time**: ≤ 500ms at p95
- **Create API**: Handle 10,000+ resident targeting
- **View API**: Support pagination (max 100)
- **Rate Limit**: 100 requests/minute/user

### 8.1 Optimization Strategy
- Database indexes on building_id, apartment_id, floor, target_type
- Batch insert for NotificationTarget
- Pagination enforced on view API
- Query optimization (select needed fields only)

---

## 9. Success Criteria

✅ All API endpoints respond within 500ms  
✅ 80%+ unit test coverage  
✅ Correct targeting for ALL/BUILDING/FLOOR/APARTMENT  
✅ Residents see only applicable notifications  
✅ Non-active residents excluded from targeting  
✅ Authorization enforced (ADMIN/MANAGEMENT create, others view only)  
✅ Title/content length validated  
✅ Target validation works (building/floor/apt exist)  
✅ Audit logging for all operations  
✅ No duplicate sends  

---

## 10. Assumptions

1. Notification IDs auto-generated via DB sequence
2. Apartment data structure provides building, floor, room info
3. Resident data has apartment reference
4. Staff user exists for createdBy field
5. Session-based authentication in place
6. Active residents = residence_status = ACTIVE
7. Database supports batch inserts
8. No concurrent notification creation conflicts
9. Notification created immediately (no scheduling)
10. No notification deletion in Phase 1 (immutable)
