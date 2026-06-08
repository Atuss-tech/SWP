# Feature: Security Guard Shift Scheduling

**Status:** Draft
**Author:** [Name] | **Reviewer:** [Name] | **Date:** [YYYY-MM-DD]
**Priority:** High

---

## 1. Business Context

The **Security Guard Shift Scheduling** feature allows the Building Management Team to create work shifts and assign security guards to specific buildings, working dates, and shift time frames.

This feature is required to ensure that every security shift has an assigned guard, preventing situations such as missing security coverage, overlapping schedules, or mistakenly assigning guards who are no longer active.

This feature supports the business goal of ensuring building security, improving operational efficiency, and helping the Building Management Team accurately control security guard schedules.

---

## 2. User Stories

### Story 1 — Create Security Shift

As a Building Management Team member, I want to create security shifts so that I can define working time frames for security guards in the building.

### Story 2 — Assign Security Guard Schedule

As a Building Management Team member, I want to assign a security guard to a schedule based on building, working date, and shift so that every shift has a responsible guard.

### Story 3 — Check Schedule Conflicts

As a Building Management Team member, when a security guard already has a schedule within the same time period, I want the system to warn about the schedule conflict so that I do not assign an incorrect shift.

### Story 4 — Prevent Assignment of Inactive or Resigned Guards

As a Building Management Team member, when a security guard is inactive or has resigned, I want the system to prevent assigning them to a schedule so that schedules are only assigned to active guards.

### Story 5 — View Security Guard Schedule

As a Building Management Team member, I want to view security guard schedules by date, week, month, building, or guard so that I can monitor and control security guard working schedules.

---

## 3. Acceptance Criteria (EARS)

### 3.1. Create Security Shift

**WHEN** the Building Management Team submits the create shift form with valid data
**THE SYSTEM SHALL** create a new shift and return the newly created shift information.

**WHEN** the Building Management Team submits the create shift form with missing required fields
**THE SYSTEM SHALL** return HTTP 400 with error code `REQUIRED_FIELD_MISSING`.

**WHEN** the Building Management Team submits the create shift form with invalid shift time
**THE SYSTEM SHALL** return HTTP 400 with error code `INVALID_SHIFT_TIME`.

**WHEN** the Building Management Team creates an overnight shift where `endTime` is earlier than `startTime`
**THE SYSTEM SHALL** allow the shift to be created and understand that the shift ends on the next day.

Example:

```text
Night shift: 22:00 - 06:00
```

The system understands that the shift starts at 22:00 today and ends at 06:00 the next day.

---

### 3.2. Assign Security Guard Schedule

**WHEN** the Building Management Team submits the schedule assignment form with valid data
**THE SYSTEM SHALL** create a security guard schedule and return the newly assigned schedule information.

**WHEN** the Building Management Team submits the schedule assignment form with an invalid security guard
**THE SYSTEM SHALL** return HTTP 400 with error code `SECURITY_GUARD_NOT_FOUND`.

**WHEN** the Building Management Team submits the schedule assignment form with an invalid building
**THE SYSTEM SHALL** return HTTP 400 with error code `BUILDING_NOT_FOUND`.

**WHEN** the Building Management Team submits the schedule assignment form with an invalid shift
**THE SYSTEM SHALL** return HTTP 400 with error code `SHIFT_NOT_FOUND`.

**WHEN** the Building Management Team assigns a security guard who does not belong to the selected building
**THE SYSTEM SHALL** return HTTP 400 with error code `GUARD_NOT_IN_BUILDING`.

**WHEN** the Building Management Team assigns a security guard who is inactive or has resigned
**THE SYSTEM SHALL** return HTTP 400 with error code `GUARD_NOT_ACTIVE`.

**WHEN** the Building Management Team assigns a security guard to a shift with overlapping time
**THE SYSTEM SHALL** return HTTP 400 with error code `SHIFT_CONFLICT`.

**WHEN** the Building Management Team assigns a schedule for an invalid working date
**THE SYSTEM SHALL** return HTTP 400 with error code `INVALID_WORK_DATE`.

**WHILE** the user does not have permission to assign security guard schedules
**THE SYSTEM SHALL** prevent schedule creation.

---

### 3.3. View Security Guard Schedule

**WHEN** the Building Management Team requests to view security guard schedules
**THE SYSTEM SHALL** return the list of security guard schedules.

**WHEN** the Building Management Team filters schedules by `buildingId`
**THE SYSTEM SHALL** return the list of schedules belonging to the selected building.

**WHEN** the Building Management Team filters schedules by `guardId`
**THE SYSTEM SHALL** return the list of schedules for the selected security guard.

**WHEN** the Building Management Team filters schedules by date
**THE SYSTEM SHALL** return the list of schedules for the selected date.

**WHEN** the Building Management Team requests schedules with an invalid `viewType`
**THE SYSTEM SHALL** return HTTP 400 with error code `INVALID_VIEW_TYPE`.

---

### 3.4. Update Security Guard Schedule

**WHEN** the Building Management Team updates a schedule with valid data
**THE SYSTEM SHALL** update the schedule and return the updated schedule information.

**WHEN** the Building Management Team updates a schedule that does not exist
**THE SYSTEM SHALL** return HTTP 404 with error code `SCHEDULE_NOT_FOUND`.

**WHEN** the Building Management Team updates a completed schedule
**THE SYSTEM SHALL** return HTTP 400 with error code `SCHEDULE_ALREADY_COMPLETED`.

**WHEN** the Building Management Team updates a schedule and causes a schedule conflict for the security guard
**THE SYSTEM SHALL** return HTTP 400 with error code `SHIFT_CONFLICT`.

**WHEN** the Building Management Team updates a schedule to an inactive or resigned security guard
**THE SYSTEM SHALL** return HTTP 400 with error code `GUARD_NOT_ACTIVE`.

---

### 3.5. Cancel Security Guard Schedule

**WHEN** the Building Management Team cancels a valid schedule
**THE SYSTEM SHALL** set the schedule status to `CANCELLED`.

**WHEN** the Building Management Team cancels a schedule that does not exist
**THE SYSTEM SHALL** return HTTP 404 with error code `SCHEDULE_NOT_FOUND`.

**WHEN** the Building Management Team cancels a completed schedule
**THE SYSTEM SHALL** return HTTP 400 with error code `SCHEDULE_ALREADY_COMPLETED`.

---

### 3.6. Authorization

**WHEN** the user is not logged in
**THE SYSTEM SHALL** return HTTP 401 with error code `UNAUTHORIZED`.

**WHEN** the user does not have permission to perform the feature
**THE SYSTEM SHALL** return HTTP 403 with error code `FORBIDDEN`.

**WHILE** the user does not have permission to manage shift scheduling
**THE SYSTEM SHALL** prevent creating shifts, updating shifts, assigning schedules, updating schedules, or cancelling schedules.

---

## 4. API Contract

### 4.1. Create Security Shift

**Endpoint:**

```http
POST /api/v1/security-shifts
```

**Request:**

```json
{
  "shiftName": "Night Shift",
  "startTime": "22:00",
  "endTime": "06:00"
}
```

**Response 201:**

```json
{
  "success": true,
  "data": {
    "id": 1,
    "shiftName": "Night Shift",
    "startTime": "22:00",
    "endTime": "06:00",
    "isOvernight": true,
    "status": "ACTIVE"
  }
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "INVALID_SHIFT_TIME",
    "message": "Invalid security shift time."
  }
}
```

**Response 401:**

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "User is not logged in."
  }
}
```

---

### 4.2. View Security Shift List

**Endpoint:**

```http
GET /api/v1/security-shifts
```

**Response 200:**

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "shiftName": "Morning Shift",
      "startTime": "06:00",
      "endTime": "14:00",
      "isOvernight": false,
      "status": "ACTIVE"
    },
    {
      "id": 2,
      "shiftName": "Night Shift",
      "startTime": "22:00",
      "endTime": "06:00",
      "isOvernight": true,
      "status": "ACTIVE"
    }
  ]
}
```

---

### 4.3. Assign Security Guard Schedule

**Endpoint:**

```http
POST /api/v1/security-schedules
```

**Request:**

```json
{
  "buildingId": 1,
  "guardId": 5,
  "workDate": "2026-06-01",
  "shiftId": 2
}
```

**Response 201:**

```json
{
  "success": true,
  "data": {
    "id": 10,
    "buildingId": 1,
    "guardId": 5,
    "workDate": "2026-06-01",
    "shiftId": 2,
    "startDateTime": "2026-06-01T22:00:00",
    "endDateTime": "2026-06-02T06:00:00",
    "status": "ASSIGNED"
  }
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "SHIFT_CONFLICT",
    "message": "The security guard already has a schedule within this time period."
  }
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "GUARD_NOT_ACTIVE",
    "message": "Cannot assign a schedule to an inactive or resigned security guard."
  }
}
```

**Response 401:**

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "User is not logged in."
  }
}
```

---

### 4.4. View Security Guard Schedule

**Endpoint:**

```http
GET /api/v1/security-schedules
```

**Query Parameters:**

```json
{
  "buildingId": 1,
  "guardId": 5,
  "date": "2026-06-01",
  "viewType": "DAY"
}
```

**Response 200:**

```json
{
  "success": true,
  "data": [
    {
      "id": 10,
      "buildingId": 1,
      "buildingName": "Building A",
      "guardId": 5,
      "guardName": "Nguyen Van A",
      "workDate": "2026-06-01",
      "shiftId": 2,
      "shiftName": "Night Shift",
      "startTime": "22:00",
      "endTime": "06:00",
      "startDateTime": "2026-06-01T22:00:00",
      "endDateTime": "2026-06-02T06:00:00",
      "status": "ASSIGNED"
    }
  ]
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "INVALID_VIEW_TYPE",
    "message": "Invalid schedule view type."
  }
}
```

---

### 4.5. Update Security Guard Schedule

**Endpoint:**

```http
PUT /api/v1/security-schedules/{id}
```

**Request:**

```json
{
  "buildingId": 1,
  "guardId": 6,
  "workDate": "2026-06-01",
  "shiftId": 2
}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 10,
    "buildingId": 1,
    "guardId": 6,
    "workDate": "2026-06-01",
    "shiftId": 2,
    "startDateTime": "2026-06-01T22:00:00",
    "endDateTime": "2026-06-02T06:00:00",
    "status": "ASSIGNED"
  }
}
```

**Response 404:**

```json
{
  "success": false,
  "error": {
    "code": "SCHEDULE_NOT_FOUND",
    "message": "Security guard schedule not found."
  }
}
```

---

### 4.6. Cancel Security Guard Schedule

**Endpoint:**

```http
PUT /api/v1/security-schedules/{id}/cancel
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 10,
    "status": "CANCELLED"
  }
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "SCHEDULE_ALREADY_COMPLETED",
    "message": "Cannot cancel a completed schedule."
  }
}
```

---

## 5. Technical Constraints

* Maximum response time: 500ms p95.
* Rate limit: 100 requests per minute per user.
* Only `ADMIN` or `BQL` users are allowed to create shifts, update shifts, assign schedules, update schedules, and cancel schedules.
* The system must not allow scheduling guards with the following statuses:

  * `INACTIVE`
  * `RESIGNED`
  * `SUSPENDED`
* The system must not allow assigning one security guard to two overlapping schedules.
* The system must support overnight shifts, for example: `22:00 - 06:00`.
* For overnight shifts, the system must calculate `endDateTime` as the next day.
* Only shifts with `ACTIVE` status can be used for schedule assignment.
* Completed schedules must not be updated or cancelled.
* Security guard schedules must support viewing by day, week, or month.
* API responses must follow a consistent format containing:

  * `success`
  * `data`
  * `error`
* All actions for creating shifts, updating shifts, assigning schedules, updating schedules, and cancelling schedules must be logged.

---

## 6. Out of Scope

* Submit shift change request — separate specification.
* Approve shift change request — separate specification.
* Reject shift change request — separate specification.
* Manage shift change request status — separate specification.
* Security guard attendance using GPS or facial recognition — will be handled in Sprint N+1.
* Calculate security guard salary based on shifts — separate specification.
* Manage security guard leave requests — separate specification.
* Send notifications via Zalo/SMS — separate specification.
* Security guard performance report — separate specification.
