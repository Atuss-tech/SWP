# Feature: Security Guard Views Personal Schedule Assigned by Admin

**Status:** Draft
**Author:** [Name]
**Date:** [YYYY-MM-DD]

## User Story

As a **Security Guard**, I want to **view my personal duty schedule assigned by the Admin** so that **I can know exactly my shift time, assigned location, building, and work status**.

## Acceptance Criteria (EARS notation)

### View Personal Duty Schedule List

WHEN **the Security Guard logs into the system and accesses the "My Duty Schedule" screen**
THE SYSTEM SHALL **display the list of duty shifts assigned to that Security Guard by the Admin**.

WHEN **the system displays the personal duty schedule**
THE SYSTEM SHALL **only show duty shifts that belong to the currently logged-in Security Guard account**.

WHEN **the Security Guard views the duty schedule list**
THE SYSTEM SHALL **display information including duty date, start time, end time, duty location/area, apartment building, notes, and shift status**.

WHEN **the Security Guard selects a specific duty shift**
THE SYSTEM SHALL **display the details of the selected duty shift**.

### Filter Duty Schedule

WHEN **the Security Guard selects a filter by day, week, or month**
THE SYSTEM SHALL **display duty shifts that match the selected time range**.

WHEN **the Security Guard selects a filter by shift status**
THE SYSTEM SHALL **display duty shifts that match the selected status**.

### Duty Schedule Status

WHEN **the duty shift has not reached its start time**
THE SYSTEM SHALL **display the status as "Upcoming"**.

WHEN **the duty shift is within the working time range**
THE SYSTEM SHALL **display the status as "Ongoing"**.

WHEN **the duty shift has passed its end time**
THE SYSTEM SHALL **display the status as "Completed"**.

WHEN **the duty shift is cancelled or changed by the Admin**
THE SYSTEM SHALL **display the status as "Cancelled" or "Changed"**.

### No Duty Schedule Available

WHEN **the Security Guard has not been assigned any duty schedule by the Admin**
THE SYSTEM SHALL **display the message: "You have not been assigned any duty schedule."**

WHEN **the Security Guard applies a filter but no matching result is found**
THE SYSTEM SHALL **display the message: "No matching duty schedule found."**

### Authorization and Security

WHEN **a user who is not a Security Guard accesses the Security Guard personal schedule API**
THE SYSTEM SHALL **deny access and return 403 Forbidden**.

WHEN **a Security Guard attempts to view another Security Guard's schedule**
THE SYSTEM SHALL **deny access and only allow viewing the schedule of the currently logged-in account**.

WHEN **an unauthenticated user accesses the personal duty schedule**
THE SYSTEM SHALL **redirect the user to the login page or return 401 Unauthorized**.

### Error Handling

WHEN **the system cannot load duty schedule data due to a server error**
THE SYSTEM SHALL **display the message: "Unable to load duty schedule. Please try again later."**

WHEN **the API returns invalid data or missing duty shift information**
THE SYSTEM SHALL **display an appropriate error message and prevent the user interface from crashing**.

WHEN **the network connection is interrupted while loading the duty schedule**
THE SYSTEM SHALL **display the message: "Network connection lost. Please check your connection."**

## Technical Notes

### API Endpoints

* `GET /api/v1/security-guards/me/schedules`
* `GET /api/v1/security-guards/me/schedules/{scheduleId}`

### DB Changes

* No database changes are required if the schedule assignment table already exists.

### Suggested Tables

* `users`
* `security_guards`
* `guard_schedules`
* `buildings`
* `shifts`
* `locations`

### Main Fields for `guard_schedules`

* `id`
* `guard_id`
* `building_id`
* `shift_id`
* `work_date`
* `start_time`
* `end_time`
* `duty_location`
* `note`
* `status`
* `assigned_by_admin_id`
* `created_at`
* `updated_at`

### Validation

* User must be authenticated.
* User role must be `SECURITY_GUARD`.
* Security Guard can only view schedules assigned to their own `guard_id`.
* `scheduleId` must exist.
* `scheduleId` must belong to the currently logged-in Security Guard.
* Date filter must use valid format `YYYY-MM-DD`.
* From date must be less than or equal to To date.
* Status filter must be one of:

  * `UPCOMING`
  * `ONGOING`
  * `COMPLETED`
  * `CANCELLED`
  * `CHANGED`

### Response Example

```json
{
  "id": 1,
  "guardName": "Nguyen Van A",
  "buildingName": "Green Park Apartment",
  "workDate": "2026-06-10",
  "startTime": "08:00",
  "endTime": "16:00",
  "dutyLocation": "Main Lobby - Block A",
  "note": "Monitor visitor entry and exit",
  "status": "UPCOMING",
  "assignedBy": "Admin"
}
```
