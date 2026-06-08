# PLAN.md - Structure Management Implementation Design

**Status:** Proposed  
**Phase:** 2 - Design & Risk Assessment  
**Date:** June 4, 2026

---

## 1. High-Level Design Overview

### Architecture Pattern: Hierarchical CRUD with Data Integrity Constraints

The structure management feature implements a three-level hierarchical data model:
- **Building** (top level) → **Floor** (middle level) → **Room** (leaf level)

This design ensures:
- Natural representation of apartment complex structure
- Cascading relationships with integrity constraints
- Efficient querying at each level
- Clear ownership hierarchy

---

## 2. System Architecture

### 2.1 API Layer Design

```
├── Building APIs
│   ├── POST /api/admin/buildings                  (Create)
│   ├── GET /api/admin/buildings                   (List with pagination/search/filter)
│   ├── GET /api/admin/buildings/{buildingId}      (Read)
│   ├── PUT /api/admin/buildings/{buildingId}      (Update)
│   └── DELETE /api/admin/buildings/{buildingId}   (Delete with validation)
│
├── Floor APIs
│   ├── POST /api/admin/buildings/{buildingId}/floors
│   ├── GET /api/admin/buildings/{buildingId}/floors
│   ├── GET /api/admin/floors/{floorId}
│   ├── PUT /api/admin/floors/{floorId}
│   └── DELETE /api/admin/floors/{floorId}
│
└── Room APIs
    ├── POST /api/admin/floors/{floorId}/rooms
    ├── GET /api/admin/floors/{floorId}/rooms
    ├── GET /api/admin/rooms/{roomId}
    ├── PUT /api/admin/rooms/{roomId}
    └── DELETE /api/admin/rooms/{roomId}
```

### 2.2 Database Schema

```
TABLE buildings
├── id (UUID, PK)
├── code (VARCHAR, UNIQUE, NOT NULL)
├── name (VARCHAR, NOT NULL)
├── address (TEXT)
├── status (ENUM: active, inactive)
├── created_at (TIMESTAMP)
├── updated_at (TIMESTAMP)
└── created_by (FK to users)

TABLE floors
├── id (UUID, PK)
├── building_id (FK, NOT NULL)
├── number (INT, NOT NULL)
├── name (VARCHAR)
├── status (ENUM: active, inactive)
├── created_at (TIMESTAMP)
├── updated_at (TIMESTAMP)
└── UNIQUE(building_id, number)

TABLE rooms
├── id (UUID, PK)
├── floor_id (FK, NOT NULL)
├── code (VARCHAR, UNIQUE, NOT NULL)
├── name (VARCHAR)
├── area (DECIMAL(8,2), NOT NULL, > 0)
├── room_type (VARCHAR: apartment, commercial, etc.)
├── status (ENUM: available, occupied, maintenance)
├── created_at (TIMESTAMP)
├── updated_at (TIMESTAMP)
└── created_by (FK to users)

TABLE audit_logs
├── id (UUID, PK)
├── entity_type (VARCHAR: building, floor, room)
├── entity_id (UUID)
├── action (ENUM: create, update, delete)
├── changes (JSON: old_values, new_values)
├── actor_id (FK to users)
├── timestamp (TIMESTAMP)
└── ip_address (VARCHAR)
```

### 2.3 Data Flow Diagrams

#### Create Building Flow
```
Admin Request
    ↓
Input Validation (code, name required)
    ↓
Check Duplicate Code
    ├─ YES → Return DUPLICATE_BUILDING_CODE
    └─ NO ↓
Save to Database
    ↓
Create Audit Log Entry
    ↓
Return Success Response
```

#### Delete Building Flow
```
Admin Request (buildingId)
    ↓
Verify Building Exists
    ├─ NO → Return BUILDING_NOT_FOUND
    └─ YES ↓
Check Related Floors
    ├─ YES → Return BUILDING_IN_USE
    └─ NO ↓
Check Cross-Module References
    (residents, fees, parking, etc.)
    ├─ YES → Return BUILDING_IN_USE
    └─ NO ↓
Soft Delete or Archive Building
    ↓
Create Audit Log Entry
    ↓
Return Success Response
```

#### Hierarchical Validation on Create/Update
```
Create Room Request
    ↓
Validate Room Data (code, area, etc.)
    ↓
Verify Floor Exists
    ├─ NO → Return FLOOR_NOT_FOUND
    └─ YES ↓
Verify Building Exists
    ├─ NO → Return BUILDING_NOT_FOUND
    └─ YES ↓
Check Duplicate Room Code
    ├─ YES → Return DUPLICATE_ROOM_CODE
    └─ NO ↓
Save Room
    ↓
Return Success
```

---

## 3. Data Validation & Error Handling

### 3.1 Validation Rules

| Entity | Field | Rule | Error Code |
|--------|-------|------|-----------|
| Building | code | Unique, non-null, max 50 chars | DUPLICATE_BUILDING_CODE, REQUIRED_FIELD_MISSING |
| Building | name | Non-null, max 255 chars | REQUIRED_FIELD_MISSING |
| Floor | number | Unique per building, positive int | DUPLICATE_FLOOR_NUMBER |
| Room | code | Unique, non-null, max 50 chars | DUPLICATE_ROOM_CODE, REQUIRED_FIELD_MISSING |
| Room | area | > 0, max 2 decimals, numeric | INVALID_ROOM_AREA |

### 3.2 Error Response Format

```json
{
  "success": false,
  "errorCode": "DUPLICATE_BUILDING_CODE",
  "message": "Building code 'B001' already exists in the system",
  "statusCode": 409,
  "timestamp": "2026-06-04T10:30:00Z",
  "details": {
    "field": "code",
    "value": "B001",
    "constraint": "UNIQUE"
  }
}
```

---

## 4. Data Integrity & Constraints

### 4.1 Foreign Key Constraints
- Floor.building_id → Building.id (RESTRICT on delete)
- Room.floor_id → Floor.id (RESTRICT on delete)

### 4.2 Cross-Module Constraints
Before allowing deletion, check:
- **Room**: linked to Resident, ApartmentOwner, ServiceFee, Parking, SupportRequest, ResidenceHistory
- **Floor**: contains any Room (soft check via count)
- **Building**: contains any Floor (soft check via count)

### 4.3 Cascade Strategy

| Action | Behavior |
|--------|----------|
| Delete Building | PREVENT if Floors exist → return BUILDING_IN_USE |
| Delete Floor | PREVENT if Rooms exist → return FLOOR_IN_USE |
| Delete Room | PREVENT if cross-module references exist → return ROOM_IN_USE |
| Update Building/Floor | Allow, record in Audit Log |

---

## 5. Performance & Scalability Considerations

### 5.1 Database Indexing Strategy

```sql
-- Building
CREATE INDEX idx_buildings_code ON buildings(code);
CREATE INDEX idx_buildings_status ON buildings(status);

-- Floor
CREATE INDEX idx_floors_building_id ON floors(building_id);
CREATE INDEX idx_floors_building_number ON floors(building_id, number);

-- Room
CREATE INDEX idx_rooms_code ON rooms(code);
CREATE INDEX idx_rooms_floor_id ON rooms(floor_id);
CREATE INDEX idx_rooms_status ON rooms(status);

-- Audit Log
CREATE INDEX idx_audit_entity ON audit_logs(entity_type, entity_id);
CREATE INDEX idx_audit_timestamp ON audit_logs(timestamp);
```

### 5.2 Query Optimization

- Pagination with limit/offset (max 100 records per page)
- Use SELECT column_list instead of SELECT *
- Join optimization: fetch Building with Floors count, Floors with Rooms count
- Cache frequently accessed data (e.g., building code uniqueness check)

### 5.3 Rate Limiting

- 100 requests per minute per user (implementable via middleware)
- Burst allowance: 20 requests per 10 seconds

### 5.4 Response Time Target: P95 < 500ms

- List operations (paginated): < 150ms
- Single object CRUD: < 100ms
- Validation checks: < 50ms

---

## 6. Security Considerations

### 6.1 Authorization

- **Role Check**: Only ADMIN role can access these endpoints
- **Session Validation**: Verify valid session exists (no JWT)
- **Audit Trail**: Record user_id, timestamp, IP address for all operations

### 6.2 Input Validation

- Sanitize string inputs (prevent SQL injection, XSS)
- Validate numeric ranges (area > 0, floor number >= 0)
- Enforce field length limits
- UUID format validation for IDs

### 6.3 Data Protection

- Soft deletes recommended (add deleted_at timestamp)
- Never cascade hard delete to related entities
- Encrypt audit logs if containing sensitive data
- Log all delete attempts (successful and failed)

---

## 7. Risk Assessment

### 7.1 Technical Risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| **Data Integrity Loss** | Medium | High | Implement foreign key constraints, validation checks, and audit logs. Test cascade scenarios thoroughly. |
| **Performance Degradation** | Medium | Medium | Use proper indexing, implement pagination, monitor query performance with targets. |
| **Concurrent Updates** | Medium | Medium | Implement optimistic locking (version field), handle conflict detection, test race conditions. |
| **Duplicate Data** | Low | High | Add unique constraints at DB level, validate before insert, test edge cases. |

### 7.2 Business Risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| **Incorrect Building Structure** | Medium | High | Implement validation, user training, audit trail for tracking changes. |
| **Data Deletion Errors** | Medium | High | Soft delete pattern, admin confirmation on delete, audit trail. |
| **Cross-Module Data Inconsistency** | Medium | High | Implement referential integrity checks, coordinate API design with other modules. |

### 7.3 Operational Risks

| Risk | Likelihood | Impact | Mitigation |
|------|-----------|--------|-----------|
| **System Downtime during Migration** | Low | High | Plan migration during maintenance window, test rollback procedures. |
| **Audit Log Storage Growth** | High | Low | Implement log archival, set retention policies. |
| **Rate Limit Bypass** | Low | Medium | Test rate limiting implementation, monitor suspicious patterns. |

---

## 8. Integration Points

### 8.1 External Module Dependencies

- **Resident Management**: Depends on Room data (FK)
- **Apartment Owner Management**: Depends on Room data (FK)
- **Service Fee Management**: Depends on Room/Building data (FK)
- **Parking Management**: Depends on Building/Floor data (FK)
- **Support Request Management**: Depends on Room data (FK)
- **Residence History**: Depends on Room data (FK)

### 8.2 Integration Validation

- Ensure Room record exists before creating Resident
- Prevent Room deletion if Residents exist
- Coordinate with other modules' APIs for dependency checks

---

## 9. Implementation Phases

### Phase 2.1: API & Database Layer
- Design and implement REST APIs
- Create database schema with migrations
- Implement validation layer

### Phase 2.2: Business Logic Layer
- Implement CRUD operations with constraints
- Add audit logging
- Add error handling and response mapping

### Phase 2.3: Frontend Integration (If applicable)
- Design admin UI for structure management
- Implement search/filter/pagination UI
- Add confirmation dialogs for delete operations

---

## 10. Success Criteria

✓ All CRUD operations work correctly  
✓ Data integrity constraints enforced  
✓ No duplicate codes/numbers created  
✓ Delete operations properly validate cross-module references  
✓ P95 response time < 500ms  
✓ Audit logs capture all operations  
✓ Rate limiting prevents abuse  
✓ Error messages clear and actionable  
✓ System handles concurrent requests safely  

