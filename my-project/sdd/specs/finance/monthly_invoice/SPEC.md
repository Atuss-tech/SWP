# Feature: Monthly Apartment Invoice Management

Status: Draft
Reviewer: [Reviewer Name]
Date: [YYYY-MM-DD]
Priority: High

## 1. Business Context

The Financial Manager needs to accurately record monthly receivables for each apartment, including electricity fees, water fees, service fees, repair fees, and room fees. If invoice creation is handled manually or without a standardized process, the system may produce incorrect amounts, miss receivables, or make it difficult to reconcile when residents raise questions.

This feature helps standardize the monthly invoice creation process, ensures all valid fees are fully and transparently included, and provides the basis for payment tracking, debt management, and internal financial reporting.

## 2. User Stories

### Story 1: Happy Path

As a Financial Manager, I want to create monthly invoices for each apartment so that I can accurately record receivables for the billing period.

### Story 2: Edge Case

As a Financial Manager, when an apartment has additional repair fees or extra service charges, I want to add those fees to the invoice so that the total receivable amount is calculated correctly.

### Story 3: Invoice Search

As a Financial Manager, I want to search invoices by apartment, billing month, invoice code, or payment status so that I can quickly reconcile paid and unpaid amounts.

### Story 4: Paid Invoice Control

As a Financial Manager, when an invoice has been fully paid, I want the system to lock important fee information so that financial data cannot be incorrectly modified after settlement.

## 3. Acceptance Criteria (EARS)

WHEN the Financial Manager creates a monthly invoice with valid data
THE SYSTEM SHALL create an apartment invoice AND return the created invoice information.

WHEN the Financial Manager creates an invoice without apartmentId or billingMonth
THE SYSTEM SHALL return HTTP 400 with error code `INVOICE_REQUIRED_FIELD_MISSING`.

WHEN the Financial Manager enters any fee amount with a negative value
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_FEE_AMOUNT`.

WHEN the system calculates the total invoice amount
THE SYSTEM SHALL include electricity fee, water fee, service fee, repair fee, room fee, and other valid charges.

WHEN the Financial Manager searches invoices by apartment, billing month, invoice code, or status
THE SYSTEM SHALL return the matching invoice list.

WHEN an invoice has been fully paid
THE SYSTEM SHALL prevent editing important fee fields if the user does not have Admin permission or senior finance permission.

WHILE a resident is viewing invoices
THE SYSTEM SHALL only display invoices belonging to that resident’s apartment.

WHEN an invoice is created successfully
THE SYSTEM SHALL record the invoice as a receivable for the apartment.

## 4. API Contract

### Endpoint: Create Monthly Apartment Invoice

`POST /api/v1/apartment-invoices`

### Request

```json
{
  "apartmentId": "string",
  "billingMonth": "YYYY-MM",
  "electricityFee": 500000,
  "waterFee": 200000,
  "serviceFee": 300000,
  "repairFee": 0,
  "roomFee": 2500000,
  "dueDate": "YYYY-MM-DD",
  "note": "string"
}
```

### Response 201

```json
{
  "success": true,
  "data": {
    "id": "string",
    "invoiceCode": "INV-2026-0001",
    "apartmentId": "string",
    "billingMonth": "2026-06",
    "electricityFee": 500000,
    "waterFee": 200000,
    "serviceFee": 300000,
    "repairFee": 0,
    "roomFee": 2500000,
    "totalAmount": 3500000,
    "paidAmount": 0,
    "remainingAmount": 3500000,
    "status": "UNPAID",
    "dueDate": "2026-06-10",
    "createdAt": "2026-06-01T08:00:00"
  }
}
```

### Response 400

```json
{
  "success": false,
  "error": {
    "code": "INVOICE_REQUIRED_FIELD_MISSING",
    "message": "Apartment ID and billing month are required."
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

### Endpoint: Search Apartment Invoices

`GET /api/v1/apartment-invoices`

### Query Parameters

```txt
apartmentId: string optional
billingMonth: YYYY-MM optional
invoiceCode: string optional
status: UNPAID | PARTIALLY_PAID | PAID | OVERDUE optional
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
        "id": "string",
        "invoiceCode": "INV-2026-0001",
        "apartmentCode": "A-1201",
        "billingMonth": "2026-06",
        "totalAmount": 3500000,
        "paidAmount": 0,
        "remainingAmount": 3500000,
        "status": "UNPAID",
        "dueDate": "2026-06-10"
      }
    ],
    "page": 1,
    "size": 20,
    "totalItems": 1
  }
}
```

## 5. Technical Constraints

* Max response time: 500ms p95 for invoice creation and invoice search APIs.
* Rate limit: 100 requests/minute per user.
* Only authenticated users can access the invoice feature.
* The Financial Manager can only manage invoices within the apartment complex assigned by the Admin.
* Residents can only view invoices belonging to their own apartment.
* The total invoice amount must be calculated by the backend; the frontend must not submit `totalAmount`.
* Monetary fields must use decimal or integer minor unit format to avoid rounding errors.
* Fully paid invoices must not be edited unless the user has Admin permission or senior finance permission.
* All create, update, delete, or invoice closing actions must be recorded in audit logs.
* The invoice list must support search, filtering, and pagination.

## 6. Out of Scope

* Online payment integration will be handled in a separate feature.
* Automatic invoice delivery through Zalo, SMS, or email will be handled in a separate notification feature.
* Late payment penalty calculation is not included in this feature.
* VAT e-invoice integration with a third-party provider is not included in this phase.
* General financial reporting will be handled in a separate reporting feature.
