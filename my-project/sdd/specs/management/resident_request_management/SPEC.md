  # Feature: Management Board Receives and Handles Resident Requests

Status: Draft
Author: [Name] | Reviewer: [Name] | Date: [YYYY-MM-DD]
Priority: High

---

## 1. Business Context

This feature allows the **Management Board** to view, receive, and handle requests submitted by residents within the apartment building or apartment complex assigned to them by the Admin.

This function helps the Management Board manage resident requests in a centralized way, reduce manual handling, assign requests to the appropriate staff members, and clearly track the processing progress of each request.

This feature supports the project’s business goals of **improving resident service quality**, **increasing transparency in request handling**, and **ensuring that each request is received within the correct management scope and assigned to a suitable staff member for resolution**.

---

## 2. User Stories

### Story 1 (Happy Path)

As a **Management Board**,
I want to **view the list of resident requests belonging to the building I am responsible for**,
so that **I can receive and track the handling process of requests in a timely manner**.

### Story 2 (Happy Path)

As a **Management Board**,
I want to **view the detailed content of a resident request**,
so that **I can check the resident information, apartment information, request type, and content that needs to be handled**.

### Story 3 (Happy Path)

As a **Management Board**,
I want to **search and filter requests by status, request type, and priority**,
so that **I can quickly find requests that need to be handled first**.

### Story 4 (Happy Path)

As a **Management Board**,
I want to **approve valid resident requests**,
so that **the request can move to the staff assignment step**.

### Story 5 (Happy Path)

As a **Management Board**,
I want to **reject invalid requests and enter a rejection reason**,
so that **residents know why their requests have not been accepted or need additional information**.

### Story 6 (Happy Path)

As a **Management Board**,
I want to **assign approved requests to suitable staff members in the system**,
so that **the assigned staff member can receive and handle the request according to their responsibility**.

### Story 7 (Happy Path)

As a **Management Board**,
I want to **view the request processing history**,
so that **I can know who approved, assigned, or updated the request and when the action was performed**.

### Story 8 (Edge Case)

As a **Management Board**,
when **I access a request that does not belong to the building I am responsible for**,
I want the system to **deny access and notify me that I do not have permission to handle this request**.

### Story 9 (Edge Case)

As a **Management Board**,
when **I assign a request to a staff member who does not exist or is no longer active**,
I want the system to **reject the assignment action and display an appropriate error**.

### Story 10 (Edge Case)

As a **Management Board**,
when **a request has already been rejected or completed**,
I want the system to **prevent re-approval or incorrect reassignment in the handling workflow**.

---

## 3. Acceptance Criteria (EARS)

### View Resident Request List

WHEN Management Board requests the resident request list
THE SYSTEM SHALL return only resident requests belonging to the apartment complex assigned to that Management Board AND return a paginated response.

### Search Requests

WHEN Management Board searches requests by keyword
THE SYSTEM SHALL return requests matching request code, resident name, apartment code, title, or description within the assigned apartment complex.

### Filter Requests By Status

WHEN Management Board filters requests by status
THE SYSTEM SHALL return only requests matching the selected status within the assigned apartment complex.

### Filter Requests By Request Type

WHEN Management Board filters requests by request type
THE SYSTEM SHALL return only requests matching the selected request type within the assigned apartment complex.

### Filter Requests By Priority

WHEN Management Board filters requests by priority
THE SYSTEM SHALL return only requests matching the selected priority within the assigned apartment complex.

### View Request Detail

WHEN Management Board requests request detail with a valid request id
THE SYSTEM SHALL return resident information, apartment information, request content, request type, priority, current status, assigned staff, and processing notes.

### Prevent Viewing Requests Outside Assigned Scope

WHEN Management Board requests detail of a request outside the assigned apartment complex
THE SYSTEM SHALL return HTTP 403 with error code ACCESS_DENIED_APARTMENT_COMPLEX.

### Request Not Found

WHEN Management Board requests detail of a non-existing request
THE SYSTEM SHALL return HTTP 404 with error code REQUEST_NOT_FOUND.

### Approve Request Successfully

WHEN Management Board approves a request with status PENDING and inside the assigned apartment complex
THE SYSTEM SHALL update request status to APPROVED AND save approval log AND return HTTP 200.

### Prevent Approval With Invalid Status

WHEN Management Board approves a request that is not in PENDING status
THE SYSTEM SHALL return HTTP 400 with error code REQUEST_STATUS_INVALID.

### Reject Request Successfully

WHEN Management Board rejects a request with a valid rejection reason
THE SYSTEM SHALL update request status to REJECTED AND save rejection reason AND save processing log AND return HTTP 200.

### Missing Rejection Reason

WHEN Management Board rejects a request without rejection reason
THE SYSTEM SHALL return HTTP 400 with error code REJECT_REASON_REQUIRED.

### Assign Staff Successfully

WHEN Management Board assigns an APPROVED request to a valid active staff member
THE SYSTEM SHALL update assignedStaffId AND change request status to ASSIGNED AND save assignment log AND return HTTP 200.

### Prevent Assignment Before Approval

WHEN Management Board assigns a request that is not in APPROVED status
THE SYSTEM SHALL return HTTP 400 with error code REQUEST_MUST_BE_APPROVED_BEFORE_ASSIGNMENT.

### Staff Not Found

WHEN Management Board assigns request to a non-existing staff member
THE SYSTEM SHALL return HTTP 400 with error code STAFF_NOT_FOUND.

### Staff Inactive

WHEN Management Board assigns request to an inactive staff member
THE SYSTEM SHALL return HTTP 400 with error code STAFF_INACTIVE.

### View Processing History

WHEN Management Board requests request history
THE SYSTEM SHALL return status change logs including oldStatus, newStatus, changedBy, changedAt, and note.

### Authorization

WHILE user role is Resident
THE SYSTEM SHALL prevent viewing all resident requests.

WHILE user role is Resident
THE SYSTEM SHALL prevent approving, rejecting, or assigning resident requests.

WHILE user role is Staff
THE SYSTEM SHALL only allow viewing and updating requests assigned to that staff member.

WHILE user role is Staff
THE SYSTEM SHALL prevent approving, rejecting, or assigning requests.

WHILE user is unauthenticated
THE SYSTEM SHALL return HTTP 401 with error code UNAUTHORIZED.

---

## 4. API Contract

### Endpoint: Get Resident Requests For Management Board

```http
GET /api/v1/management/resident-requests
```

Request Query Params:

```json
{
  "page": 0,
  "size": 10,
  "keyword": "elevator",
  "status": "PENDING",
  "requestType": "REPAIR",
  "priority": "HIGH"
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
        "title": "Elevator on the 10th floor is broken",
        "requestType": "REPAIR",
        "residentName": "Nguyen Van A",
        "apartmentCode": "A1001",
        "apartmentComplexId": 2,
        "apartmentComplexName": "Green Home Apartment Complex",
        "status": "PENDING",
        "priority": "HIGH",
        "assignedStaffId": null,
        "assignedStaffName": null,
        "createdAt": "2026-06-05T09:00:00"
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
    "message": "You do not have permission to view the resident request list"
  }
}
```

---

### Endpoint: Get Request Detail For Management Board

```http
GET /api/v1/management/resident-requests/{id}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "requestCode": "REQ001",
    "title": "Elevator on the 10th floor is broken",
    "description": "The elevator in Block A stopped suddenly and did not open on the 10th floor.",
    "requestType": "REPAIR",
    "resident": {
      "id": 15,
      "fullName": "Nguyen Van A",
      "phone": "0900000000",
      "email": "resident@example.com"
    },
    "apartment": {
      "id": 8,
      "apartmentCode": "A1001",
      "floor": 10,
      "buildingBlock": "A"
    },
    "apartmentComplex": {
      "id": 2,
      "name": "Green Home Apartment Complex"
    },
    "status": "PENDING",
    "priority": "HIGH",
    "assignedStaffId": null,
    "assignedStaffName": null,
    "createdAt": "2026-06-05T09:00:00",
    "updatedAt": "2026-06-05T09:00:00"
  }
}
```

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_APARTMENT_COMPLEX",
    "message": "You do not have permission to view requests belonging to this building"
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

### Endpoint: Approve Resident Request

```http
PATCH /api/v1/management/resident-requests/{id}/approve
```

Request:

```json
{
  "note": "The request is valid and will be moved to the staff assignment step"
}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "requestCode": "REQ001",
    "oldStatus": "PENDING",
    "newStatus": "APPROVED",
    "approvedBy": "Management Board Nguyen Van B",
    "updatedAt": "2026-06-05T09:10:00"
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

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "ACCESS_DENIED_APARTMENT_COMPLEX",
    "message": "You do not have permission to approve requests belonging to this building"
  }
}
```

---

### Endpoint: Reject Resident Request

```http
PATCH /api/v1/management/resident-requests/{id}/reject
```

Request:

```json
{
  "reason": "The request information is incomplete. Please provide an image of the issue"
}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "requestCode": "REQ001",
    "oldStatus": "PENDING",
    "newStatus": "REJECTED",
    "rejectReason": "The request information is incomplete. Please provide an image of the issue",
    "rejectedBy": "Management Board Nguyen Van B",
    "updatedAt": "2026-06-05T09:15:00"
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

### Endpoint: Assign Request To Staff

```http
PATCH /api/v1/management/resident-requests/{id}/assign
```

Request:

```json
{
  "staffId": 5,
  "note": "Assign to technical staff to inspect the elevator in Block A"
}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "requestCode": "REQ001",
    "assignedStaffId": 5,
    "assignedStaffName": "Tran Van C",
    "oldStatus": "APPROVED",
    "newStatus": "ASSIGNED",
    "assignedBy": "Management Board Nguyen Van B",
    "updatedAt": "2026-06-05T09:20:00"
  }
}
```

Response 400:

```json
{
  "success": false,
  "error": {
    "code": "REQUEST_MUST_BE_APPROVED_BEFORE_ASSIGNMENT",
    "message": "Only approved requests can be assigned to staff"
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

Response 400:

```json
{
  "success": false,
  "error": {
    "code": "STAFF_INACTIVE",
    "message": "The assigned staff member is no longer active"
  }
}
```

---

### Endpoint: Get Available Staff For Assignment

```http
GET /api/v1/management/staff
```

Request Query Params:

```json
{
  "keyword": "technical",
  "department": "TECHNICAL",
  "status": "ACTIVE"
}
```

Response 200:

```json
{
  "success": true,
  "data": [
    {
      "id": 5,
      "fullName": "Tran Van C",
      "phone": "0911111111",
      "department": "TECHNICAL",
      "position": "Technical Staff",
      "status": "ACTIVE"
    }
  ]
}
```

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You do not have permission to view the staff list"
  }
}
```

---

### Endpoint: Get Request Processing History

```http
GET /api/v1/management/resident-requests/{id}/logs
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
      "changedBy": "Management Board Nguyen Van B",
      "changedByRole": "MANAGEMENT_BOARD",
      "note": "The request is valid",
      "changedAt": "2026-06-05T09:10:00"
    },
    {
      "id": 2,
      "oldStatus": "APPROVED",
      "newStatus": "ASSIGNED",
      "changedBy": "Management Board Nguyen Van B",
      "changedByRole": "MANAGEMENT_BOARD",
      "note": "Assigned to technical staff for inspection",
      "changedAt": "2026-06-05T09:20:00"
    }
  ]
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

## 5. Technical Constraints

* Management Board can only view requests belonging to the apartment building/apartment complex assigned to them by the Admin.
* Management Board cannot view or handle requests belonging to other apartment buildings/apartment complexes.
* Management Board can only approve, reject, and assign requests within the building they are responsible for.
* Staff members are shared resources across the whole system and are not fixed to a specific building.
* Management Board can assign requests to any staff member in the system, as long as the staff member exists and is active.
* Resident can only view requests created by themselves.
* Staff can only view and update requests assigned to them.
* Admin can view all requests in the system.
* All APIs must require an authentication token.
* The request list must support pagination.
* Search must support request code, resident name, apartment code, title, and description.
* Filters must support status, request type, and priority.
* Rejection reason is required when rejecting a request.
* Only requests with status `PENDING` can be approved or rejected.
* Only requests with status `APPROVED` can be assigned to staff.
* When staff assignment is successful, the request status must change to `ASSIGNED`.
* Every status change must be saved in the processing history.
* The system must store `createdAt`, `createdBy`, `updatedAt`, and `updatedBy`.
* The system must check the request’s `apartmentComplexId` before every Management Board action.
* The system does not need to check the staff member’s `apartmentComplexId` when assigning a request.
* Max response time: 500ms p95.
* Rate limit: 100 requests/minute per user.

---

## 6. Out of Scope

* Admin assigning Management Board to an apartment building/apartment complex.
* Resident creating a new request.
* Staff updating detailed handling results.
* Direct chat between residents and Management Board.
* Automatic SMS, Email, or Zalo notification when request status changes.
* Automatic staff assignment using AI.
* Resident satisfaction rating after request completion.
* Service fee calculation generated from requests.
* Automatic integration with staff work schedules.
* Dashboard for request handling performance statistics.
* Uploading multiple large images or videos for a request.
