# Feature: Resident Submits Repair / Maintenance Request

## 1. User Problem / Pain Points

The apartment management system allows residents to submit service-related requests to the Building Management Board.

However, in real apartment operations, residents often encounter repair or maintenance issues related to their own apartment or common building areas. These issues may include electricity problems, water leakage, air conditioner failure, elevator errors, damaged hallway lights, parking area problems, broken shared equipment, or other maintenance needs.

If the system does not provide an official repair / maintenance request submission feature, residents may need to report issues manually through phone calls, direct messages, social groups, emails, or face-to-face communication with the Building Management Board.

This manual reporting process can cause many operational problems. Information may be incomplete, scattered, delayed, or lost. The Building Management Board may not receive enough details to understand the issue clearly. Photos or documents related to the issue may be sent through different channels and become difficult to manage. Residents may also be unsure whether their issue has been officially received.

Because maintenance issues may affect resident comfort, safety, building quality, and service satisfaction, the system needs a formal and structured way for residents to submit repair or maintenance requests.

The user is facing the following main problems:

* Residents need an official channel to submit repair or maintenance issues.
* Residents may currently report issues through phone calls, messages, or direct communication.
* Maintenance information may be lost when reported through informal channels.
* The Building Management Board may receive incomplete issue details.
* Residents may not know whether their request has been received.
* Photos or PDF documents may be scattered across different communication channels.
* The Building Management Board may have difficulty classifying repair and maintenance issues.
* Common area issues may not be recorded properly.
* Apartment-specific issues may be reported without enough apartment information.
* Residents may submit requests for apartments that do not belong to them if access rules are not enforced.
* A resident may accidentally or intentionally submit a request for an unauthorized apartment.
* The system needs to validate required information before creating a request.
* The system needs to prevent unsupported or oversized attachments.
* The Building Management Board needs structured request data for later receiving, assigning, tracking, and reporting.
* The apartment management process becomes less reliable if maintenance requests are not recorded in the system.

---

## 2. Feature Goals

Build a repair / maintenance request submission feature that includes:

* Allow residents to submit repair or maintenance requests.
* Allow residents to report issues related to their own apartment.
* Allow residents to report issues related to common building areas.
* Allow residents to enter a request title.
* Allow residents to select a request category.
* Allow residents to enter a detailed description of the issue.
* Allow residents to select an apartment linked to their account.
* Allow residents to optionally select request priority if supported.
* Allow residents to upload attachments before submitting the request.
* Support JPG, PNG, and PDF attachments.
* Allow residents to preview uploaded attachments before submission.
* Allow residents to remove uploaded attachments before submission.
* Validate all required fields before creating the request.
* Validate that the selected category is supported.
* Validate that the selected apartment belongs to the currently logged-in resident.
* Prevent residents from submitting requests for unauthorized apartments.
* Prevent residents from uploading unsupported file types.
* Prevent residents from uploading files larger than the allowed size.
* Prevent residents from submitting more than the allowed number of attachments.
* Generate a unique request code after successful submission.
* Create the request with initial status `PENDING`.
* Display the resident-facing status as `Waiting for Reception`.
* Return clear success and error responses for the frontend.
* Record audit information when a request is created.
* Reduce manual communication between residents and the Building Management Board.
* Improve maintenance request receiving quality.
* Create a reliable foundation for later request assignment, status tracking, notifications, and reports.

---

## 3. Primary Users

### Resident

Resident is the primary user who submits a repair or maintenance request.

Resident can:

* Log into the system.
* Access the repair / maintenance request creation screen.
* View apartments linked to their account.
* Select an apartment related to the issue.
* Select a request category.
* Enter the request title.
* Enter the issue description.
* Select request priority if the system supports it.
* Upload photos or PDF files as attachments.
* Preview uploaded attachments before submitting.
* Remove uploaded attachments before submitting.
* Submit the repair or maintenance request.
* Receive validation errors if the submitted data is invalid.
* Receive a success message after the request is submitted successfully.

Resident cannot:

* Submit a request without logging in.
* Submit a request for an apartment not linked to their account.
* Manually override apartment ownership rules.
* Submit a request without required fields.
* Submit an unsupported request category.
* Upload unsupported file types.
* Upload files larger than the allowed size.
* Upload more than the allowed number of attachments.
* View or manage requests submitted by other residents through this feature.
* Assign the request to Management Board staff.
* Assign the request to technicians.
* Change the request status through this feature.
* Pay repair fees through this feature.
* Trigger SMS, Zalo, Email, or Push Notification through this feature.

### Building Management Board

Building Management Board is the group that receives resident repair and maintenance information in later workflows.

Building Management Board may need to:

* Receive structured maintenance request information.
* Understand the issue through the title, category, description, apartment, and attachments.
* Use the submitted information for later request handling.
* Classify issues by category.
* Prepare staff or technician assignment in later features.
* Reduce manual request collection from phone calls or messages.
* Improve service quality and resident satisfaction.

Building Management Board cannot in this feature:

* Receive and process the request through a management workflow.
* Assign the request to a staff member.
* Assign the request to a technician.
* Update request status.
* Close or reject the request.
* Request repair payment.
* Send notifications to residents.

### Admin

Admin may supervise system rules, permissions, request categories, and data integrity.

Admin may need to:

* Ensure that request submission rules are enforced.
* Ensure that residents cannot submit requests for unauthorized apartments.
* Maintain supported request categories.
* Monitor abuse or spam if rate limits are triggered.
* Review audit logs if required.
* Confirm that attachment access is secure.
* Ensure that request codes are unique.

Admin cannot in this feature:

* Use the resident submission API to create requests on behalf of residents.
* Bypass resident apartment access validation.
* Process maintenance requests through this feature.
* Assign technicians through this feature.
* Configure notification workflows through this feature.

### System Auditor / Manager

System Auditor or Manager may need to review request creation records and security-related events.

This user may need to check:

* Who created the maintenance request.
* Which apartment the request was created for.
* When the request was created.
* Whether the request was created successfully.
* Whether unauthorized apartment access attempts were blocked.
* Whether attachments were uploaded correctly.
* Whether file upload errors occurred.
* Whether rate limits were triggered.
* Whether audit logs were recorded correctly.

---

## 4. Business Constraints

* Residents must be logged in before creating a repair or maintenance request.
* Residents can only create requests for apartments linked to their own resident account.
* Residents cannot create requests for unauthorized apartments.
* The frontend must not be trusted for apartment ownership validation.
* The backend must validate apartment access permission.
* A maintenance request must contain required fields.
* Required fields include:

  * title
  * category
  * description
  * apartmentId
* The request category must be one of the supported values.
* Supported categories include:

  * `REPAIR`
  * `MAINTENANCE`
  * `ELECTRICAL`
  * `WATER`
  * `AIR_CONDITIONER`
  * `ELEVATOR`
  * `COMMON_AREA`
  * `OTHER`
* A newly created request must have status `PENDING`.
* The resident-facing display status should be `Waiting for Reception`.
* Each request must have a unique request code.
* Recommended request code format is `MR-YYYYMM-XXXX`.
* Example request code: `MR-202607-0001`.
* Attachments are optional.
* If attachments are uploaded, they must follow file rules.
* Maximum 10 attachments are allowed per request.
* Maximum file size is 10MB per file.
* Only JPG, PNG, and PDF files are supported.
* Attachment URLs must not be public.
* Only the resident who created the request and authorized users can view the attachments.
* Residents should be able to preview uploaded attachments before submitting.
* Residents should be able to remove uploaded attachments before submitting.
* If request creation fails, the request must not be partially created.
* If attachment linking fails, the system must not create an inconsistent request.
* If the submitted data is invalid, the system must reject the request.
* If the request is created successfully, the resident should receive a clear success response.
* This feature only handles request submission.
* Request tracking, receiving, assigning, processing, and notification are separate features.

---

## 5. Technical Constraints

* APIs must use the project’s standard authentication mechanism.

* Unauthenticated users must not access maintenance request creation APIs.

* Authenticated users without the `RESIDENT` role must not create resident maintenance requests through this feature.

* The backend must determine the current resident from the logged-in account.

* The backend must validate that `apartmentId` belongs to the current resident.

* The backend must not trust apartment access rules from the frontend.

* Every request to create a maintenance request must validate required fields before saving.

* Every request to create a maintenance request must validate that `title` is not empty.

* Every request to create a maintenance request must validate that `category` is not empty.

* Every request to create a maintenance request must validate that `category` is one of the supported values.

* Every request to create a maintenance request must validate that `description` is not empty.

* Every request to create a maintenance request must validate that `apartmentId` is provided.

* Every request to create a maintenance request must validate apartment access permission.

* Input data must be trimmed to avoid values that contain only blank spaces.

* APIs must use Parameterized Queries to prevent SQL Injection.

* Creating a maintenance request must be handled in a transaction.

* If request creation fails, the maintenance request must not be partially saved.

* If attachment linking fails, the maintenance request must not be saved with broken attachment references.

* A newly created request must be saved with:

```text
PENDING
```

* The resident display status should be:

```text
Waiting for Reception
```

* The system must generate a unique request code.

* Recommended request code format:

```text
MR-YYYYMM-XXXX
```

* Example request code:

```text
MR-202607-0001
```

* The create request API should respond within 500ms at p95, excluding file upload time.

* The system should apply a rate limit of 50 requests per minute per user.

* File upload API must support:

```text
JPG
PNG
PDF
```

* File upload API must reject unsupported file types.

* File upload API must reject files larger than 10MB.

* A maintenance request must not contain more than 10 attachments.

* Attachment URLs must not be public.

* Attachment access must be protected by authorization rules.

* Only the resident who created the request and authorized users can view the attachments.

* If the user is not authenticated, the system must return:

```text
UNAUTHORIZED
```

* If the authenticated user is not allowed to create a resident maintenance request, the system must return:

```text
FORBIDDEN
```

* If required fields are missing, the system must return:

```text
VALIDATION_ERROR
```

* If the submitted category is invalid, the system must return:

```text
INVALID_CATEGORY
```

* If the resident submits a request for an apartment not linked to their account, the system must return:

```text
FORBIDDEN_APARTMENT_ACCESS
```

* If the uploaded file type is not supported, the system must return:

```text
UNSUPPORTED_FILE_TYPE
```

* If the uploaded file exceeds the allowed size, the system must return:

```text
FILE_SIZE_EXCEEDED
```

* If the number of attachments exceeds the allowed limit, the system must return:

```text
ATTACHMENT_LIMIT_EXCEEDED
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
    "code": "VALIDATION_ERROR",
    "message": "Invalid request data."
  }
}
```

* When a request is created, the system must record audit information.

* Audit Log should store:

  * requestId
  * residentId
  * apartmentId
  * action type
  * result status
  * createdAt
  * IP address if supported
  * user agent if supported

---

## 6. Open Questions to Clarify

### Request Submission Flow

* Should residents be allowed to submit requests for common areas without selecting a specific apartment?
* Should `apartmentId` still be required when the category is `COMMON_AREA`?
* Should residents be allowed to save a draft before submitting the request?
* Should residents be allowed to edit the request after submission?
* Should residents be allowed to cancel or delete a submitted request before the Management Board receives it?
* Should the system show a confirmation screen after successful submission?
* Should residents receive a request code immediately after submission?
* Should the system prevent duplicate requests for the same apartment and same issue within a short period?
* Should emergency cases such as fire, flooding, or trapped elevator cases be submitted through this feature?

### Category and Priority

* Who is responsible for approving the final category list?
* Should categories be fixed in code or configurable by Admin?
* Should residents be able to select priority?
* Should priority be assigned automatically by the system?
* Should priority be assigned later by the Management Board?
* What are the allowed priority values?
* Should allowed priority values include:

  * `LOW`
  * `MEDIUM`
  * `HIGH`
  * `URGENT`
* Should emergency requests trigger a different workflow in later features?

### Apartment Access Rule

* Should residents with multiple apartments be able to select any apartment linked to their account?
* Should tenants and owners have the same permission to submit maintenance requests?
* Should household members be allowed to submit requests for the apartment?
* Should inactive resident accounts be allowed to create requests?
* Should blocked or suspended resident accounts be allowed to create requests?
* Should unauthorized apartment access return `403 FORBIDDEN` or `404 NOT_FOUND` to avoid exposing apartment existence?

### Attachment Handling

* Should attachments be uploaded before creating the request?
* Should attachments be uploaded together with the request in one API call?
* Should uploaded attachments be stored temporarily before the request is created?
* If a resident uploads attachments but does not submit the request, when should unused attachments be deleted?
* Should PDF attachments be previewable in the resident interface?
* Should image attachments support preview thumbnails?
* Should the system keep original file names or generate secure file names?
* Should attachment virus scanning be required before storing files?
* Should the system compress uploaded images?
* Should the system support HEIC image files from iPhone in the future?

### Validation

* What is the minimum and maximum length for the title?
* What is the minimum and maximum length for the description?
* Should description support multiple lines?
* Should description support special characters?
* Should the system reject blank-only values after trimming?
* Should request title be unique for the same apartment?
* Should attachment file names have a maximum length?
* Should priority be required or optional?

### Security

* Should failed apartment permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should rate limit violations be recorded?
* Should attachment download access be logged?
* Should attachment URLs expire after a certain time?
* Should attachments be stored in private storage only?
* Should the system scan uploaded files before allowing access?
* Should residents be allowed to access attachments after the request is closed in later features?

### API Design

* Should attachment upload use a separate endpoint before request creation?
* Should the create request API support direct multipart form submission?
* Should the API return the full created request or only summary data?
* Should the API return display labels together with enum values?
* Should the API use the same response format as other modules?
* Should the request code be generated by the application or database?
* Should request code sequence reset every month?
* Should request code sequence be global or per building?
* Should the API support idempotency keys to prevent duplicate submissions caused by double-clicking?

### Integration With Other Modules

* Will User Management provide resident account and role mapping?
* Will Apartment Management provide apartment ownership or rental relationship data?
* Will Building Management Board module receive the request after creation?
* Will Maintenance Management handle request assignment and processing?
* Will Notification Management send confirmation after request creation?
* Will Audit Log Management record request creation actions?
* Will File Management handle attachment storage and access control?
* Will Reporting show maintenance request statistics?
* Will mobile app use the same request creation API?
* Will Zalo OA, Email, SMS, or Push Notification be integrated in later phases?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Residents viewing the list of submitted requests.
* Residents tracking request status.
* Residents viewing request history.
* Residents editing submitted requests.
* Residents cancelling submitted requests.
* Management Board receiving requests.
* Management Board assigning requests.
* Management Board updating request status.
* Management Board rejecting requests.
* Management Board closing requests.
* Technician assignment.
* Automatic technician assignment.
* Dedicated technician application.
* Technician work schedule.
* Technician progress update.
* Repair quotation.
* Repair cost confirmation.
* Online payment for repair fees.
* Service fee management.
* Complaint management.
* Announcement management.
* SMS notification.
* Email notification.
* Zalo OA notification.
* Push notification.
* Internal notification center.
* Emergency alert workflow.
* Resident satisfaction rating after repair completion.
* Exporting maintenance requests to Excel.
* Exporting maintenance requests to PDF.
* Advanced reporting dashboard.
* Admin category configuration UI.
* Mobile app-specific request submission flow.
* Offline request submission.
* Button-level permissions.
* Multi-Factor Authentication.
* Single Sign-On.
