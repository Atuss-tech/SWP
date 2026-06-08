# Feature: Receive Security Guard Shift Change Requests

**Status:** Draft
**Author:** [Name] | **Reviewer:** [Name] | **Date:** [YYYY-MM-DD]
**Priority:** Medium

---

## 1. Business Context

During apartment building operations, security guards may need to request a shift change due to personal matters, health issues, or unexpected situations. If shift changes are handled manually through phone calls or messages, the Building Management Board may find it difficult to control guard schedules, which can lead to overlapping shifts, missing guard coverage, or inaccurate information.

This feature allows the Building Management Board to receive, review, approve, or reject security guard shift change requests in the system. This feature is linked to the business goal of managing security guard schedules more accurately, reducing manual handling, and ensuring that the apartment building always has enough security staff on duty.

---

## 2. User Stories

### Story 1 (Happy Path)

As an Admin/BQL,
I want to view the list of security guard shift change requests,
so that I can receive and review requests that are waiting to be processed.

### Story 2 (Happy Path)

As an Admin/BQL,
I want to view the details of a shift change request,
so that I can know the schedule that needs to be changed, the requesting guard, the replacement guard, and the reason for the shift change.

### Story 3 (Happy Path)

As an Admin/BQL,
I want to filter shift change requests by status,
so that I can quickly find requests that are pending, approved, or rejected.

### Story 4 (Happy Path)

As an Admin/BQL,
I want to approve a valid shift change request,
so that the work schedule is updated to the replacement guard.

### Story 5 (Edge Case)

As an Admin/BQL,
when a shift change request is invalid,
I want to reject the request and enter a rejection reason,
so that the security guard knows why the request was not accepted.

### Story 6 (Edge Case)

As an Admin/BQL,
when the replacement guard has an overlapping work schedule,
I want the system to prevent approval of the request,
so that one security guard is not assigned to overlapping shifts.

### Story 7 (Edge Case)

As an Admin/BQL,
when a shift change request is no longer in pending status,
I want the system to prevent approving or rejecting it again,
so that request processing data is not corrupted or incorrectly updated.

---

## 3. Acceptance Criteria (EARS)

### View Shift Change Request List

**WHEN** Admin/BQL requests the shift change request list
**THE SYSTEM SHALL** return all shift change requests with pagination.

### Search Shift Change Requests

**WHEN** Admin/BQL searches shift change requests by keyword
**THE SYSTEM SHALL** return requests matching the requesting guard name, target guard name, schedule code, or reason.

### Filter by Status

**WHEN** Admin/BQL filters shift change requests by status
**THE SYSTEM SHALL** return only requests matching the selected status.

### View Shift Change Request Detail

**WHEN** Admin/BQL views shift change request detail
**THE SYSTEM SHALL** return requesting guard information, target guard information, schedule information, reason, status, and createdAt.

### Approve Shift Change Request Successfully

**WHEN** Admin/BQL approves a shift change request with status `PENDING`
**THE SYSTEM SHALL** update the request status to `APPROVED`, update the work schedule with `targetGuardId`, save the processing log, AND return HTTP 200.

### Prevent Approval of Non-Existing Request

**WHEN** Admin/BQL approves a non-existing shift change request
**THE SYSTEM SHALL** return HTTP 404 with error code `SHIFT_CHANGE_REQUEST_NOT_FOUND`.

### Prevent Approval of Request That Is No Longer Pending

**WHEN** Admin/BQL approves a shift change request with a status other than `PENDING`
**THE SYSTEM SHALL** return HTTP 400 with error code `REQUEST_STATUS_INVALID`.

### Check Replacement Guard Schedule Conflict

**WHEN** Admin/BQL approves a shift change request and `targetGuardId` has an overlapping schedule
**THE SYSTEM SHALL** reject the action AND return HTTP 400 with error code `TARGET_GUARD_SCHEDULE_CONFLICT`.

### Reject Shift Change Request Successfully

**WHEN** Admin/BQL rejects a shift change request with a valid rejection reason
**THE SYSTEM SHALL** update the request status to `REJECTED`, save the rejection reason, save the processing log, AND return HTTP 200.

### Validate Rejection Reason

**WHEN** Admin/BQL rejects a shift change request without a rejection reason
**THE SYSTEM SHALL** return HTTP 400 with error code `REJECT_REASON_REQUIRED`.

### Authorization

**WHILE** user role is `GUARD`
**THE SYSTEM SHALL** prevent viewing all shift change requests.

**WHILE** user role is `GUARD`
**THE SYSTEM SHALL** prevent approving or rejecting shift change requests.

**WHILE** user is unauthenticated
**THE SYSTEM SHALL** return HTTP 401 with error code `UNAUTHORIZED`.

---

## 4. API Contract

### Endpoint: Get All Shift Change Requests

```http
GET /api/v1/admin/shift-change-requests
```

**Query Params:**

```json
{
  "page": 0,
  "size": 10,
  "keyword": "Nguyễn Văn A",
  "status": "PENDING",
  "buildingId": 1
}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "scheduleId": 12,
        "requestGuardName": "Nguyễn Văn A",
        "targetGuardName": "Nguyễn Văn B",
        "buildingName": "Tòa A",
        "shiftDate": "2026-06-05",
        "shiftTime": "18:00 - 22:00",
        "reason": "I have a family matter, so I need to change this shift.",
        "status": "PENDING",
        "createdAt": "2026-05-31T10:00:00"
      }
    ],
    "page": 0,
    "size": 10,
    "totalElements": 1,
    "totalPages": 1
  }
}
```

**Response 401:**

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "User is not logged in"
  }
}
```

**Response 403:**

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You do not have permission to view the shift change request list"
  }
}
```

---

### Endpoint: Get Shift Change Request Detail

```http
GET /api/v1/admin/shift-change-requests/{id}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 1,
    "scheduleId": 12,
    "requestGuardId": 5,
    "requestGuardName": "Nguyễn Văn A",
    "targetGuardId": 8,
    "targetGuardName": "Nguyễn Văn B",
    "buildingName": "Tòa A",
    "shiftDate": "2026-06-05",
    "shiftTime": "18:00 - 22:00",
    "reason": "I have a family matter, so I need to change this shift.",
    "status": "PENDING",
    "rejectReason": null,
    "createdAt": "2026-05-31T10:00:00"
  }
}
```

**Response 404:**

```json
{
  "success": false,
  "error": {
    "code": "SHIFT_CHANGE_REQUEST_NOT_FOUND",
    "message": "Shift change request not found"
  }
}
```

---

### Endpoint: Approve Shift Change Request

```http
PATCH /api/v1/admin/shift-change-requests/{id}/approve
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 1,
    "scheduleId": 12,
    "oldGuardId": 5,
    "newGuardId": 8,
    "status": "APPROVED",
    "updatedAt": "2026-05-31T10:20:00"
  }
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "TARGET_GUARD_SCHEDULE_CONFLICT",
    "message": "The replacement guard has an overlapping work schedule"
  }
}
```

---

### Endpoint: Reject Shift Change Request

```http
PATCH /api/v1/admin/shift-change-requests/{id}/reject
```

**Request:**

```json
{
  "reason": "There is not enough replacement staff available during this time frame"
}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 1,
    "status": "REJECTED",
    "rejectReason": "There is not enough replacement staff available during this time frame",
    "updatedAt": "2026-05-31T10:30:00"
  }
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "REJECT_REASON_REQUIRED",
    "message": "Please enter a rejection reason"
  }
}
```

---

## 5. Technical Constraints

Only Admin/BQL can view all shift change requests.

Only Admin/BQL can approve or reject shift change requests.

Guard users cannot view all shift change requests from other guards.

Guard users cannot approve or reject shift change requests.

Only requests with status `PENDING` can be approved or rejected.

When rejecting a request, a rejection reason is required.

When approving a request, the system must check whether the replacement guard has an overlapping work schedule.

When approving a request, the system must update the assigned guard in the work schedule.

When approving or rejecting a request, the system must save the processing history.

The request list must support pagination.

The request list must support keyword search by requesting guard name, target guard name, schedule code, or reason.

The request list must support filtering by status and building.

All APIs must require an authentication token.

The system must store `createdAt`, `createdBy`, `updatedAt`, and `updatedBy`.

Max response time: 500ms p95.

Rate limit: 100 requests/minute per user.

---

## 6. Out of Scope

Security guard submits a shift change request.

Security guard cancels a submitted shift change request.

Automatically finding a replacement guard.

Automatically sending SMS, Email, or Zalo notifications when a request is approved or rejected.

Calculating salary, bonus, or penalty based on the updated work schedule after the shift change.

Attendance tracking after the shift change.

Dashboard for shift change request statistics.
