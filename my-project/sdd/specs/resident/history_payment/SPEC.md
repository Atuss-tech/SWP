# Feature: View Payment History

Status: Draft
Author: [Tên]
Reviewer: [Tên]
Date: [YYYY-MM-DD]
Priority: High

## 1. Business Context

Residents need to view their payment history to clearly track which monthly fees have been paid, which payments are still pending, and whether any payment has failed. This feature helps reduce disputes between residents and the building management team by providing transparent payment records.

This feature supports the business goal of improving resident self-service, reducing manual support requests, and increasing transparency in apartment fee management.

## 2. User Stories

### Story 1 — Happy Path

As a resident, I want to view my payment history so that I can check all fees I have paid and confirm my payment status.

### Story 2 — Edge Case

As a resident, when there are no payment records available, I want the system to show an empty state message so that I understand I have not made any payments yet.

### Story 3 — Filter Payment History

As a resident, I want to filter payment history by month, year, and payment status so that I can quickly find a specific transaction.

### Story 4 — View Payment Detail

As a resident, I want to open a payment record to view detailed information so that I can check the payment amount, method, transaction code, and payment date.

## 3. Acceptance Criteria (EARS)

### AC-01: View payment history successfully

WHEN a resident opens the payment history page
THE SYSTEM SHALL display a list of payment records belonging to that resident.

Each payment record SHALL include:

* Payment ID
* Fee month
* Fee type
* Total amount
* Payment method
* Payment status
* Payment date
* Transaction code, if available

### AC-02: Only show current resident’s payment data

WHILE a resident is viewing payment history
THE SYSTEM SHALL only display payment records that belong to the authenticated resident.

THE SYSTEM SHALL NOT allow a resident to view another resident’s payment history.

### AC-03: No payment history found

WHEN a resident has no payment records
THE SYSTEM SHALL display an empty state message:
"No payment history found."

### AC-04: Filter payment history by month and year

WHEN a resident filters payment history by valid month and year
THE SYSTEM SHALL return only payment records matching the selected month and year.

### AC-05: Filter payment history by payment status

WHEN a resident filters payment history by payment status
THE SYSTEM SHALL return only records matching the selected status.

Valid payment statuses include:

* PAID
* UNPAID
* PENDING
* FAILED
* REFUNDED

### AC-06: Invalid filter value

WHEN a resident submits an invalid filter value
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_FILTER_VALUE`.

### AC-07: Unauthorized access

WHEN a user is not authenticated
THE SYSTEM SHALL return HTTP 401 with error code `UNAUTHORIZED`.

### AC-08: Forbidden access

WHEN a resident tries to access another resident’s payment history
THE SYSTEM SHALL return HTTP 403 with error code `FORBIDDEN_PAYMENT_HISTORY_ACCESS`.

### AC-09: View payment detail

WHEN a resident selects a payment record
THE SYSTEM SHALL display the full detail of that payment record.

The detail SHALL include:

* Payment ID
* Resident name
* Apartment code
* Fee month
* Fee type
* Original amount
* Discount amount, if any
* Penalty amount, if any
* Total paid amount
* Payment method
* Payment status
* Transaction code
* Payment date
* Created date
* Updated date

### AC-10: Pagination

WHEN the number of payment records is greater than the page size
THE SYSTEM SHALL return paginated results.

Default page size SHALL be 10 records per page.

## 4. API Contract

### Endpoint 1: Get payment history

`GET /api/v1/residents/me/payments/history`

### Query Parameters

```json
{
  "month": "number optional, range 1-12",
  "year": "number optional",
  "status": "string optional: PAID | UNPAID | PENDING | FAILED | REFUNDED",
  "page": "number optional, default 1",
  "size": "number optional, default 10"
}
```

### Response 200

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "paymentId": "PAY-2026-0001",
        "feeMonth": 6,
        "feeYear": 2026,
        "feeType": "MONTHLY_SERVICE_FEE",
        "amount": 1500000,
        "paymentMethod": "BANK_TRANSFER",
        "status": "PAID",
        "transactionCode": "TXN123456789",
        "paymentDate": "2026-06-05T10:30:00"
      }
    ],
    "pagination": {
      "page": 1,
      "size": 10,
      "totalItems": 25,
      "totalPages": 3
    }
  }
}
```

### Response 400

```json
{
  "success": false,
  "error": {
    "code": "INVALID_FILTER_VALUE",
    "message": "Invalid month, year, or payment status."
  }
}
```

### Response 401

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Authentication is required."
  }
}
```

---

### Endpoint 2: Get payment detail

`GET /api/v1/residents/me/payments/{paymentId}`

### Path Parameters

```json
{
  "paymentId": "string required"
}
```

### Response 200

```json
{
  "success": true,
  "data": {
    "paymentId": "PAY-2026-0001",
    "residentName": "Nguyen Van A",
    "apartmentCode": "A1201",
    "feeMonth": 6,
    "feeYear": 2026,
    "feeType": "MONTHLY_SERVICE_FEE",
    "originalAmount": 1500000,
    "discountAmount": 0,
    "penaltyAmount": 0,
    "totalPaidAmount": 1500000,
    "paymentMethod": "BANK_TRANSFER",
    "status": "PAID",
    "transactionCode": "TXN123456789",
    "paymentDate": "2026-06-05T10:30:00",
    "createdAt": "2026-06-01T08:00:00",
    "updatedAt": "2026-06-05T10:30:00"
  }
}
```

### Response 403

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN_PAYMENT_HISTORY_ACCESS",
    "message": "You are not allowed to view this payment record."
  }
}
```

### Response 404

```json
{
  "success": false,
  "error": {
    "code": "PAYMENT_NOT_FOUND",
    "message": "Payment record not found."
  }
}
```

## 5. Technical Constraints

* Max response time: 500ms p95.
* Rate limit: 100 requests/minute per user.
* Payment history data must be scoped by authenticated resident ID.
* Sensitive payment information must not expose full bank account numbers or card details.
* API must support pagination to avoid loading too much data at once.
* Payment records must be sorted by payment date in descending order by default.
* All access to payment history must be logged for audit purposes.
* The system must prevent residents from accessing payment records by manually changing `paymentId`.
* The system must use HTTPS in production.
* Payment status values must be standardized across the system.

## 6. Out of Scope

* Online payment processing.
* Refund processing.
* Creating or editing payment records.
* Exporting payment history to PDF or Excel.
* Sending payment receipts by email.
* Integration with banking systems.
* Admin payment reconciliation.
* Automatic payment reminder notifications.
