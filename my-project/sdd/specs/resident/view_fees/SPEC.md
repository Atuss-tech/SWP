# Feature: Resident Views Monthly Fees

Status: Draft
Author: [Name]
Reviewer: [Name]
Date: [YYYY-MM-DD]
Priority: High

---

## 1. Business Context

This feature allows residents to view the monthly fees of the apartment they own, rent, or are authorized to manage. Residents can track the total amount due, detailed fee items, payment due date, and payment status for each month.

This feature is needed to improve financial transparency between the building management team and residents, reduce manual inquiries via phone or messaging apps, and allow residents to proactively check their monthly fees before making payments.

This feature supports the project’s business goals of digitizing apartment management processes, improving the resident experience, and helping the management team track resident debts more accurately.

---

## 2. User Stories

### Story 1 — Happy Path

As a resident, I want to view the monthly fee list for my apartment so that I know how much I need to pay each month.

### Story 2 — View Fee Details

As a resident, I want to view the detailed fee items for a selected month so that I understand how the total amount is calculated.

### Story 3 — Filter by Month and Year

As a resident, I want to filter monthly fees by month and year so that I can review fees from previous months.

### Story 4 — Edge Case: No Fee Data

As a resident, when my apartment has no generated fees for the selected month, I want to receive a clear message so that I know there is no fee data for that month.

### Story 5 — Permission Restriction

As a resident, I want to view only the fees of apartments that I am authorized to access so that the financial data of other apartments remains protected.

---

## 3. Acceptance Criteria (EARS)

### AC-01: View Monthly Fee List

WHEN a resident accesses the Monthly Fees screen
THE SYSTEM SHALL display the list of monthly fees for apartments that the resident is authorized to view.

### AC-02: Display Monthly Fee Summary

WHEN the system displays the monthly fee list
THE SYSTEM SHALL show the month/year, apartment code, total amount, paid amount, remaining amount, due date, and payment status.

### AC-03: Filter Fees by Valid Month and Year

WHEN a resident filters fees by a valid month and year
THE SYSTEM SHALL return the list of fees matching the selected filter criteria.

### AC-04: Filter Fees with Invalid Month

WHEN a resident filters fees with a month value less than 1 or greater than 12
THE SYSTEM SHALL return HTTP 400 with error code INVALID_MONTH.

### AC-05: Filter Fees with Invalid Year

WHEN a resident filters fees with an invalid year
THE SYSTEM SHALL return HTTP 400 with error code INVALID_YEAR.

### AC-06: View Monthly Fee Details

WHEN a resident selects a monthly fee record
THE SYSTEM SHALL display detailed fee items including fee name, quantity, unit price, amount, and note if available.

### AC-07: No Monthly Fee Data

WHEN a resident selects a month/year that has no generated fees
THE SYSTEM SHALL display the message “No monthly fees have been generated for this month.”

### AC-08: Unauthorized Access

WHEN a user accesses the API without being authenticated
THE SYSTEM SHALL return HTTP 401 with error code UNAUTHORIZED.

### AC-09: Prevent Access to Other Apartments’ Fees

WHILE a resident is not authorized to access the requested apartment
THE SYSTEM SHALL deny access and return HTTP 403 with error code FORBIDDEN_APARTMENT_FEE_ACCESS.

### AC-10: Monthly Fee Record Not Found

WHEN a resident requests details of a monthlyFeeId that does not exist
THE SYSTEM SHALL return HTTP 404 with error code MONTHLY_FEE_NOT_FOUND.

### AC-11: Calculate Remaining Amount

WHEN the system displays monthly fee information
THE SYSTEM SHALL calculate remainingAmount = totalAmount - paidAmount.

### AC-12: Display Unpaid Status

WHEN paidAmount = 0 AND dueDate has not passed
THE SYSTEM SHALL display the status UNPAID.

### AC-13: Display Partially Paid Status

WHEN paidAmount > 0 AND paidAmount < totalAmount AND dueDate has not passed
THE SYSTEM SHALL display the status PARTIALLY_PAID.

### AC-14: Display Paid Status

WHEN paidAmount >= totalAmount
THE SYSTEM SHALL display the status PAID.

### AC-15: Display Overdue Status

WHEN dueDate is earlier than the current date AND remainingAmount is greater than 0
THE SYSTEM SHALL display the status OVERDUE.

---

## 4. API Contract

### Endpoint 1: Get Monthly Fee List

Endpoint: GET /api/v1/resident/monthly-fees

Request Query Params:

```json
{
  "month": "number, optional, from 1 to 12",
  "year": "number, optional",
  "status": "string, optional: UNPAID | PARTIALLY_PAID | PAID | OVERDUE",
  "apartmentId": "number, optional"
}
```

Response 200:

```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "apartmentId": 101,
      "apartmentCode": "A101",
      "month": 6,
      "year": 2026,
      "totalAmount": 1200000,
      "paidAmount": 500000,
      "remainingAmount": 700000,
      "dueDate": "2026-06-10",
      "status": "PARTIALLY_PAID"
    }
  ]
}
```

Response 400:

```json
{
  "success": false,
  "error": {
    "code": "INVALID_FILTER",
    "message": "The filter criteria are invalid."
  }
}
```

Response 401:

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Please log in to continue."
  }
}
```

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN_APARTMENT_FEE_ACCESS",
    "message": "You are not allowed to view the fees of this apartment."
  }
}
```

---

### Endpoint 2: Get Monthly Fee Details

Endpoint: GET /api/v1/resident/monthly-fees/{monthlyFeeId}

Path Params:

```json
{
  "monthlyFeeId": "number, required"
}
```

Response 200:

```json
{
  "success": true,
  "data": {
    "id": 1,
    "apartmentId": 101,
    "apartmentCode": "A101",
    "month": 6,
    "year": 2026,
    "totalAmount": 1200000,
    "paidAmount": 500000,
    "remainingAmount": 700000,
    "dueDate": "2026-06-10",
    "status": "PARTIALLY_PAID",
    "items": [
      {
        "id": 1,
        "feeName": "Management Fee",
        "quantity": 1,
        "unitPrice": 500000,
        "amount": 500000,
        "note": "Management fee for June 2026"
      },
      {
        "id": 2,
        "feeName": "Parking Fee",
        "quantity": 1,
        "unitPrice": 200000,
        "amount": 200000,
        "note": "Motorbike"
      },
      {
        "id": 3,
        "feeName": "Water Fee",
        "quantity": 10,
        "unitPrice": 15000,
        "amount": 150000,
        "note": "10 m3 of water"
      }
    ]
  }
}
```

Response 401:

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Please log in to continue."
  }
}
```

Response 403:

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN_APARTMENT_FEE_ACCESS",
    "message": "You are not allowed to view the fees of this apartment."
  }
}
```

Response 404:

```json
{
  "success": false,
  "error": {
    "code": "MONTHLY_FEE_NOT_FOUND",
    "message": "Monthly fee data was not found."
  }
}
```

---

## 5. Technical Constraints

* Max response time: 500ms p95.
* Rate limit: 100 requests/minute per user.
* Only authenticated users with the resident role can access the API.
* Residents can only view monthly fees of apartments linked to their account.
* If a resident is linked to multiple apartments, the system only displays data for those authorized apartments.
* The API must not return financial data of apartments outside the resident’s access scope.
* Monetary values must use long or decimal, not float/double, to avoid calculation precision issues.
* remainingAmount must be calculated using the formula: totalAmount - paidAmount.
* totalAmount must equal the sum of all fee item amounts.
* The monthly fee list must be sorted by year and month in descending order by default.
* The system should support pagination if the fee list is large.
* Currency display format on the frontend must be VND.
* API errors must follow a consistent structure: success, error.code, error.message.
* Residents are not allowed to create, update, or delete monthly fees from this screen.
* Payment status must be calculated by the backend to prevent incorrect frontend logic.
* The API must log system errors but must not log sensitive resident information.

---

## 6. Out of Scope

* Online payment via bank QR code.
* Bank or e-wallet integration.
* VAT invoice generation.
* PDF receipt generation.
* Payment reminder notifications via email, SMS, or Zalo.
* Resident fee complaint submission.
* Management team creation, update, or import of monthly fees.
* Automatic fee calculation from electricity/water meter readings.
* Bank transaction reconciliation.
* Synchronization with the accounting module.
* Management debt summary reports.
