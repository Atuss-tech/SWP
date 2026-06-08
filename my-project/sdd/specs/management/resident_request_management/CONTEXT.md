# CONTEXT.md

# Feature: Management Board Receives And Handles Resident Requests

## 1. User Problem / Pain Points

The apartment management system needs a secure and clearly scoped way for the Management Board to receive, view, approve, reject, assign, and track resident requests within the apartment building or apartment complex assigned by Admin.

In daily apartment operations, residents may submit many types of requests, such as repair requests, incident reports, service support requests, moving-in or moving-out registrations, security reports, sanitation issues, complaints, or general support requests. If these requests are handled manually or without a clear workflow, the Management Board may miss requests, assign them to the wrong staff member, or fail to track the processing status clearly.

Each Management Board user should only handle requests that belong to the building or apartment complex they are responsible for. If the system does not strictly limit the request scope, a Management Board user may accidentally view, approve, reject, or assign requests from another building.

This creates serious operational, privacy, and accountability risks. Resident requests may contain personal information, apartment information, phone numbers, descriptions of private issues, and attached evidence. If request access is not properly controlled, resident privacy may be exposed and management responsibilities between buildings may become unclear.

The user is facing the following main problems:

* Management Board users need a centralized place to view resident requests.
* Management Board users may only be responsible for one assigned apartment building or apartment complex.
* Management Board users must not view requests from buildings they are not responsible for.
* Management Board users must not approve, reject, or assign requests from another building.
* Resident requests may be missed if there is no clear request list and processing status.
* Resident requests may be delayed if they are not assigned to a staff member.
* Invalid or incomplete requests need to be rejected with a clear reason.
* Valid requests need to be approved before they are assigned to staff.
* The system needs to prevent assigning requests before approval.
* The system needs to prevent re-approving, re-rejecting, or incorrectly reassigning requests in invalid statuses.
* Management Board users need to track who approved, rejected, assigned, or updated each request.
* Staff members are shared across the system and are not fixed to a specific building.
* Management Board users should be able to assign approved requests to any valid active staff member in the system.
* The frontend may send an incorrect or manipulated request id.
* If the backend does not validate the request’s building scope, unauthorized access or modification may occur.
* If the backend trusts request data without checking the assigned building, a Management Board user may handle requests outside their responsibility.
* Admin may lose control over which Management Board user is responsible for which building.
* Unauthorized access may be difficult to trace without Audit Log.
* A Management Board user who has not been assigned a building should not be able to access resident request management features.
* The system needs a reliable way to ensure that every request operation is limited to the assigned building only.

---

## 2. Feature Goals

Build a resident request handling feature for the Management Board that includes:

* Allow Management Board users to view only resident requests belonging to the building assigned by Admin.
* Allow Management Board users to view request details only within their assigned building.
* Allow Management Board users to search resident requests by keyword.
* Allow Management Board users to filter resident requests by status.
* Allow Management Board users to filter resident requests by request type.
* Allow Management Board users to filter resident requests by priority.
* Allow Management Board users to approve valid pending resident requests.
* Allow Management Board users to reject invalid resident requests with a required rejection reason.
* Allow Management Board users to assign approved requests to suitable staff members.
* Allow Management Board users to assign requests to any valid active staff member in the system.
* Prevent Management Board users from accessing resident requests from other buildings.
* Prevent Management Board users from approving requests outside their assigned building.
* Prevent Management Board users from rejecting requests outside their assigned building.
* Prevent Management Board users from assigning requests outside their assigned building.
* Prevent Management Board users from assigning requests that have not been approved.
* Prevent assigning requests to non-existing staff members.
* Prevent assigning requests to inactive staff members.
* Automatically determine the assigned building from the logged-in Management Board account.
* Prevent the backend from trusting building scope sent by the frontend.
* Support pagination for resident request lists.
* Return clear error codes when permission or validation rules fail.
* Record approval, rejection, assignment, and status changes in processing history.
* Record unauthorized access attempts in Audit Log.
* Record important request-handling actions in Audit Log for traceability.

---

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and is responsible for assigning buildings or apartment complexes to Management Board users.

Admin can:

* Assign one building or apartment complex to each Management Board user.
* Change the assigned building of a Management Board user if needed.
* View all resident requests across all buildings.
* Review request handling activities across the system.
* Review Audit Logs when unauthorized access or incorrect operations occur.
* Control which Management Board user is responsible for which building.
* Manage global system permissions and request configuration if needed.

### Management Board

Management Board is the user responsible for daily apartment operations within the assigned building or apartment complex.

Management Board can:

* View resident requests in the assigned building.
* View resident request details in the assigned building.
* Search resident requests in the assigned building.
* Filter resident requests by status, request type, and priority.
* Approve valid pending resident requests.
* Reject invalid resident requests with a clear rejection reason.
* Assign approved requests to staff members.
* Assign requests to any valid active staff member in the system.
* View request processing history.
* Track request progress from submission to completion.
* Monitor which requests are pending, approved, assigned, in progress, completed, or rejected.

Management Board cannot:

* View resident requests that do not belong to their assigned building.
* Approve resident requests from another building.
* Reject resident requests from another building.
* Assign resident requests from another building.
* Create resident requests on behalf of residents in this phase.
* Delete resident requests in this phase.
* Force update requests that are already completed or rejected.
* Directly change the building assignment of another Management Board user.
* Manage multiple buildings in this phase.

### Resident

Resident is the user who creates requests in the system.

Resident can:

* Create a request in their own apartment context.
* View requests created by themselves.
* See the current status of their own requests.
* See rejection reason if their request is rejected.
* See basic processing status after the request has been assigned or handled.

Resident cannot:

* View requests created by other residents.
* View all resident requests in the building.
* Approve requests.
* Reject requests.
* Assign requests to staff.
* View internal processing logs meant for Management Board or Admin.

### Staff

Staff is the user responsible for handling requests assigned by the Management Board.

Staff can:

* View requests assigned to them.
* Update handling progress for assigned requests.
* Add processing notes for assigned requests.
* Mark assigned requests as in progress or completed, depending on the workflow.

Staff cannot:

* View all resident requests in the system.
* View requests not assigned to them, unless allowed by another feature.
* Approve resident requests.
* Reject resident requests.
* Assign or reassign resident requests.
* Access Management Board-only request list.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review request handling activities and unauthorized access attempts.

This user may need to check:

* Who viewed a request.
* Who approved a request.
* Who rejected a request.
* Who assigned a request to staff.
* Which staff member was assigned.
* Who updated the request status.
* When the operation happened.
* What note or reason was entered.
* Whether the request belonged to the correct building.
* Whether the operation followed permission rules.
* Whether any unauthorized access attempt occurred.

---

## 4. Business Constraints

* Each Management Board user can only be assigned to one building or apartment complex in this phase.
* Management Board users can only view resident requests from their assigned building.
* Management Board users can only view request details from their assigned building.
* Management Board users can only approve requests from their assigned building.
* Management Board users can only reject requests from their assigned building.
* Management Board users can only assign requests from their assigned building.
* Management Board users cannot access requests from other buildings.
* Management Board users cannot manage multiple buildings in this phase.
* Management Board users cannot be assigned by floor-level permission in this phase.
* Management Board users cannot be assigned by apartment-level permission in this phase.
* A Management Board user who has not been assigned to any building must be denied access.
* A resident request must belong to one apartment, and that apartment must belong to one building or apartment complex.
* Request scope must be validated through the request’s building or apartment complex relationship.
* The system must not allow Management Board users to handle requests by sending arbitrary `buildingId`.
* The backend must determine the assigned building from the logged-in Management Board account.
* Valid requests must be approved before staff assignment.
* Only requests with status `PENDING` can be approved.
* Only requests with status `PENDING` can be rejected.
* Only requests with status `APPROVED` can be assigned to staff.
* When staff assignment is successful, the request status must become `ASSIGNED`.
* Staff members are shared resources across the whole system.
* Staff members are not fixed to one specific building in this phase.
* Management Board users can assign approved requests to any staff member in the system, as long as the staff member exists and is active.
* A request cannot be assigned to a non-existing staff member.
* A request cannot be assigned to an inactive staff member.
* When rejecting a request, the rejection reason is required.
* Unauthorized access and unauthorized modification attempts must be rejected.
* Unauthorized access and unauthorized modification attempts should be recorded in Audit Log.
* Important request actions such as approval, rejection, assignment, and status update should be recorded in Audit Log.
* Every status change should be recorded in request processing history.
* Resident personal information must only be shown to authorized users.

---

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.

* Request rate limiting is required to prevent abuse, for example 100 requests per minute per user.

* The system must use authenticated sessions or the project’s standard authentication mechanism.

* Unauthenticated users must not access Management Board resident request APIs.

* Authenticated users without proper permission must be denied access.

* The backend must determine the assigned `buildingId` or `apartmentComplexId` from the logged-in Management Board user.

* The backend must not trust `buildingId` or `apartmentComplexId` sent from the frontend for Management Board request handling.

* APIs for Management Board should not require the frontend to send `buildingId` or `apartmentComplexId`.

* If the frontend sends `buildingId` or `apartmentComplexId`, the backend should either ignore it or reject the request if it conflicts with the assigned building.

* Every request to view, approve, reject, assign, or view history must validate that the resident request belongs to the assigned building.

* The system does not need to validate staff `buildingId` or `apartmentComplexId` when assigning a request because staff members are shared across the system.

* The system must validate that the assigned staff member exists.

* The system must validate that the assigned staff member is active.

* If the Management Board user has not been assigned a building, the system must return:

```text
MANAGEMENT_NOT_ASSIGNED_BUILDING
```

* If the Management Board user tries to access or modify a request from another building, the system must return:

```text
ACCESS_DENIED_APARTMENT_COMPLEX
```

* If the Management Board user tries to approve, reject, or assign a request in an invalid status, the system must return:

```text
REQUEST_STATUS_INVALID
```

* If the Management Board user tries to assign a request before approval, the system must return:

```text
REQUEST_MUST_BE_APPROVED_BEFORE_ASSIGNMENT
```

* If the Management Board user assigns a request to a staff member that does not exist, the system must return:

```text
STAFF_NOT_FOUND
```

* If the Management Board user assigns a request to an inactive staff member, the system must return:

```text
STAFF_INACTIVE
```

* List APIs for resident requests must support pagination.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Search should support keyword matching by:

  * Request code
  * Resident name
  * Apartment code
  * Request title
  * Request description

* Filtering should support:

  * Request status
  * Request type
  * Priority
  * Created date range
  * Assigned staff

* Sorting should support:

  * Created date
  * Updated date
  * Priority
  * Status
  * Request code

* Errors must return clear error codes such as:

  * `UNAUTHORIZED`
  * `FORBIDDEN`
  * `MANAGEMENT_NOT_ASSIGNED_BUILDING`
  * `ACCESS_DENIED_APARTMENT_COMPLEX`
  * `REQUEST_NOT_FOUND`
  * `REQUEST_STATUS_INVALID`
  * `REQUEST_MUST_BE_APPROVED_BEFORE_ASSIGNMENT`
  * `REJECT_REASON_REQUIRED`
  * `STAFF_NOT_FOUND`
  * `STAFF_INACTIVE`
  * `INVALID_REQUEST_TYPE`
  * `INVALID_PRIORITY`
  * `INVALID_FILTER_VALUE`
  * `REQUIRED_FIELD_MISSING`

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
    "code": "ACCESS_DENIED_APARTMENT_COMPLEX",
    "message": "You do not have permission to access requests belonging to this building"
  }
}
```

* Passwords, authentication data, and sensitive internal user data must not be exposed in any resident request API response.

* Resident private information should only be returned when necessary for request handling.

* All unauthorized access attempts should be auditable.

* All approval, rejection, assignment, and status update operations should store:

  * `createdAt`
  * `createdBy`
  * `updatedAt`
  * `updatedBy`

* Request processing history should store:

  * Request ID
  * Old status
  * New status
  * Changed by
  * Changed by role
  * Note or reason
  * Changed at

* Audit Log should store:

  * Acting user
  * Action type
  * Target entity
  * Target entity ID
  * Old value
  * New value
  * Action time
  * IP address
  * User agent
  * Result status

---

## 6. Open Questions to Clarify

### Permissions

* Can Admin view and manage all resident requests across the system?
* Can each Management Board user only manage one assigned building?
* Can one Management Board user manage multiple buildings in the future?
* Can Management Board users view request details but not approve or reject them in some cases?
* Should permissions be role-based only, or should the system support button-level permissions later?
* Should the system support request-type-level permission later?
* Should some Management Board users only be allowed to view requests but not assign staff?
* Should Staff be allowed to see resident contact information?
* Should Resident be able to see the assigned staff name?

### Building Assignment

* Who can assign a building to a Management Board user?
* Can Admin change the assigned building of a Management Board user?
* If Admin changes the assigned building, should the Management Board user immediately lose access to the old building’s requests?
* Should the system store building assignment history?
* Should the system allow a Management Board user without an assigned building to log in but see an empty state?
* Should the system show a clear message when the Management Board user has not been assigned any building?
* Should historical requests remain visible to the old Management Board user after reassignment?

### Request Workflow

* What are the full allowed request statuses?
* Should the system use `PENDING`, `APPROVED`, `REJECTED`, `ASSIGNED`, `IN_PROGRESS`, and `COMPLETED`?
* Can a rejected request be edited and resubmitted by the resident?
* Can a completed request be reopened?
* Can an assigned request be reassigned to another staff member?
* Can Management Board cancel a request after it has been assigned?
* Should Management Board be able to add internal notes without changing status?
* Should residents be notified when status changes?
* Should residents be able to add comments after submitting a request?

### Request Types

* What are the allowed request types?
* Should request types include `REPAIR`, `COMPLAINT`, `SECURITY`, `SANITATION`, `MOVE_IN_OUT`, and `OTHER`?
* Can Admin configure request types?
* Can different buildings use different request types?
* Should some request types require additional fields?
* Should move-in or move-out requests require moving date, time slot, vehicle plate, and item description?
* Should repair requests require images or attachments?
* Should emergency requests have a separate workflow?

### Staff Assignment

* Are staff members shared across the whole system?
* Can Management Board assign any active staff member?
* Should Management Board see all staff members or only staff members from selected departments?
* Should staff assignment support department filtering?
* Should the system suggest staff members based on request type?
* Should staff workload be checked before assignment?
* Can one request be assigned to multiple staff members?
* Can one staff member reject an assigned request?
* Can staff transfer the request to another staff member?
* Should staff assignment history be stored?

### Validation

* What fields are required when a resident creates a request?
* What fields are required when Management Board approves a request?
* Is approval note required or optional?
* Is rejection reason always required?
* What is the maximum length of rejection reason?
* What is the maximum length of processing note?
* Should the system trim spaces from request title and description?
* Should the system validate uploaded attachment type and size?
* Should the system allow partial update using PATCH?
* Should duplicate requests be detected?

### Security

* If frontend sends a request id belonging to another building, should the backend return HTTP 403 or HTTP 404?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should the system rate-limit failed access attempts more strictly?
* Should the system hide whether a request exists if it belongs to another building?
* Should resident phone number and email be masked for some roles?
* Should attachments be protected by signed URLs or private access control?
* Should request logs be visible to residents, or only simplified status history?

### API Design

* Should the Management Board API path use `/api/v1/bql/...`, `/api/v1/management/...`, or `/api/v1/management-board/...`?
* Should internal error codes use `BQL` or English naming like `MANAGEMENT_BOARD`?
* Should the response always contain `success`, `data`, and `error`?
* Should pagination metadata include `page`, `size`, `totalElements`, and `totalPages`?
* Should the request list support sorting?
* Should the request list support export to Excel?
* Should staff list for assignment use a separate endpoint?
* Should approve and assign be one combined action or two separate actions?
* Should reject use `PATCH /reject` or a generic status update endpoint?
* Should request history use `/logs`, `/history`, or `/timeline`?

### Notifications

* Should residents receive a notification when their request is approved?
* Should residents receive a notification when their request is rejected?
* Should staff receive a notification when a request is assigned?
* Should Management Board receive a notification when staff completes a request?
* Should notifications be sent by in-app notification, Email, SMS, or Zalo?
* Should notification delivery be part of this phase or a separate feature?

### Integration With Other Modules

* Will Resident Management provide resident and apartment information for each request?
* Will Staff Management provide active staff data for assignment?
* Will Notification Management handle status change notifications?
* Will Audit Log record all important request actions?
* Will Maintenance Management depend on repair requests?
* Will Security Management depend on security-related requests?
* Will Move-in/Move-out Management depend on move-related requests?
* Will Reporting use request status and processing time?
* Should completed requests affect staff performance statistics?
* Should request data be used in future dashboard analytics?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Admin assigning Management Board to an apartment building or apartment complex.
* Resident creating a new request.
* Resident editing a submitted request.
* Resident resubmitting a rejected request.
* Resident rating staff or request handling quality.
* Staff updating detailed handling results.
* Staff rejecting an assigned request.
* Staff transferring requests to another staff member.
* Assigning one request to multiple staff members.
* Automatic staff assignment using AI.
* Staff workload balancing.
* Direct chat between residents and Management Board.
* Direct chat between residents and staff.
* Automatic SMS notification.
* Automatic Email notification.
* Automatic Zalo notification.
* Notification delivery tracking.
* Service fee calculation generated from requests.
* Payment collection for paid services.
* Integration with staff work schedules.
* Dashboard for request handling performance statistics.
* Excel import for resident requests.
* Excel export for resident request list.
* Uploading multiple large images or videos for a request.
* Advanced attachment storage management.
* Request reopening workflow.
* Emergency request escalation workflow.
* Multi-building assignment for Management Board users.
* Floor-level request permission.
* Apartment-level request permission.
* Button-level permissions.
* Internal Audit Log viewing UI.
* Single Sign-On.
* Multi-Factor Authentication.
