# CONTEXT.md

# Feature: Apartment Debt Management

## 1. User Problem / Pain Points

The apartment management system needs a reliable and transparent way to monitor apartment debts, overdue receivables, and payment history.

In daily apartment operations, residents may pay invoices late, partially pay invoices, or miss payments entirely. Financial Managers must continuously monitor outstanding receivables and identify apartments with overdue debt.

Without a dedicated debt management feature, Financial Managers often rely on spreadsheets, manual calculations, and invoice-by-invoice reconciliation. This process is time-consuming, error-prone, and difficult to scale as the number of apartments grows.

Debt information is directly related to the financial health of the apartment complex. Incorrect debt calculation may result in inaccurate financial reports, missed debt collection opportunities, resident disputes, and cash flow problems.

The system therefore needs a reliable mechanism to calculate debt automatically from invoice data, track overdue amounts, record payments, and provide accurate debt information at both apartment and invoice levels.

The user is facing the following main problems:

* Financial Managers need a centralized view of apartment debts.
* Outstanding receivables are difficult to track manually.
* Overdue invoices may not be identified consistently.
* Debt calculations may become inaccurate due to manual processing.
* Partial payments may be difficult to reconcile.
* Residents may dispute remaining debt amounts.
* Multiple unpaid invoices make debt tracking complicated.
* Payment history may not be easily traceable.
* Financial reports may become inaccurate when debt information is inconsistent.
* Cash flow monitoring becomes difficult without real-time debt visibility.
* Unauthorized payment adjustments may create financial risks.
* There may be no clear audit trail for debt-related operations.

---

## 2. Feature Goals

Build an apartment debt management feature that includes:

* Allow Financial Managers to view total debt by apartment.
* Allow Financial Managers to view overdue debt by apartment.
* Automatically calculate debt from invoice data.
* Automatically determine overdue debt based on due date and remaining amount.
* Support partial payment recording.
* Support full payment recording.
* Update debt balances automatically after payment.
* Update invoice status automatically after payment.
* Update debt status automatically after payment.
* Provide apartment-level debt summaries.
* Provide invoice-level debt details.
* Support debt search and filtering.
* Support payment history tracking.
* Prevent invalid payment operations.
* Record all payment-related activities in Audit Log.
* Provide accurate debt data for future reporting and collection processes.

---

## 3. Primary Users

### Admin

Admin is responsible for financial oversight and system governance.

Admin can:

* View debt information across the system.
* Review payment records.
* Review Audit Logs.
* Override debt restrictions when authorized.
* Investigate payment disputes.

Admin cannot:

* Bypass audit logging requirements.

### Financial Manager

Financial Manager is the primary user of this feature.

Financial Manager can:

* View apartment debts.
* View overdue debts.
* Search debt records.
* Record payments.
* Review payment history.
* Track receivables.
* Monitor debt collection status.

Financial Manager cannot:

* Create debt records manually.
* Modify debt calculations directly.
* Record payments exceeding remaining debt.
* Bypass validation rules.

### Resident

Resident is the owner of debt obligations.

Resident can:

* View debts belonging to their apartment.
* View unpaid invoices.
* View overdue amounts.
* Review payment history.

Resident cannot:

* Modify debt information.
* Record payments directly through this feature.
* Change invoice status.
* Adjust remaining debt.

---

## 4. Business Constraints

* Debt must be derived from invoice data.
* Debt cannot be manually created.
* Debt cannot be manually edited.
* Debt cannot exist without an invoice.
* Remaining debt must equal totalAmount minus paidAmount.
* Overdue debt must be determined automatically.
* A payment amount cannot exceed the remaining debt.
* Partial payments must be supported.
* Full payments must be supported.
* Residents can only view debt information belonging to their apartment.
* Financial Managers can only manage debts within their assigned apartment complex.
* Debt status must always reflect the current payment state.
* Cleared debts must not accept duplicate payment recording.
* All payment operations must be auditable.
* Debt calculations must remain consistent with invoice data.

---

## 5. Technical Constraints

* APIs should achieve p95 response times below 500ms.
* Rate limiting should be enforced.
* Payment recording must be atomic.
* Concurrent payment requests must not create inconsistent balances.
* Debt data must be calculated from invoice data.
* The system must automatically calculate overdue debt.
* Monetary values should use decimal precision or minor currency units.
* Search APIs must support pagination.
* Search APIs must support filtering by apartment, resident, billing month, and debt status.
* Sensitive financial information must not be exposed unnecessarily.
* APIs must return consistent response structures.
* All payment, update, and cancellation actions must be recorded in Audit Log.

---

## 6. Open Questions To Clarify

### Debt Calculation

* Should debt be calculated in real time or stored as a snapshot?
* Should debt include future invoices?
* Should debt include cancelled invoices?
* Should debt include disputed invoices?

### Payment Processing

* Which payment methods are supported?
* Can a payment be reversed?
* Can a payment be cancelled?
* Can a payment be edited after recording?
* Should payment approval be required?

### Debt Status

* Should debt status support:

  * UNPAID
  * PARTIALLY_PAID
  * OVERDUE
  * CLEARED

* Should debt status history be stored?

* Should overdue status update immediately or via scheduled job?

### Resident Access

* Should residents see only active debts?
* Should residents see cleared debt history?
* Should residents see payment history?
* Should residents download debt statements in the future?

### Security

* Should payment reversals require Admin approval?
* Should repeated payment failures trigger alerts?
* Should all failed payment attempts be logged?
* Should payment operations require dual authorization for large amounts?

### Reporting

* Will debt collection reports be required later?
* Will aging debt reports be required?
* Should debt statistics be grouped by building?
* Should debt statistics be grouped by month?
* Will debt export to Excel be required?

### Future Integrations

* Will online payment systems update debt automatically?
* Will notification systems send debt reminders automatically?
* Will accounting modules consume debt information?
* Will penalty calculation use overdue debt information?

---

## 7. Out Of Scope For This Phase

This phase does not handle:

* Online payment gateway integration.
* Automatic debt reminders.
* SMS notifications.
* Email notifications.
* Zalo notifications.
* Push notifications.
* Late payment penalty calculation.
* Interest calculation on overdue debt.
* Legal debt collection workflows.
* Debt settlement negotiation workflows.
* Debt write-off processes.
* Accounting system integration.
* Bank integration.
* Automatic recurring payment processing.
* Debt analytics dashboard.
* Debt forecasting.
* Debt export to Excel.
* Debt export to PDF.
* Mobile payment workflows.
* Resident self-service payment features.
* Multi-level debt approval workflows.
* AI-assisted debt collection recommendations.
