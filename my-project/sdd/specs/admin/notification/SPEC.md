# Feature: Resident Notification Management

**Status:** Draft
**Author:** [Name] | **Reviewer:** [Name] | **Date:** [YYYY-MM-DD]
**Priority:** High

---

## 1. Business Context

The apartment management system needs to provide a notification function so that the Admin can quickly and centrally deliver official information to residents.

This feature supports sending notifications for content such as maintenance schedules, service fee notices, apartment regulations, technical incidents, or emergency announcements.

This function helps improve communication efficiency between the Building Management Board and residents, while reducing dependence on manual notification methods.

---

## 2. User Stories

### Story 1: Create and send notifications

As an Admin,
I want to create and send notifications to residents
so that residents can receive important information from the Admin.

### Story 2: Send notifications by building, floor, or apartment

As an Admin,
I want to send notifications by building, floor, or apartment
so that only relevant residents receive the notification.

### Story 4: Validate incomplete notification information

As an Admin,
when the notification information is incomplete,
I want the system to reject sending the notification and display an appropriate error.

### Story 5: Validate non-existing target audience

As an Admin,
when the target audience does not exist,
I want the system to reject sending the notification.

---

## 3. Acceptance Criteria (EARS)

### Create notification successfully

**WHEN** Admin submits the notification form with valid data
**THE SYSTEM SHALL** create the notification **AND** return HTTP `201`.

---

### Send notification to all residents

**WHEN** Admin selects `targetType = ALL`
**THE SYSTEM SHALL** send the notification to all active residents.

---

### Send notification by building

**WHEN** Admin selects `targetType = BUILDING`
**THE SYSTEM SHALL** send the notification only to residents belonging to the selected building.

---

### Send notification by floor

**WHEN** Admin selects `targetType = FLOOR`
**THE SYSTEM SHALL** send the notification only to residents belonging to the selected floor.

---

### Send notification by apartment

**WHEN** Admin selects `targetType = APARTMENT`
**THE SYSTEM SHALL** send the notification only to residents belonging to the selected apartment.

---

### Validate title

**WHEN** Admin submits the notification form with an empty title
**THE SYSTEM SHALL** return HTTP `400` with error code `NOTIFICATION_TITLE_REQUIRED`.

---

### Validate content

**WHEN** Admin submits the notification form with empty content
**THE SYSTEM SHALL** return HTTP `400` with error code `NOTIFICATION_CONTENT_REQUIRED`.

---

### Validate target audience

**WHEN** Admin submits the notification form without a target audience
**THE SYSTEM SHALL** return HTTP `400` with error code `NOTIFICATION_TARGET_REQUIRED`.

---

### Validate non-existing target audience

**WHEN** Admin submits the notification form with a non-existing building, floor, or apartment
**THE SYSTEM SHALL** return HTTP `400` with error code `NOTIFICATION_TARGET_NOT_FOUND`.

---

### View notification list

**WHEN** Resident requests the notification list
**THE SYSTEM SHALL** return notifications applicable to that resident.

---

### Authorization

**WHILE** user role is Resident
**THE SYSTEM SHALL** prevent creating, updating, or deleting notifications.

**WHILE** user role is not Admin or Manager
**THE SYSTEM SHALL** prevent creating notifications.

---

## 4. API Contract

### Endpoint: `POST /api/v1/notifications`

#### Request

```json
{
  "title": "Elevator maintenance notice",
  "content": "The elevator in Building A will be maintained from 8:00 AM to 10:00 AM tomorrow.",
  "targetType": "ALL | BUILDING | FLOOR | APARTMENT",
  "buildingId": 1,
  "floorNumber": 10,
  "apartmentId": 101,
  "priority": "LOW | NORMAL | HIGH | URGENT"
}
```

#### Response 201

```json
{
  "success": true,
  "data": {
    "id": 1,
    "title": "Elevator maintenance notice",
    "targetType": "BUILDING",
    "priority": "HIGH",
    "createdAt": "2026-05-31T10:00:00"
  }
}
```

#### Response 400

```json
{
  "success": false,
  "error": {
    "code": "NOTIFICATION_INVALID_DATA",
    "message": "Invalid notification data"
  }
}
```

#### Response 401

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "User is not logged in"
  }
}
```

#### Response 403

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You do not have permission to send notifications"
  }
}
```

---

### Endpoint: `GET /api/v1/notifications`

#### Response 200

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "title": "Elevator maintenance notice",
      "content": "The elevator in Building A will be maintained from 8:00 AM to 10:00 AM tomorrow.",
      "priority": "HIGH",
      "createdAt": "2026-05-31T10:00:00"
    }
  ]
}
```

---

## 5. Technical Constraints

* Only Admin/Building Management users are allowed to create notifications.
* Residents can only view notifications within their own applicable scope.
* `title` is required and must not exceed `255` characters.
* `content` is required and must not exceed `2000` characters.
* `targetType` only supports: `ALL`, `BUILDING`, `FLOOR`, `APARTMENT`.
* `BUILDING` requires `buildingId`.
* `FLOOR` requires `buildingId` and `floorNumber`.
* `APARTMENT` requires `apartmentId`.
* All APIs must require an authentication token.
* The system must store `createdAt` and `createdBy`.
* Create, update, and delete actions must be recorded in the audit log.
* Maximum response time: `500ms` at `p95`.
* Rate limit: `100 requests/minute/user`.

---

## 6. Out of Scope

* Tracking read/unread status.
* Statistics on the percentage of residents who have viewed the notification.
* Sending SMS, Email, or Zalo messages.
* Real-time push notifications.
* Chat between residents and the Building Management Board.
* Managing resident requests or feedback.
* AI-assisted notification content generation.
