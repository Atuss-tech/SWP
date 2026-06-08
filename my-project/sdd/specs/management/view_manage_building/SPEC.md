# Feature: Building Management Views and Manages Assigned Building Structure

**Status:** Draft
**Author:** [Name] | 
**Priority:** High

---

## 1. Business Context

This feature exists to limit the management scope of the Building Management user in the apartment management system. Each Building Management user is assigned by the Admin to manage exactly one fixed building, preventing them from viewing or performing actions on data from other buildings.

This feature directly supports the business goals of data security, clear permission control, and ensuring that each Building Management user is responsible only for the building assigned to them.

A Building Management user is allowed to view, add, and edit floor/room information only within the building assigned by the Admin. For example, if a Building Management user is assigned to manage Building A, they can only add or edit floors/rooms belonging to Building A and are not allowed to perform actions on Building B or any other building.

---

## 2. User Stories

### Story 1: View Assigned Building

**As a** Building Management user,
**I want to** view the information of the building assigned to me by the Admin,
**So that** I know which building I am responsible for.

### Story 2: View Floor List

**As a** Building Management user,
**I want to** view the list of floors in the assigned building,
**So that** I can monitor the floor structure within my management scope.

### Story 3: View Room/Apartment List

**As a** Building Management user,
**I want to** view the list of rooms/apartments in the assigned building,
**So that** I can understand which rooms belong to the building I manage.

### Story 4: Add New Floor

**As a** Building Management user,
**I want to** add a new floor to the assigned building,
**So that** I can update the building structure when there are real-world changes.

### Story 5: Edit Floor

**As a** Building Management user,
**I want to** edit floor information within the assigned building,
**So that** I can keep floor data accurate.

### Story 6: Add New Room/Apartment

**As a** Building Management user,
**I want to** add a new room/apartment to the assigned building,
**So that** I can fully manage the list of rooms belonging to my building.

### Story 7: Edit Room/Apartment

**As a** Building Management user,
**I want to** edit room/apartment information within the assigned building,
**So that** I can update room status and information accurately.

### Story 8: No Assigned Building

**As a** Building Management user,
**When** I have not been assigned to any building by the Admin,
**I want** the system to show an error message,
**So that** I know I do not have permission to access building data.

### Story 9: Access Data from Another Building

**As a** Building Management user,
**When** I attempt to access a floor or room belonging to another building,
**I want** the system to deny access,
**So that** data from other buildings remains secure.

### Story 10: Modify Data from Another Building

**As a** Building Management user,
**When** I attempt to add or edit floors/rooms belonging to another building,
**I want** the system to deny the action,
**So that** I can only manage data within the scope of my assigned building.

---

## 3. Acceptance Criteria

### 3.1 View Assigned Building

```gherkin
WHEN a Building Management user logs in successfully and has been assigned to one building
THE SYSTEM SHALL display the assigned building information including buildingId, buildingCode, buildingName, address, floorCount, and roomCount.
```

```gherkin
WHEN a Building Management user has not been assigned to any building
THE SYSTEM SHALL return HTTP 403 with error code BQL_NOT_ASSIGNED_BUILDING.
```

```gherkin
WHILE the user is a Building Management user
THE SYSTEM SHALL only allow the user to view data belonging to the assigned building.
```

---

### 3.2 View Floor List

```gherkin
WHEN a Building Management user requests to view the floor list
THE SYSTEM SHALL return the list of floors belonging to the building assigned to that user.
```

```gherkin
WHEN a Building Management user views the details of a floor belonging to the assigned building
THE SYSTEM SHALL return floor information including floorId, floorNumber, buildingId, buildingName, and roomCount.
```

```gherkin
WHEN a Building Management user attempts to view a floor belonging to another building
THE SYSTEM SHALL return HTTP 403 with error code ACCESS_DENIED_BUILDING.
```

---

### 3.3 Add New Floor

```gherkin
WHEN a Building Management user creates a new floor with valid data
THE SYSTEM SHALL create the new floor under the building assigned to that user.
```

```gherkin
WHEN a Building Management user creates a new floor
THE SYSTEM SHALL not require the frontend to send buildingId.
```

```gherkin
WHILE the user is a Building Management user
THE SYSTEM SHALL automatically determine buildingId from the logged-in Building Management user account.
```

```gherkin
WHEN a Building Management user attempts to send a buildingId different from the assigned building
THE SYSTEM SHALL ignore the buildingId sent from the frontend or return HTTP 403 with error code ACCESS_DENIED_BUILDING.
```

```gherkin
WHEN a Building Management user creates a floor with a floorNumber that already exists in the assigned building
THE SYSTEM SHALL return HTTP 400 with error code FLOOR_ALREADY_EXISTS.
```

---

### 3.4 Edit Floor

```gherkin
WHEN a Building Management user edits a floor belonging to the assigned building with valid data
THE SYSTEM SHALL update the floor information successfully.
```

```gherkin
WHEN a Building Management user attempts to edit a floor belonging to another building
THE SYSTEM SHALL return HTTP 403 with error code ACCESS_DENIED_BUILDING.
```

```gherkin
WHEN a Building Management user edits a floorNumber that duplicates another floor in the same building
THE SYSTEM SHALL return HTTP 400 with error code FLOOR_ALREADY_EXISTS.
```

---

### 3.5 View Room List

```gherkin
WHEN a Building Management user requests to view the room list with valid data
THE SYSTEM SHALL return the list of rooms belonging to the assigned building AND support pagination.
```

```gherkin
WHEN a Building Management user filters rooms by floor
THE SYSTEM SHALL only return rooms belonging to floors within the assigned building.
```

```gherkin
WHEN a Building Management user searches rooms by room code
THE SYSTEM SHALL only search within the scope of the assigned building.
```

```gherkin
WHEN a Building Management user views the details of a room belonging to the assigned building
THE SYSTEM SHALL return room information including roomId, roomCode, roomType, area, status, floorId, floorNumber, buildingId, and buildingName.
```

```gherkin
WHEN a Building Management user attempts to view a room belonging to another building
THE SYSTEM SHALL return HTTP 403 with error code ACCESS_DENIED_BUILDING.
```

---

### 3.6 Add New Room

```gherkin
WHEN a Building Management user creates a new room with valid data
THE SYSTEM SHALL create the new room under the assigned building.
```

```gherkin
WHEN a Building Management user creates a new room
THE SYSTEM SHALL not require the frontend to send buildingId.
```

```gherkin
WHEN a Building Management user selects floorId to create a room
THE SYSTEM SHALL verify that the floorId belongs to the assigned building.
```

```gherkin
WHEN a Building Management user attempts to create a room under a floorId belonging to another building
THE SYSTEM SHALL return HTTP 403 with error code ACCESS_DENIED_BUILDING.
```

```gherkin
WHEN a Building Management user creates a room with a roomCode that already exists in the assigned building
THE SYSTEM SHALL return HTTP 400 with error code ROOM_ALREADY_EXISTS.
```

---

### 3.7 Edit Room

```gherkin
WHEN a Building Management user edits a room belonging to the assigned building with valid data
THE SYSTEM SHALL update the room information successfully.
```

```gherkin
WHEN a Building Management user attempts to edit a room belonging to another building
THE SYSTEM SHALL return HTTP 403 with error code ACCESS_DENIED_BUILDING.
```

```gherkin
WHEN a Building Management user moves a room to another floorId
THE SYSTEM SHALL verify that the new floorId belongs to the same assigned building.
```

```gherkin
WHEN a Building Management user attempts to move a room to a floor belonging to another building
THE SYSTEM SHALL return HTTP 403 with error code ACCESS_DENIED_BUILDING.
```

---

### 3.8 Building Management Permission Limits

```gherkin
WHILE the user is a Building Management user
THE SYSTEM SHALL not allow the user to create a new Building.
```

```gherkin
WHILE the user is a Building Management user
THE SYSTEM SHALL not allow the user to update a Building.
```

```gherkin
WHILE the user is a Building Management user
THE SYSTEM SHALL not allow the user to delete a Building.
```

```gherkin
WHEN a Building Management user sends a request to create, update, or delete a Building
THE SYSTEM SHALL return HTTP 403 with error code PERMISSION_DENIED.
```

```gherkin
WHILE the user is a Building Management user
THE SYSTEM SHALL only allow the user to create or edit Floors/Rooms within the assigned building.
```

```gherkin
WHEN a Building Management user sends a request to create or edit Floors/Rooms belonging to another building
THE SYSTEM SHALL return HTTP 403 with error code ACCESS_DENIED_BUILDING.
```

---

## 4. API Contract

### 4.1 Get Assigned Building

```http
GET /api/v1/bql/my-building
```

**Request**

No need to send `buildingId`.
The system automatically determines the building from the logged-in Building Management user account.

**Response 200**

```json
{
  "success": true,
  "data": {
    "buildingId": 1,
    "buildingCode": "A",
    "buildingName": "Building A",
    "address": "ABC Urban Area",
    "floorCount": 10,
    "roomCount": 120
  }
}
```

**Response 403**

```json
{
  "success": false,
  "error": {
    "code": "BQL_NOT_ASSIGNED_BUILDING",
    "message": "This Building Management user has not been assigned to any building"
  }
}
```

**Response 401**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

### 4.2 Get Floor List

```http
GET /api/v1/bql/floors
```

**Request**

No need to send `buildingId`.

**Response 200**

```json
{
  "success": true,
  "data": [
    {
      "floorId": 1,
      "floorNumber": 1,
      "buildingId": 1,
      "buildingName": "Building A",
      "roomCount": 8
    },
    {
      "floorId": 2,
      "floorNumber": 2,
      "buildingId": 1,
      "buildingName": "Building A",
      "roomCount": 8
    }
  ]
}
```

**Response 403**

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_BUILDING",
    "message": "You do not have permission to access this building"
  }
}
```

**Response 401**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

### 4.3 Get Floor Detail

```http
GET /api/v1/bql/floors/{floorId}
```

**Request**

```json
{
  "floorId": "number required"
}
```

**Response 200**

```json
{
  "success": true,
  "data": {
    "floorId": 10,
    "floorNumber": 10,
    "buildingId": 1,
    "buildingName": "Building A",
    "roomCount": 8
  }
}
```

**Response 403**

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_BUILDING",
    "message": "You do not have permission to access this floor"
  }
}
```

**Response 401**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

### 4.4 Create Floor

```http
POST /api/v1/bql/floors
```

**Request**

```json
{
  "floorNumber": 11
}
```

**Response 201**

```json
{
  "success": true,
  "data": {
    "floorId": 11,
    "floorNumber": 11,
    "buildingId": 1,
    "buildingName": "Building A",
    "roomCount": 0
  }
}
```

**Response 400**

```json
{
  "success": false,
  "error": {
    "code": "FLOOR_ALREADY_EXISTS",
    "message": "This floor already exists in the assigned building"
  }
}
```

**Response 403**

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_BUILDING",
    "message": "You do not have permission to create a floor in this building"
  }
}
```

**Response 401**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

### 4.5 Update Floor

```http
PUT /api/v1/bql/floors/{floorId}
```

**Request**

```json
{
  "floorId": "number required",
  "floorNumber": 12
}
```

**Response 200**

```json
{
  "success": true,
  "data": {
    "floorId": 11,
    "floorNumber": 12,
    "buildingId": 1,
    "buildingName": "Building A",
    "roomCount": 0
  }
}
```

**Response 400**

```json
{
  "success": false,
  "error": {
    "code": "FLOOR_ALREADY_EXISTS",
    "message": "This floor already exists in the assigned building"
  }
}
```

**Response 403**

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_BUILDING",
    "message": "You do not have permission to update this floor"
  }
}
```

**Response 401**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

### 4.6 Get Room List

```http
GET /api/v1/bql/rooms?page=1&size=20&floorId=10&status=OCCUPIED&keyword=A1001
```

**Request**

```json
{
  "page": "number optional",
  "size": "number optional",
  "floorId": "number optional",
  "status": "string optional",
  "keyword": "string optional"
}
```

**Response 200**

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
      "buildingId": 1,
      "buildingName": "Building A"
    }
  ],
  "pagination": {
    "page": 1,
    "size": 20,
    "totalItems": 1,
    "totalPages": 1
  }
}
```

**Response 400**

```json
{
  "success": false,
  "error": {
    "code": "INVALID_FILTER_VALUE",
    "message": "Invalid filter value"
  }
}
```

**Response 403**

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_BUILDING",
    "message": "You do not have permission to access rooms in this building"
  }
}
```

**Response 401**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

### 4.7 Get Room Detail

```http
GET /api/v1/bql/rooms/{roomId}
```

**Request**

```json
{
  "roomId": "number required"
}
```

**Response 200**

```json
{
  "success": true,
  "data": {
    "roomId": 1001,
    "roomCode": "A1001",
    "roomType": "Apartment",
    "area": 75.5,
    "status": "OCCUPIED",
    "floorId": 10,
    "floorNumber": 10,
    "buildingId": 1,
    "buildingName": "Building A"
  }
}
```

**Response 403**

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_BUILDING",
    "message": "You do not have permission to access this room"
  }
}
```

**Response 401**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

### 4.8 Create Room

```http
POST /api/v1/bql/rooms
```

**Request**

```json
{
  "roomCode": "A1101",
  "roomType": "Apartment",
  "area": 75.5,
  "status": "VACANT",
  "floorId": 11
}
```

**Response 201**

```json
{
  "success": true,
  "data": {
    "roomId": 1101,
    "roomCode": "A1101",
    "roomType": "Apartment",
    "area": 75.5,
    "status": "VACANT",
    "floorId": 11,
    "floorNumber": 11,
    "buildingId": 1,
    "buildingName": "Building A"
  }
}
```

**Response 400**

```json
{
  "success": false,
  "error": {
    "code": "ROOM_ALREADY_EXISTS",
    "message": "This room code already exists in the assigned building"
  }
}
```

**Response 403**

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_BUILDING",
    "message": "You do not have permission to create a room in this building"
  }
}
```

**Response 401**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

### 4.9 Update Room

```http
PUT /api/v1/bql/rooms/{roomId}
```

**Request**

```json
{
  "roomId": "number required",
  "roomCode": "A1101",
  "roomType": "Apartment",
  "area": 80,
  "status": "OCCUPIED",
  "floorId": 11
}
```

**Response 200**

```json
{
  "success": true,
  "data": {
    "roomId": 1101,
    "roomCode": "A1101",
    "roomType": "Apartment",
    "area": 80,
    "status": "OCCUPIED",
    "floorId": 11,
    "floorNumber": 11,
    "buildingId": 1,
    "buildingName": "Building A"
  }
}
```

**Response 400**

```json
{
  "success": false,
  "error": {
    "code": "INVALID_ROOM_DATA",
    "message": "Invalid room data"
  }
}
```

**Response 403**

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_BUILDING",
    "message": "You do not have permission to update this room"
  }
}
```

**Response 401**

```json
{
  "success": false,
  "message": "Unauthorized"
}
```

---

## 5. Technical Constraints

* Max response time: 500ms p95.
* Rate limit: 100 requests per minute per user.
* A Building Management user can only view data from one fixed building assigned by the Admin.
* A Building Management user can only add and edit Floors/Rooms belonging to the assigned building.
* A Building Management user is not allowed to create, update, or delete Buildings.
* A Building Management user is not allowed to perform actions on Floors/Rooms belonging to another building.
* APIs for Building Management users do not require the frontend to send `buildingId`.
* The backend must automatically determine `buildingId` from the logged-in Building Management user account.
* The backend must not trust any `buildingId` sent from the frontend for Building Management user accounts.
* Every request to view, add, or edit floors/rooms must verify whether the data belongs to the assigned building.
* If the data does not belong to the assigned building, the system must return HTTP 403.
* The room list must support search, filtering, and pagination.
* Unauthorized access or unauthorized actions must be recorded in the Audit Log.
* Add or edit actions on floors/rooms should be recorded in the Audit Log for data traceability.
* Building Management users are not allowed to send arbitrary `buildingId` values to create floors or rooms.
* When creating a room, `floorId` must belong to the building assigned to the Building Management user.
* When editing a room, if `floorId` is changed, the new `floorId` must also belong to the same assigned building.

---

## 6. Out of Scope

* Building Management users creating new Buildings.
* Building Management users updating Buildings.
* Building Management users deleting Buildings.
* Building Management users managing multiple Buildings.
* Assigning Building Management permissions by individual floor.
* Assigning Building Management permissions by individual room.
* Building Management users performing actions on floors/rooms belonging to another building.
* Building Management users deleting Floors or Rooms.
* Detailed resident management inside rooms.
* Service fee management by room.
* Parking management by room.
* Sales or rental contract management for rooms.
