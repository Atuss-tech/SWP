# Feature: Security Guard Views and Updates Resident Move-In/Move-Out Schedule Status

Status: Draft
Author: [Tên] | Reviewer: [Tên] | Date: [YYYY-MM-DD]
Priority: High

## 1. Business Context

This feature allows Security Guards to view resident move-in/move-out schedules assigned to their working shift by the Admin. It helps guards verify resident information, apartment location, move direction, and scheduled time before allowing goods to move in or out of the building.

This feature supports the business goal of improving building operation control, reducing unauthorized movement of goods, and ensuring that resident move-in/move-out activities are handled accurately according to the assigned security shift.

## 2. User Stories

### Story 1 (Happy Path)

As a Security Guard, I want to view the resident move-in/move-out schedules assigned to my shift so that I can know who is moving goods, from which building, floor, and apartment, and at what time.

### Story 2 (Edge Case)

As a Security Guard, when a move-in/move-out schedule is not assigned to my shift, I want the system to prevent me from viewing or updating it so that resident information and operation control remain secure.

### Story 3 (Update Status)

As a Security Guard, I want to update the status of a resident move-in/move-out schedule so that Admin and building management can track whether the move activity is pending, in progress, completed, or rejected.

## 3. Acceptance Criteria (EARS)

### View Assigned Move Schedule List

WHEN the Security Guard logs in and opens the “Assigned Move Schedule” screen
THE SYSTEM SHALL display only move-in/move-out schedules assigned to the Security Guard’s current or assigned shift.

WHEN the system displays the move schedule list
THE SYSTEM SHALL show schedule information including resident name, phone number, building, floor, apartment number, move type, move date, time slot, and current status.

WHEN the Security Guard selects a move schedule
THE SYSTEM SHALL display detailed information including resident name, resident phone number, building, floor, apartment number, move type, move date, start time, end time, item description, admin note, and current status.

### Update Move Schedule Status

WHEN the Security Guard updates a move schedule with a valid status
THE SYSTEM SHALL save the new status and return a successful response.

WHEN the Security Guard updates the status successfully
THE SYSTEM SHALL store the updated time and the Security Guard account that performed the update.

WHEN the Security Guard updates the move schedule status to `IN_PROGRESS`
THE SYSTEM SHALL mark the move activity as currently being handled.

WHEN the Security Guard updates the move schedule status to `COMPLETED`
THE SYSTEM SHALL mark the move activity as finished.

WHEN the Security Guard updates the move schedule status to `REJECTED`
THE SYSTEM SHALL require a rejection reason.

### Permission and Validation

WHILE the Security Guard is logged in
THE SYSTEM SHALL restrict the Security Guard from viewing move schedules that are not assigned to their shift.

WHILE the Security Guard is logged in
THE SYSTEM SHALL restrict the Security Guard from updating move schedules that are not assigned to their shift.

WHEN the Security Guard submits an invalid status
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_MOVE_STATUS`.

WHEN the Security Guard updates a schedule outside their assigned shift
THE SYSTEM SHALL return HTTP 403 with error code `SHIFT_ACCESS_DENIED`.

WHEN the requested move schedule does not exist
THE SYSTEM SHALL return HTTP 404 with error code `MOVE_SCHEDULE_NOT_FOUND`.

WHEN the Security Guard is not authenticated
THE SYSTEM SHALL return HTTP 401 with error code `UNAUTHORIZED`.

## 4. API Contract

### Endpoint 1: Get Assigned Move Schedules

Endpoint: `GET /api/v1/security/move-schedules/my-shift`

Description: Get the list of resident move-in/move-out schedules assigned to the logged-in Security Guard’s shift.

Request Query Parameters:

```json
{
  "date": "2026-06-10",
  "status": "PENDING",
  "moveType": "MOVE_IN"
}
```

Response 200:

```json
{
  "success": true,
  "data": [
    {
      "scheduleId": "MS-001",
      "residentName": "Nguyen Van A",
      "residentPhone": "0901234567",
      "buildingName": "Tower A",
      "floorNumber": 12,
      "apartmentNumber": "A1205",
      "moveType": "MOVE_OUT",
      "moveDate": "2026-06-10",
      "startTime": "08:00",
      "endTime": "10:00",
      "status": "PENDING"
    }
  ]
}
```

Response 401:

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Authentication is required."
  }
}
```

---

### Endpoint 2: Get Move Schedule Detail

Endpoint: `GET /api/v1/security/move-schedules/{scheduleId}`

Description: Get detailed information of a move-in/move-out schedule assigned to the Security Guard’s shift.

Response 200:

```json
{
  "success": true,
  "data": {
    "scheduleId": "MS-001",
    "residentName": "Nguyen Van A",
    "residentPhone": "0901234567",
    "buildingName": "Tower A",
    "floorNumber": 12,
    "apartmentNumber": "A1205",
    "moveType": "MOVE_OUT",
    "moveDate": "2026-06-10",
    "startTime": "08:00",
    "endTime": "10:00",
    "itemDescription": "Table, chair, washing machine",
    "adminNote": "Resident will move large furniture through basement gate.",
    "status": "PENDING",
    "updatedBy": null,
    "updatedAt": null
  }
}
```

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "SHIFT_ACCESS_DENIED",
    "message": "You are not allowed to access this move schedule."
  }
}
```

Response 404:

```json
{
  "success": false,
  "error": {
    "code": "MOVE_SCHEDULE_NOT_FOUND",
    "message": "Move schedule was not found."
  }
}
```

---

### Endpoint 3: Update Move Schedule Status

Endpoint: `PATCH /api/v1/security/move-schedules/{scheduleId}/status`

Description: Update the status of a resident move-in/move-out schedule assigned to the Security Guard’s shift.

Request:

```json
{
  "status": "COMPLETED",
  "note": "Resident completed moving goods at 09:45."
}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "scheduleId": "MS-001",
    "status": "COMPLETED",
    "updatedBy": "security_guard_001",
    "updatedAt": "2026-06-10T09:45:00"
  }
}
```

Response 400:

```json
{
  "success": false,
  "error": {
    "code": "INVALID_MOVE_STATUS",
    "message": "Move schedule status is invalid."
  }
}
```

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "SHIFT_ACCESS_DENIED",
    "message": "You are not allowed to update this move schedule."
  }
}
```

Response 404:

```json
{
  "success": false,
  "error": {
    "code": "MOVE_SCHEDULE_NOT_FOUND",
    "message": "Move schedule was not found."
  }
}
```

## 5. Technical Constraints

* Max response time: 500ms p95 for listing assigned move schedules.
* Rate limit: 100 requests/minute per Security Guard account.
* Only authenticated users with the `SECURITY_GUARD` role can access these APIs.
* Security Guards can only view and update schedules assigned to their shift.
* The system must not expose move schedules from other guards, other shifts, or unrelated buildings.
* Status values must be limited to:

  * `PENDING`
  * `IN_PROGRESS`
  * `COMPLETED`
  * `REJECTED`
  * `CANCELLED`
* If status is `REJECTED`, the Security Guard must provide a rejection reason.
* The system must store `updatedBy` and `updatedAt` whenever the status is changed.
* The system should support filtering by date, move type, and status.
* The system should return paginated results if the number of schedules is large.

## 6. Out of Scope

* Resident creates move-in/move-out schedule — separate resident feature.
* Admin approves or rejects move-in/move-out registration — separate Admin feature.
* QR code scanning for move schedule verification — future sprint.
* Camera or license plate recognition integration — future sprint.
* Automatic notification to residents after status update — separate notification feature.
* Export move schedule report to Excel or PDF — future reporting feature.
* Multi-step approval workflow between Admin, Resident, and Security Guard — separate specification.
