# Feature: Security Guard Requests Duty Shift Exchange

## 1. User Problem / Pain Points

The apartment management system already allows Security Guards to view their personal duty schedules assigned by Admin.

However, in real apartment operations, a Security Guard may not always be able to work the assigned duty shift due to personal emergencies, health issues, family matters, unexpected conflicts, or other urgent reasons.

If the system does not provide a structured shift exchange request feature, Security Guards may need to contact Admin manually through phone calls, chat messages, or verbal communication. This can cause unclear approval status, missing information, duplicate requests, schedule conflicts, and mistakes when updating the final duty schedule.

Because duty schedules are assigned by Admin, a Security Guard should only be able to request a shift exchange from their own assigned schedule. If the system allows a Security Guard to manually select or override `guardId`, the guard may accidentally or intentionally create a shift exchange request for another guard’s schedule.

This creates operational and security risks. A shift exchange request affects the actual duty schedule, assigned guard, assigned building, working time, duty location, and final staff arrangement. If the request is created or approved incorrectly, the apartment may have missing security coverage or conflicting duty assignments.

The user is facing the following main problems:

* Security Guards need a formal way to request a shift exchange.
* Security Guards may be unable to work an assigned shift.
* Security Guards may need to contact Admin manually through unofficial channels.
* Admin may lose track of who requested the shift exchange.
* Admin may not know which exact duty shift is being requested for exchange.
* Admin may approve a shift exchange manually but forget to update the system schedule.
* The final duty schedule may not match the actual working arrangement.
* A Security Guard may request to exchange a shift that has already started.
* A Security Guard may request to exchange a completed, cancelled, or changed shift.
* A Security Guard may create duplicate exchange requests for the same duty shift.
* A Security Guard may try to exchange a shift that does not belong to them.
* A Security Guard may select themselves as the target guard.
* The selected target guard may already have another duty shift at the same time.
* The system may create schedule conflicts if availability is not validated.
* Security Guards may not know whether their request is pending, approved, rejected, cancelled, or expired.
* The personal duty schedule may not be updated correctly after Admin approval.
* Admin may not have a clear approval history for shift exchange requests.
* The system needs a reliable way to ensure that every shift exchange request is linked to a valid assigned duty schedule.

---

## 2. Feature Goals

Build a shift exchange request feature that includes:

* Allow Security Guards to request a shift exchange from their own personal duty schedule.
* Allow Security Guards to select one valid assigned duty shift for exchange.
* Allow Security Guards to choose another Security Guard as the target guard for exchange.
* Require Security Guards to enter a reason for the shift exchange request.
* Submit the shift exchange request to Admin for review.
* Allow Admin to view shift exchange request details.
* Allow Admin to approve or reject shift exchange requests.
* Update the duty schedule only after Admin approval.
* Ensure that the updated schedule appears correctly in the personal schedule of both Security Guards.
* Prevent Security Guards from creating exchange requests for schedules that do not belong to them.
* Prevent Security Guards from creating exchange requests for shifts that are not eligible.
* Prevent duplicate pending exchange requests for the same duty shift.
* Prevent selecting a target guard who has a conflicting duty schedule.
* Prevent Security Guards from selecting themselves as the target guard.
* Track the status of each shift exchange request.
* Keep enough history for Admin to review shift exchange actions later.
* Reduce manual communication between Security Guards and Admin.
* Avoid mistakes caused by unofficial shift exchange agreements.

---

## 3. Primary Users

### Admin

Admin is responsible for reviewing, approving, or rejecting shift exchange requests submitted by Security Guards.

Admin can:

* View all submitted shift exchange requests.
* View the original duty shift information.
* View the requesting Security Guard.
* View the selected target Security Guard.
* View the reason submitted by the requesting guard.
* Check whether the target guard has a conflicting duty schedule.
* Approve a valid pending shift exchange request.
* Reject a pending shift exchange request.
* Add an Admin response note if needed.
* Ensure that the duty schedule is updated correctly after approval.
* Review shift exchange request records if supported.

Admin cannot in this feature:

* Create a shift exchange request as a Security Guard.
* Approve an invalid exchange request.
* Approve a request if the original duty shift has already started, ended, been cancelled, or been changed.
* Approve a request if the target guard has a conflicting schedule.
* Approve a request without updating the related duty schedule.
* Use this feature as the main Admin schedule assignment feature.

### Security Guard

Security Guard is the primary user who creates the shift exchange request.

Security Guard can:

* Log into the system.
* Access the “My Duty Schedule” screen.
* View assigned duty shifts.
* Select one eligible upcoming duty shift.
* Open the shift exchange request form.
* Select another Security Guard to exchange the shift with.
* Enter a reason for the exchange request.
* Submit the request to Admin.
* View the status of submitted exchange requests.
* See the updated personal schedule after Admin approval.

Security Guard cannot:

* Create a shift exchange request for another guard’s schedule.
* Select a duty shift that does not belong to them.
* Request exchange for an ongoing shift.
* Request exchange for a completed shift.
* Request exchange for a cancelled shift.
* Request exchange for a changed shift.
* Submit duplicate pending requests for the same duty shift.
* Select themselves as the target guard.
* Approve their own shift exchange request.
* Update the final duty schedule directly.
* Change `guardId` or `scheduleId` manually to bypass ownership rules.

### Target Security Guard

Target Security Guard is the Security Guard selected by the requesting guard for the shift exchange.

Target Security Guard may need to:

* Appear in the selectable guard list if eligible.
* Be checked for schedule conflicts.
* Receive the assigned shift after Admin approval.
* See the newly assigned shift in their personal duty schedule after approval.

Target Security Guard cannot in this feature:

* Approve the shift exchange request.
* Reject the shift exchange request.
* Modify the request submitted by another Security Guard.
* Remove the assigned shift after Admin approval.
* Directly update the duty schedule.

### Building Management Board / Management

Building Management Board or Management may need to supervise guard operations depending on project permission design.

Management may need to:

* Monitor whether enough guards are assigned to each building or area.
* Check shift exchange information if authorized.
* Coordinate building security operations.
* Report issues when schedule coverage is affected.

Management cannot in this feature:

* Create shift exchange requests as a Security Guard.
* Approve or reject shift exchange requests unless granted Admin-level permission.
* Access Security Guard-only APIs without permission.
* Modify duty schedules through this feature.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review shift exchange records and unauthorized access attempts.

This user may need to check:

* Who created a shift exchange request.
* Which schedule was selected.
* Which Security Guard requested the exchange.
* Which target guard was selected.
* Who approved or rejected the request.
* When the request was created, approved, rejected, cancelled, or expired.
* Whether the duty schedule was updated correctly.
* Whether unauthorized access attempts were blocked correctly.

---

## 4. Business Constraints

* Security Guards can only request shift exchange for schedules assigned to their own account.
* Security Guards cannot request shift exchange for another Security Guard’s schedule.
* Security Guards cannot create duty schedules.
* Security Guards cannot update duty schedules directly.
* Security Guards cannot delete duty schedules.
* Security Guards cannot assign schedules to themselves.
* Security Guards cannot manually change the building, location, time, or status of a duty shift.
* A shift exchange request must be linked to a valid `scheduleId`.
* The selected `scheduleId` must belong to the currently logged-in Security Guard.
* The system must not allow the frontend to control or override `guardId`.
* The backend must determine the requesting guard from the authenticated user account.
* Only shifts with status `UPCOMING` can be requested for exchange.
* Shifts with status `ONGOING`, `COMPLETED`, `CANCELLED`, or `CHANGED` cannot be requested for exchange.
* A Security Guard cannot select themselves as the target guard.
* The target Security Guard must exist.
* The target Security Guard must have the role `SECURITY_GUARD`.
* The target Security Guard must not have a conflicting duty schedule at the same time.
* One duty shift can only have one `PENDING` exchange request at a time.
* Admin is responsible for approving or rejecting shift exchange requests.
* The duty schedule must only be updated after Admin approval.
* If Admin rejects the request, the original duty schedule must remain unchanged.
* If Admin approves the request, the system must update the duty schedule consistently.
* After approval, the target guard must see the newly assigned shift in their personal schedule.
* After approval, the requesting guard must no longer see the exchanged shift as an active assigned shift, or the shift must be shown with status `CHANGED` depending on the schedule history rule.
* The system must keep enough history for Admin to review shift exchange decisions.
* The system should reduce manual communication between Security Guards and Admin.
* The system should prevent confusion caused by unofficial shift exchange agreements.

---

## 5. Technical Constraints

* APIs must use the project’s standard authentication mechanism.

* Unauthenticated users must not access shift exchange request APIs.

* Authenticated users without the `SECURITY_GUARD` role must not create shift exchange requests.

* Authenticated users without the `ADMIN` role must not approve or reject shift exchange requests.

* The backend must determine the current Security Guard from the logged-in account.

* The backend must not trust `guardId` sent from the frontend.

* The create request API should not require the frontend to send `requestingGuardId`.

* Every request to create a shift exchange request must validate that `scheduleId` belongs to the current Security Guard.

* Every request to create a shift exchange request must validate that the selected schedule has status `UPCOMING`.

* Every request to create a shift exchange request must validate that no other `PENDING` request exists for the same `scheduleId`.

* Every request to create a shift exchange request must validate that `targetGuardId` is not the same as the current Security Guard.

* Every request to create a shift exchange request must validate that the target guard exists and has role `SECURITY_GUARD`.

* Every request to create a shift exchange request must validate that the target guard does not have a conflicting duty schedule.

* Admin approval must validate that the request status is still `PENDING`.

* Admin approval must validate that the related duty shift is still valid.

* Admin approval must update both `shift_exchange_requests` and `guard_schedules`.

* Updating request status and updating duty schedule must be handled in the same transaction.

* If updating `guard_schedules` fails, the request status must not be changed to `APPROVED`.

* If approving the request succeeds, the updated schedule must be reflected in the personal schedule APIs.

* If the user is not authenticated, the system must return:

```text
UNAUTHORIZED
```

* If the authenticated user is not a Security Guard when creating a request, the system must return:

```text
FORBIDDEN
```

* If the authenticated user is not an Admin when approving or rejecting a request, the system must return:

```text
FORBIDDEN
```

* If the selected schedule does not exist, the system must return:

```text
SCHEDULE_NOT_FOUND
```

* If the selected schedule does not belong to the current Security Guard, the system must return:

```text
SCHEDULE_OUT_OF_SCOPE
```

* If the selected schedule is not eligible for exchange, the system must return:

```text
SCHEDULE_NOT_EXCHANGEABLE
```

* If the target guard is missing, the system must return:

```text
TARGET_GUARD_REQUIRED
```

* If the target guard does not exist, the system must return:

```text
TARGET_GUARD_NOT_FOUND
```

* If the target guard is the same as the requesting guard, the system must return:

```text
TARGET_GUARD_INVALID
```

* If the target guard has a conflicting duty schedule, the system must return:

```text
TARGET_GUARD_SCHEDULE_CONFLICT
```

* If the reason is empty, the system must return:

```text
REASON_REQUIRED
```

* If a pending request already exists for the selected schedule, the system must return:

```text
DUPLICATE_PENDING_REQUEST
```

* If the request does not exist, the system must return:

```text
SHIFT_EXCHANGE_REQUEST_NOT_FOUND
```

* If Admin tries to approve a request that is no longer valid, the system must return:

```text
REQUEST_NO_LONGER_VALID
```

* If Admin tries to approve or reject a request that is not pending, the system must return:

```text
REQUEST_STATUS_INVALID
```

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
    "code": "SCHEDULE_OUT_OF_SCOPE",
    "message": "You do not have permission to access this duty schedule"
  }
}
```

* Shift exchange responses should not expose unnecessary personal information of other Security Guards.

* Passwords, authentication data, and sensitive user data must not be exposed in shift exchange API responses.

* Important shift exchange actions should be auditable.

* Audit Log should store unauthorized attempts with:

  * Acting user
  * Action type
  * Target entity
  * Target entity ID
  * Guard ID
  * Result status
  * Action time
  * IP address
  * User agent

---

## 6. Open Questions to Clarify

### Shift Exchange Flow

* Should the target Security Guard need to confirm acceptance before Admin approves the request?
* Should the request go to the target Security Guard first, then Admin?
* Should the request go directly to Admin without target guard confirmation?
* Should Admin be allowed to choose a different target guard?
* Should Admin be allowed to edit the selected target guard before approval?
* Should the system support direct shift replacement instead of two-way exchange?
* Should the system support true shift swap where two guards exchange their assigned shifts with each other?

### Schedule Update Rule

* After approval, should the original schedule record be updated with the new guard, or should the system create a new schedule record?
* Should the original guard’s old schedule be kept with status `CHANGED`?
* Should the system keep a separate schedule history table?
* Should the system store the previous guard ID and new guard ID?
* Should the target guard’s personal schedule show that the shift was received from an exchange request?
* Should the requesting guard still see the exchanged shift in history?
* Should completed exchange records remain visible forever or only for a limited time?

### Validation

* How many hours before shift start should a guard be allowed to request an exchange?
* Should a guard be allowed to request exchange on the same day?
* Should night shifts have different exchange rules?
* Should the system allow exchange for overnight shifts, for example 22:00 to 06:00?
* Should the target guard be from the same building only?
* Should the target guard be from the same team only?
* Should the target guard need the same skill level or permission level?
* Should guards with inactive accounts appear in the target guard list?
* Should guards on leave be excluded from the target guard list?

### Admin Approval

* Should Admin be required to enter a note when approving?
* Should Admin be required to enter a rejection reason?
* Should rejected requests be editable and resubmitted?
* Should cancelled requests be restorable?
* Should expired requests be automatically marked as `EXPIRED`?
* Should the system automatically expire pending requests when the shift starts?
* Should Admin receive a warning if approving the request creates coverage risk?
* Should Admin see target guard workload before approval?

### Notification

* Should the requesting guard receive a notification when the request is approved or rejected?
* Should the target guard receive a notification when they are assigned a new shift after approval?
* Should Admin receive notification when a new request is submitted?
* Should notifications be sent through in-app notification only?
* Should notifications be sent through Email, SMS, or Zalo OA later?
* Should unread request status changes be highlighted?
* Should urgent requests trigger higher-priority notification?

### Security

* Should unauthorized access return `403 FORBIDDEN` or `404 NOT_FOUND` to avoid exposing request existence?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should Security Guards be allowed to view the target guard’s schedule availability details or only see eligible/ineligible status?
* Should the reason field be visible to the target guard?
* Should Admin response notes be visible to both guards?
* Should IP address and user agent be stored for shift exchange actions?

### API Design

* Should create request API use `/api/v1/security-guards/me/shift-exchange-requests`?
* Should Admin approval API use `/api/v1/admin/shift-exchange-requests/{requestId}/approve`?
* Should request detail API return schedule detail together with exchange request detail?
* Should the list API support pagination?
* Should the list API support filtering by status?
* Should request status be exposed as raw enum, display label, or both?
* Should the API return current computed schedule status together with stored schedule status?
* Should the system expose `requestingGuardId` and `targetGuardId` in responses?

### Integration With Other Modules

* Will the personal schedule feature provide the selected `scheduleId`?
* Will Admin Schedule Management update the original schedule records?
* Will User Management provide Security Guard account and role mapping?
* Will Building Management provide building information for the request detail?
* Will Audit Log Management record request creation, approval, rejection, and cancellation?
* Will Notification Management send request status updates?
* Will Attendance Management use the updated schedule after approval?
* Will Payroll Management use the final schedule for salary calculation?
* Will Reporting show shift exchange frequency by guard or building?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Admin creating duty schedules.
* Admin assigning duty schedules.
* Admin editing normal duty schedules outside the exchange workflow.
* Admin deleting duty schedules.
* Security Guard creating their own schedule.
* Security Guard directly updating their assigned schedule.
* Security Guard directly assigning the shift to another guard without Admin approval.
* Security Guard requesting leave.
* Attendance check-in.
* Attendance check-out.
* GPS attendance verification.
* QR code attendance verification.
* Payroll calculation.
* Salary calculation.
* Overtime calculation.
* Automatic suitable guard recommendation.
* AI-based shift replacement suggestion.
* Target guard confirmation workflow.
* Multi-step approval workflow.
* Bulk shift exchange for multiple days.
* Shift exchange without Admin approval.
* Push notification.
* SMS notification.
* Email notification.
* Zalo OA notification.
* Calendar synchronization.
* Exporting shift exchange history to Excel.
* Exporting shift exchange history to PDF.
* Mobile app-specific shift exchange flow.
* Admin global schedule dashboard.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
