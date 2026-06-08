# CONTEXT.md

# Feature: Update Operational Data

## 1. User Problem / Pain Points

The apartment management system needs a structured and secure way for Admin or the Building Management Board to update monthly operational data for each building.

In daily apartment operations, the Building Management Board must record recurring operational information such as electricity readings, water readings, service fees, and repair costs. These data points are important because they directly affect resident charges, billing, receivables, and financial transparency.

If the system does not provide a controlled operational data update feature, the Building Management Board may record data manually through Excel files, paper forms, chat messages, or unofficial documents. This can lead to incorrect readings, missing data, duplicate records, delayed billing, wrong fee calculation, and disputes with residents.

Because each Building Management Board user is assigned to only one building in this phase, the system must strictly ensure that operational data can only be created or updated within the assigned building. If the frontend sends a manipulated or incorrect `buildingId`, the backend must not trust it.

Operational data is not only an operation issue but also a financial input. Incorrect operational data can result in incorrect invoices, inaccurate resident receivables, wrong debt tracking, and unreliable financial reports.

The user is facing the following main problems:

* Building Management Board users need to update electricity, water, service, and repair data every billing period.
* Operational data may be entered manually and inconsistently.
* Electricity or water readings may be lower than the previous period due to input mistakes.
* Service fees or repair costs may be entered with incorrect amounts.
* Duplicate operational data may be created for the same apartment and billing month.
* Building Management Board users may accidentally update data for the wrong building.
* The frontend may send an incorrect or manipulated `buildingId`.
* If the backend trusts `buildingId` from the frontend, unauthorized operational data updates may occur.
* Accountants may receive incorrect data for billing and receivable tracking.
* Residents may be charged incorrectly if operational data is wrong.
* Confirmed operational data may be edited without proper control.
* There may be no clear audit trail showing who created, updated, confirmed, rejected, or deleted operational data.
* Corrections after confirmation may be difficult to control.
* The system needs a reliable workflow from draft data to financial review and confirmation.

---

## 2. Feature Goals

Build an operational data update feature that includes:

* Allow Admin to create, update, view, and manage operational data for all buildings.
* Allow Building Management Board users to create and update operational data only for their assigned building.
* Prevent Building Management Board users from updating operational data for another building.
* Prevent Building Management Board users from manually selecting or overriding `buildingId`.
* Automatically determine the assigned `buildingId` from the logged-in Building Management Board account.
* Allow updating electricity readings for each apartment and billing month.
* Allow updating water readings for each apartment and billing month.
* Allow creating service fee records for apartments or the whole building.
* Allow creating repair cost records for a specific apartment or shared/common area.
* Validate electricity and water readings before saving.
* Validate that current readings are not lower than previous readings.
* Validate service fee and repair cost amounts.
* Prevent duplicate operational data for the same apartment, billing month, and type.
* Allow Accountant to view, review, and confirm the financial impact of operational data.
* Prevent Accountant from directly creating raw operational data.
* Support operational data statuses such as `DRAFT`, `PENDING_REVIEW`, `CONFIRMED`, and `REJECTED`.
* Prevent direct editing after data is confirmed.
* Record create, update, delete, confirm, reject, and correction actions in Audit Log.
* Provide reliable operational data for invoice generation and resident receivable tracking.
* Keep this feature focused by excluding online payment, e-invoice issuance, resident disputes, and accounting journal automation in this phase.

---

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system.

Admin can:

* Create operational data for any building.
* Update operational data for any building.
* View operational data across all buildings.
* Delete or deactivate operational data if allowed.
* Correct confirmed operational data if the correction workflow allows it.
* Assign one building to each Building Management Board user.
* Review operational data and audit logs when needed.
* Control which Building Management Board user can manage which building.

Admin cannot in this phase:

* Automatically generate accounting journal entries through this feature.
* Process resident payments through this feature.
* Issue VAT invoices or e-invoices through this feature.
* Resolve resident complaints or disputes through this feature.

### Building Management Board / Management

Building Management Board is the primary user responsible for entering operational data.

Management can:

* Create electricity data for apartments in the assigned building.
* Create water data for apartments in the assigned building.
* Create service fee data for the assigned building.
* Create repair cost data for apartments or common areas in the assigned building.
* Update operational data before confirmation.
* View operational data within the assigned building.
* Submit operational data for financial review.
* Correct rejected data if the workflow allows it.

Management cannot:

* Update operational data for another building.
* View operational data from another building.
* Manually change their assigned building.
* Assign a building to themselves.
* Override `buildingId` from the frontend.
* Edit confirmed operational data directly.
* Confirm financial impact by themselves if this permission belongs to Accountant.
* Generate invoices directly through this feature.
* Manage resident payments through this feature.
* Create accounting journal entries through this feature.

### Accountant

Accountant is responsible for reviewing financial impact before billing or receivable creation.

Accountant can:

* View operational data submitted by Admin or Building Management Board.
* Review calculated electricity fees.
* Review calculated water fees.
* Review service fees.
* Review repair costs.
* Confirm operational data for billing.
* Reject operational data and provide a rejection reason.
* Use confirmed operational data as input for invoices or receivable tracking.

Accountant cannot:

* Directly create raw operational data.
* Directly change electricity or water readings.
* Directly change raw repair or service records without a correction workflow.
* Update data outside financial review permissions.
* Override building assignment rules.
* Bypass audit log requirements.

### Resident

Resident is the person who is charged based on confirmed operational data.

Resident may later view:

* Electricity charges.
* Water charges.
* Service fees.
* Repair costs.
* Total payable amount after billing.

Resident cannot in this phase:

* Create operational data.
* Update operational data.
* Delete operational data.
* Confirm operational data.
* Reject operational data.
* Modify calculated fees.
* Manage billing rules.
* Submit disputes through this feature.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review operational data actions and unauthorized access attempts.

This user may need to check:

* Who created operational data.
* Who updated operational data.
* Who deleted operational data.
* Who confirmed operational data.
* Who rejected operational data.
* Who attempted to update data outside the assigned building.
* What data was changed.
* What the old value and new value were.
* Which building, apartment, billing month, and data type were affected.
* When the action happened.
* Whether the action followed permission rules.

---

## 4. Business Constraints

* Admin can manage operational data for all buildings.
* Each Building Management Board user can only be assigned to one building in this phase.
* Building Management Board users can only create operational data for their assigned building.
* Building Management Board users can only update operational data for their assigned building.
* Building Management Board users can only view operational data from their assigned building.
* Building Management Board users cannot update data for another building.
* Building Management Board users cannot manually select or override `buildingId`.
* The system must automatically determine `buildingId` from the authenticated Building Management Board account.
* A Building Management Board user who has not been assigned to any building must be denied access.
* Accountant can view and review operational data but cannot directly create raw operational data.
* Accountant can confirm or reject operational data if financial review is enabled.
* Resident cannot update operational data.
* Electricity data must include previous reading and current reading.
* Water data must include previous reading and current reading.
* Current electricity reading must be greater than or equal to previous electricity reading.
* Current water reading must be greater than or equal to previous water reading.
* Service fee amount must be greater than 0.
* Repair cost amount must be greater than 0.
* Operational data must be unique by building, apartment, billing month, and data type.
* Confirmed operational data cannot be edited directly by Building Management Board.
* Correction after confirmation must require Admin permission or a correction workflow.
* All important operational data actions must be recorded in Audit Log.
* Confirmed operational data can be used for invoice generation or resident receivable tracking.
* Invoice generation is handled by a separate billing feature.
* Online payment is handled by a separate payment feature.

---

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.
* Request rate limiting is required to prevent abuse, for example 100 requests per minute per user.
* The system must use authenticated sessions or the project’s standard authentication mechanism.
* Unauthenticated users must not access operational data APIs.
* Authenticated users without proper permission must be denied access.
* The backend must determine the assigned `buildingId` from the logged-in Building Management Board user.
* The backend must not trust `buildingId` sent from the frontend for Building Management Board users.
* APIs for Building Management Board should not require frontend to send `buildingId`.
* If the frontend sends `buildingId`, the backend should either ignore it or reject the request if it conflicts with the assigned building.
* Every request to view, create, update, or delete operational data must validate building scope.
* Every electricity or water update must validate that the apartment belongs to the assigned building.
* Every service fee update must validate that the selected apartment or building belongs to the assigned building.
* Every repair cost update must validate that the related apartment or common area belongs to the assigned building.
* Billing month must follow the `YYYY-MM` format.
* Money values must use decimal type, not floating point.
* The system must support the following operational data types:

  * `ELECTRICITY`
  * `WATER`
  * `SERVICE`
  * `REPAIR`
* The system must support the following statuses:

  * `DRAFT`
  * `PENDING_REVIEW`
  * `CONFIRMED`
  * `REJECTED`
* The system must prevent duplicate records for the same apartment, billing month, and operational data type.
* The system should validate abnormal consumption changes if configured.
* List APIs for operational data must support pagination.
* Default page size should be 20 records.
* Maximum page size should be 100 records.
* Search should support keyword matching by:

  * Apartment code
  * Building name
  * Billing month
  * Data type
  * Status
* Filtering should support:

  * Building
  * Apartment
  * Billing month
  * Data type
  * Status
  * Created date
  * Created by
* Sorting should support:

  * Created date
  * Updated date
  * Billing month
  * Data type
  * Status
  * Amount
* Errors must return clear error codes such as:

  * `BQL_NOT_ASSIGNED_BUILDING`
  * `ACCESS_DENIED_BUILDING`
  * `PERMISSION_DENIED`
  * `OPERATIONAL_DATA_OUT_OF_SCOPE`
  * `APARTMENT_OUT_OF_SCOPE`
  * `APARTMENT_NOT_FOUND`
  * `BUILDING_NOT_FOUND`
  * `BILLING_MONTH_REQUIRED`
  * `INVALID_BILLING_MONTH`
  * `OPERATIONAL_TYPE_REQUIRED`
  * `INVALID_OPERATIONAL_TYPE`
  * `PREVIOUS_INDEX_REQUIRED`
  * `CURRENT_INDEX_REQUIRED`
  * `INVALID_ELECTRIC_INDEX`
  * `INVALID_WATER_INDEX`
  * `INVALID_SERVICE_FEE_AMOUNT`
  * `INVALID_REPAIR_COST_AMOUNT`
  * `DUPLICATE_OPERATIONAL_DATA`
  * `OPERATIONAL_DATA_NOT_FOUND`
  * `LOCKED_OPERATIONAL_DATA`
  * `REJECTION_REASON_REQUIRED`
  * `INVALID_STATUS_TRANSITION`
  * `UNAUTHORIZED`
  * `FORBIDDEN`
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
    "code": "INVALID_ELECTRIC_INDEX",
    "message": "Current electricity reading must be greater than or equal to the previous reading."
  }
}
```

* Passwords, authentication data, and sensitive resident data must not be exposed in any operational data API response.
* Operational data responses should not expose unnecessary resident personal information.
* All unauthorized access attempts should be auditable.
* All create, update, delete, confirm, and reject operations should store:

  * `createdAt`
  * `createdBy`
  * `updatedAt`
  * `updatedBy`
* Audit Log should store:

  * Acting user
  * Action type
  * Target entity
  * Target entity ID
  * Assigned building ID
  * Apartment ID, if applicable
  * Billing month
  * Operational data type
  * Old value
  * New value
  * Action time
  * IP address
  * User agent
  * Result status

---

## 6. Open Questions to Clarify

### Permissions

* Can Admin create and update operational data for all buildings?
* Can Admin delete operational data, or should deletion be soft delete only?
* Can Building Management Board users delete draft operational data?
* Can Building Management Board users edit data after submission for financial review?
* Can Building Management Board users edit rejected data and resubmit it?
* Can Accountant confirm operational data?
* Can Accountant reject operational data?
* Can Accountant edit raw operational data, or only reject it for correction?
* Should permissions be role-based only, or should the system support button-level permissions later?

### Building Assignment

* Can each Building Management Board user only manage one assigned building?
* Can one Building Management Board user manage multiple buildings in the future?
* Who can assign a building to a Building Management Board user?
* If Admin changes the assigned building, should the Building Management Board user immediately lose access to old building operational data?
* Should the system store building assignment history?
* Should a Building Management Board user without an assigned building be allowed to log in but see an empty state?
* What message should be shown when the Building Management Board user has not been assigned any building?

### Operational Data Creation

* Should operational data be created in `DRAFT` status first?
* Should operational data be submitted directly as `PENDING_REVIEW`?
* Should the system support bulk upload from Excel?
* Should the system support importing electricity and water readings from files?
* Should the system allow attaching meter photos?
* Should the system allow attaching repair receipts?
* Should the system allow notes for each operational data record?
* Should operational data code be auto-generated by the system?

### Electricity And Water

* Should electricity and water pricing rules be fixed or configurable by Admin?
* Should pricing rules support tiers?
* Should the system automatically use the previous month’s current reading as the next month’s previous reading?
* What should happen if there is no previous reading?
* Should the system allow manual override of previous reading?
* Should abnormal consumption increases trigger warning only or block saving?
* What percentage should be considered abnormal consumption?
* Should the system allow negative consumption in any special case, such as meter replacement?
* Should meter replacement have a separate workflow?

### Service Fee

* Should service fees apply to one apartment, selected apartments, one floor, or the entire building?
* Should service fees be fixed monthly or manually entered each month?
* Should service fees be calculated by apartment area?
* Should service fees support different rates by apartment type?
* Should the system prevent duplicate service fees in the same billing month?
* Should service fees require Accountant approval before billing?

### Repair Cost

* Should repair costs be linked to a separate repair ticket feature?
* Should repair costs apply to a specific apartment or a shared/common area?
* How should shared repair costs be allocated?

  * Equally across apartments?
  * Based on apartment area?
  * Manually selected by Admin?
* Should repair costs require evidence such as receipts or images?
* Should repair costs require approval before being charged to residents?
* Should repair costs be separated from regular monthly fees on the invoice?

### Financial Review

* Should Accountant review all operational data before billing?
* Should only abnormal data require Accountant review?
* Should confirmation automatically lock operational data?
* Should confirmed operational data automatically trigger invoice generation?
* Should invoice generation be a separate manual action?
* What is the correction workflow after confirmation?
* Should corrected data create a new version instead of overwriting the old record?
* Should residents be able to see changes after correction?

### Validation

* Should the system trim spaces from text fields?
* Should the system reject empty descriptions for repair costs?
* Should `description` be required for repair costs?
* Should amount fields allow decimals?
* Should amount fields have a maximum value?
* Should duplicate detection be based on apartment, billing month, and type only?
* Should duplicate detection also consider fee type for service fees?
* Should invalid status transitions return `INVALID_STATUS_TRANSITION`?
* Should the system return `403 FORBIDDEN` or `404 NOT_FOUND` when data belongs to another building?

### Security

* If frontend sends a `buildingId` that conflicts with the assigned building, should the backend ignore it or return HTTP 403?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should the system hide whether operational data exists if it belongs to another building?
* Which operational data fields are considered sensitive?
* Should financial amounts be visible to all Building Management Board users or only selected users?
* Should confirmed financial data require stronger permission to view?

### API Design

* Should the Management API path use `/api/v1/bql/...` or `/api/v1/management/...`?
* Should the response always contain `success`, `data`, and `error`?
* Should pagination metadata include `page`, `size`, `totalItems`, and `totalPages`?
* Should operational data list support sorting?
* Should operational data list support export to Excel?
* Should create and submit be one endpoint or separated into draft and submit endpoints?
* Should confirmation use a separate endpoint such as `/confirm`?
* Should rejection use a separate endpoint such as `/reject`?
* Should soft delete use `DELETE` endpoint or `PATCH status = DELETED` endpoint?

### Integration With Other Modules

* Will Apartment Management provide apartment and floor validation?
* Will Building Management provide assigned building information?
* Will Resident Management provide active resident information for billing?
* Will Billing Management use confirmed operational data to create invoices?
* Will Payment Management use invoices generated from operational data?
* Will Accounting Management generate journal entries from confirmed operational data?
* Will Maintenance Management provide repair tickets?
* Will Audit Log Management allow Admin to review operational data changes?
* Should resident complaints be linked to operational data records in a future phase?
* Should reports use operational data by building, apartment, month, and fee type?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Online payment integration.
* VAT invoice or e-invoice issuance.
* Automatic accounting journal entry generation.
* Advanced financial reporting.
* Resident complaint or fee dispute workflow.
* Resident payment history.
* Resident debt collection workflow.
* Automatic meter reading from IoT devices.
* Real-time meter synchronization.
* Bank integration.
* SMS notification after fee generation.
* Email notification after fee generation.
* Zalo OA notification after fee generation.
* Real-time push notification after fee generation.
* AI-based abnormal consumption detection.
* AI-based repair cost classification.
* Service fee pricing rule management if handled by a separate feature.
* Electricity and water pricing configuration if handled by a separate feature.
* Repair ticket management if handled by a separate feature.
* Resident mobile app billing view.
* Export invoice to PDF.
* Export operational data to Excel.
* Multi-building assignment for Building Management Board users.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
