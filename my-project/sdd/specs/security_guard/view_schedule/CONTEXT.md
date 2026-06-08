
# Feature: Security Guard Views Personal Schedule Assigned By Admin

## 1. User Problem / Pain Points

The apartment management system needs a secure and clearly scoped way for Security Guards to view their personal duty schedules assigned by Admin.

In daily apartment operations, Security Guards need to know exactly when they are scheduled to work, where they must be stationed, which building or area they are responsible for, and what the current status of each duty shift is.

If the system does not provide a structured personal schedule viewing feature, Security Guards may need to rely on paper schedules, chat messages, phone calls, or direct confirmation from Admin. This can cause confusion, missed shifts, wrong working locations, duplicated questions, and poor operational coordination.

Because duty schedules are assigned by Admin, Security Guards should only be able to view schedules that belong to their own account. If the system allows a Security Guard to manually select or override `guardId`, the guard may accidentally or intentionally access another guard’s schedule.

This creates operational and security risks. Duty schedules may contain sensitive work assignment information such as shift time, assigned location, building name, duty area, notes, and status. Showing this information to the wrong user can cause confusion, privacy issues, and loss of trust in the management system.

The user is facing the following main problems:

* Security Guards need to know their assigned duty schedule clearly.
* Security Guards may miss a shift if the schedule is communicated manually.
* Security Guards may go to the wrong building or wrong duty location.
* Security Guards may not know whether a shift is upcoming, ongoing, completed, cancelled, or changed.
* Security Guards may need to repeatedly ask Admin about their assigned shifts.
* Admin may waste time answering repeated questions about duty schedules.
* Security Guards may accidentally view schedules that do not belong to them.
* The frontend may send an incorrect or manipulated `guardId`.
* If the backend trusts `guardId` from the frontend, unauthorized schedule access may occur.
* The system may expose another guard’s schedule if user scope is not enforced.
* Changed or cancelled shifts may not be clearly shown to the Security Guard.
* There may be no clear handling when the Security Guard has no assigned schedule.
* There may be no clear handling when filters return no results.
* The system needs a reliable way to ensure that every schedule viewing operation is limited to the logged-in Security Guard only.

---

## 2. Feature Goals

Build a personal duty schedule viewing feature that includes:

* Allow Security Guards to view only their own duty schedules.
* Allow Security Guards to view the list of duty shifts assigned by Admin.
* Allow Security Guards to view details of a selected duty shift.
* Display key schedule information such as duty date, start time, end time, duty location, apartment building, notes, and shift status.
* Support filtering duty schedules by day, week, or month.
* Support filtering duty schedules by shift status.
* Display empty-state messages when no schedule is assigned.
* Display empty-state messages when no matching filter result is found.
* Prevent Security Guards from viewing another Security Guard’s schedule.
* Prevent Security Guards from manually selecting or overriding `guardId`.
* Automatically determine the current `guard_id` from the logged-in Security Guard account.
* Return clear error responses when permission or validation rules fail.
* Ensure that unauthenticated users cannot access personal duty schedule APIs.
* Ensure that non-Security Guard users cannot access Security Guard personal schedule APIs.
* Keep the feature simple in this phase by excluding shift change requests, leave requests, attendance check-in/check-out, payroll, and Admin schedule assignment management.

---

## 3. Primary Users

### Admin

Admin is responsible for creating and assigning duty schedules to Security Guards.

Admin can:

* Create duty schedules for Security Guards.
* Assign Security Guards to specific buildings, areas, or duty locations.
* Update assigned shifts when necessary.
* Cancel or change duty schedules when required.
* Manage Security Guard accounts and permissions.
* Review duty schedule records if Admin schedule management is supported.
* Ensure that duty shifts are properly assigned before Security Guards view them.

Admin cannot in this feature:

* Use this screen as the Security Guard’s personal schedule screen.
* Allow a Security Guard to view schedules of other guards.
* Bypass backend authorization checks for Security Guard schedule access.

### Security Guard

Security Guard is the primary user of this feature.

Security Guard can:

* Log into the system.
* Access the “My Duty Schedule” screen.
* View a list of personal duty shifts assigned by Admin.
* View details of a selected duty shift.
* Filter duty schedules by day, week, or month.
* Filter duty schedules by shift status.
* See whether a shift is `UPCOMING`, `ONGOING`, `COMPLETED`, `CANCELLED`, or `CHANGED`.
* Read duty notes provided by Admin.
* Know the assigned building and duty location for each shift.

Security Guard cannot:

* View another Security Guard’s schedule.
* Manually select another `guardId`.
* Create duty schedules.
* Update duty schedules.
* Delete duty schedules.
* Assign shifts to themselves.
* Change their own shift status manually.
* Request a shift change in this feature.
* Request leave in this feature.
* Check in or check out in this feature.
* View payroll or salary information from this feature.

### Building Management Board / Management

Building Management Board may need to supervise guard operations depending on project permission design.

Management may need to:

* View guard schedule information if authorized in another feature.
* Coordinate building security operations.
* Confirm that Security Guards are assigned to the correct building or duty area.
* Report issues when schedule assignment is missing or incorrect.

Management cannot in this feature:

* Access Security Guard personal schedule APIs without permission.
* View personal schedule data using Security Guard-only endpoints.
* Modify Security Guard schedules through this feature.
* Override Security Guard schedule ownership rules.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review schedule-related access and unauthorized attempts.

This user may need to check:

* Who attempted to access a Security Guard schedule.
* Which schedule record was accessed.
* Whether the schedule belonged to the logged-in Security Guard.
* Whether unauthorized access was blocked correctly.
* When the access attempt happened.
* Which user role performed the action.
* Whether the system returned the correct error response.
* Whether sensitive schedule data was protected.

---

## 4. Business Constraints

* Security Guards can only view schedules assigned to their own account.
* Security Guards cannot view schedules assigned to another Security Guard.
* Security Guards cannot create duty schedules.
* Security Guards cannot update duty schedules.
* Security Guards cannot delete duty schedules.
* Security Guards cannot assign schedules to themselves.
* Security Guards cannot manually change the building, location, time, or status of a duty shift.
* Admin is responsible for assigning duty schedules.
* The system must only show duty shifts that belong to the currently logged-in Security Guard.
* The system must not allow the frontend to control or override `guardId`.
* The backend must determine `guard_id` from the authenticated user account.
* If a Security Guard has no assigned schedules, the system must show a clear empty-state message.
* If a filter returns no matching result, the system must show a clear no-result message.
* A user who is not a Security Guard must not access Security Guard personal schedule APIs.
* An unauthenticated user must not access personal duty schedule APIs.
* A Security Guard must not access a schedule detail if the schedule does not belong to them.
* Duty schedule status must be displayed clearly.
* Changed or cancelled shifts must be visible to the Security Guard.
* Schedule information must include enough details for the Security Guard to know where and when to work.
* The system should reduce manual communication between Admin and Security Guards about assigned shifts.
* The system should prevent confusion caused by paper schedules, group chat messages, or unofficial communication channels.

---

## 5. Technical Constraints

* APIs must use the project’s standard authentication mechanism.

* Unauthenticated users must not access Security Guard schedule APIs.

* Authenticated users without the `SECURITY_GUARD` role must be denied access.

* The backend must determine the current Security Guard from the logged-in account.

* The backend must not trust `guardId` sent from the frontend.

* APIs for Security Guard personal schedules should not require frontend to send `guardId`.

* If the frontend sends `guardId`, the backend should ignore it or reject the request if it conflicts with the authenticated Security Guard.

* Every request to view schedule data must validate that the schedule belongs to the current Security Guard.

* Every request to view schedule detail must validate that `scheduleId` belongs to the current Security Guard.

* If the user is not authenticated, the system must return:

```text
UNAUTHORIZED
```

* If the authenticated user is not a Security Guard, the system must return:

```text
FORBIDDEN
```

* If the Security Guard tries to access another guard’s schedule, the system must return:

```text
SCHEDULE_OUT_OF_SCOPE
```

* If the selected schedule does not exist, the system must return:

```text
SCHEDULE_NOT_FOUND
```

* If the Security Guard has no assigned duty schedule, the system must return an empty list and display:

```text
You have not been assigned any duty schedule.
```

* If the Security Guard applies a filter but no matching schedule is found, the system must return an empty list and display:

```text
No matching duty schedule found.
```

* If the server fails to load schedule data, the system must display:

```text
Unable to load duty schedule. Please try again later.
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

* Status filter must be one of:

```text
UPCOMING
ONGOING
COMPLETED
CANCELLED
CHANGED
```

* If the date format is invalid, the system must return:

```text
INVALID_DATE_FORMAT
```

* If from date is greater than to date, the system must return:

```text
INVALID_DATE_RANGE
```

* If the status filter is invalid, the system must return:

```text
INVALID_SCHEDULE_STATUS
```

* List APIs for schedules should support pagination.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Filtering should support:

  * Duty date
  * Date range
  * Day
  * Week
  * Month
  * Shift status
  * Building
  * Duty location

* Sorting should support:

  * Duty date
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
    "code": "SCHEDULE_OUT_OF_SCOPE",
    "message": "You do not have permission to access this duty schedule"
  }
}
```

* Schedule responses should not expose unnecessary personal information of other Security Guards.

* Passwords, authentication data, and sensitive user data must not be exposed in schedule API responses.

* Schedule detail API should return only the fields required for the Security Guard.

* All unauthorized access attempts should be auditable.

* All schedule viewing attempts may store access logs if required by the project.

* Important schedule changes made by Admin should store:

  * `createdAt`
  * `createdBy`
  * `updatedAt`
  * `updatedBy`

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

### Permissions

* Can Admin view all Security Guard schedules across all buildings?
* Can Building Management Board view Security Guard schedules in their assigned building?
* Can Security Team Leader view schedules of guards in the same team?
* Should Security Guard schedule APIs be available only to users with role `SECURITY_GUARD`?
* Should Security Guards be allowed to view past schedules?
* Should Security Guards be allowed to export their own schedule?
* Should unauthorized access return `403 FORBIDDEN` or `404 NOT_FOUND` to avoid exposing schedule existence?
* Should permission checks be role-based only, or should the system support button-level permissions later?

### Schedule Assignment

* Who can assign duty schedules to Security Guards?
* Can Admin assign multiple shifts to the same Security Guard in one day?
* Can a Security Guard have overlapping shifts?
* Should the system prevent Admin from assigning overlapping shifts?
* Can one shift be assigned to multiple Security Guards?
* Can one Security Guard be assigned to multiple buildings in the future?
* If a Security Guard is moved to another building, should old schedules still be visible?
* If a Security Guard account is deactivated, should assigned schedules still be visible to Admin?

### Schedule Status

* Should `UPCOMING`, `ONGOING`, and `COMPLETED` be calculated automatically based on server time?
* Should `CANCELLED` and `CHANGED` be set manually by Admin?
* Should status be stored in the database or calculated dynamically?
* Should the system support `MISSED`, `ABSENT`, or `LATE` status later?
* Which timezone should be used to calculate schedule status?
* How should the system handle overnight shifts, for example 22:00 to 06:00?
* Should the system update status in real time on the frontend?
* Should completed schedules be locked from further change?

### Schedule Viewing

* Should Security Guards see schedules in calendar view, table view, or both?
* Should the default screen show today’s schedule, this week’s schedule, or this month’s schedule?
* Should the system highlight the current ongoing shift?
* Should the system show changed or cancelled shifts at the top?
* Should the system show a warning before an upcoming shift?
* Should Security Guards be able to search by building, location, or note?
* Should the schedule list support pagination or infinite scroll?
* Should the system show schedule history by month?

### Notification

* Should Security Guards receive a notification when a new schedule is assigned?
* Should Security Guards receive a notification when a schedule is changed?
* Should Security Guards receive a notification when a schedule is cancelled?
* Should urgent schedule changes trigger push notification, SMS, Email, or Zalo OA in the future?
* Should the system show unread schedule changes?
* Should Security Guards confirm that they have seen the updated schedule?

### Attendance And Shift Confirmation

* Should Security Guards be required to confirm the start of a duty shift?
* Should Security Guards be required to confirm the end of a duty shift?
* Should this feature integrate with check-in/check-out later?
* Should GPS or QR code be used for attendance verification?
* Should late arrival be calculated from the duty schedule?
* Should absence be detected automatically if the Security Guard does not check in?
* Should schedule data be used for payroll calculation later?

### Validation

* Should date filter support only single date or date range?
* Should week filter start on Monday or Sunday?
* Should month filter use calendar month or rolling 30 days?
* Should filters allow combining date range and status?
* Should invalid filters return an error or fallback to default filter?
* Should `scheduleId` be numeric, UUID, or another format?
* Should schedule notes have a maximum length?
* Should duty location be required?
* Should building name be required in the response?
* Should `startTime` always be before `endTime` for same-day shifts?
* How should the system validate overnight shifts?

### Security

* If frontend sends a `guardId` that conflicts with the logged-in Security Guard, should the backend ignore it or return HTTP 403?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized access attempts trigger Admin notification?
* Should the system hide whether another guard’s schedule exists?
* Which schedule fields are considered sensitive?
* Should schedule notes be hidden if they contain internal Admin information?
* Should Security Guards see the name of the Admin who assigned the shift?
* Should IP address and user agent be stored for schedule access attempts?

### API Design

* Should the Security Guard API path use `/api/v1/security-guards/me/schedules`?
* Should schedule detail API use `/api/v1/security-guards/me/schedules/{scheduleId}`?
* Should the response always contain `success`, `data`, and `error`?
* Should pagination metadata include `page`, `size`, `totalItems`, and `totalPages`?
* Should the schedule list response include all detail fields or only summary fields?
* Should schedule detail and schedule notes be returned in one API or separated?
* Should filtering by day, week, and month be represented by `filterType` or by `fromDate` and `toDate`?
* Should the system expose computed status in the response?
* Should the system expose raw status from database and computed display status separately?

### Integration With Other Modules

* Will Admin Schedule Management provide the original schedule assignment data?
* Will Building Management provide building name and building information?
* Will Location Management provide duty area and location details?
* Will User Management provide the Security Guard account mapping?
* Will Audit Log Management record unauthorized access attempts?
* Will Notification Management send schedule change alerts?
* Will Attendance Management use schedule data for check-in/check-out?
* Will Payroll Management use schedule data for salary calculation?
* Will Reporting show guard workload by building, date, or shift?
* Should schedule changes be visible in a future schedule history module?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Admin creating duty schedules.
* Admin updating duty schedules.
* Admin deleting duty schedules.
* Admin assigning Security Guards to shifts.
* Security Guard creating their own schedule.
* Security Guard editing their own schedule.
* Security Guard deleting their own schedule.
* Security Guard assigning themselves to a shift.
* Security Guard viewing another Security Guard’s schedule.
* Security Guard requesting a shift change.
* Security Guard requesting leave.
* Security Guard confirming shift attendance.
* Security Guard check-in.
* Security Guard check-out.
* GPS attendance verification.
* QR code attendance verification.
* Late arrival calculation.
* Absence calculation.
* Payroll calculation.
* Salary calculation.
* Overtime calculation.
* Shift swap approval workflow.
* Leave approval workflow.
* Push notification for schedule changes.
* SMS notification for schedule changes.
* Email notification for schedule changes.
* Zalo OA notification for schedule changes.
* Real-time schedule update.
* Schedule change history UI.
* Export schedule to Excel.
* Export schedule to PDF.
* Calendar synchronization.
* Mobile app-specific schedule flow.
* Multi-building schedule assignment for one Security Guard.
* Security Team Leader schedule management.
* Admin global schedule dashboard.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
