# Feature: Resident Submits Repair / Maintenance Request

Status: Draft
Author: [Name] | Reviewer: [Name] | Date: [YYYY-MM-DD]
Priority: High

## 1. Business Context

The **Resident Submits Repair / Maintenance Request** feature allows residents to create requests when they encounter issues related to their apartment or common areas such as electricity, water, air conditioner, elevator, hallway, parking area, or maintenance items.

This feature gives residents an official channel to submit requests instead of calling, messaging, or reporting directly to the Management Board, thereby reducing information loss and making the request receiving process clearer.

This feature is linked to the business goal of improving resident service quality, standardizing the Management Board’s operation process, and increasing resident satisfaction when using the apartment management system.

## 2. User Stories

### Story 1 (Happy Path):

As a resident, I want to submit a repair or maintenance request so that the management board can receive and handle the issue related to my apartment or common building areas.

### Story 2 (Edge Case):

As a resident, when I submit a request with missing or invalid information, I want the system to show clear validation errors so that I can correct the information and submit again.

### Story 3 (Attachment):

As a resident, I want to attach photos or PDF files to my request so that the management board can understand the issue more clearly.

### Story 4 (Apartment Access):

As a resident, when I select an apartment for the request, I want the system to only allow apartments linked to my account so that requests cannot be submitted for unauthorized apartments.

## 3. Acceptance Criteria (EARS)

### WHEN resident submits the maintenance request form with valid data

THE SYSTEM SHALL create a new maintenance request record, generate a unique request code, assign status `PENDING`, save the submitted information, and return HTTP 201 with the created request data.

### WHEN resident submits the maintenance request form with missing required fields

THE SYSTEM SHALL return HTTP 400 with error code `VALIDATION_ERROR`.

Required fields include:

* title
* category
* description
* apartmentId

### WHEN resident submits the maintenance request form with an invalid category

THE SYSTEM SHALL return HTTP 400 with error code `INVALID_CATEGORY`.

Supported categories include:

* `REPAIR`
* `MAINTENANCE`
* `ELECTRICAL`
* `WATER`
* `AIR_CONDITIONER`
* `ELEVATOR`
* `COMMON_AREA`
* `OTHER`

### WHEN resident submits a request for an apartment that is not linked to their account

THE SYSTEM SHALL return HTTP 403 with error code `FORBIDDEN_APARTMENT_ACCESS`.

### WHEN resident uploads an attachment with supported file type and valid size

THE SYSTEM SHALL save the attachment and return an attachment ID that can be linked to the maintenance request.

### WHEN resident uploads an unsupported file type

THE SYSTEM SHALL return HTTP 415 with error code `UNSUPPORTED_FILE_TYPE`.

### WHEN resident uploads a file larger than the allowed size

THE SYSTEM SHALL return HTTP 413 with error code `FILE_SIZE_EXCEEDED`.

### WHEN resident submits more than the allowed number of attachments

THE SYSTEM SHALL return HTTP 400 with error code `ATTACHMENT_LIMIT_EXCEEDED`.

### WHILE resident is creating a request

THE SYSTEM SHALL allow the resident to preview or remove uploaded attachments before submitting the request.

### WHILE resident is logged in

THE SYSTEM SHALL only allow the resident to create requests for apartments associated with their resident account.

## 4. API Contract

### Endpoint: POST /api/v1/maintenance-requests/attachments

Upload an attachment before creating a maintenance request.

### Request:

```text
Content-Type: multipart/form-data
file: JPG | PNG | PDF
```

### Response 201:

```json
{
  "success": true,
  "data": {
    "id": 501,
    "fileName": "air-conditioner-leak.jpg",
    "fileUrl": "/api/v1/files/501",
    "fileType": "JPG",
    "fileSize": 2048000,
    "uploadedAt": "2026-07-01T09:55:00Z"
  }
}
```

### Response 413:

```json
{
  "success": false,
  "error": {
    "code": "FILE_SIZE_EXCEEDED",
    "message": "The uploaded file exceeds the allowed size."
  }
}
```

### Response 415:

```json
{
  "success": false,
  "error": {
    "code": "UNSUPPORTED_FILE_TYPE",
    "message": "Only JPG, PNG, and PDF files are supported."
  }
}
```

### Endpoint: POST /api/v1/maintenance-requests

Create a new repair or maintenance request.

### Request:

```json
{
  "title": "Air conditioner is leaking water",
  "category": "AIR_CONDITIONER",
  "description": "The air conditioner in the living room keeps leaking water.",
  "apartmentId": 101,
  "priority": "MEDIUM",
  "attachmentIds": [
    501,
    502
  ]
}
```

### Response 201:

```json
{
  "success": true,
  "message": "Your repair / maintenance request has been submitted successfully.",
  "data": {
    "id": 1001,
    "requestCode": "MR-202607-0001",
    "title": "Air conditioner is leaking water",
    "status": "PENDING",
    "displayStatus": "Waiting for Reception",
    "priority": "MEDIUM",
    "createdAt": "2026-07-01T10:00:00Z"
  }
}
```

### Response 400:

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid request data.",
    "details": [
      {
        "field": "title",
        "message": "Please enter a request title."
      },
      {
        "field": "category",
        "message": "Please select a request category."
      },
      {
        "field": "description",
        "message": "Please describe the issue that needs to be handled."
      }
    ]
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

### Response 403:

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN_APARTMENT_ACCESS",
    "message": "You do not have permission to submit a request for this apartment."
  }
}
```

## 5. Technical Constraints

- Max response time: 500ms (p95)

Applies to the create request API when excluding file upload time.

- Rate limit: 50 requests/minute per user

This limit applies to request creation and file upload actions to prevent spam or system abuse.

- Required fields

Required fields include:

* title
* category
* description
* apartmentId

- Request code

The request code must be unique across the entire system.

Recommended format:

```text
MR-YYYYMM-XXXX
```

Example:

```text
MR-202607-0001
```

- Initial status

A newly created request SHALL have the initial status:

```text
PENDING
```

Display status for residents:

```text
Waiting for Reception
```

- Attachment constraints

* Maximum 10 attachments per request.
* Maximum file size: 10MB per file.
* Only JPG, PNG, and PDF are supported.
* Attachment URLs must not be public.
* Only the resident who created the request and authorized users can view the attachments.

- Security constraints

* Residents can only create requests for apartments linked to their own account.
* The API must check apartmentId access permission in the backend.
* The API must use Parameterized Queries to prevent SQL Injection.
* Input data must be trimmed to avoid values that contain only blank spaces.

- Audit constraints

When a request is created, the system SHALL record:

* requestId
* residentId
* apartmentId
* action = `CREATE_REQUEST`
* createdAt

## 6. Out of Scope

- Residents viewing the list and tracking request status — will be separated into another feature.

- Management Board receiving, assigning, and updating request status — separate spec.

- Online payment for repair fees — will be in Sprint N+1 or a separate feature.

- Automatic technician assignment — separate spec.

- Dedicated application for technicians — separate spec.

- Notification integration through SMS, Zalo, Email, or Push Notification — separate spec.
