# Feature: Update Operational Data

Status: Draft
Author: [Name] | Reviewer: [Name] | Date: [YYYY-MM-DD]
Priority: High

## 1. Business Context

The **Update Operational Data** feature allows the **Admin or Building Management Team** to record monthly operational data such as **electricity, water, service fees, and repair costs**.

Operational data is the foundation for calculating resident charges, generating receivables, supporting invoice creation, and tracking resident debt. If this data is missing or incorrect, the system may calculate the wrong amount that residents need to pay, which directly affects revenue, cash flow, and management transparency.

This feature supports the project’s business goals of **digitizing apartment operation management**, **reducing manual data-entry errors**, **automating resident fee calculation**, and **improving financial transparency by building and apartment unit**.

---

## 2. User Stories

### Story 1 — Happy Path

As an **Admin**, I want to **update operational data for all buildings** so that **the system can accurately calculate charges incurred by residents**.

### Story 2 — Building Management Updates Assigned Building Data

As a **Building Management Team member**, I want to **enter electricity readings, water readings, service fees, and repair costs for my assigned building** so that **operational data is recorded according to actual monthly activities**.

### Story 3 — Edge Case

As a **Building Management Team member**, when **the entered electricity or water reading is lower than the previous period**, I want **the system to display a warning and prevent saving invalid data** so that **incorrect charges are not generated for residents**.

### Story 4 — Financial Review

As an **Accountant**, I want to **view and review operational data updated by the Admin or Building Management Team** so that **I can reconcile the incurred amounts before invoices or resident receivables are created**.

---

## 3. Acceptance Criteria (EARS)

### 3.1. Submit Valid Operational Data

WHEN Admin or Building Management Team submits operational data with valid building, apartment, billing month, and fee information
THE SYSTEM SHALL create an operational data record AND return HTTP 201 with the created data.

### 3.2. Update Electricity Data

WHEN user submits electricity data with a valid previous reading and current reading
THE SYSTEM SHALL calculate electricity consumption AND calculate the electricity fee based on configured pricing rules.

WHEN user submits electricity data where the current reading is lower than the previous reading
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_ELECTRIC_INDEX`.

### 3.3. Update Water Data

WHEN user submits water data with a valid previous reading and current reading
THE SYSTEM SHALL calculate water consumption AND calculate the water fee based on configured pricing rules.

WHEN user submits water data where the current reading is lower than the previous reading
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_WATER_INDEX`.

### 3.4. Update Service Fee

WHEN user submits a service fee with a valid fee type, billing month, and amount
THE SYSTEM SHALL create a service fee record AND attach it to the selected apartment or building.

WHEN user submits a service fee with an amount less than or equal to 0
THE SYSTEM SHALL return HTTP 400 with error code `INVALID_SERVICE_FEE_AMOUNT`.

### 3.5. Update Repair Cost

WHEN user submits a repair cost with valid repair information, amount, and description
THE SYSTEM SHALL create a repair cost record AND link it to the related apartment or common area.

WHEN repair cost is assigned to a specific apartment
THE SYSTEM SHALL include the repair amount in that apartment’s payable amount.

### 3.6. Authorization

WHEN user role is Admin
THE SYSTEM SHALL allow creating, updating, viewing, and deleting operational data for all buildings.

WHEN user role is Building Management Team
THE SYSTEM SHALL allow creating and updating operational data only for the assigned building.

WHEN user role is Accountant
THE SYSTEM SHALL allow viewing and reviewing operational data but SHALL NOT allow creating raw operational records.

WHEN user tries to update data for a building they are not assigned to
THE SYSTEM SHALL return HTTP 403 with error code `BUILDING_ACCESS_DENIED`.

### 3.7. Data Status

WHEN operational data is created successfully
THE SYSTEM SHALL set status to `DRAFT` or `PENDING_REVIEW`.

WHILE operational data status is `CONFIRMED`
THE SYSTEM SHALL prevent direct editing by the Building Management Team.

WHEN confirmed data needs correction
THE SYSTEM SHALL require Admin permission or a correction workflow.

---

## 4. API Contract

### Endpoint

`POST /api/v1/operational-data`

### Request

```json
{
  "buildingId": "string",
  "apartmentId": "string",
  "billingMonth": "2026-06",
  "type": "ELECTRICITY | WATER | SERVICE | REPAIR",
  "previousIndex": 1200,
  "currentIndex": 1350,
  "amount": 500000,
  "description": "string",
  "repairTicketId": "string"
}
```

### Field Description

| Field          |   Type | Required | Description                                                       |
| -------------- | -----: | -------: | ----------------------------------------------------------------- |
| buildingId     | string |      Yes | Building ID                                                       |
| apartmentId    | string | Optional | Apartment ID, required if the fee applies to a specific apartment |
| billingMonth   | string |      Yes | Billing period in `YYYY-MM` format                                |
| type           |   enum |      Yes | Operational data type: electricity, water, service, or repair     |
| previousIndex  | number | Optional | Previous period reading, used for electricity/water               |
| currentIndex   | number | Optional | Current period reading, used for electricity/water                |
| amount         | number | Optional | Service fee or repair cost amount                                 |
| description    | string | Optional | Note or description                                               |
| repairTicketId | string | Optional | Related repair ticket ID                                          |

### Response 201

```json
{
  "success": true,
  "data": {
    "id": "opd_001",
    "buildingId": "bld_001",
    "apartmentId": "apt_101",
    "billingMonth": "2026-06",
    "type": "ELECTRICITY",
    "consumption": 150,
    "amount": 525000,
    "status": "PENDING_REVIEW"
  }
}
```

### Response 400

```json
{
  "success": false,
  "error": {
    "code": "INVALID_ELECTRIC_INDEX",
    "message": "Current electricity reading must be greater than or equal to the previous reading."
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

### Response 403

```json
{
  "success": false,
  "error": {
    "code": "BUILDING_ACCESS_DENIED",
    "message": "You do not have permission to update operational data for this building."
  }
}
```

---

## 5. Technical Constraints

* Max response time: 500ms p95.
* Rate limit: 100 requests/minute per user.
* Only **Admin** and **Building Management Team** can create or update operational data.
* Building Management Team can only update data for the building assigned by Admin.
* Accountant can only view, review, and confirm financial impact; Accountant cannot directly create raw operational data.
* Confirmed operational data cannot be edited directly.
* All create/update/delete actions must be recorded in the audit log.
* Operational data must be unique by:

  * buildingId
  * apartmentId
  * billingMonth
  * type
* Money values must use decimal type, not floating point.
* Billing month must follow the `YYYY-MM` format.
* System must validate abnormal values, including:

  * current electricity reading lower than previous reading
  * current water reading lower than previous reading
  * fee amount less than or equal to 0
  * duplicate fee record in the same billing month
* System must support the following data statuses:

  * `DRAFT`
  * `PENDING_REVIEW`
  * `CONFIRMED`
  * `REJECTED`

---

## 6. Out of Scope

* Online payment integration will be handled in a separate feature.
* VAT invoice / e-invoice issuance is not included in this feature.
* Automatic meter reading from IoT devices is not included in this sprint.
* Advanced financial reports are not included in this feature.
* Resident complaint or fee dispute workflow will be handled in a separate spec.
* Mobile notification to residents after fee generation will be handled in Sprint N+1.
* Accounting journal entry automation will be handled in a separate accounting feature.
