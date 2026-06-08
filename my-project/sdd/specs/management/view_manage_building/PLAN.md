# PLAN.md - Building Management View & Manage Assigned Building Structure Implementation Plan

**Status:** Draft  
**Date:** 2026-06-05  
**Phase:** Design & Planning  

---

## 1. Design Architecture Overview

### 1.1 System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Client Layer                             │
│  (BQL/Management UI - JSP / Web Interface)                       │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      API Controller Layer                         │
│  BuildingManagementController - GET/POST/PUT endpoints           │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Business Logic Layer                           │
│  BuildingManagementService - retrieve assigned building          │
│  FloorManagementService - list, create, update floors            │
│  RoomManagementService - list, search, filter, create, update    │
│  BuildingDataValidationService - validate data operations        │
│  BuildingScopeEnforcementService - check permission scope        │
│  AuthorizationService - permission enforcement                   │
│  AuditService - audit logging                                   │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                  Persistence Layer (DAO/Repository)             │
│  BuildingRepository - building queries                          │
│  FloorRepository - floor CRUD & queries                         │
│  RoomRepository - room CRUD & search queries                    │
│  StaffRepository - staff/user building assignment               │
│  AuditRepository - audit log                                     │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                      Database Layer                              │
│  Building, Floor, Room, Staff Tables                             │
└─────────────────────────────────────────────────────────────────┘
```

### 1.2 Key Components

| Component | Responsibility |
|-----------|-----------------|
| **BuildingManagementController** | HTTP routing, authorization checks, response formatting |
| **BuildingManagementService** | Retrieve assigned building from logged-in user |
| **FloorManagementService** | List floors, get detail, create floor, update floor |
| **RoomManagementService** | List rooms with search/filter, get detail, create room, update room |
| **BuildingDataValidationService** | Validate floor numbers, room codes, unique constraints |
| **BuildingScopeEnforcementService** | Verify access is limited to assigned building |
| **AuthorizationService** | Enforce MANAGEMENT-only permissions |
| **AuditService** | Log create/update operations |
| **BuildingRepository** | Database queries for building |
| **FloorRepository** | Database CRUD for floors |
| **RoomRepository** | Database CRUD for rooms with search |
| **StaffRepository** | Get staff building assignment |

---

## 2. Data Model & Database Design

### 2.1 Building Table (Existing)

```sql
-- Assumed to exist already
CREATE TABLE building (
    building_id VARCHAR(20) PRIMARY KEY,
    building_code VARCHAR(50) NOT NULL UNIQUE,
    building_name VARCHAR(255) NOT NULL,
    address VARCHAR(500),
    floor_count INT DEFAULT 0,
    room_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(20),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by VARCHAR(20)
);
```

### 2.2 Floor Table (Existing, with audit support)

```sql
-- Assumed to exist already, with audit columns
CREATE TABLE floor (
    floor_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    floor_number INT NOT NULL,
    building_id VARCHAR(20) NOT NULL,
    room_count INT DEFAULT 0,
    status VARCHAR(50) DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(20) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by VARCHAR(20),
    
    UNIQUE KEY uk_building_floor (building_id, floor_number),
    KEY idx_building_id (building_id),
    KEY idx_floor_number (floor_number),
    KEY idx_status (status),
    
    FOREIGN KEY (building_id) REFERENCES building(building_id)
);
```

### 2.3 Room Table (Existing, with audit support)

```sql
-- Assumed to exist already, with audit columns
CREATE TABLE room (
    room_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    room_code VARCHAR(50) NOT NULL,
    room_type VARCHAR(50) NOT NULL,
    area DECIMAL(10,2),
    status VARCHAR(50) DEFAULT 'VACANT',
    floor_id BIGINT NOT NULL,
    building_id VARCHAR(20) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(20) NOT NULL,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    updated_by VARCHAR(20),
    
    UNIQUE KEY uk_building_room_code (building_id, room_code),
    KEY idx_building_id (building_id),
    KEY idx_floor_id (floor_id),
    KEY idx_room_code (room_code),
    KEY idx_status (status),
    KEY idx_room_type (room_type),
    
    FOREIGN KEY (floor_id) REFERENCES floor(floor_id),
    FOREIGN KEY (building_id) REFERENCES building(building_id)
);
```

### 2.4 Staff/User Building Assignment (Existing)

```sql
-- Assumed to exist already
CREATE TABLE staff (
    staff_id VARCHAR(20) PRIMARY KEY,
    staff_name VARCHAR(255) NOT NULL,
    staff_email VARCHAR(255),
    role VARCHAR(50) NOT NULL,
    assigned_building_id VARCHAR(20),
    status VARCHAR(50) DEFAULT 'ACTIVE',
    
    FOREIGN KEY (assigned_building_id) REFERENCES building(building_id)
);
```

### 2.5 Audit Log (Existing, for tracking)

```sql
-- Assumed to exist already
CREATE TABLE audit_log (
    audit_id BIGINT PRIMARY KEY AUTO_INCREMENT,
    entity_type VARCHAR(50) NOT NULL,
    entity_id VARCHAR(50),
    action_type VARCHAR(50) NOT NULL,
    actor_id VARCHAR(20),
    old_value TEXT,
    new_value TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    KEY idx_entity (entity_type, entity_id),
    KEY idx_timestamp (timestamp)
);
```

### 2.6 Data Constraints & Rules

**Permission Rules:**
- Management user can only access their assigned_building_id
- Building ID in requests must match assigned building (validation)
- No Management user should create/update/delete buildings
- FloorId in room operations must belong to assigned building

**Uniqueness Rules:**
- Floor number unique per building (UNIQUE building_id, floor_number)
- Room code unique per building (UNIQUE building_id, room_code)

**Data Validation Rules:**
- floor_number: positive integer
- room_code: non-empty, no special characters
- area: positive decimal
- status: ACTIVE, INACTIVE, OCCUPIED, VACANT, SUSPENDED

---

## 3. Data Flow Diagrams

### 3.1 Management User Views Assigned Building

```
┌─────────────┐
│ Management  │
│ user logs   │
│ in          │
└──────┬──────┘
       │ GET /api/v1/bql/my-building
       ▼
┌──────────────────────────────────────────────────┐
│ Controller.getAssignedBuilding()                 │
│ - Check MANAGEMENT role                          │
│ - Extract logged-in user                         │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ BuildingManagementService.getAssignedBuilding()  │
│ - Get user's assigned_building_id from Staff     │
│ - If NULL: throw BQL_NOT_ASSIGNED_BUILDING       │
│ - Query building data                            │
└──────┬───────────────────────────────────────────┘
       │
       ├─ Not assigned? ──→ 403 BQL_NOT_ASSIGNED_BUILDING
       │
       └─ Has assignment
              │
              ▼
         ┌──────────────────────────────────────────┐
         │ Return 200 with building info            │
         │ {buildingId, buildingCode, name, etc}    │
         └──────────────────────────────────────────┘
```

### 3.2 Management User Lists Floors in Assigned Building

```
┌─────────────┐
│ Management  │
│ user        │
│ views       │
│ floor list  │
└──────┬──────┘
       │ GET /api/v1/bql/floors
       ▼
┌──────────────────────────────────────────────────┐
│ Controller.listFloors()                          │
│ - Check MANAGEMENT role                          │
│ - Extract logged-in user                         │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ BuildingScopeEnforcementService                  │
│ .verifyBuildingAccess()                          │
│ - Get assigned building_id                       │
│ - Return building_id (NOT from frontend)         │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ FloorManagementService.listFloors()              │
│ - Query floors WHERE building_id = assigned      │
│ - Join building name                             │
│ - Order by floor_number                          │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ Repository.findByBuildingId()                    │
│ - Execute query                                  │
│ - Return list                                    │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ Return 200 with floor list                       │
│ [{floorId, floorNumber, roomCount, ...}]         │
└──────┬───────────────────────────────────────────┘
```

### 3.3 Management User Creates Floor in Assigned Building

```
┌─────────────┐
│ Management  │
│ user        │
│ creates     │
│ new floor   │
└──────┬──────┘
       │ POST /api/v1/bql/floors
       │ {floorNumber: 11}
       ▼
┌──────────────────────────────────────────────────┐
│ Controller.createFloor()                         │
│ - Check MANAGEMENT role                          │
│ - Validate request body                          │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ BuildingScopeEnforcementService                  │
│ .verifyBuildingAccess()                          │
│ - Get assigned building_id (ignore frontend)     │
│ - Return building_id                             │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ BuildingDataValidationService                    │
│ .validateFloorNumber()                           │
│ - Check floor_number not exists in building      │
│ - Return FLOOR_ALREADY_EXISTS if duplicate       │
└──────┬───────────────────────────────────────────┘
       │
       ├─ Duplicate found? ──→ 400 FLOOR_ALREADY_EXISTS
       │
       └─ No duplicate
              │
              ▼
         ┌──────────────────────────────────────────┐
         │ FloorManagementService.createFloor()     │
         │ - Insert floor with building_id          │
         │ - created_by = logged-in user            │
         └──────────────────────────────────────────┘
              │
              ▼
         ┌──────────────────────────────────────────┐
         │ AuditService.logFloorCreation()          │
         │ - Record who created floor               │
         │ - Record new_value                       │
         └──────────────────────────────────────────┘
              │
              ▼
         ┌──────────────────────────────────────────┐
         │ Return 201 with floor data               │
         │ {floorId, floorNumber, buildingId, ...}  │
         └──────────────────────────────────────────┘
```

### 3.4 Management User Lists Rooms with Search & Filter

```
┌─────────────┐
│ Management  │
│ user        │
│ searches    │
│ rooms       │
│ (keyword,   │
│  floor,     │
│  status)    │
└──────┬──────┘
       │ GET /api/v1/bql/rooms?keyword=A1&floorId=10&status=OCCUPIED&page=1&size=20
       ▼
┌──────────────────────────────────────────────────┐
│ Controller.listRooms()                           │
│ - Check MANAGEMENT role                          │
│ - Validate pagination params                     │
│ - Extract filters                                │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ BuildingScopeEnforcementService                  │
│ .verifyBuildingAccess()                          │
│ - Get assigned building_id                       │
│ - If floorId provided: verify belongs to building│
└──────┬───────────────────────────────────────────┘
       │
       ├─ FloorId from different building? ──→ 403 ACCESS_DENIED_BUILDING
       │
       └─ Scope verified
              │
              ▼
         ┌──────────────────────────────────────────┐
         │ RoomManagementService.searchRooms()      │
         │ - Filter: WHERE building_id = assigned   │
         │ - Filter: WHERE floor_id = ? (if provided)
         │ - Filter: WHERE status = ? (if provided)│
         │ - Search: room_code LIKE keyword        │
         │ - Pagination & sorting                   │
         └──────────────────────────────────────────┘
              │
              ▼
         ┌──────────────────────────────────────────┐
         │ Return 200 with paginated room list      │
         │ {items, pagination}                      │
         └──────────────────────────────────────────┘
```

### 3.5 Management User Updates Room in Assigned Building

```
┌─────────────┐
│ Management  │
│ user        │
│ updates     │
│ room info   │
└──────┬──────┘
       │ PUT /api/v1/bql/rooms/{roomId}
       │ {roomCode, roomType, area, status, floorId}
       ▼
┌──────────────────────────────────────────────────┐
│ Controller.updateRoom()                          │
│ - Check MANAGEMENT role                          │
│ - Validate request body                          │
└──────┬───────────────────────────────────────────┘
       │
       ▼
┌──────────────────────────────────────────────────┐
│ RoomManagementService.getRoomById()              │
│ - Fetch existing room                            │
│ - Verify belongs to assigned building            │
└──────┬───────────────────────────────────────────┘
       │
       ├─ Room from different building? ──→ 403 ACCESS_DENIED_BUILDING
       │
       └─ Room belongs to building
              │
              ▼
         ┌──────────────────────────────────────────┐
         │ BuildingScopeEnforcementService          │
         │ .verifyFloorBelongsToBuilding()          │
         │ - If floor_id changed: verify new floor  │
         │   belongs to same assigned building      │
         └──────────────────────────────────────────┘
              │
              ├─ Floor from different building? ──→ 403 ACCESS_DENIED_BUILDING
              │
              └─ Floor in same building
                     │
                     ▼
                ┌──────────────────────────────────┐
                │ BuildingDataValidationService    │
                │ .validateRoomCode()              │
                │ - Check new room_code not exists │
                │   in building (excluding self)   │
                └──────────────────────────────────┘
                     │
                     ├─ Code exists? ──→ 400 ROOM_ALREADY_EXISTS
                     │
                     └─ Code unique
                            │
                            ▼
                       ┌──────────────────────────────┐
                       │ RoomManagementService.update │
                       │ - Update room data           │
                       │ - updated_by = logged-in     │
                       └──────────────────────────────┘
                            │
                            ▼
                       ┌──────────────────────────────┐
                       │ AuditService.logRoomUpdate() │
                       │ - Record changes              │
                       └──────────────────────────────┘
                            │
                            ▼
                       ┌──────────────────────────────┐
                       │ Return 200 with room data    │
                       └──────────────────────────────┘
```

---

## 4. API Design & Response Structure

### 4.1 Get Assigned Building Response

```json
{
  "success": true,
  "data": {
    "buildingId": "B001",
    "buildingCode": "A",
    "buildingName": "Building A",
    "address": "ABC Urban Area",
    "floorCount": 10,
    "roomCount": 120
  }
}
```

### 4.2 List Floors Response

```json
{
  "success": true,
  "data": [
    {
      "floorId": 1,
      "floorNumber": 1,
      "buildingId": "B001",
      "buildingName": "Building A",
      "roomCount": 8
    }
  ]
}
```

### 4.3 List Rooms Response (with pagination)

```json
{
  "success": true,
  "data": [
    {
      "roomId": 1001,
      "roomCode": "A1001",
      "roomType": "Apartment",
      "area": 75.5,
      "status": "OCCUPIED",
      "floorId": 10,
      "floorNumber": 10,
      "buildingId": "B001",
      "buildingName": "Building A"
    }
  ],
  "pagination": {
    "page": 1,
    "size": 20,
    "totalItems": 100,
    "totalPages": 5
  }
}
```

### 4.4 API Endpoints Summary

| Method | Endpoint | Purpose | Auth | Role |
|--------|----------|---------|------|------|
| GET | /api/v1/bql/my-building | Get assigned building | Required | MANAGEMENT |
| GET | /api/v1/bql/floors | List all floors | Required | MANAGEMENT |
| GET | /api/v1/bql/floors/{floorId} | Floor detail | Required | MANAGEMENT |
| POST | /api/v1/bql/floors | Create floor | Required | MANAGEMENT |
| PUT | /api/v1/bql/floors/{floorId} | Update floor | Required | MANAGEMENT |
| GET | /api/v1/bql/rooms | List rooms (search/filter) | Required | MANAGEMENT |
| GET | /api/v1/bql/rooms/{roomId} | Room detail | Required | MANAGEMENT |
| POST | /api/v1/bql/rooms | Create room | Required | MANAGEMENT |
| PUT | /api/v1/bql/rooms/{roomId} | Update room | Required | MANAGEMENT |

---

## 5. Risk Assessment

### 5.1 High-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Cross-Building Access** | High | Critical | - Always retrieve assigned building from user session/token<br/>- Never trust buildingId from frontend<br/>- Verify every floor/room belongs to assigned building<br/>- Unit tests for scope verification |
| **Duplicate Floor Numbers** | Medium | High | - Check existing floors before creation<br/>- Enforce UNIQUE constraint at database level<br/>- Return FLOOR_ALREADY_EXISTS error<br/>- Test edge cases |
| **Duplicate Room Codes** | Medium | High | - Check room_code within same building<br/>- Enforce UNIQUE constraint at database level<br/>- Test with similar codes (A1001 vs A1002) |
| **Floor Reassignment Attacks** | Medium | High | - When updating room floor, verify new floor in assigned building<br/>- Prevent moving rooms to other buildings<br/>- Test floor verification logic |

### 5.2 Medium-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Unassigned Building Access** | Low | Medium | - Check assigned_building_id not NULL<br/>- Return BQL_NOT_ASSIGNED_BUILDING if missing<br/>- Test with unassigned user |
| **Complex Search Queries** | Medium | Medium | - Index on building_id, floor_id, room_code<br/>- Test with 10,000+ rooms<br/>- Pagination enforced |
| **Authorization Bypass** | Low | High | - Check MANAGEMENT role on every endpoint<br/>- Verify 403 for unauthorized roles<br/>- Test with ADMIN, GUARD roles |

### 5.3 Low-Risk Areas

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Missing Data** | Low | Low | - Verify floor/room exists before actions<br/>- Return 404 if not found |
| **Invalid Pagination** | Low | Low | - Validate page/size params<br/>- Default to safe values |
| **Audit Log Gaps** | Low | Medium | - Log all create/update operations<br/>- Test audit entries created |

---

## 6. Implementation Strategy

### 6.1 Development Phases

**Phase 1: Foundation & Authorization**
- Core classes and DTOs
- Authorization service
- Scope enforcement service
- Existing table review

**Phase 2: Building Operations**
- Building service
- Building repository queries
- Get assigned building endpoint

**Phase 3: Floor Operations**
- Floor service
- Floor repository
- List, get detail, create, update endpoints
- Floor validation

**Phase 4: Room Operations**
- Room service
- Room repository with search
- List with search/filter, get detail, create, update endpoints
- Room validation

**Phase 5: Audit & Logging**
- Audit service
- Log all operations

**Phase 6: Testing**
- Unit tests
- Integration tests
- E2E tests

---

## 7. Security & Performance

### 7.1 Security
- Authorization enforced on all endpoints (MANAGEMENT only)
- Building scope verified from user session (not frontend)
- Prevents cross-building access
- Unique constraints on business keys (floor number, room code)
- Audit logging for all operations
- Rate limiting (100 req/min per user)

### 7.2 Performance
- Response time ≤ 500ms p95
- Database indexes on search/filter fields
- Pagination support (default 20, max 100)
- Query optimization

---

## 8. Success Criteria

✅ Management user can only view assigned building  
✅ Management user can only access floors in assigned building  
✅ Management user can only access rooms in assigned building  
✅ Cross-building access prevented with ACCESS_DENIED_BUILDING error  
✅ Unassigned building returns BQL_NOT_ASSIGNED_BUILDING error  
✅ Floor number uniqueness enforced per building  
✅ Room code uniqueness enforced per building  
✅ Search/filter/pagination working for rooms  
✅ All endpoints respond within 500ms  
✅ 80%+ test coverage  
✅ Audit logging for create/update operations  

---

## 9. Assumptions

1. Building, Floor, Room, Staff tables already exist
2. Staff.assigned_building_id links management user to building
3. Authentication provides logged-in user context
4. Only MANAGEMENT role accesses these endpoints
5. One management user = one assigned building (no multi-building)
6. Admin cannot access these BQL endpoints (separate endpoints exist)
7. Floor/Room status field exists and contains valid values
8. Audit log table exists for tracking
9. No soft delete for floors/rooms in this phase
10. No delete operations for management users in this phase
