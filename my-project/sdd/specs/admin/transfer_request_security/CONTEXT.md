# CONTEXT.md

# Feature: Receive Security Guard Shift Change Requests

## 1. User Problem / Pain Points

The apartment management system needs a centralized place to receive and manage security guard shift change requests.

During apartment operations, security guards may need to change or transfer their assigned shifts because of personal matters, health issues, family emergencies, or unexpected situations. If these requests are handled manually through phone calls, messages, or informal communication, the Building Management Board may lose control of the security schedule.

Currently, if shift change requests are not managed clearly, other functions such as security scheduling, attendance tracking, payroll calculation, incident reporting, and guard performance tracking may become inaccurate or difficult to control.

The user is facing the following main problems:

* Security guards may request shift changes through phone calls or messages, making it difficult for Admin/BQL to track all requests.
* Admin/BQL may miss pending shift change requests if there is no centralized request list.
* A request may be approved even when the replacement guard already has another overlapping shift.
* A request may be approved after it has already been processed, causing duplicated or incorrect schedule changes.
* A request may be rejected without a clear reason, making it difficult for the guard to understand the result.
* The system may update the security schedule incorrectly if the request status, target guard, or original schedule is not validated.
* Guard users should not be allowed to view all shift change requests from other guards.
* Guard users should not be allowed to approve or reject shift change requests.
* Admin/BQL needs a reliable way to view, search, filter, approve, and reject shift change requests.
* The system needs to record who approved or rejected each request for audit and traceability.

---

## 2. Feature Goals

Build a shift change request receiving and processing feature that includes:

* View the list of security guard shift change requests.
* View shift change request details.
* Search shift change requests by requesting guard name, target guard name, schedule code, or reason.
* Filter shift change requests by status and building.
* Allow Admin/BQL to approve valid shift change requests.
* Allow Admin/BQL to reject invalid shift change requests with a rejection reason.
* Prevent approval when the replacement guard has an overlapping schedule.
* Prevent approving or rejecting requests that are no longer in `PENDING` status.
* Update the original work schedule when a request is approved.
* Store processing history when a request is approved or rejected.
* Protect shift change request data with role-based permissions.
* Support pagination for large request lists.
* Provide clear error messages and error codes when validation or business rules fail.

---

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and can manage shift change requests across the system.

Admin can:

* View all security guard shift change requests.
* View shift change request details.
* Search shift change requests.
* Filter requests by status and building.
* Approve valid shift change requests.
* Reject invalid shift change requests.
* Enter a rejection reason when rejecting a request.
* Review request processing history.
* Check whether the replacement guard has a schedule conflict.
* Ensure the original work schedule is updated correctly after approval.

### Building Management Board

The Building Management Board is responsible for managing daily building operations and ensuring that each security shift has proper guard coverage.

The Building Management Board can:

* View shift change requests for the building or apartment complex they manage.
* View request details, including the requesting guard, replacement guard, schedule information, and reason.
* Approve a valid request if the replacement guard is available.
* Reject an invalid request with a clear reason.
* Monitor pending, approved, and rejected requests.
* Ensure that shift changes do not cause missing guard coverage or overlapping schedules.

Depending on the permission design, each BQL user may only view and process requests related to their assigned apartment complex or building.

### Security Guard

Security Guard is the person who submits or is related to a shift change request.

Within this feature, Guard users are not allowed to approve or reject shift change requests.

Security Guard may need to:

* Submit a shift change request in a separate feature.
* View their own submitted requests if the system allows it in another feature.
* Know whether their request has been approved or rejected.
* See the rejection reason if the request is rejected.

However, in this phase, submitting a request and cancelling a submitted request are out of scope.

### System Auditor / Manager

System Auditor or higher-level manager may need to review request processing history.

This user may need to check:

* Who approved a shift change request.
* Who rejected a shift change request.
* When the request was processed.
* What schedule was changed.
* Which guard was replaced.
* What rejection reason was entered.
* Whether the processing action followed system rules.

---

## 4. Business Constraints

* Only `ADMIN` and authorized `MANAGEMENT` / `BQL` users can view all shift change requests.
* Only `ADMIN` and authorized `MANAGEMENT` / `BQL` users can approve or reject shift change requests.
* Guard users cannot view all shift change requests from other guards.
* Guard users cannot approve or reject shift change requests.
* Unauthenticated users must not access shift change request management.
* Authenticated users without permission must be denied access.
* Only requests with status `PENDING` can be approved.
* Only requests with status `PENDING` can be rejected.
* A request that is already `APPROVED` cannot be approved again.
* A request that is already `REJECTED` cannot be rejected again.
* A request that is already processed cannot be changed back to `PENDING` in this phase.
* When rejecting a request, Admin/BQL must enter a rejection reason.
* The rejection reason must not be empty.
* When approving a request, the system must verify that the shift change request exists.
* When approving a request, the system must verify that the original schedule exists.
* When approving a request, the system must verify that the replacement guard exists.
* When approving a request, the system must verify that the replacement guard is active.
* When approving a request, the system must verify that the replacement guard belongs to the correct building or apartment complex if this rule applies.
* When approving a request, the system must check whether the replacement guard has an overlapping schedule.
* If the replacement guard has an overlapping schedule, the system must reject the approval action.
* When a request is approved, the system must update the work schedule from the original guard to the replacement guard.
* When a request is approved, the system must update the request status to `APPROVED`.
* When a request is rejected, the system must update the request status to `REJECTED`.
* When a request is approved or rejected, the system must store processing history.
* The request list must support search, filtering, and pagination.
* The system must protect schedule data integrity across related modules such as attendance, payroll, incident reporting, and security reports.

---

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.

* Request rate limiting is required to prevent spam, for example 100 requests per minute per user.

* List APIs must support pagination when the data grows large.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Search should support keyword matching by:

  * Requesting guard name
  * Target guard name
  * Schedule code
  * Reason

* Filtering should support:

  * Request status
  * Building
  * Requesting guard
  * Target guard
  * Created date range

* Sorting should support:

  * Created date
  * Updated date
  * Request status
  * Shift date
  * Building name
  * Requesting guard name
  * Target guard name

* Errors must return clear error codes such as:

  * `SHIFT_CHANGE_REQUEST_NOT_FOUND`
  * `SCHEDULE_NOT_FOUND`
  * `REQUEST_GUARD_NOT_FOUND`
  * `TARGET_GUARD_NOT_FOUND`
  * `TARGET_GUARD_NOT_ACTIVE`
  * `TARGET_GUARD_NOT_IN_BUILDING`
  * `TARGET_GUARD_SCHEDULE_CONFLICT`
  * `REQUEST_STATUS_INVALID`
  * `REJECT_REASON_REQUIRED`
  * `REQUIRED_FIELD_MISSING`
  * `UNAUTHORIZED`
  * `FORBIDDEN`

* The system must use session-based authentication and must not use JWT if this is a general project constraint.

* The system must use the standard roles:

  * `ADMIN`
  * `MANAGEMENT`
  * `FINANCE`
  * `TECHNICIAN`
  * `GUARD`
  * `RESIDENT`

* Passwords and authentication data must not be exposed in any shift change request API response.

* All approve and reject operations must be protected by permission checks.

* All approve and reject operations must be auditable.

* The system must store:

  * `createdAt`
  * `createdBy`
  * `updatedAt`
  * `updatedBy`
  * `processedAt`
  * `processedBy`

* APIs must return consistent response structures.

Example success response:

```json
{
  "success": true,
  "data": {}
}
```

Example error response:

```json
{
  "success": false,
  "error": {
    "code": "TARGET_GUARD_SCHEDULE_CONFLICT",
    "message": "The replacement guard has an overlapping work schedule"
  }
}
```

* When approving a shift change request, the system must check overlapping schedules using calculated schedule start and end datetime.

The recommended overlap rule is:

```text
existingStart < newEnd AND newStart < existingEnd
```

If this condition is true, the system must reject the approval action with:

```text
TARGET_GUARD_SCHEDULE_CONFLICT
```

---

## 6. Open Questions to Clarify

### Permissions

* Can Admin view and process all shift change requests across all apartment complexes?
* Can each BQL user only view and process requests for their assigned apartment complex?
* Can BQL process requests for all buildings in one apartment complex or only specific buildings?
* Can Security Guard view only their own submitted requests?
* Can Finance Staff view approved shift change requests for payroll calculation?
* Can System Auditor view processing history?
* Should permissions be role-based only, or should the system support button-level permissions later?

### Request Ownership

* Can one guard submit a shift change request for any schedule assigned to them?
* Can one guard submit multiple requests for the same schedule?
* Should the system prevent duplicate pending requests for the same schedule?
* Can the replacement guard be selected freely by the requesting guard?
* Does the replacement guard need to confirm before Admin/BQL approves the request?
* Can Admin/BQL change the target guard before approving the request?

### Schedule Validation

* What schedule statuses can be used for shift change requests?

  * `ASSIGNED`
  * `IN_PROGRESS`
  * `COMPLETED`
  * `CANCELLED`

* Can a guard request a shift change for a schedule that has already started?

* Can a guard request a shift change for a completed schedule?

* Can a guard request a shift change for a cancelled schedule?

* Should the system block requests that are too close to the shift start time?

* Is there a minimum time before the shift starts for submitting a request?

* Should Admin/BQL be allowed to approve a request after the shift has already started?

### Replacement Guard

* Must the replacement guard belong to the same building?
* Must the replacement guard belong to the same apartment complex?
* Can the replacement guard have a different role or skill level?
* Does the system need to check whether the replacement guard is active?
* Does the system need to check whether the replacement guard is suspended or resigned?
* Does the system need to check minimum rest time between shifts?
* Can the same replacement guard accept multiple shift changes in one day if they do not overlap?

### Request Status

* What is the standard list of shift change request statuses?

  * `PENDING`
  * `APPROVED`
  * `REJECTED`
  * `CANCELLED`

* Is `CANCELLED` handled in this feature or in a separate feature?

* Can a rejected request be resubmitted?

* Can an approved request be reversed?

* Can Admin/BQL reopen a rejected request?

* Should the system store rejection reason only for rejected requests?

* Should the system store approval notes?

### Data Model

* Should the shift change request store `scheduleId` only, or also store a snapshot of schedule data?
* Should the request store old guard information as a snapshot?
* Should the request store target guard information as a snapshot?
* Should the system store `oldGuardId` and `newGuardId` separately?
* Should the request store `buildingId` for faster filtering?
* Should the request store `apartmentComplexId` for permission control?
* Should the system store `processedBy` and `processedAt` directly in the request table?
* Should processing history be stored in a separate table?

### Processing History / Audit Log

* What information should the processing history store?

  * Acting user
  * Action time
  * Action type
  * Request ID
  * Schedule ID
  * Old guard
  * New guard
  * Old status
  * New status
  * Rejection reason
  * IP address
  * Login device

* Who has permission to view processing history?

* How long should processing history be retained?

* Should processing history be exportable?

* Should failed approval attempts be logged?

* Should schedule conflict attempts be logged?

### Notification

* Should the system notify the requesting guard when the request is approved?

* Should the system notify the requesting guard when the request is rejected?

* Should the system notify the replacement guard after approval?

* Should the system notify BQL when a new request is submitted?

* Which notification channels should be supported?

  * In-app notification
  * Email
  * SMS
  * Zalo

* Should notification be included in this phase or separated into another feature?

### Integration With Other Modules

* Will the Attendance module use the updated schedule after approval?
* Will the Payroll module calculate salary based on the updated guard schedule?
* Will the Incident Report module link incidents to the updated guard on duty?
* Will the Security Report module use approved shift change data?
* Should approved shift change requests affect guard KPI or performance reports?
* Should the system prevent payroll calculation if shift change data is inconsistent?
* Should shift change history be visible when viewing a guard schedule?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Security guard submitting a shift change request.
* Security guard cancelling a submitted shift change request.
* Replacement guard confirmation before approval.
* Automatically finding a replacement guard.
* Automatically suggesting available guards.
* Automatically generating replacement schedules.
* Sending SMS, Email, or Zalo notifications when a request is approved or rejected.
* Attendance tracking after the shift change.
* Salary, bonus, or penalty calculation after the shift change.
* Payroll adjustment after the shift change.
* Guard KPI or performance reports.
* Dashboard for shift change request statistics.
* Calendar synchronization.
* Excel import for shift change requests.
* Excel export for shift change request list.
* Mobile app approval flow.
* Multi-step approval workflow.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
