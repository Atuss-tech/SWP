# Feature: Resident Request Handling

**Status:** Draft
**Author:** [Name] | **Reviewer:** [Name] | **Date:** [YYYY-MM-DD]
**Priority:** High

---

## 1. Business Context

The apartment management system needs a feature to receive and handle requests submitted by residents, such as repair requests, incident reports, service support requests, or move-in/move-out registration.

This feature helps the Building Management Board centrally track all resident requests, assign them to the appropriate staff members, and clearly update the processing progress.

This feature supports the business goals of **improving resident service quality**, **reducing manual handling**, and **increasing transparency in the request receiving and resolution process**.

---

## 2. User Stories

### Story 1 (Happy Path)

As an **Admin**,
I want to **view all requests submitted by residents**,
so that **I can receive, check, and handle requests in a timely manner**.

### Story 2 (Happy Path)

As an **Admin**,
I want to **search and filter requests by status**,
so that **I can quickly find requests that need to be handled**.

### Story 3 (Happy Path)

As an **Admin**,
I want to **approve valid resident requests**,
so that **the request can move to the staff assignment step**.

### Story 4 (Happy Path)

As an **Admin**,
I want to **assign requests to suitable staff members**,
so that **the request is handled by the correct person in charge**.

### Story 5 (Happy Path)

As an **Admin**,
I want to **track progress and view the request processing history**,
so that **I can control the entire handling process from receipt to completion**.

### Story 6 (Edge Case)

As an **Admin**,
when **a request is invalid or missing required information**,
I want to **reject the request and enter a rejection reason**.

### Story 7 (Edge Case)

As an **Admin**,
when **the assigned staff member does not exist or is invalid**,
I want the system to **reject the assignment action and display an appropriate error**.

---

## 3. Acceptance Criteria (EARS)

### View All Requests

WHEN Admin/BQL requests the resident request list,
THE SYSTEM SHALL return all resident requests with pagination.

### Search Requests

WHEN Admin/BQL searches requests by keyword,
THE SYSTEM SHALL return requests matching the request code, resident name, apartment code, title, or description.

### Filter by Status

WHEN Admin/BQL filters requests by status,
THE SYSTEM SHALL return only requests matching the selected status.

### Filter by Request Type

WHEN Admin/BQL filters requests by request type,
THE SYSTEM SHALL return only requests matching the selected request type.

### Approve Request Successfully

WHEN Admin/BQL approves a request with status `PENDING`,
THE SYSTEM SHALL update the request status to `APPROVED` AND return HTTP 200.

### Prevent Approving a Non-Existing Request

WHEN Admin/BQL approves a non-existing request,
THE SYSTEM SHALL return HTTP 404 with error code `REQUEST_NOT_FOUND`.

### Reject Request Successfully

WHEN Admin/BQL rejects a request with a valid rejection reason,
THE SYSTEM SHALL update the request status to `REJECTED` AND save the rejection reason AND return HTTP 200.

### Validate Rejection Reason

WHEN Admin/BQL rejects a request without a rejection reason,
THE SYSTEM SHALL return HTTP 400 with error code `REJECT_REASON_REQUIRED`.

### Assign Staff Successfully

WHEN Admin/BQL assigns an approved request to a valid staff member,
THE SYSTEM SHALL update `assignedStaffId` AND change the request status to `ASSIGNED` AND return HTTP 200.

### Validate Non-Existing Staff

WHEN Admin/BQL assigns a request to a non-existing staff member,
THE SYSTEM SHALL return HTTP 400 with error code `STAFF_NOT_FOUND`.

### Track Progress

WHEN Admin/BQL views request details,
THE SYSTEM SHALL return the current status, assigned staff, resident information, request content, and processing notes.

### View Processing History

WHEN Admin/BQL requests request history,
THE SYSTEM SHALL return status change logs including old status, new status, changed by, changed at, and note.

### Authorization

WHILE the user role is Resident,
THE SYSTEM SHALL prevent viewing all resident requests.

WHILE the user role is Resident,
THE SYSTEM SHALL prevent approving, rejecting, or assigning requests.

WHILE the user is unauthenticated,
THE SYSTEM SHALL return HTTP 401.

---

## 4. API Contract

### Endpoint: Get All Resident Requests

```http
GET /api/v1/admin/resident-requests
```

Query Params:

```json
{
  "page": 0,
  "size": 10,
  "keyword": "elevator",
  "status": "PENDING",
  "requestType": "MOVE_IN_OUT"
}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1,
        "requestCode": "REQ001",
        "title": "Register move-in to apartment",
        "requestType": "MOVE_IN_OUT",
        "residentName": "Nguyen Van A",
        "apartmentCode": "A1001",
        "status": "PENDING",
        "priority": "NORMAL",
        "assignedStaffName": null,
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

Response 401:

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "User is not authenticated"
  }
}
```

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You do not have permission to view all resident requests"
  }
}
```

---

### Endpoint: Get Request Detail

```http
GET /api/v1/admin/resident-requests/{id}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "requestCode": "REQ001",
    "title": "Register move-in to apartment",
    "description": "My family needs to move belongings into apartment A1001.",
    "requestType": "MOVE_IN_OUT",
    "residentName": "Nguyen Van A",
    "apartmentCode": "A1001",
    "status": "PENDING",
    "priority": "NORMAL",
    "assignedStaffId": null,
    "assignedStaffName": null,
    "createdAt": "2026-05-31T10:00:00",
    "moveInfo": {
      "moveType": "MOVE_IN",
      "moveDate": "2026-06-05",
      "timeSlot": "08:00 - 10:00",
      "vehiclePlate": "30A-12345",
      "itemDescription": "Refrigerator, washing machine, table and chairs"
    }
  }
}
```

Response 404:

```json
{
  "success": false,
  "error": {
    "code": "REQUEST_NOT_FOUND",
    "message": "Request not found"
  }
}
```

---

### Endpoint: Approve Request

```http
PATCH /api/v1/admin/resident-requests/{id}/approve
```

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "status": "APPROVED",
    "updatedAt": "2026-05-31T10:10:00"
  }
}
```

Response 400:

```json
{
  "success": false,
  "error": {
    "code": "REQUEST_STATUS_INVALID",
    "message": "Only pending requests can be approved"
  }
}
```

---

### Endpoint: Reject Request

```http
PATCH /api/v1/admin/resident-requests/{id}/reject
```

Request:

```json
{
  "reason": "The request information is incomplete"
}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "status": "REJECTED",
    "rejectReason": "The request information is incomplete",
    "updatedAt": "2026-05-31T10:15:00"
  }
}
```

Response 400:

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

### Endpoint: Assign Request to Staff

```http
PATCH /api/v1/admin/resident-requests/{id}/assign
```

Request:

```json
{
  "staffId": 5,
  "note": "Assign to the morning-shift security staff to support vehicle access control at the gate"
}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "assignedStaffId": 5,
    "status": "ASSIGNED",
    "updatedAt": "2026-05-31T10:20:00"
  }
}
```

Response 400:

```json
{
  "success": false,
  "error": {
    "code": "STAFF_NOT_FOUND",
    "message": "The assigned staff member does not exist"
  }
}
```

---

### Endpoint: Get Request Processing History

```http
GET /api/v1/admin/resident-requests/{id}/logs
```

Response 200:

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "oldStatus": "PENDING",
      "newStatus": "APPROVED",
      "changedBy": "Admin",
      "note": "The request is valid",
      "changedAt": "2026-05-31T10:10:00"
    },
    {
      "id": 2,
      "oldStatus": "APPROVED",
      "newStatus": "ASSIGNED",
      "changedBy": "Admin",
      "note": "Assigned to the morning-shift security staff",
      "changedAt": "2026-05-31T10:20:00"
    }
  ]
}
```

---

## 5. Technical Constraints

* Only Admin/BQL can view all resident requests.
* Residents can only view requests created by themselves.
* Only Admin/BQL can approve, reject, and assign requests.
* Staff members can only view and update requests assigned to them.
* All APIs must require an authentication token.
* The request list must support pagination.
* Search must support request code, resident name, apartment code, title, and description.
* Filters must support status, request type, and priority.
* A rejection reason is required when rejecting a request.
* Only requests with status `PENDING` can be approved or rejected.
* Only requests with status `APPROVED` can be assigned to staff.
* When a staff assignment is successful, the request status changes to `ASSIGNED`.
* Every status change must be saved in the processing history.
* The system must store `createdAt`, `createdBy`, `updatedAt`, and `updatedBy`.
* Max response time: 500ms p95.
* Rate limit: 100 requests/minute per user.

---

## 6. Out of Scope

* Direct chat between residents and the Building Management Board.
* Automatic SMS, Email, or Zalo notifications when status changes.
* Automatic staff assignment using AI.
* Satisfaction rating after request completion.
* Uploading multiple images/videos for a request.
* Calculating additional service fees generated from requests.
* Automatic integration with staff work schedules.
* Dashboard for request handling performance statistics.
