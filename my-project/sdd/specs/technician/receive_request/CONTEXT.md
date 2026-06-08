# Feature: Technician Receives Maintenance Requests from Admin or Building Management

## 1. User Problem / Pain Points

The apartment management system needs a clear process for handling maintenance requests created by Admin or Building Management.

In real apartment operations, residents may report issues such as broken air conditioners, water leakage, electrical problems, elevator issues, damaged equipment, or other facility problems. Admin or Building Management is responsible for creating and sending these maintenance requests to the technical staff.

However, if the system does not provide a structured feature for technicians to receive, view, and update maintenance requests, the maintenance process may depend on phone calls, chat messages, paper notes, or verbal communication. This can cause missing requests, unclear work status, delayed handling, and incomplete work history.

Technicians need to know exactly which apartment or room has a problem, what the issue is, when the request was received, who created the request, and what actions have already been taken. Admin and Building Management also need to monitor whether each request is pending, being handled, completed, cancelled, or blocked by permission rules.

If technicians can freely edit completed requests or update requests outside their assigned apartment building or area, the system may lose data integrity. Incorrect updates can cause wrong maintenance history, unclear responsibility, and difficulty when reviewing past work.

The user is facing the following main problems:

* Technicians need a formal way to receive maintenance requests from Admin or Building Management.
* Technicians need to view all assigned maintenance requests in one place.
* Technicians need to understand the exact apartment, room, and issue before handling the request.
* Admin and Building Management need to track the progress of each maintenance request.
* Requests may be missed if they are sent through unofficial channels.
* Maintenance progress may not be updated on time.
* Work history may be incomplete if technicians do not record their technical actions.
* Admin may not know which technician updated the request.
* Building Management may not know whether the issue is pending, in progress, or completed.
* A technician may try to update a request that does not belong to their assigned building or area.
* A non-technician user may try to update maintenance request status.
* A completed request may be modified incorrectly after completion.
* A technician may mark a request as completed without entering the technical action.
* The system may lose important maintenance evidence if work history is not saved.
* The system needs a reliable way to ensure that every status update is recorded with updatedBy and updatedAt.
* The system needs to prevent unauthorized updates to maintenance requests.
* The system needs to keep maintenance history accurate for later review.

---

## 2. Feature Goals

Build a maintenance request receiving feature that includes:

* Allow technicians to receive maintenance requests sent by Admin or Building Management.
* Allow technicians to view a list of maintenance requests assigned to their apartment building or area.
* Allow technicians to view maintenance request details.
* Display apartment/room information, issue description, status, received date, creator information, and work history.
* Allow technicians to update request status from `PENDING` to `IN_PROGRESS`.
* Allow technicians to update request status to `COMPLETED` after entering technical action details.
* Require technical action content before a request can be completed.
* Save every status update into the work history.
* Save every technical action into the work history.
* Prevent non-technician users from updating request status.
* Prevent technicians from viewing or updating requests outside their assigned building or area.
* Prevent completed requests from being modified freely.
* Allow Admin or Building Management permission to handle special cases for completed requests.
* Keep enough work history for Admin and Building Management to review the full maintenance process.
* Reduce manual communication between technicians and Building Management.
* Avoid missing maintenance requests.
* Improve transparency in maintenance handling.
* Ensure that all maintenance actions are auditable.

---

## 3. Primary Users

### Admin

Admin is responsible for managing the apartment system and may create or send maintenance requests to technicians.

Admin can:

* Create maintenance requests in a separate feature.
* Send maintenance requests to technicians.
* View maintenance request status.
* View request details.
* View apartment/room information.
* View work history.
* View who updated the request.
* View when the request was updated.
* Monitor whether requests are pending, in progress, completed, or cancelled.
* Review completed maintenance requests.
* Handle special cases if a completed request needs correction.
* Check whether technicians are handling requests properly.

Admin cannot in this feature:

* Use this feature as the main maintenance request creation feature.
* Delete work history after it has been saved.
* Ignore permission and audit requirements.
* Use this feature as the full technician assignment module.
* Use this feature as the notification module.

### Building Management

Building Management is responsible for managing apartment operations and sending maintenance requests when incidents occur.

Building Management can:

* Create or send maintenance requests in a separate feature.
* View request progress.
* View request details.
* View current request status.
* View technician work history.
* Check whether the request has been completed.
* Review technical actions after completion.
* Coordinate with residents if needed.
* Monitor issues in their assigned apartment building.

Building Management cannot in this feature:

* Directly perform technician work.
* Update technical actions as a technician.
* Delete technician work history.
* Modify completed request history freely.
* Use this feature as the full incident reporting module.
* Use this feature as the resident feedback module.

### Technician

Technician is the primary user who receives and handles maintenance requests.

Technician can:

* Log into the system.
* Access the maintenance request list.
* View maintenance requests sent by Admin or Building Management.
* View only requests belonging to their assigned apartment building or area.
* View apartment/room information.
* View short and detailed issue descriptions.
* View request status.
* View received date.
* View who created the request.
* View work history.
* Start handling a request by updating status from `PENDING` to `IN_PROGRESS`.
* Complete a request by updating status to `COMPLETED`.
* Enter technical action details before completing the request.
* Save technical actions into work history.
* Track their own maintenance work.

Technician cannot:

* Create maintenance requests in this feature.
* View requests outside their assigned apartment building or area.
* Update requests outside their assigned apartment building or area.
* Update status without the `TECHNICIAN` role.
* Mark a request as `COMPLETED` without entering technical action.
* Freely modify a completed request.
* Delete work history.
* Change createdBy or receivedDate.
* Manually override another technician’s work history.
* Access Admin-only maintenance functions.
* Access Building Management-only functions without permission.

### Resident

Resident is the person affected by the maintenance issue.

Resident may need to:

* Report an issue through a separate feature.
* Receive maintenance support from the technician.
* See progress if the project later supports resident tracking.

Resident cannot in this feature:

* Directly update maintenance request status.
* Enter technician work history.
* Assign requests to technicians.
* Modify maintenance request records.
* Access technician-only APIs.
* Access Admin-only APIs.
* Access Building Management-only APIs.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review maintenance handling records and unauthorized access attempts.

This user may need to check:

* Who created the maintenance request.
* Which apartment/room the request belongs to.
* Which technician updated the request.
* What status changes were made.
* What technical actions were recorded.
* When the request was received.
* When the request was updated.
* Whether unauthorized access attempts were blocked.
* Whether completed requests were modified correctly.
* Whether work history was stored properly.

---

## 4. Business Constraints

* Maintenance requests are created or sent by Admin or Building Management.
* Technicians receive and handle maintenance requests.
* Technicians can only view requests assigned to their apartment building or area.
* Technicians can only update requests assigned to their apartment building or area.
* Only users with the `TECHNICIAN` role can update maintenance request status.
* Non-technician users must not update technician handling status.
* A request must be linked to a valid apartment, room, or unit.
* A request must have a valid issue description.
* A request must have a valid status.
* A request must have creator information.
* A request must have received date information.
* Valid request statuses include `PENDING`, `IN_PROGRESS`, `COMPLETED`, and `CANCELLED`.
* Technicians can update status from `PENDING` to `IN_PROGRESS`.
* Technicians can update status from `IN_PROGRESS` to `COMPLETED`.
* When a request is marked as `COMPLETED`, technical action is required.
* A request must not be marked as `COMPLETED` without technical action.
* Every status update must be saved into work history.
* Every technical action update must be saved into work history.
* Work history must include status, technical action, updatedBy, and updatedAt.
* Work history must not be deleted after being saved.
* Completed requests must not be modified freely.
* Completed requests can only be reopened or corrected by users with Admin or Building Management permission if the project allows it.
* The frontend must not be trusted to control permission-sensitive fields.
* The backend must validate the current user role and scope before allowing updates.
* The system should prevent missing maintenance requests.
* The system should reduce manual communication between technicians and Building Management.
* The system should keep maintenance records clear and auditable.

---

## 5. Technical Constraints

* APIs must use the project’s standard authentication mechanism.

* Unauthenticated users must not access technician maintenance request APIs.

* Authenticated users without the `TECHNICIAN` role must not update maintenance request status.

* The backend must determine the current user from the authenticated account.

* The backend must validate that the technician is assigned to the related apartment building or area.

* The backend must not trust role, technicianId, buildingId, or areaId sent from the frontend.

* The request list API must only return requests within the technician’s allowed scope.

* The request detail API must only return details if the technician has permission to view the request.

* Every request update must validate that the maintenance request exists.

* Every request update must validate that the request belongs to the technician’s assigned building or area.

* Every request update must validate that the target status is valid.

* Every request update must validate the current status transition rule.

* The system must allow status transition from `PENDING` to `IN_PROGRESS`.

* The system must allow status transition from `IN_PROGRESS` to `COMPLETED`.

* The system must reject invalid status transitions.

* The system must require `technicalAction` when the target status is `COMPLETED`.

* The system must validate that issue description does not exceed 1000 characters.

* The system must validate that technical action content does not exceed 2000 characters.

* The system must record `createdAt`, `createdBy`, `updatedAt`, and `updatedBy`.

* The system must save work history whenever status or technical action is updated.

* Updating request status and saving work history should be handled in the same transaction.

* If saving work history fails, the request status must not be updated.

* If updating request status fails, work history must not be saved as a successful update.

* Completed requests must not be updated by technicians unless a specific reopen or correction rule is defined.

* APIs must return consistent response structures.

* Max response time must be 500ms p95.

* Rate limit must be 100 requests per minute per user.

* If the user is not authenticated, the system must return:

```text
UNAUTHORIZED
```

* If the authenticated user does not have the `TECHNICIAN` role when updating a request, the system must return:

```text
FORBIDDEN
```

* If the maintenance request does not exist, the system must return:

```text
REQUEST_NOT_FOUND
```

* If the maintenance request is outside the technician’s assigned scope, the system must return:

```text
REQUEST_OUT_OF_SCOPE
```

* If the target status is not valid, the system must return:

```text
INVALID_STATUS
```

* If the status transition is not allowed, the system must return:

```text
INVALID_STATUS_TRANSITION
```

* If the technician tries to complete the request without technical action, the system must return:

```text
TECHNICAL_ACTION_REQUIRED
```

* If the issue description exceeds the allowed length, the system must return:

```text
DESCRIPTION_TOO_LONG
```

* If the technical action exceeds the allowed length, the system must return:

```text
TECHNICAL_ACTION_TOO_LONG
```

* If the request is already completed and the technician tries to update it again, the system must return:

```text
REQUEST_ALREADY_COMPLETED
```

* Example success response:

```json
{
  "success": true,
  "data": {}
}
```

* Example error response:

```json
{
  "success": false,
  "error": {
    "code": "TECHNICAL_ACTION_REQUIRED",
    "message": "Please enter the technical action before completing the request"
  }
}
```

* Maintenance request responses should not expose unnecessary personal information of residents, technicians, Admin, or Building Management users.

* Passwords, authentication data, and sensitive user data must not be exposed in maintenance request API responses.

* Important maintenance request actions should be auditable.

* Audit Log should store important actions with:

  * Acting user
  * Action type
  * Target entity
  * Target entity ID
  * Request ID
  * Apartment/room ID
  * Result status
  * Action time
  * IP address
  * User agent

---

## 6. Open Questions to Clarify

### Maintenance Request Flow

* Should technicians need to manually accept a request before handling it?
* Should a request be automatically assigned to a technician?
* Should one request be handled by multiple technicians?
* Should Admin or Building Management choose the technician before sending the request?
* Should technicians be allowed to reject a request?
* Should technicians be allowed to transfer a request to another technician?
* Should technicians be allowed to pause a request?
* Should the system support emergency maintenance requests?
* Should the system support priority levels such as Low, Medium, High, and Urgent?

### Status Update Rule

* Should technicians be allowed to update directly from `PENDING` to `COMPLETED`?
* Should technicians be allowed to change `IN_PROGRESS` back to `PENDING`?
* Should completed requests be reopened?
* Who can reopen a completed request?
* Should reopened requests keep the old work history?
* Should cancelled requests be visible to technicians?
* Who can cancel a maintenance request?
* Should cancellation require a reason?
* Should the system automatically mark overdue requests?

### Work History

* Should every status update require a technical action note?
* Should only `COMPLETED` status require technical action?
* Should Admin and Building Management be able to add notes to work history?
* Should work history show system-generated actions?
* Should work history show both old status and new status?
* Should work history be exportable later?
* Should work history be visible to residents?
* Should deleted users still appear in work history as historical names?

### Validation

* Should technicians only see requests in their assigned building?
* Should technicians also be filtered by floor, area, or maintenance category?
* Should technical action support special characters?
* Should technical action support line breaks?
* Should the system block duplicate maintenance requests for the same room and issue?
* Should the system allow multiple active requests for the same apartment?
* Should the request have a due date or expected completion time?
* Should overdue requests be highlighted?

### Admin and Building Management Permission

* Should Building Management be allowed to update completed requests?
* Should only Admin be allowed to reopen completed requests?
* Should Building Management be allowed to cancel requests?
* Should Admin be able to assign or reassign technicians?
* Should Admin be able to edit technician work history?
* Should edits to completed requests require an audit reason?
* Should Admin and Building Management see all requests or only requests in their assigned apartment building?

### Notification

* Should technicians receive a notification when a new request is created?
* Should Admin receive a notification when a technician starts processing a request?
* Should Building Management receive a notification when the request is completed?
* Should residents receive a notification when their issue is completed?
* Should notifications be sent through in-app notification only?
* Should notifications be sent through Email, SMS, or Zalo OA later?
* Should urgent requests trigger higher-priority notification?
* Should unread maintenance requests be highlighted?

### Security

* Should unauthorized access return `403 FORBIDDEN` or `404 NOT_FOUND` to avoid exposing request existence?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should technicians be allowed to view resident personal information?
* Should resident phone numbers be hidden from technicians?
* Should Admin response notes be visible to technicians?
* Should Building Management notes be visible to technicians?
* Should IP address and user agent be stored for maintenance request actions?

### API Design

* Should technician request list API use `/api/v1/technician/maintenance-requests`?
* Should request detail API return full room information or only roomId and roomName?
* Should the list API support pagination?
* Should the list API support filtering by status?
* Should the list API support filtering by received date?
* Should the list API support keyword search by room name or issue description?
* Should request status be exposed as raw enum, display label, or both?
* Should the API return workHistories in ascending or descending order?
* Should the API return creator role together with creator name?
* Should the API expose technicianId in responses?

### Integration With Other Modules

* Will the Admin maintenance request creation feature provide the request ID?
* Will Building Management provide building and room information?
* Will User Management provide technician role and assigned area mapping?
* Will Room Management provide room details for request display?
* Will Notification Management send request status updates?
* Will Audit Log Management record request creation, status updates, and unauthorized attempts?
* Will Resident Management provide resident contact information if needed?
* Will Reporting show maintenance request frequency by building, room, or issue type?
* Will SLA Management track expected completion time?
* Will Feedback Management collect resident satisfaction after completion?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Admin creating maintenance requests.
* Building Management creating maintenance requests.
* Resident creating maintenance requests.
* Automatic technician assignment.
* Manual technician reassignment.
* Multi-technician handling workflow.
* Technician transfer request.
* Technician rejection workflow.
* Request reopening workflow.
* Request cancellation workflow.
* Emergency escalation workflow.
* SLA tracking.
* Overdue request warning.
* Uploading before/after maintenance images.
* Uploading repair documents.
* Uploading invoices or receipts.
* Spare parts usage tracking.
* Maintenance cost calculation.
* Warranty claim handling.
* Resident satisfaction rating.
* Resident feedback after completion.
* Push notification.
* SMS notification.
* Email notification.
* Zalo OA notification.
* Calendar synchronization.
* Exporting maintenance history to Excel.
* Exporting maintenance history to PDF.
* Mobile app-specific maintenance flow.
* Admin global maintenance dashboard.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
