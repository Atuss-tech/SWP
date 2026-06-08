# Feature: Staff Management and Authorization

**Status:** Draft
**Author:** [Name]
**Reviewer:** [Name]
**Date:** [YYYY-MM-DD]
**Priority:** High

---

# 1. Business Context

The system shall provide a **Staff Management and Authorization** feature that allows Administrators to manage all staff accounts within the apartment management system.

Administrators can create accounts, view staff lists, view staff details, search, filter, update information, assign roles, reset passwords, and activate/deactivate staff accounts.

This feature enables the system to enforce clear access control, ensuring that each staff member can only access functions appropriate to their responsibilities, while enhancing data security and supporting efficient apartment operations.

---

# 2. User Stories

## Story 1 (Happy Path)

As an Admin, I want to view the complete list of staff members in the system so that I can manage staff accounts and roles.

## Story 2 (Happy Path)

As an Admin, I want to create staff accounts and assign appropriate roles so that staff members can log in and use the functions relevant to their responsibilities.

## Story 3 (Happy Path)

As an Admin, I want to search staff members by full name, phone number, email, or role so that I can quickly find the account I need to manage.

## Story 4 (Happy Path)

As an Admin, I want to view staff details so that I can review the account profile before updating information or changing permissions.

## Story 5 (Happy Path)

As an Admin, I want to update staff information so that contact information remains accurate.

## Story 6 (Happy Path)

As an Admin, I want to update staff roles so that access permissions always align with assigned responsibilities.

## Story 7 (Happy Path)

As an Admin, I want to deactivate or reactivate staff accounts so that I can control access when staff leave or return to work.

## Story 8 (Happy Path)

As an Admin, I want to reset staff passwords so that staff members can regain access when they forget their passwords.

## Story 9 (Edge Case)

As an Admin, when entering an existing email address or phone number, I want the system to display an error so that duplicate accounts cannot be created.

## Story 10 (Edge Case)

As an Admin, when attempting to deactivate my own account or the last active Admin account in the system, I want the system to reject the action so that a valid administrator account always remains available.

## Story 11 (Edge Case)

As a non-Admin user, when accessing the Staff Management feature, I want access to be denied so that staff information remains protected.

---

# 3. Acceptance Criteria (EARS)

## View Staff List

**WHEN** an Admin accesses the Staff Management screen
**THE SYSTEM SHALL** display the complete list of staff members in the system.

**WHEN** the staff list is displayed
**THE SYSTEM SHALL** display staff ID, full name, phone number, email, role, account status, and creation date.

**WHEN** the staff list contains a large number of records
**THE SYSTEM SHALL** display data with pagination.

---

## View Staff Details

**WHEN** an Admin selects a staff member from the list
**THE SYSTEM SHALL** display the detailed information of the selected staff member.

**WHEN** staff details are displayed
**THE SYSTEM SHALL** display staff ID, full name, phone number, email, role, account status, creation date, and latest update date.

**WHEN** the staff member does not exist
**THE SYSTEM SHALL** return HTTP 404 with error code `STAFF_NOT_FOUND`.

---

## Search Staff

**WHEN** an Admin enters a search keyword
**THE SYSTEM SHALL** return a list of matching staff members.

**WHEN** an Admin searches by full name, phone number, or email
**THE SYSTEM SHALL** display staff members whose information closely matches the search keyword.

**WHEN** no matching staff member is found
**THE SYSTEM SHALL** display an empty list and the message:

> No matching staff member found

---

## Filter Staff by Role

**WHEN** an Admin selects the "Management Board" role
**THE SYSTEM SHALL** display staff members with the `MANAGEMENT` role.

**WHEN** an Admin selects the "Finance Manager" role
**THE SYSTEM SHALL** display staff members with the `FINANCE` role.

**WHEN** an Admin selects the "Technician" role
**THE SYSTEM SHALL** display staff members with the `TECHNICIAN` role.

**WHEN** an Admin selects the "Security Guard" role
**THE SYSTEM SHALL** display staff members with the `SECURITY` role.

**WHEN** an Admin clears the role filter
**THE SYSTEM SHALL** display the staff list according to the remaining filter conditions.

---

## Create Staff Account

**WHEN** an Admin submits a valid staff account creation form
**THE SYSTEM SHALL** create a new staff account AND return the newly created account information.

**WHEN** an Admin submits a form missing full name, phone number, email, password, or role
**THE SYSTEM SHALL** return HTTP 400 with error code `REQUIRED_FIELD_MISSING`.

**WHEN** an Admin enters an existing email address
**THE SYSTEM SHALL** return HTTP 400 with error code `EMAIL_ALREADY_EXISTS`.

**WHEN** an Admin enters an existing phone number
**THE SYSTEM SHALL** return HTTP 400 with error code `PHONE_ALREADY_EXISTS`.

**WHEN** an Admin selects an invalid role
**THE SYSTEM SHALL** return HTTP 400 with error code `INVALID_ROLE`.

---

## Update Staff Information

**WHEN** an Admin submits a valid staff information update request
**THE SYSTEM SHALL** save the new information AND return the updated data.

**WHEN** an Admin updates an email address that already exists
**THE SYSTEM SHALL** return HTTP 400 with error code `EMAIL_ALREADY_EXISTS`.

**WHEN** an Admin updates a phone number that already exists
**THE SYSTEM SHALL** return HTTP 400 with error code `PHONE_ALREADY_EXISTS`.

**WHEN** the staff member to be updated does not exist
**THE SYSTEM SHALL** return HTTP 404 with error code `STAFF_NOT_FOUND`.

---

## Update Staff Role

**WHEN** an Admin updates a staff member's role with a valid role
**THE SYSTEM SHALL** save the new role AND return the updated information.

**WHEN** an Admin updates a role with an invalid value
**THE SYSTEM SHALL** return HTTP 400 with error code `INVALID_ROLE`.

**WHEN** the staff member to be updated does not exist
**THE SYSTEM SHALL** return HTTP 404 with error code `STAFF_NOT_FOUND`.

**WHEN** an Admin attempts to change the role of the last active Admin account
**THE SYSTEM SHALL** reject the request
**AND** return HTTP 400 with error code `LAST_ADMIN_PROTECTED`.

---

## Deactivate and Reactivate Staff Accounts

**WHEN** an Admin deactivates an active staff account
**THE SYSTEM SHALL** update the account status to `INACTIVE`.

**WHEN** an Admin reactivates a deactivated staff account
**THE SYSTEM SHALL** update the account status to `ACTIVE`.

**WHEN** the staff account does not exist
**THE SYSTEM SHALL** return HTTP 404 with error code `STAFF_NOT_FOUND`.

**WHEN** an Admin attempts to deactivate their own account
**THE SYSTEM SHALL** reject the request
**AND** return HTTP 400 with error code `CANNOT_DEACTIVATE_SELF`.

**WHEN** an Admin attempts to deactivate the last active Admin account
**THE SYSTEM SHALL** reject the request
**AND** return HTTP 400 with error code `LAST_ADMIN_PROTECTED`.

---

## Reset Password

**WHEN** an Admin submits a password reset request for a staff member
**THE SYSTEM SHALL** update the password using encrypted storage.

**WHEN** the new password does not meet the security policy requirements
**THE SYSTEM SHALL** return HTTP 400 with error code `INVALID_PASSWORD`.

**WHEN** the staff member does not exist
**THE SYSTEM SHALL** return HTTP 404 with error code `STAFF_NOT_FOUND`.

---

## Access Control

**WHEN** an unauthenticated user accesses the Staff Management feature
**THE SYSTEM SHALL** deny access and return HTTP 401 with error code `UNAUTHORIZED`.

**WHEN** an authenticated user without the Admin role accesses the feature
**THE SYSTEM SHALL** deny access and return HTTP 403 with error code `FORBIDDEN`.

**WHEN** a user has the Admin role
**THE SYSTEM SHALL** allow access to the Staff Management feature.

**WHILE** the system is processing create, update, role assignment, deactivate/reactivate, or password reset requests
**THE SYSTEM SHALL** prevent duplicate requests and display a processing state.

---

# 4. API Contract

## GET /api/v1/staff

### Query Parameters

```json
{
  "keyword": "Nguyen Van A",
  "role": "MANAGEMENT",
  "status": "ACTIVE",
  "page": 1,
  "size": 20,
  "sort": "fullName,asc"
}
```

### Response 200

```json
{
  "success": true,
  "data": {
    "items": [],
    "pagination": {
      "page": 1,
      "size": 20,
      "totalItems": 50,
      "totalPages": 3
    }
  }
}
```

## GET /api/v1/staff/{staffId}

### Response 200

```json
{
  "success": true,
  "data": {
    "staffId": "STF001",
    "fullName": "Nguyen Van A",
    "phone": "0912345678",
    "email": "nguyenvana@example.com",
    "role": "MANAGEMENT",
    "status": "ACTIVE",
    "createdAt": "2026-05-31T10:00:00",
    "updatedAt": "2026-05-31T12:00:00"
  }
}
```

## POST /api/v1/staff

```json
{
  "fullName": "Nguyen Van A",
  "phone": "0912345678",
  "email": "nguyenvana@example.com",
  "password": "Password@123",
  "role": "MANAGEMENT"
}
```

## PUT /api/v1/staff/{staffId}

```json
{
  "fullName": "Nguyen Van B",
  "phone": "0988888888",
  "email": "nguyenvanb@example.com"
}
```

## PATCH /api/v1/staff/{staffId}/role

```json
{
  "role": "FINANCE"
}
```

## PATCH /api/v1/staff/{staffId}/status

```json
{
  "status": "INACTIVE"
}
```

## PATCH /api/v1/staff/{staffId}/reset-password

```json
{
  "newPassword": "Password@123"
}
```

Response:

```json
{
  "success": true,
  "message": "Password reset successfully"
}
```

---

# 5. Technical Constraints

* Maximum response time: 500ms at p95.
* Rate limit: 100 requests/minute/user.
* Only Admin users may access the Staff Management feature.
* Staff lists must support pagination.
* Default page size: 20 records.
* Maximum page size: 100 records.
* Search must support fuzzy matching by full name, email, and phone number.
* Staff email addresses must be unique.
* Staff phone numbers must be unique.
* Passwords must be encrypted before storage.
* Passwords must never be returned in API responses.

## Roles

```text
ADMIN        : Administrator
MANAGEMENT   : Management Board
FINANCE      : Finance Manager
TECHNICIAN   : Technician
SECURITY     : Security Guard
```

## Statuses

```text
ACTIVE       : Active
INACTIVE     : Deactivated / Disabled
```

Additional requirements:

* At least one ACTIVE ADMIN account must always exist.
* Admins cannot deactivate their own accounts.
* Admins cannot change the role of the last active Admin.
* Account creation and update timestamps must be recorded.
* Role change history must be recorded.
* Account activation/deactivation history must be recorded.
* Password reset history must be recorded for auditing purposes.
* Password requirements:

  * Minimum 8 characters
  * At least one uppercase letter
  * At least one lowercase letter
  * At least one number
  * At least one special character
* Duplicate requests must be prevented while processing.

---

# 6. Out of Scope

* Payroll management
* Attendance management
* Shift management
* Duty schedule management
* Leave request management
* Employment contract management
* Detailed personnel profile management (National ID, certificates, permanent address)
* Reward and disciplinary management
* Performance evaluation management
* Internal staff notifications
* External attendance system integration
* Staff login history viewing
* Internal Audit Log viewing
* Button-level permissions
* Single Sign-On (SSO)
* Multi-Factor Authentication (MFA)
