# Feature: Resident Receives Notifications from Admin or Assigned Building Management

Status: Draft
Author: [Tên] | Reviewer: [Tên] | Date: [YYYY-MM-DD]
Priority: High

## 1. Business Context

Residents need to receive important announcements from the apartment system, such as maintenance schedules, payment reminders, service interruptions, emergency notices, or general building updates.

This feature allows Admin and the assigned Building Management team to send notifications to residents in the correct apartment complex. It helps improve communication, reduce missed information, and support faster interaction between residents and building management.

This feature supports the business goal of improving resident experience, increasing management efficiency, and reducing manual communication through phone calls, paper notices, or social media groups.

## 2. User Stories

### Story 1 (Happy Path):

As a resident, I want to receive notifications from Admin or my assigned Building Management team so that I can stay updated with important apartment-related information.

### Story 2 (Edge Case):

As a resident, when a notification is sent to another apartment complex, I want the system to prevent me from viewing it so that resident information remains relevant and secure.

## 3. Acceptance Criteria (EARS)

### AC1: Resident receives notification from Admin

WHEN Admin sends a notification to all residents or to a specific apartment complex, building, floor, or apartment,
THE SYSTEM SHALL deliver the notification to all matching residents AND show it in their notification list.

### AC2: Resident receives notification from assigned Building Management

WHEN Building Management sends a notification to residents,
THE SYSTEM SHALL check the apartment complex assigned to that Building Management user AND only deliver the notification to residents in that apartment complex.

### AC3: Resident views notification list

WHEN resident opens the notification page,
THE SYSTEM SHALL display notifications sorted by newest first AND show title, preview content, sender, sent time, priority, and read/unread status.

### AC4: Resident views notification detail

WHEN resident selects a notification,
THE SYSTEM SHALL display the full notification content AND mark the notification as read for that resident.

### AC5: Resident sees unread count

WHEN resident logs in or opens the dashboard,
THE SYSTEM SHALL display the number of unread notifications.

### AC6: Unauthorized access to unrelated notification

WHEN resident tries to access a notification that does not belong to their apartment complex, building, floor, or apartment,
THE SYSTEM SHALL return HTTP 403 with error code NOTIFICATION_ACCESS_DENIED.

### AC7: Notification not found

WHEN resident requests a notification ID that does not exist,
THE SYSTEM SHALL return HTTP 404 with error code NOTIFICATION_NOT_FOUND.

### AC8: Empty notification list

WHEN resident has no notifications,
THE SYSTEM SHALL display an empty state message: "No notifications available."

### AC9: Invalid notification request

WHEN user submits a request with invalid notification ID,
THE SYSTEM SHALL return HTTP 400 with error code INVALID_NOTIFICATION_ID.

### AC10: Resident restriction

WHILE user is logged in as resident,
THE SYSTEM SHALL NOT allow the user to create, update, or delete notifications.

## 4. API Contract

### Endpoint 1: Get Resident Notifications

Endpoint: GET /api/v1/resident/notifications

Query Parameters:

```json
{
  "page": "number, optional",
  "size": "number, optional",
  "status": "string, optional: all | read | unread"
}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "totalUnread": 3,
    "notifications": [
      {
        "id": 1,
        "title": "Water Supply Interruption Notice",
        "preview": "The water supply will be interrupted from 9:00 AM...",
        "senderName": "Building Management A",
        "senderRole": "BUILDING_MANAGEMENT",
        "priority": "HIGH",
        "isRead": false,
        "createdAt": "2026-06-07T09:00:00"
      }
    ],
    "pagination": {
      "page": 0,
      "size": 10,
      "totalElements": 25,
      "totalPages": 3
    }
  }
}
```

Response 401:

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Please log in to continue."
  }
}
```

---

### Endpoint 2: Get Notification Detail

Endpoint: GET /api/v1/resident/notifications/{notificationId}

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "title": "Water Supply Interruption Notice",
    "content": "The water supply will be interrupted from 9:00 AM to 12:00 PM for maintenance.",
    "senderName": "Building Management A",
    "senderRole": "BUILDING_MANAGEMENT",
    "priority": "HIGH",
    "isRead": true,
    "createdAt": "2026-06-07T09:00:00"
  }
}
```

Response 400:

```json
{
  "success": false,
  "error": {
    "code": "INVALID_NOTIFICATION_ID",
    "message": "Invalid notification ID."
  }
}
```

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "NOTIFICATION_ACCESS_DENIED",
    "message": "You do not have permission to view this notification."
  }
}
```

Response 404:

```json
{
  "success": false,
  "error": {
    "code": "NOTIFICATION_NOT_FOUND",
    "message": "Notification not found."
  }
}
```

---

### Endpoint 3: Mark Notification as Read

Endpoint: PATCH /api/v1/resident/notifications/{notificationId}/read

Response 200:

```json
{
  "success": true,
  "data": {
    "notificationId": 1,
    "isRead": true,
    "readAt": "2026-06-07T10:15:00"
  }
}
```

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "NOTIFICATION_ACCESS_DENIED",
    "message": "You do not have permission to update this notification."
  }
}
```

---

### Endpoint 4: Get Unread Notification Count

Endpoint: GET /api/v1/resident/notifications/unread-count

Response 200:

```json
{
  "success": true,
  "data": {
    "totalUnread": 3
  }
}
```

## 5. Technical Constraints

* Max response time: 500ms p95 for notification list and unread count.
* Rate limit: 100 requests/minute per user.
* Notification list must support pagination.
* Resident can only access notifications assigned to their apartment complex, building, floor, apartment, or all residents.
* Read/unread status must be stored per resident.
* Building Management can only send notifications to residents in the apartment complex assigned by Admin.
* The system must prevent duplicate notification delivery records for the same resident and notification.
* Notification APIs must require authentication.
* Access control must be checked on every notification detail request.
* Large notification delivery should use batch insert or background job if the number of residents is high.

## 6. Out of Scope

* Push notifications on mobile app — will be handled in a future sprint.
* Email notification integration — separate spec.
* SMS/Zalo OA notification integration — separate spec.
* Resident reply or comment on notifications — separate feature.
* Notification scheduling — future enhancement.
* Notification templates — future enhancement.
* Attachment support for images or PDF files — future enhancement.
* Admin/BQL notification creation screen — separate feature spec.
