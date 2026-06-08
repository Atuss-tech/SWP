# Feature: Receive Maintenance Requests from Admin or Building Management

Status: Draft
Author: Khôi Nguyễn Bá | Reviewer: [Reviewer Name] | Date: 2026-06-01
Priority: High

## 1. Business Context

This feature allows technicians to receive and manage maintenance requests sent by the Admin or Building Management team. Technicians can view apartment/room information, issue descriptions, request status, received date, sender information, and work history.

This feature supports the project goal of improving maintenance request tracking, reducing missed tasks, and ensuring that all technical handling activities are recorded clearly in the system.

## 2. User Stories

Story 1 (Happy Path):
As a technician, I want to receive and view a list of maintenance requests from the Admin or Building Management so that I can know which tasks need to be handled.

Story 2 (Edge Case):
As a technician, when a maintenance request has already been completed, I want the system to prevent unauthorized changes so that the work history remains accurate and cannot be modified incorrectly.

## 3. Acceptance Criteria (EARS)

WHEN the technician opens the maintenance request list
THE SYSTEM SHALL display all requests sent by the Admin or Building Management.

WHEN the technician selects a specific maintenance request
THE SYSTEM SHALL display the request details, including apartment/room information, full issue description, current status, received date, sender information, and work history.

WHEN the technician starts handling a request with status PENDING
THE SYSTEM SHALL allow the technician to update the status from PENDING to IN_PROGRESS.

WHEN the technician completes the maintenance task and provides a technical action description
THE SYSTEM SHALL update the status to COMPLETED AND save the technical action into the work history.

WHEN the technician updates the request status to COMPLETED without entering a technical action
THE SYSTEM SHALL return HTTP 400 with error code TECHNICAL_ACTION_REQUIRED.

WHEN the technician updates the status or technical action
THE SYSTEM SHALL save a work history record including status, technical action content, updated by, and updated at.

WHILE the user does not have the TECHNICIAN role
THE SYSTEM SHALL prevent the user from updating the maintenance request status.

WHILE the request status is COMPLETED
THE SYSTEM SHALL prevent further status updates unless the user has Admin or Building Management permission.

## 4. API Contract

Endpoint: GET /api/v1/technician/maintenance-requests

Request: None

Response 200:
{
  "success": true,
  "data": [
    {
      "id": "MR001",
      "roomId": "A101",
      "roomName": "Room A101",
      "description": "Air conditioner is not working",
      "status": "PENDING",
      "receivedDate": "2026-06-01",
      "createdBy": "Building Management"
    },
    {
      "id": "MR002",
      "roomId": "B202",
      "roomName": "Room B202",
      "description": "Water leakage in the bathroom",
      "status": "IN_PROGRESS",
      "receivedDate": "2026-06-01",
      "createdBy": "Admin"
    }
  ]
}

Response 401:
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "The user is not logged in or the session has expired"
  }
}

Response 403:
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You do not have permission to view technician maintenance requests"
  }
}

Endpoint: GET /api/v1/technician/maintenance-requests/{id}

Request: None

Response 200:
{
  "success": true,
  "data": {
    "id": "MR001",
    "room": {
      "id": "A101",
      "name": "Room A101"
    },
    "description": "The air conditioner is not working. The resident reported that the device is not cooling.",
    "status": "IN_PROGRESS",
    "receivedDate": "2026-06-01",
    "createdBy": "Building Management",
    "workHistories": [
      {
        "status": "PENDING",
        "technicalAction": "Building Management created the maintenance request",
        "updatedBy": "Building Management",
        "updatedAt": "2026-06-01T09:00:00"
      },
      {
        "status": "IN_PROGRESS",
        "technicalAction": "Technician accepted the request",
        "updatedBy": "Technician",
        "updatedAt": "2026-06-01T09:30:00"
      }
    ]
  }
}

Response 404:
{
  "success": false,
  "error": {
    "code": "REQUEST_NOT_FOUND",
    "message": "Maintenance request not found"
  }
}

Endpoint: PUT /api/v1/technician/maintenance-requests/{id}/status

Request:
{
  "status": "COMPLETED",
  "technicalAction": "Checked the power supply, cleaned the indoor unit, and replaced the air conditioner capacitor. The device is now working normally."
}

Response 200:
{
  "success": true,
  "data": {
    "id": "MR001",
    "status": "COMPLETED",
    "technicalAction": "Checked the power supply, cleaned the indoor unit, and replaced the air conditioner capacitor. The device is now working normally.",
    "updatedBy": "Technician",
    "updatedAt": "2026-06-01T11:00:00"
  }
}

Response 400:
{
  "success": false,
  "error": {
    "code": "TECHNICAL_ACTION_REQUIRED",
    "message": "Please enter the technical action before completing the request"
  }
}

Response 400:
{
  "success": false,
  "error": {
    "code": "INVALID_STATUS",
    "message": "Invalid maintenance request status"
  }
}

Response 403:
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "Only technicians are allowed to update the maintenance request status"
  }
}

## 5. Technical Constraints

- Max response time: 500ms p95.
- Rate limit: 100 requests/minute per user.
- Only users with the TECHNICIAN role can receive and update maintenance requests.
- Admin or Building Management is responsible for creating/sending maintenance requests.
- The technician is responsible for receiving and handling maintenance requests.
- Every status update must be saved into the work history.
- Work history must not be deleted after being saved.
- Valid statuses include:
  - PENDING: Waiting for technician acceptance
  - IN_PROGRESS: Being handled
  - COMPLETED: Completed
  - CANCELLED: Cancelled
- When the status is COMPLETED, technicalAction is required.
- Issue description must not exceed 1000 characters.
- Technical action content must not exceed 2000 characters.
- The system must record createdAt, createdBy, updatedAt, and updatedBy.
- Technicians can only view requests belonging to the apartment building or area assigned to them.

## 6. Out of Scope

- Creating maintenance requests by Admin or Building Management will be described in a separate feature.
- Automatic technician assignment is not included in this feature.
- Uploading before/after maintenance images is not included in the current scope.
- Sending notifications via email/SMS/Zalo is not included in the current scope.
- Resident satisfaction rating after maintenance completion will be handled in a future sprint.