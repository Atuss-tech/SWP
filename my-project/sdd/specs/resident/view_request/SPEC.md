# Feature: Resident Views and Tracks Repair / Maintenance Requests

Status: Draft
Author: [Name] | Reviewer: [Name] | Date: [YYYY-MM-DD]
Priority: High

## 1. Business Context

The **Resident Views and Tracks Repair / Maintenance Requests** feature allows residents to review submitted requests, track processing status, view update history, and understand the final result of each request.

This feature helps residents avoid repeatedly calling or messaging to ask about processing progress, while increasing transparency between residents and the Management Board during issue handling.

This feature is linked to the business goal of improving resident experience, increasing transparency in building operations, and improving service quality after residents submit requests.

## 2. User Stories

### Story 1 (Happy Path):

As a resident, I want to view my submitted repair or maintenance requests so that I can track their current status and progress.

### Story 2 (Edge Case):

As a resident, when I try to view a request that does not belong to me, I want the system to block access so that resident privacy is protected.

### Story 3 (Request Detail):

As a resident, I want to view the details of a submitted request so that I can review the information, attachments, status, and processing history.

### Story 4 (Filter and Search):

As a resident, I want to filter or search my requests so that I can quickly find the request I need.

### Story 5 (Rejected or Completed Request):

As a resident, I want to see the rejection reason or completion note so that I understand the final result of my request.

## 3. Acceptance Criteria (EARS)

### WHEN resident opens the maintenance request list

THE SYSTEM SHALL return only the maintenance requests created by the currently logged-in resident.

### WHEN resident opens the maintenance request list

THE SYSTEM SHALL display request items sorted by `createdAt DESC` by default.

### WHEN resident views the request list

THE SYSTEM SHALL support pagination and return page information including current page, page size, total items, and total pages.

### WHEN resident filters requests by status, category, or priority

THE SYSTEM SHALL return only requests that match the selected filters.

### WHEN resident searches by request code or title

THE SYSTEM SHALL return only requests that match the search keyword.

### WHEN resident views a request detail with valid access permission

THE SYSTEM SHALL display the request detail including request code, title, category, description, apartment, priority, attachments, current status, submitted date, updated date, and processing history.

### WHEN resident views a request that is rejected

THE SYSTEM SHALL display the rejection reason if available.

### WHEN resident views a request that is completed

THE SYSTEM SHALL display the completion note and completed time if available.

### WHEN resident accesses processing history

THE SYSTEM SHALL display a simplified resident-facing history of status changes and notes.

### WHEN request status is displayed to resident

THE SYSTEM SHALL show a friendly display status instead of only technical status values.

### WHILE resident is logged in

THE SYSTEM SHALL prevent the resident from viewing requests created by other residents.

### WHILE resident is viewing attachments

THE SYSTEM SHALL only allow access to attachments belonging to the resident’s own requests.

### WHEN resident attempts to access a request that does not belong to them

THE SYSTEM SHALL return HTTP 403 with error code `FORBIDDEN`.

### WHEN resident attempts to access a request that does not exist

THE SYSTEM SHALL return HTTP 404 with error code `MAINTENANCE_REQUEST_NOT_FOUND`.

## 4. API Contract

### Endpoint: GET /api/v1/maintenance-requests

Return the list of maintenance requests created by the currently logged-in resident.

### Request:

```text
Query parameters:
page: number optional
size: number optional
status: string optional
category: string optional
priority: string optional
keyword: string optional
```

Example:

```text
GET /api/v1/maintenance-requests?page=0&size=10&status=PENDING&category=AIR_CONDITIONER&priority=MEDIUM&keyword=air%20conditioner
```

### Response 200:

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "id": 1001,
        "requestCode": "MR-202607-0001",
        "title": "Air conditioner is leaking water",
        "category": "AIR_CONDITIONER",
        "status": "PENDING",
        "displayStatus": "Waiting for Reception",
        "priority": "MEDIUM",
        "createdAt": "2026-07-01T10:00:00Z",
        "updatedAt": "2026-07-01T10:00:00Z"
      }
    ],
    "page": 0,
    "size": 10,
    "totalItems": 1,
    "totalPages": 1
  }
}
```

### Response 401: unauthorized

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Login is required."
  }
}
```

### Endpoint: GET /api/v1/maintenance-requests/{id}

Return detailed information of a maintenance request.

### Request:

```text
Path variable:
id: number required
```

### Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1001,
    "requestCode": "MR-202607-0001",
    "title": "Air conditioner is leaking water",
    "category": "AIR_CONDITIONER",
    "description": "The air conditioner in the living room keeps leaking water.",
    "apartmentId": 101,
    "apartmentName": "A-101",
    "priority": "MEDIUM",
    "status": "IN_PROGRESS",
    "displayStatus": "In Progress",
    "attachments": [
      {
        "id": 501,
        "fileName": "image1.jpg",
        "fileUrl": "/api/v1/files/501",
        "fileType": "JPG"
      }
    ],
    "history": [
      {
        "status": "PENDING",
        "displayStatus": "Waiting for Reception",
        "note": "Request submitted.",
        "createdAt": "2026-07-01T10:00:00Z"
      },
      {
        "status": "IN_PROGRESS",
        "displayStatus": "In Progress",
        "note": "The Management Board is handling this request.",
        "createdAt": "2026-07-01T11:00:00Z"
      }
    ],
    "rejectionReason": null,
    "completionNote": null,
    "completedAt": null,
    "createdAt": "2026-07-01T10:00:00Z",
    "updatedAt": "2026-07-01T11:00:00Z"
  }
}
```

### Response 403:

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You do not have permission to view this request."
  }
}
```

### Response 404:

```json
{
  "success": false,
  "error": {
    "code": "MAINTENANCE_REQUEST_NOT_FOUND",
    "message": "Repair / maintenance request not found."
  }
}
```

### Endpoint: GET /api/v1/maintenance-requests/{id}/history

Return the processing history of a maintenance request.

### Request:

```text
Path variable:
id: number required
```

### Response 200:

```json
{
  "success": true,
  "data": [
    {
      "status": "PENDING",
      "displayStatus": "Waiting for Reception",
      "note": "Request submitted.",
      "createdAt": "2026-07-01T10:00:00Z"
    },
    {
      "status": "ASSIGNED",
      "displayStatus": "Assigned for Handling",
      "note": "The request has been assigned to the responsible department.",
      "createdAt": "2026-07-01T10:30:00Z"
    },
    {
      "status": "IN_PROGRESS",
      "displayStatus": "In Progress",
      "note": "The issue is being handled.",
      "createdAt": "2026-07-01T11:00:00Z"
    }
  ]
}
```

### Response 401: unauthorized

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Login is required."
  }
}
```

## 5. Technical Constraints

- Max response time: 500ms (p95)

Applies to the request list, request detail, and processing history APIs under normal data conditions.

- Rate limit: 100 requests/minute per user

Applies to read APIs such as list, detail, and processing history.

- Pagination

The request list SHALL support pagination.

Default values:

```text
page = 0
size = 10
```

- Sorting

The request list SHALL be sorted by default using:

```text
createdAt DESC
```

- Filtering

The request list SHOULD support filtering by:

* status
* category
* priority

- Searching

The request list SHOULD support searching by:

* requestCode
* title

- Access control

Residents SHALL only be able to view requests created by themselves.

This rule applies to:

* Request list
* Request detail
* Processing history
* Attachments

- Attachment security

Attachments must not be publicly accessible.

Only the resident who created the request and authorized users can view or download attachments.

- Display status

The system SHALL display friendly statuses for residents.

| System Status | Display Status        |
| ------------- | --------------------- |
| PENDING       | Waiting for Reception |
| ASSIGNED      | Assigned for Handling |
| IN_PROGRESS   | In Progress           |
| COMPLETED     | Completed             |
| REJECTED      | Rejected              |

- Database performance

List and detail queries SHALL avoid N+1 Queries.

Recommended indexes:

```text
Index on residentId
Index on status
Index on category
Index on priority
Index on createdAt
Index on requestCode
```

- Security

The API SHALL use Parameterized Queries to prevent SQL Injection.

The backend SHALL check data access permission instead of relying only on the frontend.

## 6. Out of Scope

- Resident creating a repair / maintenance request — already separated into another feature.

- Management Board receiving, assigning, and updating request status — separate spec.

- Resident editing a request after submission — separate spec if needed.

- Resident canceling a submitted request — separate spec if needed.

- Notifications via SMS, Zalo, Email, or Push Notification — separate spec.

- Online payment for repair costs — will be in Sprint N+1 or separate spec.

- Statistical reports on the number of repair / maintenance requests — separate spec.
