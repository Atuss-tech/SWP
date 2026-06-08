# Feature: Resident Notification Management for Building Management Board

Status: Draft
Author: [Name] | Reviewer: [Name] | Date: [YYYY-MM-DD]
Priority: High

---

## 1. Business Context

The Building Management Board needs a feature to create and send official notifications to residents within the building assigned to them. These notifications may include maintenance schedules, service fee notices, apartment regulations, technical issues, operational updates, or emergency announcements.

This feature supports the business goal of improving apartment operation efficiency, reducing manual communication, and ensuring that residents only receive notifications relevant to their building, floor, or apartment.

---

## 2. User Stories

### Story 1 (Happy Path)

As a Building Management Board user,
I want to create and send notifications to residents in my assigned building
so that residents can receive official and timely information from the Building Management Board.

### Story 2 (Happy Path)

As a Building Management Board user,
I want to send notifications to all residents in my assigned building
so that all residents within my management scope receive important information.

### Story 3 (Happy Path)

As a Building Management Board user,
I want to send notifications by floor or apartment
so that only relevant residents receive the appropriate notification.

### Story 4 (Edge Case)

As a Building Management Board user,
when notification information is incomplete or invalid,
I want the system to reject the request and display an appropriate error.

### Story 5 (Edge Case)

As a Building Management Board user,
when the selected floor or apartment does not exist in my assigned building,
I want the system to reject the notification request.

### Story 6 (Edge Case)

As a Building Management Board user,
when I attempt to send a notification outside my assigned building scope,
I want the system to reject the request.

---

## 3. Acceptance Criteria (EARS)

### Create Notification Successfully

WHEN Building Management Board user submits notification form with valid data
THE SYSTEM SHALL create notification AND return HTTP 201.

### Send Notification to All Residents in Assigned Building

WHEN Building Management Board user submits notification form with `targetType = ALL`
THE SYSTEM SHALL send notification to all active residents in the assigned building AND return HTTP 201.

### Send Notification by Floor

WHEN Building Management Board user submits notification form with `targetType = FLOOR` and valid `floorNumber`
THE SYSTEM SHALL send notification to residents of the selected floor in the assigned building AND return HTTP 201.

### Send Notification by Apartment

WHEN Building Management Board user submits notification form with `targetType = APARTMENT` and valid `apartmentId`
THE SYSTEM SHALL send notification to residents of the selected apartment in the assigned building AND return HTTP 201.

### Validate Required Title

WHEN Building Management Board user submits notification form with empty title
THE SYSTEM SHALL return HTTP 400 with error code `NOTIFICATION_TITLE_REQUIRED`.

### Validate Title Length

WHEN Building Management Board user submits notification form with title longer than 255 characters
THE SYSTEM SHALL return HTTP 400 with error code `NOTIFICATION_TITLE_TOO_LONG`.

### Validate Required Content

WHEN Building Management Board user submits notification form with empty content
THE SYSTEM SHALL return HTTP 400 with error code `NOTIFICATION_CONTENT_REQUIRED`.

### Validate Content Length

WHEN Building Management Board user submits notification form with content longer than 2000 characters
THE SYSTEM SHALL return HTTP 400 with error code `NOTIFICATION_CONTENT_TOO_LONG`.

### Validate Required Target Type

WHEN Building Management Board user submits notification form without targetType
THE SYSTEM SHALL return HTTP 400 with error code `NOTIFICATION_TARGET_REQUIRED`.

### Validate Invalid Target Type

WHEN Building Management Board user submits notification form with invalid targetType
THE SYSTEM SHALL return HTTP 400 with error code `NOTIFICATION_TARGET_INVALID`.

### Validate Required Floor Number

WHEN Building Management Board user submits notification form with `targetType = FLOOR` but missing floorNumber
THE SYSTEM SHALL return HTTP 400 with error code `FLOOR_NUMBER_REQUIRED`.

### Validate Required Apartment ID

WHEN Building Management Board user submits notification form with `targetType = APARTMENT` but missing apartmentId
THE SYSTEM SHALL return HTTP 400 with error code `APARTMENT_ID_REQUIRED`.

### Validate Non-existing Floor

WHEN Building Management Board user submits notification form with non-existing floorNumber in assigned building
THE SYSTEM SHALL return HTTP 400 with error code `FLOOR_NOT_FOUND`.

### Validate Non-existing Apartment

WHEN Building Management Board user submits notification form with non-existing apartmentId in assigned building
THE SYSTEM SHALL return HTTP 400 with error code `APARTMENT_NOT_FOUND`.

### Prevent Sending Notification Outside Assigned Building Scope

WHEN Building Management Board user attempts to send notification outside assigned building scope
THE SYSTEM SHALL return HTTP 403 with error code `BUILDING_ACCESS_DENIED`.

### Validate Unauthenticated User

WHILE user is unauthenticated
THE SYSTEM SHALL prevent creating notification AND return HTTP 401 with error code `UNAUTHORIZED`.

### Validate Non-Building Management Board User

WHILE user role is not Building Management Board
THE SYSTEM SHALL prevent creating notification AND return HTTP 403 with error code `FORBIDDEN`.

### View Notification List

WHEN Building Management Board user requests notification list
THE SYSTEM SHALL return only notifications created within assigned building scope.

---

## 4. API Contract

### Endpoint: POST /api/v1/management/notifications

### Request

```json
{
  "title": "Elevator Maintenance Notice",
  "content": "The elevator will be under maintenance from 8:00 AM to 10:00 AM tomorrow.",
  "targetType": "ALL | FLOOR | APARTMENT",
  "floorNumber": 10,
  "apartmentId": 101,
  "priority": "LOW | NORMAL | HIGH | URGENT"
}
```

### Field Rules

```text
title: string, required, max 255 characters
content: string, required, max 2000 characters
targetType: string, required, allowed values: ALL, FLOOR, APARTMENT
floorNumber: number, required when targetType = FLOOR
apartmentId: number, required when targetType = APARTMENT
priority: string, optional, default NORMAL, allowed values: LOW, NORMAL, HIGH, URGENT
```

### Business Rule

```text
The system SHALL determine buildingId from the authenticated Building Management Board account.
Building Management Board users are not allowed to manually select or override buildingId.
```

### Response 201

```json
{
  "success": true,
  "data": {
    "id": 1,
    "title": "Elevator Maintenance Notice",
    "targetType": "ALL",
    "priority": "HIGH",
    "buildingId": 1,
    "createdAt": "2026-05-31T10:00:00",
    "createdBy": 5
  }
}
```

### Response 400

```json
{
  "success": false,
  "error": {
    "code": "NOTIFICATION_INVALID_DATA",
    "message": "Invalid notification data"
  }
}
```

### Response 400 — Missing Title

```json
{
  "success": false,
  "error": {
    "code": "NOTIFICATION_TITLE_REQUIRED",
    "message": "Notification title is required"
  }
}
```

### Response 400 — Missing Content

```json
{
  "success": false,
  "error": {
    "code": "NOTIFICATION_CONTENT_REQUIRED",
    "message": "Notification content is required"
  }
}
```

### Response 400 — Invalid Target

```json
{
  "success": false,
  "error": {
    "code": "NOTIFICATION_TARGET_INVALID",
    "message": "Notification target is invalid"
  }
}
```

### Response 401

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "User is not authenticated"
  }
}
```

### Response 403

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "User does not have permission to manage resident notifications"
  }
}
```

### Response 403 — Building Access Denied

```json
{
  "success": false,
  "error": {
    "code": "BUILDING_ACCESS_DENIED",
    "message": "Building Management Board user is not allowed to send notifications outside the assigned building"
  }
}
```

---

### Endpoint: GET /api/v1/management/notifications

### Response 200

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "title": "Elevator Maintenance Notice",
      "content": "The elevator will be under maintenance from 8:00 AM to 10:00 AM tomorrow.",
      "targetType": "ALL",
      "priority": "HIGH",
      "buildingId": 1,
      "createdAt": "2026-05-31T10:00:00",
      "createdBy": 5
    }
  ]
}
```

### Response 401

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "User is not authenticated"
  }
}
```

### Response 403

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "User does not have permission to view notification list"
  }
}
```

---

## 5. Technical Constraints

* This feature is designed for Building Management Board users.
* All APIs must require an authentication token.
* Only users with the Building Management Board role can create and view management notifications.
* Building Management Board users can only operate within the building assigned to them by Admin.
* The system must determine `buildingId` from the authenticated Building Management Board account.
* The request must not allow Building Management Board users to manually select or override `buildingId`.
* Residents are not allowed to create, update, or delete notifications.
* `title` is required and must not exceed 255 characters.
* `content` is required and must not exceed 2000 characters.
* `targetType` only supports: `ALL`, `FLOOR`, `APARTMENT`.
* `ALL` means all active residents in the assigned building.
* `FLOOR` requires `floorNumber`.
* `APARTMENT` requires `apartmentId`.
* `floorNumber` must belong to the assigned building.
* `apartmentId` must belong to the assigned building.
* The system must store `createdAt`, `createdBy`, `updatedAt`, and `updatedBy`.
* Create, update, and delete actions must be recorded in the audit log.
* Max response time: 500ms p95.
* Rate limit: 100 requests/minute per user.

---

## 6. Out of Scope

* Admin creating system-wide notifications.
* Admin assigning Building Management Board users to buildings.
* Resident viewing notifications.
* Read/unread notification tracking.
* Notification view-rate statistics.
* SMS, Email, or Zalo notification delivery.
* Real-time push notifications.
* Chat between residents and the Building Management Board.
* Resident request/complaint management.
* AI-assisted notification content generation.
