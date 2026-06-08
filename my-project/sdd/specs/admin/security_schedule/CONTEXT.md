# CONTEXT.md

# Feature: Security Guard Shift Scheduling

## 1. User Problem / Pain Points

The apartment management system needs a centralized feature to manage security guard shifts and work schedules for each apartment building.

Currently, if security guard shifts are not managed clearly, the Building Management Board may face problems such as missing guards during important time periods, assigning guards to overlapping schedules, or mistakenly assigning inactive or resigned guards to work.

The user is facing the following main problems:

* It is difficult to know whether every building has enough security guard coverage for each shift.
* Security guards may be assigned to overlapping shifts if the system does not check schedule conflicts.
* Security guards who are inactive, suspended, or resigned may still be assigned by mistake.
* Overnight shifts such as `22:00 - 06:00` may be calculated incorrectly if the system only checks the working date.
* Building Management Board needs a clear way to create, update, cancel, and view guard schedules.
* Admin and BQL need permission control so that unauthorized users cannot change security schedules.
* Completed schedules should not be changed or cancelled because this may cause incorrect operation records.
* The system needs search, filtering, and calendar-style viewing to help manage schedules by date, week, month, building, and guard.
* All important actions must be recorded in the Audit Log to track who created, updated, or cancelled a schedule.

---

## 2. Feature Goals

Build a security guard shift scheduling feature that includes:

* Security shift management.
* Security guard schedule assignment.
* Schedule conflict checking.
* Support for overnight shifts.
* Prevention of assigning inactive, resigned, or suspended guards.
* Viewing guard schedules by day, week, month, building, or guard.
* Allow Admin and authorized Building Management Board users to create, update, and cancel schedules.
* Ensure one guard cannot be assigned to overlapping schedules.
* Ensure only active shifts can be used for schedule assignment.
* Ensure completed schedules cannot be updated or cancelled.
* Record all create, update, and cancel operations in the Audit Log.
* Provide clear error messages and error codes when validation or business rules fail.
* Maintain accurate security coverage for apartment buildings.

---

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and can manage security shift scheduling across the system.

Admin can:

* Create a new security shift.
* View the list of security shifts.
* Update security shift information.
* Activate or deactivate security shifts.
* Assign security guards to schedules.
* View security guard schedules.
* Update security guard schedules.
* Cancel security guard schedules.
* Search and filter schedules.
* Review Audit Log records related to schedule operations.
* Manage schedules for all buildings if system permission allows.

---

### Building Management Board

The Building Management Board is responsible for managing daily building operations, including ensuring that security guards are assigned to the right building, date, and shift.

The Building Management Board can:

* View available security shifts.
* Assign security guards to building schedules.
* View schedules by day, week, month, building, or guard.
* Update schedules when operational changes happen.
* Cancel schedules when needed.
* Check whether a building has enough guard coverage.
* Avoid assigning guards who are inactive, suspended, or resigned.
* Avoid schedule conflicts when assigning guards.

Depending on system permission design, each BQL user may only manage the apartment complex or building assigned by Admin.

---

### Security Guard

Security Guard is the person being assigned to work schedules.

Within this feature, Security Guard is mainly the target of schedule assignment.

Security Guard may need to:

* View assigned schedules if the system provides guard-side access.
* Know assigned building, working date, shift name, start time, and end time.
* Receive schedule information from the Building Management Board.

In this phase, advanced guard-side functions such as shift change requests, attendance check-in, GPS tracking, facial recognition, and salary calculation are not included.

---

### Finance Staff

Finance Staff may need to view guard schedules in the future if security guard salary or shift-based payment calculation is added.

Within this feature, Finance Staff does not create, update, or cancel guard schedules unless permission is explicitly granted.

---

### System Auditor / Manager

System Auditor or higher-level manager may need to review scheduling activities through Audit Log records.

This user may need to check:

* Who created a schedule.
* Who updated a schedule.
* Who cancelled a schedule.
* What data changed before and after the operation.
* When the operation happened.

---

## 4. Business Constraints

* Only `ADMIN` and authorized `MANAGEMENT` / `BQL` users can create, update, assign, or cancel security schedules.

* Unauthenticated users must not access security shift scheduling.

* Authenticated users without permission must be denied access.

* The system must not allow assigning a security guard who does not exist.

* The system must not allow assigning a security guard who does not belong to the selected building.

* The system must not allow assigning security guards with the following statuses:

  * `INACTIVE`
  * `RESIGNED`
  * `SUSPENDED`

* The system must not allow assigning one security guard to two overlapping schedules.

* The system must support overnight shifts, for example:

```text
Night Shift: 22:00 - 06:00
```

* For overnight shifts, the system must calculate `endDateTime` as the next day.
* The system must check schedule conflicts using real start and end datetime, not only `workDate` and `shiftId`.
* Only shifts with `ACTIVE` status can be used for schedule assignment.
* A schedule must belong to an existing building.
* A schedule must use an existing shift.
* A schedule must use an existing active security guard.
* Completed schedules must not be updated.
* Completed schedules must not be cancelled.
* Cancelled schedules should not be treated as active working schedules.
* The system must prevent duplicate schedule assignment requests while processing create or update actions.
* Schedule lists must support search, filtering, sorting, and pagination.
* All create, update, and cancel operations must be recorded in the Audit Log.
* The system must protect schedule data integrity across related modules such as attendance, payroll, security reports, and incident reports.

---

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.
* Request rate limiting is required to prevent spam, for example 100 requests per minute per user.
* List APIs must support pagination when schedule data grows large.
* Default page size should be 20 records.
* Maximum page size should be 100 records.

Search should support keyword matching by:

* Security guard name.
* Security guard code.
* Building name.
* Building code.
* Shift name.
* Schedule status.

Filtering should support:

* Building.
* Security guard.
* Working date.
* Date range.
* Week.
* Month.
* Shift.
* Schedule status.
* Guard status.

Sorting should support:

* Created date.
* Updated date.
* Working date.
* Start time.
* End time.
* Building name.
* Guard name.
* Schedule status.

Errors must return clear error codes such as:

* `SECURITY_GUARD_NOT_FOUND`
* `BUILDING_NOT_FOUND`
* `SHIFT_NOT_FOUND`
* `GUARD_NOT_IN_BUILDING`
* `GUARD_NOT_ACTIVE`
* `SHIFT_CONFLICT`
* `INVALID_WORK_DATE`
* `INVALID_SHIFT_TIME`
* `INVALID_VIEW_TYPE`
* `SCHEDULE_NOT_FOUND`
* `SCHEDULE_ALREADY_COMPLETED`
* `SHIFT_NOT_ACTIVE`
* `DUPLICATE_SHIFT_NAME`
* `REQUIRED_FIELD_MISSING`
* `UNAUTHORIZED`
* `FORBIDDEN`

The system must use session-based authentication and must not use JWT if this is a general project constraint.

The system should use the standard roles:

* `ADMIN`
* `MANAGEMENT`
* `FINANCE`
* `TECHNICIAN`
* `GUARD`
* `RESIDENT`

Passwords and authentication data must not be exposed in any shift or schedule API response.

All write operations must be protected by permission checks.

All write operations must be auditable.

APIs must return consistent response structures.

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
    "code": "SHIFT_CONFLICT",
    "message": "The security guard already has a schedule within this time period."
  }
}
```

The system must calculate schedule time as follows:

```text
If endTime > startTime:
  startDateTime = workDate + startTime
  endDateTime = workDate + endTime

If endTime <= startTime:
  startDateTime = workDate + startTime
  endDateTime = workDate + 1 day + endTime
```

The system must check overlapping schedules using this rule:

```text
existingStart < newEnd AND newStart < existingEnd
```

If this condition is true, the system must reject the schedule with error code:

```text
SHIFT_CONFLICT
```

---

## 6. Open Questions to Clarify

### Permissions

* Can Building Management Board users manage schedules for all buildings?
* Can each BQL user only manage one apartment complex assigned by Admin?
* Can Admin manage schedules for all apartment complexes?
* Can Security Guard view their own schedule in the system?
* Can Finance Staff view guard schedules for salary calculation?
* Can Technician or other staff view guard schedule information?
* Should permissions be role-based only, or should the system support button-level permissions later?
* Who can cancel a guard schedule?
* Who can update a schedule after it has already started?

---

### Data Model

* Does the system have the concept of “Apartment Complex” above Building?
* Does each security guard belong to one building, multiple buildings, or one apartment complex?
* Should the guard-building relationship be stored in a separate mapping table?
* Should each schedule link to `apartmentComplexId`, `buildingId`, `guardId`, and `shiftId`?
* Should the system store both `workDate` and calculated `startDateTime` / `endDateTime`?
* Should the system store shift name and time snapshot inside schedule to preserve historical data?
* Should a schedule have a reason field when updated or cancelled?
* Should the system support multiple guards in one schedule record, or one schedule record per guard?

---

### Security Shift

* Is the shift list shared globally across the system?
* Does each apartment complex have its own shift list?
* Can two shifts have the same time range but different names?
* Can two shifts overlap?
* Should shift name be unique?
* Should shift name be unique globally or only within one apartment complex?
* What is the maximum allowed shift duration?
* Can a shift last more than 24 hours?
* Should inactive shifts be hidden from assignment lists?
* Can Admin delete a shift that has already been used in schedules?
* Should the system use soft delete for shifts?

---

### Schedule Assignment

* Can one guard work multiple shifts in one day if the shifts do not overlap?
* Does the system need a minimum rest time between two shifts?
* Can one building have multiple guards in the same shift?
* Does the system need to check minimum guard coverage per building and shift?
* Should the system warn if a building has no guard assigned for a shift?
* Should the system allow recurring schedule creation by week or month?
* Should schedule assignment support bulk creation?
* Should schedule assignment support copying last week’s schedule?
* Should schedule assignment support Excel import in the future?

---

### Schedule Status

* What is the standard list of schedule statuses?

  * `ASSIGNED`
  * `IN_PROGRESS`
  * `COMPLETED`
  * `CANCELLED`
  * `MISSED`
  * `REPLACED`

* Who changes a schedule from `ASSIGNED` to `IN_PROGRESS`?

* Who changes a schedule from `IN_PROGRESS` to `COMPLETED`?

* Should the system automatically complete a schedule after end time?

* Should the system mark a schedule as `MISSED` if the guard does not check in?

* Can a cancelled schedule be restored?

* Can a schedule be changed after it has already started?

---

### Guard Status

* What is the standard list of security guard statuses?

  * `ACTIVE`
  * `INACTIVE`
  * `RESIGNED`
  * `SUSPENDED`

* Should guards with `SUSPENDED` status be hidden from assignment lists?

* Should guards with `RESIGNED` status remain visible in historical schedules?

* What happens to future schedules when a guard resigns?

* Should the system automatically cancel future schedules of resigned guards?

* Should the system warn Admin/BQL when a scheduled guard becomes inactive?

---

### Data Deletion

* Should security shifts use hard delete or soft delete?
* Should security schedules use hard delete or only cancellation?
* Can Admin delete draft schedules?
* Can Admin delete a schedule that has not started yet?
* Should deleted shifts or schedules be restorable?
* Should historical schedules be locked from deletion?

---

### Audit Log

* What information should the Audit Log store?

  * Acting user.
  * Action time.
  * Action type.
  * Entity type.
  * Entity ID.
  * Data before update.
  * Data after update.
  * IP address.
  * Login device.
  * Reason for change.

* Who has permission to view Audit Log records?

* How long should Audit Log data be retained?

* Should Audit Log data be exportable?

* Should every failed schedule assignment attempt be logged?

* Should schedule conflict attempts be logged?

---

### Notification

* Should the system notify a security guard when a new schedule is assigned?

* Should the system notify a guard when a schedule is updated?

* Should the system notify a guard when a schedule is cancelled?

* Which notification channels should be supported?

  * In-app notification.
  * Email.
  * SMS.
  * Zalo.

* How long before a shift should the system remind the guard?

* Should the guard confirm that they have seen the schedule?

* Should BQL receive a warning if a shift has no guard assigned?

---

### Integration With Other Modules

* Will the Attendance module link to security schedules using `scheduleId`?
* Will the Payroll module calculate salary based on completed schedules?
* Will the Incident Report module link incidents to the guard schedule?
* Will the Visitor Management module need to know which guard was on duty?
* Will security reports use schedule data?
* Will Building/Floor/Room data be used together with guard schedules?
* Should guard schedules be exportable to Excel or PDF?
* Should the system support printing weekly or monthly guard schedules?
* Should schedule data be used for KPI or performance reports?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Security guard attendance using GPS.
* Security guard attendance using facial recognition.
* Security guard salary calculation.
* Security guard payroll management.
* Security guard leave request management.
* Shift change request submission.
* Shift change request approval.
* Shift change request rejection.
* Shift replacement workflow.
* Automatic schedule generation.
* AI-based schedule optimization.
* Minimum rest time calculation between shifts.
* Guard performance report.
* Incident report management.
* Visitor management.
* Notification via Zalo/SMS/Email.
* Excel import for guard schedules.
* Excel export for guard schedules.
* Calendar synchronization.
* Mobile app check-in.
* QR code check-in.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
