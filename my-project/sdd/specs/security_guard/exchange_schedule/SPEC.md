# Feature: Security Guard Requests Duty Shift Exchange

**Status:** Draft
**Author:** [Name] | **Reviewer:** [Name] | **Date:** [YYYY-MM-DD]
**Priority:** High

---

## 1. Business Context

This feature is needed so that Security Guards can proactively request a duty shift exchange when they are unable to work an assigned shift. Instead of reporting the issue manually through phone calls or messages, the system will record the request, send it to the Admin for approval, and automatically update the duty schedule after approval.

This feature supports the project business goal of **digitizing security staff management, reducing mistakes in duty schedule changes, improving transparency, and helping the Admin control shift updates in the apartment management system**.

This feature is directly linked to:

**Feature: Security Guard Views Personal Schedule Assigned by Admin**

Main linked flow:

**Security Guard views personal duty schedule**
→ **Selects the duty shift to exchange**
→ **Submits a shift exchange request**
→ **Admin approves or rejects the request**
→ **System updates the duty schedule**

---

## 2. User Stories

### Story 1 — Happy Path

As a **Security Guard**, I want to **select a duty shift from my personal schedule and submit a shift exchange request with another Security Guard** so that **I can request a shift change when I cannot work the assigned shift**.

### Story 2 — Edge Case

As a **Security Guard**, when **the duty shift has already started, has been completed, has been cancelled, or already has a pending exchange request**, I want to **receive a clear message explaining why I cannot submit a shift exchange request** so that **I do not submit invalid or duplicate requests**.

### Story 3 — Admin Approval

As an **Admin**, I want to **view, approve, or reject shift exchange requests submitted by Security Guards** so that **I can control schedule changes and ensure that the updated duty schedule remains valid**.

### Story 4 — Schedule Update After Approval

As a **Security Guard**, when **the Admin approves my shift exchange request**, I want to **have my personal duty schedule updated correctly** so that **I know which shifts I still need to work and which shifts have been transferred to another guard**.

---

## 3. Acceptance Criteria — EARS

### 3.1. Open Shift Exchange Request from Personal Schedule

WHEN **the Security Guard logs in and accesses the “My Duty Schedule” screen**
THE SYSTEM SHALL **display the list of duty shifts assigned by the Admin to the currently logged-in Security Guard**.

WHEN **the Security Guard selects a specific duty shift from the “My Duty Schedule” screen**
THE SYSTEM SHALL **display the shift details including duty date, start time, end time, building, duty location, note, and shift status**.

WHEN **the selected duty shift has status `UPCOMING`**
THE SYSTEM SHALL **display the “Request Shift Exchange” button**.

WHEN **the selected duty shift has status `ONGOING`, `COMPLETED`, `CANCELLED`, or `CHANGED`**
THE SYSTEM SHALL **hide or disable the “Request Shift Exchange” button**.

WHILE **the Security Guard is viewing the personal duty schedule**
THE SYSTEM SHALL **only allow the Security Guard to submit a shift exchange request for a duty shift that belongs to their own account**.

---

### 3.2. Create Shift Exchange Request

WHEN **the Security Guard opens the shift exchange request form from a valid duty shift**
THE SYSTEM SHALL **automatically retrieve the selected shift information from `guard_schedules` and display it on the form**.

WHEN **the Security Guard selects another guard to exchange the shift with**
THE SYSTEM SHALL **validate that the selected guard exists and has the role `SECURITY_GUARD`**.

WHEN **the Security Guard selects themselves as the target guard**
THE SYSTEM SHALL **return HTTP 400 with error code `TARGET_GUARD_INVALID`**.

WHEN **the Security Guard selects a guard who already has a conflicting duty schedule at the same time**
THE SYSTEM SHALL **return HTTP 400 with error code `TARGET_GUARD_SCHEDULE_CONFLICT`**.

WHEN **the Security Guard submits the shift exchange request form with valid data**
THE SYSTEM SHALL **create a new shift exchange request with status `PENDING` AND return HTTP 201**.

WHEN **the Security Guard submits the form without selecting a target guard**
THE SYSTEM SHALL **return HTTP 400 with error code `TARGET_GUARD_REQUIRED`**.

WHEN **the Security Guard submits the form without entering a reason**
THE SYSTEM SHALL **return HTTP 400 with error code `REASON_REQUIRED`**.

WHEN **the Security Guard already has a pending shift exchange request for the same duty shift**
THE SYSTEM SHALL **return HTTP 400 with error code `DUPLICATE_PENDING_REQUEST`**.

---

### 3.3. Admin Approves or Rejects Shift Exchange Request

WHEN **the Admin accesses the shift exchange request management screen**
THE SYSTEM SHALL **display the list of shift exchange requests submitted by Security Guards**.

WHEN **the Admin views the details of a shift exchange request**
THE SYSTEM SHALL **display the original duty shift, requesting Security Guard, target Security Guard, exchange reason, request status, and request submission time**.

WHEN **the Admin approves a shift exchange request with status `PENDING`**
THE SYSTEM SHALL **update the request status to `APPROVED` AND update the duty schedule in the `guard_schedules` table**.

WHEN **the Admin rejects a shift exchange request with status `PENDING`**
THE SYSTEM SHALL **update the request status to `REJECTED` AND save the Admin response note if provided**.

WHEN **the Admin approves a request but the duty shift has already started, been completed, been cancelled, or been changed**
THE SYSTEM SHALL **return HTTP 400 with error code `REQUEST_NO_LONGER_VALID`**.

WHEN **a non-Admin user attempts to approve or reject a shift exchange request**
THE SYSTEM SHALL **return HTTP 403 Forbidden**.

---

### 3.4. Update Duty Schedule After Admin Approval

WHEN **the Admin successfully approves a shift exchange request**
THE SYSTEM SHALL **transfer the duty shift from the requesting Security Guard to the selected target Security Guard**.

WHEN **the duty schedule is updated after Admin approval**
THE SYSTEM SHALL **display the newly assigned duty shift in the “My Duty Schedule” screen of the target Security Guard**.

WHEN **the requesting Security Guard views the “My Duty Schedule” screen after the request is approved**
THE SYSTEM SHALL **not display the exchanged shift as an active assigned shift for that guard, or display it with status `CHANGED` depending on the schedule history rule**.

WHEN **the target Security Guard views the “My Duty Schedule” screen after the request is approved**
THE SYSTEM SHALL **display the newly assigned shift with status `UPCOMING` if the shift has not started yet**.

---

### 3.5. Authorization and Security

WHEN **an unauthenticated user accesses the shift exchange request API**
THE SYSTEM SHALL **return HTTP 401 Unauthorized**.

WHEN **a user without the `SECURITY_GUARD` role creates a shift exchange request**
THE SYSTEM SHALL **return HTTP 403 Forbidden**.

WHEN **a Security Guard attempts to create a shift exchange request for another guard’s duty schedule**
THE SYSTEM SHALL **return HTTP 403 Forbidden**.

WHEN **a Security Guard attempts to view another guard’s shift exchange requests**
THE SYSTEM SHALL **return HTTP 403 Forbidden**.

WHILE **a shift exchange request is in `PENDING` status**
THE SYSTEM SHALL **not allow another shift exchange request to be created for the same duty shift**.

---

## 4. API Contract

### 4.1. Create Shift Exchange Request

**Endpoint:** `POST /api/v1/security-guards/me/shift-exchange-requests`

**Request:**

```json
{
  "scheduleId": 1,
  "targetGuardId": 5,
  "reason": "I have a personal emergency and cannot work this shift."
}
```

**Response 201:**

```json
{
  "success": true,
  "data": {
    "id": 10,
    "scheduleId": 1,
    "requestingGuardId": 2,
    "requestingGuardName": "Nguyen Van A",
    "targetGuardId": 5,
    "targetGuardName": "Tran Van B",
    "workDate": "2026-06-10",
    "startTime": "08:00",
    "endTime": "16:00",
    "buildingName": "Green Park Apartment",
    "dutyLocation": "Main Lobby - Block A",
    "reason": "I have a personal emergency and cannot work this shift.",
    "status": "PENDING",
    "createdAt": "2026-06-06T10:30:00"
  }
}
```

**Response 400:**

```json
{
  "success": false,
  "error": {
    "code": "TARGET_GUARD_SCHEDULE_CONFLICT",
    "message": "The selected Security Guard has a conflicting duty schedule."
  }
}
```

**Response 401:**

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "User is not authenticated."
  }
}
```

**Response 403:**

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You do not have permission to perform this action."
  }
}
```

---

### 4.2. Get My Shift Exchange Requests

**Endpoint:** `GET /api/v1/security-guards/me/shift-exchange-requests`

**Response 200:**

```json
{
  "success": true,
  "data": [
    {
      "id": 10,
      "scheduleId": 1,
      "targetGuardName": "Tran Van B",
      "workDate": "2026-06-10",
      "startTime": "08:00",
      "endTime": "16:00",
      "status": "PENDING",
      "createdAt": "2026-06-06T10:30:00"
    }
  ]
}
```

---

### 4.3. Admin Gets Shift Exchange Requests

**Endpoint:** `GET /api/v1/admin/shift-exchange-requests`

**Response 200:**

```json
{
  "success": true,
  "data": [
    {
      "id": 10,
      "requestingGuardName": "Nguyen Van A",
      "targetGuardName": "Tran Van B",
      "buildingName": "Green Park Apartment",
      "workDate": "2026-06-10",
      "startTime": "08:00",
      "endTime": "16:00",
      "status": "PENDING",
      "createdAt": "2026-06-06T10:30:00"
    }
  ]
}
```

---

### 4.4. Admin Approves Shift Exchange Request

**Endpoint:** `PATCH /api/v1/admin/shift-exchange-requests/{requestId}/approve`

**Request:**

```json
{
  "adminNote": "The schedule has been checked and the shift exchange is approved."
}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 10,
    "status": "APPROVED",
    "approvedBy": "Admin",
    "approvedAt": "2026-06-06T11:00:00",
    "message": "The shift exchange request has been approved and the duty schedule has been updated."
  }
}
```

---

### 4.5. Admin Rejects Shift Exchange Request

**Endpoint:** `PATCH /api/v1/admin/shift-exchange-requests/{requestId}/reject`

**Request:**

```json
{
  "adminNote": "The shift exchange cannot be approved because staff coverage must remain unchanged in the assigned area."
}
```

**Response 200:**

```json
{
  "success": true,
  "data": {
    "id": 10,
    "status": "REJECTED",
    "rejectedBy": "Admin",
    "rejectedAt": "2026-06-06T11:10:00",
    "message": "The shift exchange request has been rejected."
  }
}
```

---

## 5. Technical Constraints

* Max response time: **500ms p95** for creating, viewing, approving, and rejecting shift exchange requests.
* Rate limit: **100 requests/minute per user**.
* Only users with the `SECURITY_GUARD` role can create shift exchange requests.
* Only users with the `ADMIN` role can approve or reject shift exchange requests.
* One duty shift can have only **one `PENDING` shift exchange request** at a time.
* The system must not allow shift exchange if the duty shift has already started or ended.
* The system must not allow shift exchange if the selected target Security Guard has a conflicting duty schedule.
* When the Admin approves a request, updating `shift_exchange_requests` and `guard_schedules` must be handled in the same transaction.
* If the duty schedule update fails, the shift exchange request status must not be changed to `APPROVED`.
* The system must record change history so that the Admin can review schedule changes later.
* The API must verify data ownership and must not trust `guardId` sent from the client.
* `scheduleId` must be checked against the currently logged-in Security Guard account.
* Time data must use the same system timezone, for example `Asia/Ho_Chi_Minh`.

---

## 6. Out of Scope

* Automatically suggesting suitable Security Guards for shift exchange — planned for a future sprint.
* Allowing the selected target Security Guard to confirm acceptance before sending the request to Admin — separate feature.
* Calculating salary or allowances after shift exchange — belongs to the attendance/payroll module.
* Sending notifications through Zalo, SMS, or Email — separate notification feature.
* Exchanging multiple shifts across multiple days — not included in this feature.
* Automatically exchanging shifts without Admin approval — not supported in the current version.
* Integrating duty schedules with attendance devices — belongs to the attendance module.
