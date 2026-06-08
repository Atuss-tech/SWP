# Feature: Resident Views and Tracks Repair / Maintenance Requests

## 1. User Problem / Pain Points

The apartment management system allows residents to submit repair or maintenance requests when they encounter issues related to their apartment or common building areas.

However, after a request is submitted, residents still need a clear way to view and track the processing status of their own requests. In real apartment operations, residents often want to know whether their request has been received, assigned, handled, completed, or rejected.

If the system does not allow residents to view and track submitted repair / maintenance requests, residents may repeatedly call, message, or directly contact the Building Management Board to ask about the progress. This creates extra workload for the Building Management Board and reduces transparency in the service process.

Residents may also need to review the request details, uploaded attachments, processing history, rejection reason, or completion note. Without a tracking feature, residents may feel that their request is not being handled clearly or professionally.

Because repair and maintenance requests may affect resident comfort, safety, and satisfaction, the system needs a resident-facing tracking feature that allows residents to view only their own submitted requests and monitor progress securely.

The user is facing the following main problems:

* Residents need a formal way to view submitted repair or maintenance requests.
* Residents need to track the current status of each request.
* Residents may repeatedly contact the Building Management Board to ask about request progress.
* The Building Management Board may spend extra time answering repeated progress questions.
* Residents may not know whether their request is pending, assigned, in progress, completed, or rejected.
* Residents may need to review request details after submission.
* Residents may need to check uploaded attachments related to their request.
* Residents may need to see processing history and update notes.
* Residents may need to understand why a request was rejected.
* Residents may need to understand the final result after a request is completed.
* Residents may have many requests and need filtering or searching.
* Residents need pagination when the request list becomes long.
* Residents must not be allowed to view requests created by other residents.
* Attachments must not be publicly accessible.
* The system needs to protect resident privacy and request data.
* The Building Management Board needs a transparent process to reduce manual communication.

---

## 2. Feature Goals

Build a repair / maintenance request tracking feature that includes:

* Allow residents to view their own submitted repair / maintenance requests.
* Return only requests created by the currently logged-in resident.
* Display request list sorted by newest first.
* Support pagination for the request list.
* Support filtering requests by status.
* Support filtering requests by category.
* Support filtering requests by priority.
* Support searching requests by request code.
* Support searching requests by title.
* Allow residents to view request details.
* Display request code, title, category, description, apartment, priority, attachments, current status, submitted date, updated date, and processing history.
* Display friendly resident-facing statuses instead of only technical status values.
* Allow residents to view simplified processing history.
* Display rejection reason when a request is rejected.
* Display completion note and completed time when a request is completed.
* Protect request details from unauthorized access.
* Prevent residents from viewing requests created by other residents.
* Protect attachment access.
* Allow only the request owner and authorized users to view attachments.
* Return clear error responses when a request does not exist.
* Return clear error responses when the resident has no permission to view the request.
* Reduce repeated calls or messages from residents asking about request progress.
* Improve transparency between residents and the Building Management Board.
* Improve resident service experience after request submission.

---

## 3. Primary Users

### Resident

Resident is the primary user who views and tracks submitted repair or maintenance requests.

Resident can:

* Log into the system.
* Open the repair / maintenance request list.
* View only requests created by their own account.
* View request code.
* View request title.
* View request category.
* View request priority.
* View current request status.
* View friendly display status.
* View request created date.
* View request updated date.
* Filter requests by status.
* Filter requests by category.
* Filter requests by priority.
* Search requests by request code.
* Search requests by title.
* Open a request detail page.
* View request description.
* View apartment information related to the request.
* View attachments related to their own request.
* View simplified processing history.
* View rejection reason if the request is rejected.
* View completion note if the request is completed.
* View completed time if available.

Resident cannot:

* View requests created by other residents.
* View request details that do not belong to them.
* View attachments belonging to other residents’ requests.
* Access private files without permission.
* Modify request status through this feature.
* Assign the request to staff or technicians.
* Edit the submitted request through this feature.
* Cancel the submitted request through this feature.
* Submit a new repair / maintenance request through this feature.
* Pay repair costs through this feature.
* Trigger SMS, Zalo, Email, or Push Notification through this feature.

### Building Management Board

Building Management Board is the group responsible for handling repair and maintenance requests in other workflows.

Building Management Board may benefit from this feature because residents can track request progress by themselves instead of repeatedly asking staff.

Building Management Board may need to:

* Reduce repeated resident calls or messages about request progress.
* Improve transparency during request handling.
* Ensure residents can see clear request status.
* Ensure residents can understand rejection or completion results.
* Improve resident satisfaction through visible progress updates.

Building Management Board cannot in this feature:

* Receive new repair / maintenance requests.
* Assign requests to staff.
* Assign requests to technicians.
* Update request status.
* Add internal processing notes.
* Close or reject requests.
* Process repair payments.
* Send notifications to residents.

### Admin

Admin may supervise system access rules, request visibility, status display rules, and data security.

Admin may need to:

* Ensure residents can only view their own requests.
* Ensure request list access is filtered by current resident.
* Ensure detail access is protected.
* Ensure attachment access is protected.
* Ensure request history is displayed correctly.
* Maintain status display mapping if configurable.
* Monitor failed access attempts if audit logging is supported.
* Ensure system performance for list and detail APIs.

Admin cannot in this feature:

* Use the resident tracking API to bypass request access rules.
* Modify maintenance request processing status.
* Assign requests to staff or technicians.
* Configure notification workflows through this feature.
* Use this feature as the Management Board request processing module.

### System Auditor / Manager

System Auditor or Manager may need to review access attempts, privacy protection, and request visibility rules.

This user may need to check:

* Which resident viewed a request.
* Whether the resident had permission to view the request.
* Whether unauthorized access attempts were blocked.
* Whether private attachments were protected.
* Whether request history was displayed correctly.
* Whether failed request lookups were handled correctly.
* Whether rate limits were triggered.
* Whether the system exposed only resident-facing information.

---

## 4. Business Constraints

* Residents must be logged in before viewing repair / maintenance requests.
* Residents can only view repair / maintenance requests created by themselves.
* Residents cannot view requests created by other residents.
* Residents cannot access details of unauthorized requests.
* Residents cannot access attachments belonging to other residents’ requests.
* The request list must return only requests created by the currently logged-in resident.
* The request list must be sorted by `createdAt DESC` by default.
* The request list must support pagination.
* The request list should support filtering by:

  * status
  * category
  * priority
* The request list should support searching by:

  * requestCode
  * title
* The request detail must display key request information.
* Request detail should include:

  * request code
  * title
  * category
  * description
  * apartment
  * priority
  * attachments
  * current status
  * submitted date
  * updated date
  * processing history
* Rejected requests should display rejection reason if available.
* Completed requests should display completion note and completed time if available.
* Processing history should be simplified and resident-facing.
* Technical status values should be mapped to friendly display statuses.
* Attachment URLs must not be public.
* Only the resident who created the request and authorized users can view or download attachments.
* If a resident attempts to view a request that does not belong to them, the system must reject access.
* If a request does not exist, the system must return a clear not found error.
* This feature only handles resident viewing and tracking.
* Creating requests is handled in another feature.
* Management Board processing workflow is handled in another feature.
* Notifications are handled in another feature.

---

## 5. Technical Constraints

* APIs must use the project’s standard authentication mechanism.

* Unauthenticated users must not access repair / maintenance request tracking APIs.

* Authenticated users without the `RESIDENT` role must not access resident request tracking APIs through this feature.

* The backend must determine the current resident from the logged-in account.

* The backend must filter request list data by the current resident.

* The backend must validate request ownership before returning request detail.

* The backend must validate request ownership before returning request history.

* The backend must validate request ownership before allowing attachment access.

* The frontend must not be trusted for request access control.

* The request list API must support pagination.

* Default pagination values should be:

```text
page = 0
size = 10
```

* The request list API must sort data by default using:

```text
createdAt DESC
```

* The request list API should support filtering by:

```text
status
category
priority
```

* The request list API should support searching by:

```text
requestCode
title
```

* The request list, request detail, and request history APIs should respond within 500ms at p95 under normal data conditions.

* The system should apply a rate limit of 100 requests per minute per user for read APIs.

* APIs must use Parameterized Queries to prevent SQL Injection.

* List and detail queries must avoid N+1 Queries.

* Recommended indexes include:

```text
residentId
status
category
priority
createdAt
requestCode
```

* Attachment URLs must not be public.

* Attachment access must be protected by authorization rules.

* Only the resident who created the request and authorized users can view attachments.

* The system must map technical statuses to friendly resident-facing statuses.

Status display mapping should include:

| System Status | Display Status          |
| ------------- | ----------------------- |
| `PENDING`     | `Waiting for Reception` |
| `ASSIGNED`    | `Assigned for Handling` |
| `IN_PROGRESS` | `In Progress`           |
| `COMPLETED`   | `Completed`             |
| `REJECTED`    | `Rejected`              |

* If the user is not authenticated, the system must return:

```text
UNAUTHORIZED
```

* If the resident attempts to access a request that does not belong to them, the system must return:

```text
FORBIDDEN
```

* If the request does not exist, the system must return:

```text
MAINTENANCE_REQUEST_NOT_FOUND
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
    "code": "FORBIDDEN",
    "message": "You do not have permission to view this request."
  }
}
```

* Resident-facing request responses should not expose unnecessary internal information.

* Internal staff-only notes should not be exposed unless approved for resident display.

* Passwords, authentication data, and sensitive system data must not be exposed in resident request APIs.

* Important request access events should be auditable if supported.

* Audit Log should store unauthorized access attempts with:

  * Acting user
  * Resident ID
  * Request ID
  * Action type
  * Target entity
  * Result status
  * Action time
  * IP address
  * User agent

---

## 6. Open Questions to Clarify

### Request List Flow

* Should residents see all requests by default or only active requests?
* Should completed and rejected requests be hidden by default after a certain time?
* Should residents be able to sort requests by oldest first?
* Should residents be able to sort requests by priority?
* Should residents be able to filter requests by created date range?
* Should residents be able to filter requests by apartment?
* Should residents with multiple apartments see all their requests together or grouped by apartment?
* Should the system show total request count by status?
* Should the request list show a short description preview?
* Should the request list show attachment count?

### Request Detail Flow

* Should request detail show full apartment information or only apartment name/code?
* Should request detail show the name of the assigned staff or technician?
* Should resident-facing request detail hide internal notes?
* Should completion note be required before a request can be marked as completed?
* Should rejection reason be required before a request can be marked as rejected?
* Should residents be able to download attachments from the request detail page?
* Should residents be able to preview image attachments in the browser?
* Should residents be able to preview PDF attachments in the browser?
* Should residents be able to add extra information after the request has been submitted?

### Processing History

* Which history events should be visible to residents?
* Should internal assignment changes be visible to residents?
* Should technician reassignment be visible to residents?
* Should internal Management Board notes be hidden from residents?
* Should history notes be manually written or automatically generated?
* Should history display both technical status and display status?
* Should processing history be returned inside request detail or through a separate API only?
* Should history be sorted by newest first or oldest first?
* Should history support pagination if there are many updates?

### Status Display

* Who is responsible for approving resident-facing display statuses?
* Should display statuses support Vietnamese and English?
* Should display statuses be fixed in code or configurable by Admin?
* Should `ASSIGNED` be shown to residents or hidden as `In Progress`?
* Should residents see estimated handling time for each status?
* Should residents see delay reason if the request is not completed on time?
* Should emergency requests use different display statuses?

### Search and Filter

* Should keyword search support both request code and title at the same time?
* Should keyword search support description content?
* Should keyword search be case-insensitive?
* Should keyword search support partial match?
* Should filters support multiple statuses at once?
* Should filters support multiple categories at once?
* Should filters support multiple priorities at once?
* Should the API validate invalid filter values?
* Should invalid filter values return empty results or validation errors?

### Access Control

* Should unauthorized request access return `403 FORBIDDEN` or `404 NOT_FOUND` to avoid exposing request existence?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should blocked or suspended resident accounts be allowed to view old requests?
* Should inactive resident accounts be allowed to view request history?
* Should household members be allowed to view requests created by the apartment owner?
* Should tenants and owners have the same visibility rules?
* Should residents be able to view requests created by other members of the same apartment?

### Attachment Security

* Should attachment download access be logged?
* Should attachment URLs expire after a certain time?
* Should attachment files be served through signed URLs?
* Should attachments be stored in private storage only?
* Should residents be allowed to view attachments after the request is closed?
* Should deleted attachments still appear in historical records?
* Should attachments uploaded by Management Board be visible to residents?
* Should attachments uploaded by technicians be visible to residents?

### API Design

* Should the request list API use `/api/v1/maintenance-requests` or `/api/v1/residents/me/maintenance-requests`?
* Should request detail use numeric ID or request code?
* Should request detail API support lookup by `requestCode`?
* Should history be included in detail response by default?
* Should history have a separate endpoint?
* Should the API return full updated status labels together with enum values?
* Should the API use the same response format as other modules?
* Should the API support cursor-based pagination instead of page-based pagination?
* Should the API return available filter options for the frontend?
* Should the API return unread update count in future versions?

### Integration With Other Modules

* Will User Management provide resident account and role mapping?
* Will Apartment Management provide apartment ownership or rental relationship data?
* Will Maintenance Management provide request processing status?
* Will File Management handle attachment access control?
* Will Notification Management notify residents when request status changes?
* Will Audit Log Management record unauthorized access attempts?
* Will Reporting show resident request statistics?
* Will mobile app use the same request tracking API?
* Will Zalo OA, Email, SMS, or Push Notification be integrated in later phases?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Resident creating a repair / maintenance request.
* Resident editing a submitted request.
* Resident canceling a submitted request.
* Resident deleting a submitted request.
* Resident adding more attachments after submission.
* Resident adding comments after submission.
* Resident rating repair service.
* Resident reopening a completed request.
* Management Board receiving new requests.
* Management Board assigning requests.
* Management Board updating request status.
* Management Board rejecting requests.
* Management Board closing requests.
* Technician assignment.
* Automatic technician assignment.
* Technician mobile application.
* Technician work progress update.
* Technician internal notes.
* Repair quotation.
* Repair cost confirmation.
* Online payment for repair costs.
* Service fee management.
* Complaint management.
* Announcement management.
* SMS notification.
* Email notification.
* Zalo OA notification.
* Push notification.
* Internal notification center.
* Emergency alert workflow.
* Statistical reports on maintenance requests.
* Exporting maintenance requests to Excel.
* Exporting maintenance requests to PDF.
* Advanced reporting dashboard.
* Admin category configuration UI.
* Admin status configuration UI.
* Mobile app-specific request tracking flow.
* Offline request tracking.
* Button-level permissions.
* Multi-Factor Authentication.
* Single Sign-On.
