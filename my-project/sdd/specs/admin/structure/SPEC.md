# Feature: Building, Floor, and Room Structure Management

**Status:** Draft  
**Author:** [Name]  
**Priority:** High  

---

## 1. Business Context

The apartment management system needs to maintain the physical structure of the entire residential complex, including Buildings, Floors, and Rooms/Apartments. This is foundational data that allows other functions such as resident management, apartment owner management, service fee management, parking management, and support request management to operate correctly.

Centralized management of the building structure helps the Building Management Board easily monitor, operate, and expand the system when new buildings or apartment areas are added.

This feature allows the Admin to perform full CRUD operations on Buildings, Floors, and Rooms/Apartments, including creating new records, viewing lists/details, updating information, and deleting data when no related constraints exist. CRUD control ensures that building structure data remains accurate, consistent, and maintains integrity when used by other modules.

---

## 2. User Stories

### Story 1 - Create

As an Admin, I want to create Buildings, Floors, and Rooms so that the system can accurately store the operational structure of the apartment complex.

### Story 2 - Read

As an Admin, I want to view the list and details of Buildings, Floors, and Rooms so that I can monitor the entire physical structure of the apartment complex.

### Story 3 - Update

As an Admin, I want to update information about a Building, Floor, or Room so that the data always reflects the actual current status.

### Story 4 - Delete

As an Admin, I want to delete a Building, Floor, or Room when no related data has been generated so that the system does not retain unused data.

### Story 5 - Edge Case

As an Admin, when a Floor or Room already has related data, I want the system to prevent deletion so that data integrity is maintained.

### Story 6 - Edge Case

As an Admin, when creating a new Floor or Room, I want the system to verify that the parent data exists before allowing the record to be saved.

---

## 3. Acceptance Criteria

## Building Management

### Create

**WHEN** Admin creates a new Building with valid data  
**THE SYSTEM SHALL** create a new Building and save it to the database.

**WHEN** Admin enters a Building code that already exists  
**THE SYSTEM SHALL** reject the request and return the error `DUPLICATE_BUILDING_CODE`.

**WHEN** Admin creates a Building but does not provide the Building code or Building name  
**THE SYSTEM SHALL** reject the request and return the error `REQUIRED_FIELD_MISSING`.

### Read

**WHEN** Admin views the Building list  
**THE SYSTEM SHALL** display the Building list including Building code, Building name, address, number of Floors, created date, and updated date.

**WHEN** Admin views the details of a Building  
**THE SYSTEM SHALL** display the Building information and the list of Floors belonging to that Building.

**WHEN** Admin searches by Building name or Building code  
**THE SYSTEM SHALL** return a list of matching Buildings.

### Update

**WHEN** Admin updates Building information  
**THE SYSTEM SHALL** save the changes and record the updated time.

**WHEN** Admin updates the Building code to a code that already exists  
**THE SYSTEM SHALL** reject the request and return the error `DUPLICATE_BUILDING_CODE`.

### Delete

**WHILE** a Building contains at least one Floor  
**THE SYSTEM SHALL** not allow the Building to be deleted.

**WHEN** Admin deletes a Building that has no Floors  
**THE SYSTEM SHALL** allow the Building to be deleted.

**WHEN** Admin deletes a Building that is referenced by another module  
**THE SYSTEM SHALL** reject the request and return the error `BUILDING_IN_USE`.

---

## Floor Management

### Create

**WHEN** Admin creates a new Floor under a valid Building  
**THE SYSTEM SHALL** create the Floor and link it to the corresponding Building.

**WHEN** Admin creates a Floor for a Building that does not exist  
**THE SYSTEM SHALL** return the error `BUILDING_NOT_FOUND`.

**WHEN** Admin creates a Floor with a floor number that already exists in the same Building  
**THE SYSTEM SHALL** return the error `DUPLICATE_FLOOR_NUMBER`.

**WHEN** Admin creates a Floor but does not provide the Building ID or floor number  
**THE SYSTEM SHALL** reject the request and return the error `REQUIRED_FIELD_MISSING`.

### Read

**WHEN** Admin views the list of Floors by Building  
**THE SYSTEM SHALL** display the list of Floors belonging to the selected Building.

**WHEN** Admin views Floor details  
**THE SYSTEM SHALL** display the Floor ID, floor number, related Building, number of Rooms, created date, and updated date.

### Update

**WHEN** Admin updates Floor information  
**THE SYSTEM SHALL** save the changes and record the updated time.

**WHEN** Admin updates the floor number to a number that already exists in the same Building  
**THE SYSTEM SHALL** return the error `DUPLICATE_FLOOR_NUMBER`.

### Delete

**WHEN** Admin deletes a Floor that has no Rooms  
**THE SYSTEM SHALL** allow the Floor to be deleted.

**WHILE** a Floor contains at least one Room  
**THE SYSTEM SHALL** not allow the Floor to be deleted.

**WHEN** Admin deletes a Floor that is referenced by another module  
**THE SYSTEM SHALL** reject the request and return the error `FLOOR_IN_USE`.

---

## Room Management

### Create

**WHEN** Admin creates a new Room under a valid Floor  
**THE SYSTEM SHALL** create the Room and link it to the corresponding Floor.

**WHEN** Admin creates a Room for a Floor that does not exist  
**THE SYSTEM SHALL** return the error `FLOOR_NOT_FOUND`.

**WHEN** Admin creates a Room with a duplicate Room code  
**THE SYSTEM SHALL** return the error `DUPLICATE_ROOM_CODE`.

**WHEN** Admin creates a Room with an area less than or equal to 0  
**THE SYSTEM SHALL** return the error `INVALID_ROOM_AREA`.

**WHEN** Admin creates a Room but does not provide the Room code, Room type, area, or status  
**THE SYSTEM SHALL** reject the request and return the error `REQUIRED_FIELD_MISSING`.

### Read

**WHEN** Admin views Room information  
**THE SYSTEM SHALL** display the Room code, Room type, area, status, Building, and Floor.

**WHEN** Admin searches by Room code  
**THE SYSTEM SHALL** return the corresponding Room information.

**WHEN** Admin filters the Room list by Building, Floor, Room type, or status  
**THE SYSTEM SHALL** return a list of Rooms matching the filter conditions.

### Update

**WHEN** Admin updates Room information  
**THE SYSTEM SHALL** save the changes and record the updated time.

**WHEN** Admin updates the Room status  
**THE SYSTEM SHALL** save the new status.

**WHEN** Admin updates the Room code to a code that already exists  
**THE SYSTEM SHALL** reject the request and return the error `DUPLICATE_ROOM_CODE`.

**WHEN** Admin updates the Room area to a value less than or equal to 0  
**THE SYSTEM SHALL** reject the request and return the error `INVALID_ROOM_AREA`.

### Delete

**WHILE** a Room is linked to residents or an owner  
**THE SYSTEM SHALL** not allow the Room to be deleted.

**WHEN** Admin deletes a Room that has no residents, owner, or related data  
**THE SYSTEM SHALL** allow the Room to be deleted.

**WHEN** Admin deletes a Room that is referenced by another module such as service fees, parking, support requests, or residence history  
**THE SYSTEM SHALL** reject the request and return the error `ROOM_IN_USE`.

---

## 4. API Contract

## Create Building

**Endpoint:**

```http
POST /api/v1/buildings
```

**Request:**

```json
{
  "buildingCode": "A",
  "buildingName": "Building A",
  "address": "ABC Urban Area"
}
```

**Response 201:**

```json
{
  "success": true,
  "data": {
    "id": 1,
    "buildingCode": "A",
    "buildingName": "Building A"
  }
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "DUPLICATE_BUILDING_CODE",
    "message": "Building code already exists"
  }
}
```

---

## View Building List

**Endpoint:**

```http
GET /api/v1/buildings?page=1&size=20&keyword=A
```

**Response 200:**

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "buildingCode": "A",
      "buildingName": "Building A",
      "address": "ABC Urban Area",
      "floorCount": 10
    }
  ]
}
```

---

## Update Building

**Endpoint:**

```http
PUT /api/v1/buildings/{id}
```

**Request:**

```json
{
  "buildingName": "Building A1",
  "address": "ABC Urban Area - Zone 1"
}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 1,
    "buildingCode": "A",
    "buildingName": "Building A1",
    "address": "ABC Urban Area - Zone 1"
  }
}
```

---

## Delete Building

**Endpoint:**

```http
DELETE /api/v1/buildings/{id}
```

**Response 200:**

```json
{
  "success": true,
  "message": "Building deleted successfully"
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "BUILDING_IN_USE",
    "message": "Building cannot be deleted because it contains floors or related data"
  }
}
```

---

## Create Floor

**Endpoint:**

```http
POST /api/v1/floors
```

**Request:**

```json
{
  "buildingId": 1,
  "floorNumber": 10
}
```

**Response 201:**

```json
{
  "success": true,
  "data": {
    "id": 10,
    "buildingId": 1,
    "floorNumber": 10
  }
}
```

---

## View Floor List By Building

**Endpoint:**

```http
GET /api/v1/buildings/{buildingId}/floors
```

**Response 200:**

```json
{
  "success": true,
  "data": [
    {
      "id": 10,
      "buildingId": 1,
      "floorNumber": 10,
      "roomCount": 8
    }
  ]
}
```

---

## Update Floor

**Endpoint:**

```http
PUT /api/v1/floors/{id}
```

**Request:**

```json
{
  "floorNumber": 11
}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 10,
    "buildingId": 1,
    "floorNumber": 11
  }
}
```

---

## Delete Floor

**Endpoint:**

```http
DELETE /api/v1/floors/{id}
```

**Response 200:**

```json
{
  "success": true,
  "message": "Floor deleted successfully"
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "FLOOR_IN_USE",
    "message": "Floor cannot be deleted because it contains rooms or related data"
  }
}
```

---

## Create Room

**Endpoint:**

```http
POST /api/v1/rooms
```

**Request:**

```json
{
  "floorId": 10,
  "roomCode": "A1001",
  "roomType": "Apartment",
  "area": 75.5,
  "status": "AVAILABLE"
}
```

**Response 201:**

```json
{
  "success": true,
  "data": {
    "id": 1001,
    "floorId": 10,
    "roomCode": "A1001",
    "roomType": "Apartment",
    "area": 75.5,
    "status": "AVAILABLE"
  }
}
```

---

## View Room List

**Endpoint:**

```http
GET /api/v1/rooms?page=1&size=20&buildingId=1&floorId=10&status=AVAILABLE
```

**Response 200:**

```json
{
  "success": true,
  "data": [
    {
      "id": 1001,
      "roomCode": "A1001",
      "roomType": "Apartment",
      "area": 75.5,
      "status": "AVAILABLE",
      "buildingName": "Building A",
      "floorNumber": 10
    }
  ]
}
```

---

## View Room Details

**Endpoint:**

```http
GET /api/v1/rooms/{id}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 1001,
    "roomCode": "A1001",
    "roomType": "Apartment",
    "area": 75.5,
    "status": "AVAILABLE",
    "buildingName": "Building A",
    "floorNumber": 10
  }
}
```

---

## Update Room

**Endpoint:**

```http
PUT /api/v1/rooms/{id}
```

**Request:**

```json
{
  "roomCode": "A1001",
  "roomType": "Apartment",
  "area": 80.0,
  "status": "OCCUPIED"
}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 1001,
    "roomCode": "A1001",
    "roomType": "Apartment",
    "area": 80.0,
    "status": "OCCUPIED"
  }
}
```

---

## Delete Room

**Endpoint:**

```http
DELETE /api/v1/rooms/{id}
```

**Response 200:**

```json
{
  "success": true,
  "message": "Room deleted successfully"
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "ROOM_IN_USE",
    "message": "Room cannot be deleted because it has residents, owner or related data"
  }
}
```

---

## Unauthorized Response

**Response 401:**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

## 5. Technical Constraints

- Max response time: 500ms p95.
- Rate limit: 100 requests/minute/user.
- Building code must be unique across the entire system.
- Floor number must be unique within the same Building.
- Room code must be unique across the entire system.
- Room area must be greater than 0.
- Room area must be stored with a maximum of 2 decimal places.
- Data referenced by another module must not be deleted.
- Pagination must be supported when the list exceeds 100 records.
- All CRUD operations must be recorded in the Audit Log.
- Only Admin is allowed to create, update, and delete Buildings, Floors, and Rooms.
- When deleting data, the system must check constraints before performing deletion.
- When updating data, the system must check for duplicate codes and data validity before saving.
- Read operations must support searching, filtering, and pagination to ensure performance with large datasets.

---

## 6. Out of Scope

- Synchronizing data with an ERP system.
- Managing service fees by Room.
- Moving Room data between Buildings.
- Managing detailed resident information in a Room.
- Managing detailed owner information of a Room.
- Managing Room sale or rental contracts.
- Managing parking by Room.
- Calculating revenue or debt by Room.
