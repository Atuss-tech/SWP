# Feature: Security Guard Views and Updates Resident Move-In/Move-Out Schedule Status Assigned by Admin

## 1. User Problem / Pain Points

The apartment management system needs a clear and secure way for Security Guards to view and update resident move-in/move-out schedules assigned by Admin according to their working shifts.

In daily apartment operations, residents may register schedules to move items into or out of their apartment. These activities must be controlled carefully because they involve residents, apartment units, building access, goods movement, elevators, basement gates, lobby areas, and security checkpoints.

Security Guards are the people who directly check residents and goods at the gate, lobby, basement, or goods entrance area. Therefore, they need to know exactly which resident is allowed to move items, which building the resident belongs to, which floor and apartment number are involved, what time the movement is scheduled, and whether the schedule is for moving items in or moving items out.

If the system does not provide a structured feature for Security Guards, guards may need to rely on paper notes, chat messages, phone calls, or direct confirmation from Admin. This can cause delays, confusion, unauthorized item movement, wrong resident verification, and poor coordination between Security Guards, Admin, Building Management, and residents.

Because move-in/move-out schedules are assigned by Admin, Security Guards should only be able to view and update schedules that belong to their assigned shift. If the system allows a Security Guard to manually select or override `guardId`, `shiftId`, or building information, the guard may accidentally or intentionally access schedules outside their scope.

This creates operational and security risks. Move schedules may contain resident-related information such as resident name, phone number, building, floor, apartment number, item description, move direction, Admin notes, and processing status. Showing or allowing updates to the wrong user can cause privacy issues, incorrect status tracking, resident complaints, and loss of trust in the management system.

The user is facing the following main problems:

* Security Guards need to know which residents are allowed to move items during their assigned shift.
* Security Guards need to verify resident name, phone number, building, floor, and apartment number.
* Security Guards may not know whether the schedule is for move-in or move-out.
* Security Guards may allow the wrong person to move items if schedule information is unclear.
* Security Guards may need to repeatedly contact Admin or Building Management to confirm move schedule details.
* Admin may waste time answering repeated questions from Security Guards.
* Residents may have to wait at the gate, lobby, or basement while Security Guards verify information manually.
* Security Guards may not know whether a move schedule is pending, in progress, completed, rejected, or cancelled.
* Security Guards may not have a quick way to update the actual processing status after checking the resident.
* Admin and Building Management may not know whether a move schedule has been handled or not.
* There may be no clear handling when a Security Guard has no assigned move schedule.
* There may be no clear handling when filters return no matching results.
* A Security Guard may accidentally view schedules that do not belong to their assigned shift.
* The frontend may send an incorrect or manipulated `guardId` or `shiftId`.
* If the backend trusts `guardId` or `shiftId` from the frontend, unauthorized access or update may occur.
* The system may expose another resident’s move schedule if user scope is not enforced.
* Cancelled or rejected schedules may not be clearly shown to the Security Guard.
* The system needs a reliable way to ensure that every view and update operation is limited to the logged-in Security Guard’s assigned shift only.

---

## 2. Feature Goals

Build a move-in/move-out schedule viewing and status update feature for Security Guards that includes:

* Allow Security Guards to view only move schedules assigned to their shift by Admin.
* Allow Security Guards to view the list of resident move-in/move-out schedules assigned to them.
* Allow Security Guards to view details of a selected move schedule.
* Display key resident information such as resident name, phone number, building, floor, and apartment number.
* Display key move schedule information such as move type, move date, start time, end time, item description, Admin note, and current status.
* Allow Security Guards to update the processing status of assigned move schedules.
* Allow Security Guards to add a processing note when updating status.
* Require a rejection reason when the schedule status is updated to `REJECTED`.
* Support filtering move schedules by date, move type, and status.
* Display empty-state messages when no move schedule is assigned.
* Display empty-state messages when no matching filter result is found.
* Prevent Security Guards from viewing move schedules outside their assigned shift.
* Prevent Security Guards from updating move schedules outside their assigned shift.
* Prevent Security Guards from manually selecting or overriding `guardId` or `shiftId`.
* Automatically determine the current Security Guard from the logged-in account.
* Automatically determine schedule access scope from the Security Guard’s assigned shift.
* Return clear error responses when permission or validation rules fail.
* Ensure that unauthenticated users cannot access Security Guard move schedule APIs.
* Ensure that non-Security Guard users cannot access Security Guard move schedule APIs.
* Store update information including `updatedBy` and `updatedAt` whenever a status is changed.
* Keep the feature simple in this phase by excluding resident schedule creation, Admin approval flow, QR code scanning, camera integration, notification automation, and report export.

---

## 3. Primary Users

### Admin

Admin is responsible for creating, approving, and assigning resident move-in/move-out schedules to Security Guards or security shifts.

Admin can:

* Review resident move-in/move-out requests.
* Approve or reject resident move-in/move-out requests in a separate feature.
* Assign approved move schedules to a Security Guard or a security shift.
* Update schedule assignment when necessary.
* Cancel move schedules when required.
* Provide notes for Security Guards.
* Manage Security Guard accounts and permissions.
* Review move schedule records if Admin schedule management is supported.
* Ensure that move schedules are assigned before Security Guards handle them.

Admin cannot in this feature:

* Use this screen as the Security Guard’s assigned move schedule screen.
* Allow a Security Guard to view schedules outside their assigned shift.
* Allow a Security Guard to update schedules outside their assigned scope.
* Bypass backend authorization checks for Security Guard schedule access.

### Security Guard

Security Guard is the primary user of this feature.

Security Guard can:

* Log into the system.
* Access the “Assigned Move Schedules” screen.
* View a list of resident move-in/move-out schedules assigned by Admin.
* View details of a selected move schedule.
* See resident information including resident name and phone number.
* See apartment information including building, floor, and apartment number.
* See whether the schedule is `MOVE_IN` or `MOVE_OUT`.
* See move date, start time, and end time.
* See item description and notes from Admin or Building Management.
* Filter move schedules by date, move type, and status.
* Update the processing status of an assigned move schedule.
* Add processing notes when updating status.
* Enter a rejection reason when rejecting a schedule.
* Know whether a schedule is `PENDING`, `IN_PROGRESS`, `COMPLETED`, `REJECTED`, or `CANCELLED`.

Security Guard cannot:

* View move schedules outside their assigned shift.
* View move schedules assigned to another Security Guard if not in the same assigned scope.
* Manually select another `guardId`.
* Manually select another `shiftId`.
* Create resident move-in/move-out schedules.
* Approve resident move-in/move-out schedules.
* Cancel schedules unless the business rule allows it.
* Edit original schedule information such as resident, apartment, move date, move time, or item description.
* Delete move schedules.
* Assign move schedules to themselves.
* Update schedules that have already been cancelled.
* Access resident information that is not required for move schedule verification.
* Export reports in this feature.
* Use QR code scanning in this feature.
* Use camera or license plate recognition in this feature.

### Resident

Resident is the person who registers or owns the move-in/move-out activity.

Resident may need this feature indirectly because it helps Security Guards verify the resident’s move schedule correctly.

Resident expects that:

* Their approved move schedule is visible to the assigned Security Guard.
* Security Guard can verify their name, phone number, building, floor, and apartment number.
* Security Guard can know whether the resident is moving items in or out.
* Security Guard can process the move activity quickly.
* The actual move status is updated correctly.
* Their information is not exposed to unrelated Security Guards.

Resident cannot in this feature:

* Create a move schedule.
* Edit a move schedule.
* Approve or reject a move schedule.
* Assign a move schedule to Security Guards.
* Directly update the Security Guard processing status.

### Building Management Board / Management

Building Management Board may need to supervise building operations depending on project permission design.

Management may need to:

* Coordinate building security operations.
* Ensure move-in/move-out schedules are handled correctly.
* Confirm that residents move items according to approved schedules.
* Check whether Security Guards have processed schedules correctly.
* Report issues when a schedule is missing, incorrect, rejected, or delayed.

Management cannot in this feature:

* Access Security Guard-only APIs without permission.
* Update Security Guard processing status through this Security Guard-only feature.
* Override Security Guard schedule ownership rules.
* Modify resident move schedule data through this feature.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review move schedule access and unauthorized attempts.

This user may need to check:

* Who accessed a move schedule.
* Who attempted to update a move schedule.
* Which move schedule was accessed or updated.
* Whether the schedule belonged to the logged-in Security Guard’s assigned shift.
* Whether unauthorized access was blocked correctly.
* When the access or update attempt happened.
* Which user role performed the action.
* Whether the system returned the correct error response.
* Whether resident information was protected.

---

## 4. Business Constraints

* Security Guards can only view move schedules assigned to their shift by Admin.
* Security Guards cannot view move schedules outside their assigned shift.
* Security Guards cannot update move schedules outside their assigned shift.
* Security Guards cannot create move schedules.
* Security Guards cannot approve move schedules.
* Security Guards cannot delete move schedules.
* Security Guards cannot assign schedules to themselves.
* Security Guards cannot manually change resident, building, floor, apartment, move date, move time, or item description.
* Security Guards can only update processing status and related processing note.
* Admin is responsible for approving and assigning move schedules.
* The system must only show move schedules that belong to the currently logged-in Security Guard’s assigned shift.
* The system must not allow the frontend to control or override `guardId`.
* The system must not allow the frontend to control or override schedule ownership scope.
* The backend must determine `guard_id` from the authenticated user account.
* The backend must determine shift access from the authenticated Security Guard’s assigned shift.
* If a Security Guard has no assigned move schedules, the system must show a clear empty-state message.
* If a filter returns no matching result, the system must show a clear no-result message.
* A user who is not a Security Guard must not access Security Guard move schedule APIs.
* An unauthenticated user must not access Security Guard move schedule APIs.
* A Security Guard must not access a schedule detail if the schedule does not belong to their assigned scope.
* A Security Guard must not update a schedule if the schedule does not belong to their assigned scope.
* Move schedule status must be displayed clearly.
* Cancelled schedules must be visible but should not be editable by Security Guards.
* Rejected schedules must show rejection reason if available.
* Resident information must include enough details for the Security Guard to verify the correct person, apartment, and move activity.
* The system should reduce manual communication between Admin, Security Guards, Building Management, and residents.
* The system should prevent confusion caused by paper schedules, chat messages, phone calls, or unofficial communication channels.

---

## 5. Technical Constraints

* APIs must use the project’s standard authentication mechanism.

* Unauthenticated users must not access Security Guard move schedule APIs.

* Authenticated users without the `SECURITY_GUARD` role must be denied access.

* The backend must determine the current Security Guard from the logged-in account.

* The backend must not trust `guardId` sent from the frontend.

* APIs for Security Guard assigned move schedules should not require the frontend to send `guardId`.

* If the frontend sends `guardId`, the backend should ignore it or reject the request if it conflicts with the authenticated Security Guard.

* Every request to view move schedule data must validate that the schedule belongs to the current Security Guard’s assigned shift.

* Every request to view move schedule detail must validate that `scheduleId` belongs to the current Security Guard’s assigned scope.

* Every request to update move schedule status must validate that `scheduleId` belongs to the current Security Guard’s assigned scope.

* If the user is not authenticated, the system must return:

```text
UNAUTHORIZED
```

* If the authenticated user is not a Security Guard, the system must return:

```text
FORBIDDEN
```

* If the Security Guard tries to access a move schedule outside their assigned scope, the system must return:

```text
MOVE_SCHEDULE_OUT_OF_SCOPE
```

* If the selected move schedule does not exist, the system must return:

```text
MOVE_SCHEDULE_NOT_FOUND
```

* If the Security Guard tries to update a schedule outside their assigned shift, the system must return:

```text
SHIFT_ACCESS_DENIED
```

* If the Security Guard submits an invalid status, the system must return:

```text
INVALID_MOVE_STATUS
```

* If the status is `REJECTED` but no rejection reason is provided, the system must return:

```text
REJECTION_REASON_REQUIRED
```

* If the move schedule has already been cancelled, the system must return:

```text
MOVE_SCHEDULE_ALREADY_CANCELLED
```

* If the Security Guard has no assigned move schedules, the system must return an empty list and display:

```text
You have not been assigned any move schedule.
```

* If the Security Guard applies a filter but no matching move schedule is found, the system must return an empty list and display:

```text
No matching move schedule found.
```

* If the server fails to load move schedule data, the system must display:

```text
Unable to load move schedule. Please try again later.
```

* If the network connection is interrupted, the system must display:

```text
Network connection lost. Please check your connection.
```

* Date filters must use the valid format:

```text
YYYY-MM-DD
```

* From date must be less than or equal to To date.

* Move type filter must be one of:

```text
MOVE_IN
MOVE_OUT
```

* Status filter must be one of:

```text
PENDING
IN_PROGRESS
COMPLETED
REJECTED
CANCELLED
```

* If the date format is invalid, the system must return:

```text
INVALID_DATE_FORMAT
```

* If from date is greater than to date, the system must return:

```text
INVALID_DATE_RANGE
```

* If the move type filter is invalid, the system must return:

```text
INVALID_MOVE_TYPE
```

* If the status filter is invalid, the system must return:

```text
INVALID_MOVE_STATUS
```

* List APIs for move schedules should support pagination.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Filtering should support:

  * Move date
  * Date range
  * Move type
  * Schedule status
  * Building
  * Floor
  * Apartment number

* Sorting should support:

  * Move date
  * Start time
  * End time
  * Status
  * Created date
  * Updated date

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
    "code": "MOVE_SCHEDULE_OUT_OF_SCOPE",
    "message": "You do not have permission to access this move schedule"
  }
}
```

* Move schedule list response should return summary fields only.

* Move schedule detail response should return the fields required for Security Guard verification and processing.

* Schedule responses should not expose unnecessary sensitive resident information.

* Passwords, authentication data, and sensitive user data must not be exposed in move schedule API responses.

* Resident information should be limited to verification fields such as name, phone number, building, floor, and apartment number.

* Every status update must store:

  * `updatedAt`
  * `updatedBy`
  * `status`
  * `note`

* All unauthorized access attempts should be auditable.

* All move schedule update attempts may store access logs if required by the project.

* Audit Log should store unauthorized attempts with:

  * Acting user
  * Action type
  * Target entity
  * Target entity ID
  * Guard ID
  * Shift ID
  * Result status
  * Action time
  * IP address
  * User agent

---

## 6. Open Questions to Clarify

### Permissions

* Can Admin view all move schedules across all buildings?
* Can Building Management Board view move schedules in their assigned building?
* Can Security Team Leader view move schedules handled by guards in the same team?
* Should Security Guard move schedule APIs be available only to users with role `SECURITY_GUARD`?
* Should Security Guards be allowed to view past move schedules?
* Should Security Guards be allowed to export their assigned move schedules?
* Should unauthorized access return `403 FORBIDDEN` or `404 NOT_FOUND` to avoid exposing schedule existence?
* Should permission checks be role-based only, or should the system support button-level permissions later?

### Move Schedule Assignment

* Who can assign move schedules to Security Guards?
* Is a move schedule assigned to a specific Security Guard or to a whole security shift?
* If multiple Security Guards are in the same shift, who can update the status?
* Can one move schedule be assigned to multiple Security Guards?
* Can one Security Guard handle multiple move schedules at the same time?
* Can a move schedule be transferred from one Security Guard to another?
* Can a move schedule be transferred from one shift to another?
* If a Security Guard is moved to another building, should old assigned schedules still be visible?
* If a Security Guard account is deactivated, should assigned schedules still be visible to Admin?

### Move Schedule Status

* Should `PENDING`, `IN_PROGRESS`, and `COMPLETED` be updated manually by Security Guards?
* Should `CANCELLED` be set only by Admin or also by Security Guards?
* Should status be stored in the database or calculated dynamically?
* Should the system support `LATE`, `NO_SHOW`, or `EXPIRED` status later?
* Which timezone should be used to calculate schedule time?
* How should the system handle schedules that cross midnight?
* Should the frontend update status in real time?
* Should completed schedules be locked from further change?
* Should rejected schedules be editable later?
* Should a Security Guard be allowed to undo a wrong status update?

### Move Schedule Viewing

* Should Security Guards see move schedules in table view, calendar view, or both?
* Should the default screen show today’s schedules, this week’s schedules, or current shift schedules only?
* Should the system highlight schedules that are currently within the allowed move time?
* Should the system show cancelled or rejected schedules at the top or bottom?
* Should the system show a warning when the resident arrives too early or too late?
* Should Security Guards be able to search by resident name, phone number, building, floor, or apartment number?
* Should the schedule list support pagination or infinite scroll?
* Should the system show move schedule history by month?

### Notification

* Should Security Guards receive a notification when a new move schedule is assigned?
* Should Security Guards receive a notification when a move schedule is changed?
* Should Security Guards receive a notification when a move schedule is cancelled?
* Should Admin receive a notification when a Security Guard updates status?
* Should residents receive a notification when their move schedule status changes?
* Should urgent schedule changes trigger push notification, SMS, Email, or Zalo OA in the future?
* Should the system show unread move schedule updates?
* Should Security Guards confirm that they have seen the assigned move schedule?

### Verification And Evidence

* Should Security Guards verify residents using resident name and phone number only?
* Should the system support QR code verification later?
* Should the system support image evidence when the move activity is completed?
* Should Security Guards be able to upload photos of moved items?
* Should the system record which gate or entrance was used?
* Should the system record whether the goods elevator was used?
* Should Security Guards be required to enter a note when completing a schedule?
* Should Security Guards be required to enter a reason when rejecting a schedule?

### Validation

* Should date filter support only single date or date range?
* Should filters allow combining date range, move type, and status?
* Should invalid filters return an error or fallback to default filter?
* Should `scheduleId` be numeric, UUID, or another format?
* Should processing notes have a maximum length?
* Should item description have a maximum length?
* Should resident phone number be masked?
* Should apartment number always be required?
* Should building and floor always be required in the response?
* Should `startTime` always be before `endTime` for same-day schedules?
* How should the system validate schedules that cross midnight?

### Security

* If frontend sends a `guardId` that conflicts with the logged-in Security Guard, should the backend ignore it or return HTTP 403?
* If frontend sends a `shiftId` that conflicts with the assigned shift, should the backend ignore it or return HTTP 403?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized access attempts trigger Admin notification?
* Should the system hide whether another move schedule exists?
* Which resident fields are considered sensitive?
* Should resident phone number be fully visible or partially masked?
* Should Security Guards see the name of the Admin who approved the schedule?
* Should Security Guards see the name of the Admin who assigned the schedule?
* Should IP address and user agent be stored for schedule access attempts?

### API Design

* Should the Security Guard API path use `/api/v1/security/move-schedules/my-shift`?
* Should schedule detail API use `/api/v1/security/move-schedules/{scheduleId}`?
* Should status update API use `/api/v1/security/move-schedules/{scheduleId}/status`?
* Should the response always contain `success`, `data`, and `error`?
* Should pagination metadata include `page`, `size`, `totalItems`, and `totalPages`?
* Should the schedule list response include all detail fields or only summary fields?
* Should schedule detail and processing notes be returned in one API or separated?
* Should filtering by date range be represented by `fromDate` and `toDate`?
* Should the system expose computed display status in the response?
* Should the system expose raw status from database and display status separately?

### Integration With Other Modules

* Will Resident Management provide resident name, phone number, and apartment information?
* Will Apartment Management provide building, floor, and apartment number?
* Will Admin Move Schedule Management provide approved move schedule data?
* Will Shift Management provide Security Guard shift assignment data?
* Will User Management provide Security Guard account mapping?
* Will Audit Log Management record unauthorized access and update attempts?
* Will Notification Management send schedule change alerts?
* Will Report Management show move schedule statistics by building, date, or status?
* Will QR Code Management be used for schedule verification in the future?
* Will Camera or License Plate Recognition be integrated in a future phase?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Resident creating move-in/move-out schedules.
* Resident editing move-in/move-out schedules.
* Resident cancelling move-in/move-out schedules.
* Admin creating move schedules.
* Admin approving move schedules.
* Admin rejecting move schedules.
* Admin assigning Security Guards to move schedules.
* Admin updating original move schedule information.
* Admin deleting move schedules.
* Security Guard creating move schedules.
* Security Guard editing resident information.
* Security Guard editing apartment information.
* Security Guard editing move date or move time.
* Security Guard editing item description.
* Security Guard deleting move schedules.
* Security Guard assigning schedules to themselves.
* Security Guard viewing schedules outside their assigned shift.
* Security Guard updating schedules outside their assigned shift.
* Security Guard cancelling move schedules unless defined in a separate feature.
* Resident receiving automatic notifications.
* Admin receiving automatic notifications.
* Push notification for schedule changes.
* SMS notification for schedule changes.
* Email notification for schedule changes.
* Zalo OA notification for schedule changes.
* QR code verification.
* Camera integration.
* License plate recognition.
* Goods elevator booking.
* Gate access control integration.
* Image evidence upload.
* Real-time schedule update.
* Move schedule change history UI.
* Export move schedules to Excel.
* Export move schedules to PDF.
* Dispute handling workflow.
* Fine or violation handling.
* Payment or service fee calculation for move activities.
* Multi-building schedule assignment for one Security Guard.
* Security Team Leader move schedule management.
* Admin global move schedule dashboard.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
