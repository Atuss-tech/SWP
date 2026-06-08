# CONTEXT.md

# Feature: Resident Request Handling

## 1. User Problem / Pain Points

The apartment management system needs a centralized place to receive, review, assign, and track all requests submitted by residents, such as repair requests, incident reports, service support requests, complaints, feedback, or move-in / move-out registration.

Currently, if resident requests are handled manually through phone calls, paper forms, direct messages, Zalo groups, or informal communication channels, the Building Management Board may face many operational problems.

The user is facing the following main problems:

* It is difficult to track all resident requests when there are many buildings, floors, rooms, residents, request types, and staff members.
* Resident requests may be missed, delayed, duplicated, or handled by the wrong person.
* Admin and Building Management users need to quickly search and filter requests by request code, resident name, apartment code, title, description, request type, status, and priority.
* If request status is not updated clearly, residents and managers may not know whether a request is pending, approved, rejected, assigned, in progress, or completed.
* If requests are approved or rejected without proper validation, invalid or incomplete requests may continue to the next handling step.
* If requests are assigned to invalid or unsuitable staff members, the handling process may be delayed or fail.
* If processing history is not stored, the system cannot show who changed the request status, when it changed, and why it changed.
* Other modules such as resident management, apartment management, maintenance, security, notification, staff management, and service operations depend on accurate request data.
* The system needs clear access control so that only authorized users can view, approve, reject, assign, and update resident requests.
* Admin and Building Management users need a safe and transparent way to manage the full request handling workflow from receipt to completion.

---

## 2. Feature Goals

Build a resident request handling feature that includes:

* Resident request list management.
* Request detail viewing.
* Search, filtering, sorting, and pagination for request lists.
* Allow Admin and authorized Building Management users to view resident requests.
* Allow Admin and authorized Building Management users to approve valid pending requests.
* Allow Admin and authorized Building Management users to reject invalid requests with a clear rejection reason.
* Allow Admin and authorized Building Management users to assign approved requests to valid staff members.
* Allow Staff to view and update requests assigned to them.
* Allow Residents to view requests created by themselves.
* Support tracking request progress from submission to completion.
* Support viewing request processing history.
* Ensure only valid status transitions are allowed.
* Ensure assigned staff members exist and have permission to handle the request.
* Ensure every status change is recorded in request history.
* Return clear validation messages and error codes when business rules fail.
* Improve transparency, reduce manual handling, and increase service quality for residents.

---

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and is responsible for controlling the full resident request handling process.

Admin can:

* View the complete resident request list.
* Search requests by request code, resident name, apartment code, title, or description.
* Filter requests by status, request type, priority, building, floor, room, and assigned staff.
* Sort requests by created date, updated date, priority, status, or request type.
* View request details.
* View resident information related to the request.
* View apartment information related to the request.
* Approve valid pending requests.
* Reject invalid or incomplete requests.
* Enter rejection reasons.
* Assign approved requests to valid staff members.
* Reassign requests if needed.
* View request processing history.
* Track request progress.
* Soft close or complete requests if the workflow allows.
* Manage request data safely according to validation and permission rules.

### Building Management Board

The Building Management Board uses resident request data to operate daily apartment management activities such as repair support, incident handling, move-in / move-out coordination, complaint handling, resident support, and internal staff assignment.

Depending on system permission rules, the Building Management Board can:

* View resident requests within the apartment complex they manage.
* Search and filter request data.
* View request details.
* Check whether a request is valid or invalid.
* Approve valid requests.
* Reject invalid requests with a reason.
* Assign approved requests to suitable staff members.
* Track request progress.
* View processing history.
* Coordinate with Staff, Security Guard, Technician, or Finance Staff if the request requires support from other roles.

### Staff

Staff members are responsible for handling requests assigned to them.

Within the scope of this feature, Staff can:

* View requests assigned to them.
* View request details necessary for handling the task.
* Update request handling progress if permission is granted.
* Add processing notes if required.
* Mark a request as in progress or completed if the workflow allows.
* Report problems during request handling.

Staff must not be allowed to view or update requests that are not assigned to them unless they have additional permission.

### Resident

Residents are the users who submit requests to the Building Management Board.

Within the scope of this feature, Residents can:

* View requests created by themselves.
* View the current status of their own requests.
* View rejection reasons if their requests are rejected.
* View basic processing progress if allowed.
* Receive updates through another notification feature if integrated later.

Residents must not be allowed to view requests created by other residents.

Residents must not be allowed to approve, reject, assign, or update request handling information.

### Technician

Technician may need to handle technical or maintenance-related requests.

Within the scope of this feature, Technician can only view necessary request information related to assigned technical tasks if permission is granted.

### Security Guard

Security Guard may need to handle requests related to access control, visitor control, move-in / move-out support, parking, safety incidents, or security reports.

Within the scope of this feature, Security Guard can only view necessary request information related to assigned security tasks if permission is granted.

### Finance Staff

Finance Staff may need to view requests related to service fees, payment confirmation, refund issues, billing complaints, or financial support.

Within the scope of this feature, Finance Staff can only view request data if permission is granted.

---

## 4. Business Constraints

* Only Admin and authorized Building Management users can access the full Resident Request Handling feature.

* Only Admin and authorized Building Management users can view all resident requests.

* Residents can only view requests created by themselves.

* Staff members can only view and update requests assigned to them.

* Unauthenticated users cannot access resident request handling.

* Authenticated users without permission cannot access resident request handling.

* Only Admin and authorized Building Management users can approve resident requests.

* Only Admin and authorized Building Management users can reject resident requests.

* Only Admin and authorized Building Management users can assign requests to staff.

* Request type must use predefined system values only.

* Recommended request types include:

  * `REPAIR`
  * `INCIDENT`
  * `SERVICE_SUPPORT`
  * `COMPLAINT`
  * `FEEDBACK`
  * `MOVE_IN_OUT`
  * `OTHER`

* Request status must use predefined system values only.

* Recommended request statuses include:

  * `PENDING`
  * `APPROVED`
  * `REJECTED`
  * `ASSIGNED`
  * `IN_PROGRESS`
  * `COMPLETED`
  * `CANCELLED`

* Request priority must use predefined system values only.

* Recommended priority values include:

  * `LOW`
  * `NORMAL`
  * `HIGH`
  * `URGENT`

* A request must be linked to a valid resident.

* A request must be linked to a valid apartment.

* A request may be linked to a valid building, floor, room, or apartment depending on the apartment structure module.

* When viewing request detail, the system must return resident information, apartment information, request content, current status, assigned staff, and processing notes.

* Only requests with status `PENDING` can be approved.

* Only requests with status `PENDING` can be rejected.

* Rejection reason is required when rejecting a request.

* Only requests with status `APPROVED` can be assigned to staff.

* When a request is assigned successfully, the request status must change to `ASSIGNED`.

* The assigned staff member must exist.

* The assigned staff member must be active.

* The assigned staff member must have a valid role to handle the request.

* A request cannot be approved if it does not exist.

* A request cannot be rejected if it does not exist.

* A request cannot be assigned if it does not exist.

* A request cannot be assigned to a non-existing staff member.

* Every status change must be saved in the processing history.

* Processing history must include old status, new status, changed by, changed at, and note.

* The system must store audit fields such as `createdAt`, `createdBy`, `updatedAt`, and `updatedBy`.

* The request list must support search, filtering, sorting, and pagination.

* API responses must use consistent success and error structures.

* The system must prevent duplicate requests while approve, reject, assign, or status update actions are processing.

* Request data must be protected because it may contain personal information, apartment information, incident descriptions, or sensitive resident complaints.

---

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms for resident request list APIs.

* Request rate limiting is required to prevent spam, for example 100 requests per minute per user.

* List APIs must support pagination when the data grows large.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Search must support fuzzy matching by:

  * Request code
  * Resident name
  * Phone number
  * Apartment code
  * Request title
  * Request description

* Filtering must support:

  * Request status
  * Request type
  * Priority
  * Building
  * Floor
  * Room
  * Apartment
  * Assigned staff
  * Created date range
  * Updated date range

* Sorting should support:

  * Created date
  * Updated date
  * Priority
  * Request status
  * Request type
  * Resident name
  * Apartment code

* Errors must return clear error codes such as:

  * `INVALID_FILTER`
  * `REQUIRED_FIELD_MISSING`
  * `INVALID_REQUEST_DATA`
  * `INVALID_REQUEST_TYPE`
  * `INVALID_REQUEST_STATUS`
  * `INVALID_REQUEST_PRIORITY`
  * `REQUEST_NOT_FOUND`
  * `RESIDENT_NOT_FOUND`
  * `APARTMENT_NOT_FOUND`
  * `STAFF_NOT_FOUND`
  * `REQUEST_STATUS_INVALID`
  * `REJECT_REASON_REQUIRED`
  * `ASSIGNMENT_NOT_ALLOWED`
  * `DUPLICATE_ACTION`
  * `UNAUTHORIZED`
  * `FORBIDDEN`
  * `INTERNAL_SERVER_ERROR`

* The system must use session-based authentication and must not use JWT if this is a general project constraint.

* The system must use the standard roles:

  * `ADMIN`
  * `MANAGEMENT`
  * `FINANCE`
  * `TECHNICIAN`
  * `GUARD`
  * `RESIDENT`

* Only `ADMIN` and `MANAGEMENT` roles are allowed to fully manage resident requests in this phase.

* Staff roles such as `TECHNICIAN`, `GUARD`, and `FINANCE` may only view or update requests assigned to them if permission is granted.

* User roles without permission must receive HTTP 403 with error code `FORBIDDEN`.

* Unauthenticated users must receive HTTP 401 with error code `UNAUTHORIZED`.

* Missing required fields must return HTTP 400 with error code `REQUIRED_FIELD_MISSING`.

* Invalid request data must return HTTP 400 with error code `INVALID_REQUEST_DATA`.

* Invalid request status must return HTTP 400 with error code `INVALID_REQUEST_STATUS`.

* Invalid request type must return HTTP 400 with error code `INVALID_REQUEST_TYPE`.

* Missing request records must return HTTP 404 with error code `REQUEST_NOT_FOUND`.

* Missing resident records must return HTTP 404 with error code `RESIDENT_NOT_FOUND`.

* Missing apartment records must return HTTP 404 with error code `APARTMENT_NOT_FOUND`.

* Missing staff records must return HTTP 400 or HTTP 404 with error code `STAFF_NOT_FOUND`.

* Invalid status transitions must return HTTP 400 with error code `REQUEST_STATUS_INVALID`.

* Missing rejection reason must return HTTP 400 with error code `REJECT_REASON_REQUIRED`.

* Duplicate approve, reject, assign, or update actions must return HTTP 409 with error code `DUPLICATE_ACTION`.

* Request list responses must be sorted consistently to avoid duplicate or missing records during pagination.

* The system must prevent duplicate requests while data is loading or a write operation is being processed.

* Resident request data must be retrieved from related resident, apartment, building, floor, room, staff, and request history tables.

* Data returned by the API must only serve the purpose of viewing, searching, filtering, approving, rejecting, assigning, updating, and tracking resident requests.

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
    "code": "REQUEST_NOT_FOUND",
    "message": "Request not found"
  }
}
```

---

## 6. Open Questions to Clarify

### Permissions

* Can the Building Management Board view and handle all resident requests, or only requests in the apartment complex they manage?
* Can Finance Staff view requests related to service fees or payment complaints?
* Can Technician view resident phone numbers when handling assigned repair requests?
* Can Security Guard view resident phone numbers when handling access control or move-in / move-out requests?
* Can Residents view the full processing history of their own requests?
* Can Residents see assigned staff information?
* Can Residents cancel their own requests?
* Can Staff update request status, or can only Admin/BQL update status?
* Should permission be role-based only, or should the system support button-level permissions later?
* Should Admin be the only role allowed to reopen, cancel, or force complete requests?

### Request Type

* What are the official request types in the system?
* Are request types fixed, or can Admin configure them?
* Does each request type require different fields?
* For repair requests, are images required?
* For incident reports, are incident time and incident location required?
* For move-in / move-out requests, are move date, time slot, vehicle plate, and item description required?
* Should complaint and feedback be handled in this feature or in a separate feedback module?
* Should emergency requests be treated as a separate request type?

### Request Status Workflow

* What is the final standard list of request statuses?

  * `PENDING`
  * `APPROVED`
  * `REJECTED`
  * `ASSIGNED`
  * `IN_PROGRESS`
  * `COMPLETED`
  * `CANCELLED`

* Should the system support `IN_PROGRESS` and `COMPLETED` statuses in this phase?

* Who can mark a request as `IN_PROGRESS`?

* Who can mark a request as `COMPLETED`?

* Can Admin/BQL reopen a completed request?

* Can a rejected request be resubmitted?

* Can a resident cancel a pending request?

* Can a request be reassigned after it is already assigned?

* Can a request move from `ASSIGNED` back to `APPROVED` if staff assignment is removed?

### Staff Assignment

* Can one request be assigned to multiple staff members?
* Can Admin/BQL reassign a request to another staff member?
* Should the system store old assigned staff and new assigned staff when reassignment happens?
* Should the system check staff availability before assignment?
* Should the system check staff workload before assignment?
* Should staff receive a notification when a request is assigned?
* Can staff reject an assigned request?
* Can staff transfer an assigned request to another staff member?
* Should each request type only allow assignment to specific roles?

### Request Data Model

* Does request data come from a resident request table only, or should each request type have its own detail table?
* Should request attachments be stored in this phase?
* Should request priority be selected by Resident or assigned by Admin/BQL?
* Should request code be generated automatically?
* Should the request code include building or date information?
* Should request description be required for all request types?
* Should the system store location details such as building, floor, room, and apartment?
* Should request data be linked directly to `residentId`, `apartmentId`, `roomId`, or all of them?
* Should request history be stored in the same module or in a shared audit log module?

### Resident Visibility

* Can residents view only request status, or also processing notes?
* Can residents view rejection reasons?
* Can residents view assigned staff name and phone number?
* Can residents update request content after submission?
* Can residents add more information after a request is rejected?
* Can residents rate satisfaction after completion?
* Can residents comment on an in-progress request?

### Attachments

* Can residents upload images or videos when submitting repair or incident requests?
* If attachment upload is supported, what file types are allowed?
* What is the maximum file size?
* How many attachments can one request have?
* Can Staff upload completion images?
* Can Admin/BQL remove inappropriate attachments?
* How long should attachments be stored?

### Notifications

* Should residents receive notifications when their request is approved, rejected, assigned, in progress, or completed?
* Should staff receive notifications when a request is assigned?
* Should Admin/BQL receive notifications when a new urgent request is submitted?
* Will notifications be handled by Email, SMS, Zalo, in-app notification, or all channels?
* Should notification be included in this feature or handled by a separate notification feature?
* Should notification failure affect request status changes?

### SLA and Priority

* Should each request type have an expected resolution time?
* Should urgent requests be highlighted in the request list?
* Should overdue requests be marked automatically?
* Should Admin/BQL receive alerts for overdue requests?
* Should priority be manually selected or automatically calculated?
* Should the system prevent low-priority requests from being marked urgent by residents?

### Audit Log and History

* Should all create, approve, reject, assign, reassign, update, cancel, and complete actions be recorded in the Audit Log?

* What information should the request history store?

  * Acting user
  * Action time
  * Action type
  * Old status
  * New status
  * Old assigned staff
  * New assigned staff
  * Note
  * Rejection reason
  * IP address
  * Login device

* Who has permission to view request-related Audit Logs?

* How long should request history be retained?

* Should request history be exportable?

* Can Admin/BQL delete request history?

### Integration With Other Modules

* Will the Resident Management module provide resident information?
* Will the Apartment Structure module provide building, floor, room, and apartment information?
* Will the Staff Management module provide valid staff users for assignment?
* Will the Notification module send updates when request status changes?
* Will the Maintenance module handle repair-related requests after approval?
* Will the Security module handle incident or move-in / move-out requests?
* Will the Finance module handle requests related to service fees or payment issues?
* Will the Dashboard module show request handling statistics?
* Will request handling performance be used for staff KPI calculation?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Resident-side request creation.
* Direct chat between residents and the Building Management Board.
* Automatic SMS, Email, or Zalo notifications when request status changes.
* Automatic staff assignment using AI.
* Staff workload calculation.
* Staff work schedule integration.
* Request SLA automation.
* Overdue request alerts.
* Satisfaction rating after request completion.
* Uploading multiple images or videos for a request.
* Staff completion image upload.
* Calculating additional service fees generated from requests.
* Payment or refund processing related to requests.
* Advanced request dashboard.
* Staff KPI calculation based on request completion.
* Exporting request reports.
* Importing request data from Excel.
* Exporting request lists to Excel or PDF.
* Advanced Audit Log viewing.
* Button-level permissions.
* Resident complaint escalation workflow.
* Emergency incident response workflow.
* Integration with external systems.
* Single Sign-On.
* Multi-Factor Authentication.
