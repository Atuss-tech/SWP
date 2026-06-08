# Feature: Update Resident Personal Information

Status: Draft
Author: [Name] | Reviewer: [Name] | Date: [YYYY-MM-DD]
Priority: Medium

---

## 1. Business Context

The **Update Resident Personal Information** feature allows residents to edit their basic personal profile information in the apartment management system, including full name, date of birth, gender, phone number, email, and contact address.

This feature helps the Building Management Board maintain accurate resident information for operational activities such as sending announcements, handling resident requests, providing support services, managing incidents, sending fee notifications, and improving resident care.

This feature supports the business goal of **improving the resident experience, reducing manual workload for the Building Management Board, and ensuring that resident profile data is complete, accurate, and easy to update**.

---

## 2. User Stories

### Story 1 — Happy Path

As a **logged-in resident**, I want to **update my personal information** so that **the Building Management Board can contact and support me using the most accurate information**.

### Story 2 — Invalid Data

As a **logged-in resident**, when I enter invalid personal information, I want the system to display clear validation errors so that I can correct the data before saving.

### Story 3 — Unauthenticated Resident

As an **unauthenticated resident**, when I try to update personal information, I want the system to block the request so that resident personal data is protected.

### Story 4 — Duplicate Email or Phone Number

As a **logged-in resident**, when I update my email or phone number to one that is already used by another account, I want the system to reject the update to prevent duplicate account information.

### Story 5 — Resident Can Only Update Their Own Profile

As a **logged-in resident**, I want to be able to update only my own profile so that other people cannot modify my personal information incorrectly.

---

## 3. Acceptance Criteria — EARS

### AC1 — Update personal information successfully

WHEN the resident submits the personal information update form with valid data
THE SYSTEM SHALL update the resident’s personal information
AND return HTTP 200 with the updated profile data.

### AC2 — Invalid full name

WHEN the resident submits the personal information update form with an empty or invalid full name
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_FULL_NAME`.

### AC3 — Invalid date of birth

WHEN the resident submits the personal information update form with a future date of birth
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_DATE_OF_BIRTH`.

### AC4 — Invalid gender

WHEN the resident submits the personal information update form with a gender value outside the allowed list
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_GENDER`.

### AC5 — Invalid phone number

WHEN the resident submits the personal information update form with an invalid phone number format
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_PHONE_NUMBER`.

### AC6 — Phone number already exists

WHEN the resident submits the personal information update form with a phone number already used by another account
THE SYSTEM SHALL return HTTP 409 with error code `PHONE_NUMBER_ALREADY_EXISTS`.

### AC7 — Invalid email

WHEN the resident submits the personal information update form with an invalid email format
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_EMAIL`.

### AC8 — Email already exists

WHEN the resident submits the personal information update form with an email already used by another account
THE SYSTEM SHALL return HTTP 409 with error code `EMAIL_ALREADY_EXISTS`.

### AC9 — Unauthenticated resident

WHEN the resident is not logged in or the token is invalid
THE SYSTEM SHALL reject the personal information update request
AND return HTTP 401 with error code `UNAUTHORIZED`.

### AC10 — Resident can only update their own profile

WHILE the resident is logged in
THE SYSTEM SHALL allow the resident to update only their own personal information
AND SHALL NOT allow the resident to update another resident’s profile.

### AC11 — Contact address is too long

WHEN the resident enters a contact address that exceeds the allowed length
THE SYSTEM SHALL return HTTP 400 with error code `ADDRESS_TOO_LONG`.

### AC12 — Successful update must record modification time

WHEN the resident’s personal information is updated successfully
THE SYSTEM SHALL update the `updatedAt` field
AND record the latest modification time.

---

## 4. API Contract

### Endpoint

```http
PUT /api/v1/residents/me/profile
```

### Authentication

Required: Bearer Token

```http
Authorization: Bearer <access_token>
```

### Request Body

```json
{
  "fullName": "Nguyen Van A",
  "dateOfBirth": "2000-11-14",
  "gender": "MALE",
  "phoneNumber": "0987654321",
  "email": "nguyenvana@example.com",
  "contactAddress": "Apartment A1205, ABC Apartment Building, Hanoi"
}
```

### Field Rules

| Field          | Data Type | Required | Validation                                   |
| -------------- | --------- | -------: | -------------------------------------------- |
| fullName       | string    |      Yes | 2–100 characters, not empty                  |
| dateOfBirth    | date      |       No | Must not be a future date                    |
| gender         | string    |       No | Allowed values: `MALE`, `FEMALE`, `OTHER`    |
| phoneNumber    | string    |      Yes | Valid Vietnamese phone number format, unique |
| email          | string    |      Yes | Valid email format, unique                   |
| contactAddress | string    |       No | Maximum 255 characters                       |

### Response 200 — Success

```json
{
  "success": true,
  "message": "Personal information updated successfully",
  "data": {
    "id": 15,
    "residentCode": "RES-00015",
    "fullName": "Nguyen Van A",
    "dateOfBirth": "2000-11-14",
    "gender": "MALE",
    "phoneNumber": "0987654321",
    "email": "nguyenvana@example.com",
    "contactAddress": "Apartment A1205, ABC Apartment Building, Hanoi",
    "updatedAt": "2026-06-06T21:00:00"
  }
}
```

### Response 400 — Invalid Data

```json
{
  "success": false,
  "error": {
    "code": "INVALID_EMAIL",
    "message": "Email format is invalid"
  }
}
```

### Response 401 — Unauthorized

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Resident must be logged in to update personal information"
  }
}
```

### Response 409 — Duplicate Data

```json
{
  "success": false,
  "error": {
    "code": "EMAIL_ALREADY_EXISTS",
    "message": "This email is already used by another account"
  }
}
```

### Response 500 — Internal Server Error

```json
{
  "success": false,
  "error": {
    "code": "INTERNAL_SERVER_ERROR",
    "message": "Something went wrong. Please try again later"
  }
}
```

---

## 5. Technical Constraints

* Maximum response time: **500ms p95**.
* Rate limit: **100 requests/minute/resident**.
* The resident must be logged in before updating personal information.
* The resident can only update their own profile.
* Email and phone number must be unique in the system.
* Input data must be validated on both frontend and backend.
* The backend must not rely only on frontend validation.
* Residents are not allowed to update important information managed by the Building Management Board, such as resident code, apartment unit, building, floor, account role, or residence status.
* Each successful update must record the modification time in the `updatedAt` field.
* The system should log update activities for debugging, dispute checking, and security monitoring.
* The API should follow RESTful conventions.
* The error response format must be consistent across the entire system.

---

## 6. Out of Scope

* Changing password.
* Uploading or changing profile avatar.
* Verifying a new email using OTP.
* Verifying a new phone number using SMS OTP.
* Building Management Board updating a resident profile.
* Admin updating a resident profile.
* Changing the resident’s owned or rented apartment unit.
* Changing the resident code.
* Changing building, floor, or apartment unit information.
* Changing residence status such as living, moved out, temporary residence, or permanent residence.
* Deleting a resident account.
* Linking resident information with service fee, request, maintenance, or announcement modules.
* Advanced audit log showing old and new values.
* Two-factor authentication.
* Linking social accounts such as Google, Facebook, or Zalo.
