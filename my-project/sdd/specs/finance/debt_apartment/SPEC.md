# Feature: Apartment Debt Management

Status: Draft
Reviewer: [Reviewer Name]
Date: [YYYY-MM-DD]
Priority: High

## 1. Business Context

The Financial Manager needs to accurately track unpaid receivables for each apartment, including total debt, overdue debt, and payment history. Without a clear debt management feature, cash flow reconciliation, debt reminders, and receivable control may become inaccurate and difficult to manage.

This feature helps the Financial Manager control apartment-level debt, identify overdue amounts, record payments, and support the debt collection process more effectively.

## 2. User Stories

### Story 1: Happy Path

As a Financial Manager, I want to view the total debt of each apartment so that I can control unpaid receivables.

### Story 2: Edge Case

As a Financial Manager, when an invoice is overdue but has not been fully paid, I want the system to automatically mark it as overdue so that I can prioritize follow-up and payment reminders.

### Story 3: Record Payment

As a Financial Manager, I want to record partial or full payments from residents so that the remaining debt of each apartment is always accurate.

### Story 4: Debt Search

As a Financial Manager, I want to search debts by apartment, resident, billing month, or debt status so that I can quickly check unpaid or overdue amounts.

## 3. Acceptance Criteria (EARS)

WHEN the Financial Manager opens the debt management page
THE SYSTEM SHALL display total debt, overdue debt, and the number of unpaid invoices for each apartment.

WHEN an invoice has not been fully paid and has passed its due date
THE SYSTEM SHALL automatically mark the debt as `OVERDUE`.

WHEN the Financial Manager records a valid payment
THE SYSTEM SHALL update paidAmount, remainingAmount, invoice status, and debt status.

WHEN a resident fully pays the remaining amount
THE SYSTEM SHALL update the invoice status to `PAID` AND update the debt status to `CLEARED`.

WHEN the Financial Manager enters a payment amount greater than the remaining debt
THE SYSTEM SHALL return HTTP 400 with error code `PAYMENT_EXCEEDS_REMAINING_DEBT`.

WHEN the Financial Manager searches debts by apartment code, resident name, billing month, or status
THE SYSTEM SHALL return the matching debt list.

WHEN the Financial Manager filters by overdue debt
THE SYSTEM SHALL only display debts where dueDate has passed and remainingAmount is greater than 0.

WHILE a resident is viewing debt information
THE SYSTEM SHALL only display debts belonging to that resident’s apartment.

WHILE a debt has already been cleared
THE SYSTEM SHALL prevent duplicate payment recording if the user does not have Admin permission.

## 4. API Contract

### Endpoint: Get Apartment Debt List

`GET /api/v1/apartment-debts`

### Query Parameters

```txt
apartmentId: string optional
residentId: string optional
billingMonth: YYYY-MM optional
status: UNPAID | PARTIALLY_PAID | OVERDUE | CLEARED optional
page: number optional
size: number optional
```

### Response 200

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "apartmentId": "string",
        "apartmentCode": "A-1201",
        "residentName": "Nguyen Van A",
        "totalDebt": 3500000,
        "overdueDebt": 1500000,
        "unpaidInvoiceCount": 2,
        "overdueInvoiceCount": 1,
        "status": "OVERDUE"
      }
    ],
    "page": 1,
    "size": 20,
    "totalItems": 1
  }
}
```

### Endpoint: Get Apartment Debt Detail

`GET /api/v1/apartment-debts/{apartmentId}`

### Response 200

```json
{
  "success": true,
  "data": {
    "apartmentId": "string",
    "apartmentCode": "A-1201",
    "residentName": "Nguyen Van A",
    "totalDebt": 3500000,
    "overdueDebt": 1500000,
    "debts": [
      {
        "invoiceId": "string",
        "invoiceCode": "INV-2026-0001",
        "billingMonth": "2026-06",
        "totalAmount": 2500000,
        "paidAmount": 1000000,
        "remainingAmount": 1500000,
        "dueDate": "2026-06-10",
        "status": "OVERDUE"
      }
    ]
  }
}
```

### Endpoint: Record Debt Payment

`POST /api/v1/apartment-debts/{invoiceId}/payments`

### Request

```json
{
  "paymentAmount": 1000000,
  "paymentMethod": "CASH",
  "paymentDate": "YYYY-MM-DD",
  "note": "string"
}
```

### Response 201

```json
{
  "success": true,
  "data": {
    "paymentId": "string",
    "invoiceId": "string",
    "invoiceCode": "INV-2026-0001",
    "totalAmount": 2500000,
    "paidAmount": 2000000,
    "remainingAmount": 500000,
    "status": "PARTIALLY_PAID",
    "paymentDate": "2026-06-05"
  }
}
```

### Response 400

```json
{
  "success": false,
  "error": {
    "code": "PAYMENT_EXCEEDS_REMAINING_DEBT",
    "message": "Payment amount cannot exceed the remaining debt."
  }
}
```

### Response 401

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "User must be authenticated to perform this action."
  }
}
```

## 5. Technical Constraints

* Max response time: 500ms p95 for debt list, debt detail, and payment recording APIs.
* Rate limit: 100 requests/minute per user.
* Only authenticated users can access the debt management feature.
* The Financial Manager can only view and manage debts within the apartment complex assigned by the Admin.
* Residents can only view debts belonging to their own apartment.
* Debt must be calculated from invoice data; manual total debt input is not allowed.
* The system must automatically determine overdue debt based on dueDate and remainingAmount.
* Payment recording must be atomic to prevent incorrect data when multiple actions happen at the same time.
* All payment recording, update, or cancellation actions must be recorded in audit logs.
* The debt list must support search, filtering, and pagination.
* Monetary fields must use decimal or integer minor unit format to avoid rounding errors.

## 6. Out of Scope

* Automatic debt reminders through Zalo, SMS, email, or app notification will be handled in a separate notification feature.
* Late payment penalty calculation will be handled in a separate feature.
* Online payment gateway integration will be handled in a separate payment feature.
* Accounting reports and general financial reports are not included in this feature.
* Legal debt collection processes are not included in this feature.
