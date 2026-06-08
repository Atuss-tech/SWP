# CONTEXT.md

# Feature: View Payment History

## 1. User Problem / Pain Points

The apartment management system allows the Building Management Board to generate monthly fees, record payments, and manage resident financial obligations. However, residents still need a clear and convenient way to view their own payment history.

In real apartment operations, residents often want to confirm whether a payment has been successfully recorded, how much they paid, when they paid, what payment method was used, and which monthly fee or service fee the payment was applied to.

If the system does not provide a resident-facing payment history feature, residents may repeatedly contact the Building Management Board to ask whether their payment has been received or confirmed. This increases manual workload for staff and reduces transparency in financial communication.

Residents may also need to review previous payments, compare payment records with their own bank transfer history, check failed or pending payments, and verify whether the remaining unpaid amount has been updated correctly.

Because payment records are related to financial obligations, resident trust, and building operation transparency, the system needs a secure resident-facing feature that allows residents to view only payment records of apartments they are authorized to access.

The user is facing the following main problems:

* Residents need a formal way to view their payment history.
* Residents need to know which payments have been successfully recorded.
* Residents need to know which payments are still pending, failed, refunded, or cancelled.
* Residents need to check payment date, payment method, amount, and transaction code.
* Residents may repeatedly contact the Building Management Board to confirm payment status.
* The Building Management Board may spend extra time answering repeated payment questions.
* Residents may need to compare system payment records with their bank transfer history.
* Residents may need to review previous months’ payment records.
* Residents may need to know which monthly fee a payment belongs to.
* Residents may need to confirm whether their payment reduced the remaining unpaid amount.
* Residents may own or rent multiple apartments and need to view payment history for authorized apartments only.
* Residents must not be allowed to view payment history of other apartments or other residents.
* Payment history is financial data and must be protected.
* The system needs to improve transparency between residents and the Building Management Board.
* The Building Management Board needs to reduce manual communication about payment confirmation.

---

## 2. Feature Goals

Build a payment history viewing feature that includes:

* Allow residents to view payment history of their authorized apartments.
* Return only payment records belonging to apartments linked to the currently logged-in resident.
* Display payment history sorted by newest payment date first.
* Support pagination for long payment history.
* Support filtering payment history by month.
* Support filtering payment history by year.
* Support filtering payment history by payment status.
* Support filtering payment history by apartment if the resident has multiple apartments.
* Support filtering payment history by payment method if required.
* Allow residents to view payment detail.
* Display apartment code, payment amount, payment date, payment method, transaction code, and payment status.
* Display the related monthly fee or fee period if available.
* Display friendly resident-facing payment statuses.
* Prevent residents from viewing payment records of unauthorized apartments.
* Return clear error responses when a payment record does not exist.
* Return clear error responses when the resident has no permission to view the payment record.
* Improve payment transparency for residents.
* Reduce repeated calls or messages from residents asking about payment confirmation.
* Support future extension for receipt generation, invoice generation, bank reconciliation, online payment, and payment dispute handling.

---

## 3. Primary Users

### Resident

Resident is the primary user who views payment history.

Resident can:

* Log into the system.
* Open the payment history list.
* View only payment history of apartments linked to their account.
* View apartment code.
* View payment amount.
* View payment date.
* View payment method.
* View transaction code if available.
* View current payment status.
* View friendly display status.
* Filter payments by month.
* Filter payments by year.
* Filter payments by status.
* Filter payments by apartment if they have multiple apartments.
* Open a payment detail page.
* View the related monthly fee if available.
* Review previous payment records.
* Compare payment history with their own bank transfer records.

Resident cannot:

* View payment history of apartments not linked to their account.
* View financial data of other residents or other apartments.
* Create payment records through this feature.
* Update payment records through this feature.
* Delete payment records through this feature.
* Confirm payment manually through this feature.
* Change payment status through this feature.
* Process online payment through this feature.
* Perform bank reconciliation through this feature.
* Generate receipts through this feature.
* Generate VAT invoices through this feature.
* Submit payment complaints through this feature.
* Trigger SMS, Zalo, Email, or Push Notification through this feature.

### Building Management Board

Building Management Board is responsible for recording, confirming, and managing payments in other workflows.

Building Management Board may benefit from this feature because residents can view payment records by themselves instead of repeatedly asking staff for confirmation.

Building Management Board may need to:

* Reduce repeated resident calls or messages about payment status.
* Improve transparency in payment communication.
* Ensure residents can see correct payment status.
* Ensure residents can understand which fee a payment was applied to.
* Improve resident satisfaction through clear financial information.
* Reduce manual explanation work for recurring payment confirmation questions.

Building Management Board cannot in this feature:

* Create payment records.
* Import payment records from Excel.
* Update payment records.
* Delete payment records.
* Confirm resident payments.
* Adjust payment status.
* Perform bank reconciliation.
* Generate receipts.
* Generate invoices.
* Send payment reminders.

### Admin

Admin may supervise access rules, resident-apartment mapping, system security, and data visibility.

Admin may need to:

* Ensure residents can only view payments of authorized apartments.
* Ensure payment history list access is filtered by current resident.
* Ensure payment detail access is protected.
* Ensure financial data is not leaked.
* Ensure status display rules are correct.
* Maintain resident-apartment relationship data if required.
* Monitor failed access attempts if audit logging is supported.
* Ensure system performance for list and detail APIs.

Admin cannot in this feature:

* Use the resident payment history API to bypass apartment access rules.
* Modify payment records through this feature.
* Configure payment methods through this feature.
* Process payments through this feature.
* Generate invoices through this feature.
* Use this feature as the Building Management Board payment management module.

### System Auditor / Manager

System Auditor or Manager may need to review access attempts, data security, and financial visibility rules.

This user may need to check:

* Which resident viewed a payment record.
* Whether the resident had permission to view the payment record.
* Whether unauthorized access attempts were blocked.
* Whether payment detail data was displayed correctly.
* Whether failed payment lookups were handled correctly.
* Whether rate limits were triggered.
* Whether the system exposed only resident-facing financial information.

---

## 4. Business Constraints

* Residents must be logged in before viewing payment history.

* Residents can only view payment history of apartments linked to their account.

* Residents cannot view payment history of other apartments.

* Residents cannot access payment details of unauthorized apartments.

* The payment history list must return only records belonging to apartments authorized for the current resident.

* If a resident has multiple apartments, the system may return payment history for all authorized apartments or allow filtering by apartment.

* The payment history list must be sorted by `paymentDate DESC` by default.

* The payment history list must support pagination.

* The payment history list should support filtering by:

  * month
  * year
  * status
  * apartment
  * payment method

* The payment detail must display key payment information.

* Payment detail should include:

  * apartment code
  * payment amount
  * payment date
  * payment method
  * payment status
  * transaction code
  * related monthly fee
  * related fee month
  * related fee year
  * note if available

* Payment records should be linked to a monthly fee record when applicable.

* Payment status must be calculated or updated consistently.

* If payment is created but not confirmed, the status should be `PENDING`.

* If payment is confirmed successfully, the status should be `PAID`.

* If payment processing fails, the status should be `FAILED`.

* If payment is reversed or returned, the status should be `REFUNDED`.

* If payment is cancelled before completion, the status should be `CANCELLED`.

* Technical status values should be mapped to friendly resident-facing statuses.

* If a resident attempts to view a payment record that does not belong to their authorized apartments, the system must reject access.

* If a payment record does not exist, the system must return a clear not found error.

* This feature only handles resident viewing of payment history.

* Creating payments is handled in another feature.

* Confirming payments is handled in another feature.

* Online payment is handled in another feature.

* Bank reconciliation is handled in another feature.

* Receipt and invoice generation are handled in separate features.

---

## 5. Technical Constraints

* APIs must use the project’s standard authentication mechanism.

* Unauthenticated users must not access resident payment history APIs.

* Authenticated users without the `RESIDENT` role must not access resident payment history APIs through this feature.

* The backend must determine the current resident from the logged-in account.

* The backend must determine authorized apartments from the current resident account.

* The backend must filter payment history list data by authorized apartment IDs.

* The backend must validate apartment access before returning payment detail.

* The frontend must not be trusted for apartment or payment access control.

* The payment history list API must support pagination.

* Default pagination values should be:

```text
page = 0
size = 10
```

* The payment history list API must sort data by default using:

```text
paymentDate DESC
```

* The payment history list API should support filtering by:

```text
month
year
status
apartmentId
paymentMethod
```

* The payment history list and detail APIs should respond within 500ms at p95 under normal data conditions.

* The system should apply a rate limit of 100 requests per minute per user for read APIs.

* APIs must use Parameterized Queries to prevent SQL Injection.

* List and detail queries must avoid N+1 Queries.

* Recommended indexes include:

```text
residentId
apartmentId
paymentDate
status
paymentMethod
monthlyFeeId
transactionCode
```

* Monetary values must use `long`, `BigDecimal`, or `Decimal`, depending on the project stack.

* Monetary values must not use `float` or `double`.

* The backend should return payment status consistently.

* The system must map technical statuses to friendly resident-facing statuses.

Status display mapping should include:

| System Status | Display Status |
| ------------- | -------------- |
| `PENDING`     | `Pending`      |
| `PAID`        | `Paid`         |
| `FAILED`      | `Failed`       |
| `REFUNDED`    | `Refunded`     |
| `CANCELLED`   | `Cancelled`    |

* If the user is not authenticated, the system must return:

```text
UNAUTHORIZED
```

* If the resident attempts to access a payment record that does not belong to their authorized apartments, the system must return:

```text
FORBIDDEN_PAYMENT_HISTORY_ACCESS
```

* If the payment record does not exist, the system must return:

```text
PAYMENT_NOT_FOUND
```

* If the month filter is invalid, the system must return:

```text
INVALID_MONTH
```

* If the year filter is invalid, the system must return:

```text
INVALID_YEAR
```

* If the payment status filter is invalid, the system must return:

```text
INVALID_PAYMENT_STATUS
```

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
    "code": "FORBIDDEN_PAYMENT_HISTORY_ACCESS",
    "message": "You do not have permission to view this payment record."
  }
}
```

* Resident-facing payment responses should not expose unnecessary internal information.

* Internal accounting notes should not be exposed unless approved for resident display.

* Full bank account numbers must not be exposed.

* Full card numbers must not be exposed.

* Passwords, authentication data, and sensitive system data must not be exposed in resident payment history APIs.

* Important payment history access events should be auditable if supported.

* Audit Log should store unauthorized access attempts with:

  * Acting user
  * Resident ID
  * Apartment ID
  * Payment ID
  * Action type
  * Target entity
  * Result status
  * Action time
  * IP address
  * User agent

---

## 6. Open Questions to Clarify

### Payment History List Flow

* Should residents see all payment records by default or only successful payments?
* Should failed or cancelled payments be shown by default?
* Should residents be able to sort payments by oldest first?
* Should residents be able to filter by payment status?
* Should residents be able to filter by date range?
* Should residents be able to filter by apartment?
* Should residents with multiple apartments see all payments together or grouped by apartment?
* Should the system show total paid amount across all months?
* Should the system show total refunded amount?
* Should the payment history list show a short related fee preview?
* Should the payment history list show the related monthly fee code?
* Should the payment history list show a warning badge for failed payments?

### Payment Detail Flow

* Should payment detail show full apartment information or only apartment code?
* Should payment detail show the resident name?
* Should payment detail show the Building Management Board contact information?
* Should payment detail show the related monthly fee breakdown?
* Should payment detail show the remaining unpaid amount after this payment?
* Should payment detail show bank transfer information?
* Should payment detail show payment gateway information?
* Should payment detail show internal accounting notes?
* Should residents be able to download payment receipts as PDF?
* Should residents be able to print the payment detail page?
* Should residents be able to report an incorrect payment record?

### Payment Status

* Should payment status be calculated in real time or stored in the database?
* Should pending payments expire after a certain time?
* Should failed payments show failure reason?
* Should refunded payments show refund date and refund amount?
* Should cancelled payments remain visible to residents?
* Should residents see overpayment amount if payment amount is greater than the fee amount?
* Should residents see the person who confirmed the payment?
* Should residents see pending payment confirmation status?
* Should residents see manual payment confirmation notes?

### Search and Filter

* Should keyword search support transaction code?
* Should keyword search support apartment code?
* Should keyword search support related monthly fee code?
* Should filters support multiple statuses at once?
* Should filters support multiple apartments at once?
* Should filters support multiple payment methods at once?
* Should the API validate invalid filter values?
* Should invalid filter values return empty results or validation errors?
* Should the API return available filter options for the frontend?

### Access Control

* Should unauthorized payment access return `403 FORBIDDEN` or `404 NOT_FOUND` to avoid exposing payment existence?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should blocked resident accounts be allowed to view old payment history?
* Should inactive resident accounts be allowed to view payment history?
* Should tenants and owners have the same visibility rules?
* Should household members be allowed to view payment history?
* Should residents be able to view payments for apartments they no longer live in?
* Should access depend on the resident-apartment relationship effective date?

### Data and Calculation

* Should payment amount be stored separately from monthly fee paid amount?
* Should payment records support partial payments?
* Should one payment be linked to multiple monthly fees?
* Should one monthly fee have multiple payment records?
* Should payment records support adjustment after confirmation?
* Should adjusted payment records keep version history?
* Should payment records support refund records?
* Should payment records support attachments such as transfer screenshots?
* Should payment records support separate confirmation status and payment status?

### API Design

* Should the payment history API use `/api/v1/resident/payments` or `/api/v1/residents/me/payments/history`?
* Should payment detail use numeric ID or payment code?
* Should payment detail API support lookup by transaction code?
* Should related monthly fee data be included in detail response by default?
* Should the API support cursor-based pagination instead of page-based pagination?
* Should the API return unread or new payment count in future versions?
* Should the API use the same response format as other modules?
* Should the API return status label together with enum value?

### Integration With Other Modules

* Will User Management provide resident account and role mapping?
* Will Apartment Management provide apartment ownership or rental relationship data?
* Will Monthly Fee Management provide generated monthly fee records?
* Will Payment Management provide payment records and status?
* Will Accounting Management synchronize payment and debt data?
* Will Notification Management notify residents when payment status changes?
* Will Audit Log Management record unauthorized access attempts?
* Will Reporting show resident payment statistics?
* Will mobile app use the same payment history API?
* Will Zalo OA, Email, SMS, or Push Notification be integrated in later phases?
* Will QR bank payment be added in a separate feature?
* Will receipt or invoice generation be added in a separate feature?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Resident paying monthly fees online.
* Bank QR code payment.
* Bank transfer verification.
* Bank transaction reconciliation.
* E-wallet integration.
* Payment gateway integration.
* Payment confirmation by residents.
* Payment confirmation by Building Management Board.
* Creating payment records.
* Editing payment records.
* Deleting payment records.
* Refund processing.
* Receipt generation.
* VAT invoice generation.
* PDF invoice export.
* PDF receipt export.
* Sending payment reminders.
* SMS notification.
* Email notification.
* Zalo OA notification.
* Push notification.
* Internal notification center.
* Resident submitting payment complaints.
* Resident editing payment information.
* Resident deleting payment information.
* Building Management Board creating payments.
* Building Management Board editing payments.
* Building Management Board importing payments from Excel.
* Building Management Board approving payments.
* Automatic fee calculation from electricity meter readings.
* Automatic fee calculation from water meter readings.
* Parking fee registration.
* Service fee configuration.
* Fee category configuration.
* Discount configuration.
* Late payment penalty calculation.
* Accounting journal generation.
* Debt report for Building Management Board.
* Exporting payment history list to Excel.
* Exporting payment history list to PDF.
* Advanced financial dashboard.
* Button-level permissions.
* Multi-Factor Authentication.
* Single Sign-On.
