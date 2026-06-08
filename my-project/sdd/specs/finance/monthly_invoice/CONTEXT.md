# CONTEXT.md

# Feature: Monthly Apartment Invoice Management

## 1. User Problem / Pain Points

The apartment management system needs a reliable and standardized way for Financial Managers to create, manage, and track monthly apartment invoices.

In daily apartment operations, Financial Managers are responsible for collecting monthly fees from residents, including electricity fees, water fees, service fees, repair fees, room fees, and other applicable charges.

If the system does not provide a structured invoice management feature, invoice creation may rely on spreadsheets, manual calculations, or disconnected tools. This can lead to calculation mistakes, missing receivables, duplicate invoices, payment disputes, and difficulty tracking outstanding balances.

Because apartment invoices directly impact financial records and resident payments, the system must ensure that invoice data is accurate, auditable, and protected from unauthorized modification.

Incorrect invoice management may create serious financial and operational risks. Residents may be charged incorrectly, receivables may be lost, financial reports may become inaccurate, and disputes may increase.

The user is facing the following main problems:

* Financial Managers need a consistent way to create monthly invoices.
* Manual calculations may produce incorrect invoice amounts.
* Some receivables may be omitted accidentally.
* Duplicate invoices may be created for the same apartment and billing month.
* It may be difficult to track paid and unpaid invoices.
* Residents may dispute invoice amounts.
* Paid invoices may be modified without authorization.
* Invoice history and changes may not be traceable.
* Financial reporting may become inaccurate due to inconsistent invoice data.
* There may be no reliable audit trail for invoice operations.
* The system needs a reliable way to calculate total invoice amounts automatically.

---

## 2. Feature Goals

Build a monthly apartment invoice management feature that includes:

* Allow Financial Managers to create monthly invoices.
* Allow Financial Managers to record electricity, water, service, repair, room, and other valid charges.
* Automatically calculate total invoice amounts.
* Record invoice receivables for each apartment.
* Allow searching invoices by apartment, billing month, invoice code, and payment status.
* Allow residents to view only invoices belonging to their apartment.
* Prevent invalid invoice data from being stored.
* Prevent negative fee amounts.
* Prevent unauthorized modification of paid invoices.
* Support invoice payment tracking.
* Support outstanding balance tracking.
* Support audit logging for financial operations.
* Provide reliable data for future reporting and debt management features.

---

## 3. Primary Users

### Admin

Admin is responsible for system-wide configuration and financial supervision.

Admin can:

* View all apartment invoices.
* Manage user permissions.
* Review audit logs.
* Override invoice restrictions when authorized.

Admin cannot:

* Bypass audit logging requirements.

### Financial Manager

Financial Manager is the primary user of this feature.

Financial Manager can:

* Create monthly invoices.
* Update unpaid invoices.
* Search invoices.
* Review payment status.
* Manage apartment receivables.
* Add additional charges when necessary.

Financial Manager cannot:

* Modify fully paid invoices without special permission.
* Access apartments outside assigned scope.
* Bypass invoice validation rules.

### Resident

Resident is the recipient of apartment invoices.

Resident can:

* View invoices belonging to their apartment.
* View payment status.
* Review invoice details.

Resident cannot:

* Create invoices.
* Update invoices.
* Delete invoices.
* Modify fee amounts.

### System Auditor

System Auditor may review financial activities and invoice changes.

This user may need to check:

* Who created an invoice.
* Who updated an invoice.
* Who deleted an invoice.
* What values changed.
* When changes occurred.
* Whether permission rules were followed.
* Whether financial controls were enforced correctly.

---

## 4. Business Constraints

* Each invoice must belong to exactly one apartment.
* Each invoice must belong to one billing month.
* Invoice creation requires apartmentId and billingMonth.
* Fee amounts cannot be negative.
* Total invoice amount must be calculated by the backend.
* Residents can only view invoices belonging to their apartment.
* Fully paid invoices cannot be modified by ordinary Financial Managers.
* All financial operations must be auditable.
* Only authenticated users may access invoice APIs.
* Invoice search must support filtering and pagination.
* Receivables must be recorded when invoices are created.
* Invoice status must accurately reflect payment progress.

---

## 5. Technical Constraints

* APIs should achieve p95 response times below 500ms.
* Rate limiting should be enforced.
* The backend must calculate totalAmount.
* Frontend must not submit totalAmount.
* Monetary values should use decimal precision or minor currency units.
* All create, update, delete, and settlement operations must be recorded in Audit Log.
* Invoice APIs must validate permissions.
* Search APIs must support pagination.
* Search APIs should support filtering by apartment, billing month, invoice code, and status.
* Financial data must be protected from unauthorized access.
* Sensitive financial information must not be exposed unnecessarily.
* APIs must return consistent response structures.

---

## 6. Open Questions To Clarify

### Invoice Rules

* Can one apartment have multiple invoices in the same billing month?
* Should duplicate invoice creation be prevented?
* Can invoices be created for future months?
* Can invoices be created for historical months?

### Payment Tracking

* How is invoice status updated after payment?
* Should partial payment be supported?
* Should overdue invoices be calculated automatically?
* Should payment history be stored separately?

### Additional Charges

* Should the system support dynamic charge types in the future?
* Should parking fees be included?
* Should penalty fees be included?
* Should custom fee categories be supported?

### Invoice Lifecycle

* Can unpaid invoices be deleted?
* Should invoice deletion be soft delete or hard delete?
* Should invoice versions be stored?
* Should invoice status history be retained?

### Security

* Should failed modification attempts be logged?
* Should invoice access violations trigger alerts?
* Should paid invoice changes require dual approval?

### Reporting

* Which reports will consume invoice data?
* Will debt management depend on invoice status?
* Should invoice export to Excel or PDF be supported later?

---

## 7. Out Of Scope For This Phase

This phase does not handle:

* Online payment integration.
* SMS invoice delivery.
* Email invoice delivery.
* Zalo invoice delivery.
* VAT electronic invoice integration.
* Late payment penalty calculation.
* Debt collection workflows.
* Financial reporting dashboards.
* Automatic recurring invoice generation.
* Invoice export to PDF.
* Invoice export to Excel.
* Third-party accounting integration.
* Resident payment gateway integration.
