# CONTEXT.md

# Feature: Resident Receives Notifications from Admin or Assigned Building Management Board

## 1. User Problem / Pain Points

The apartment management system needs a reliable way to deliver important information from Admin or the assigned Building Management Board to residents.

In real apartment operations, residents often need to receive announcements related to maintenance schedules, electricity or water interruptions, payment reminders, emergency notices, security updates, facility rules, community events, and other important building information.

If the system does not provide an official notification receiving feature, residents may depend on informal communication channels such as phone calls, printed notices, Zalo groups, Facebook groups, direct messages, or face-to-face communication with the Building Management Board.

This manual communication process can cause many operational problems. Residents may miss important notices. Messages may be sent to the wrong group. Some residents may receive irrelevant information from another apartment complex. The Building Management Board may not know whether residents have seen the announcement. Admin may also have difficulty controlling which residents receive which notifications.

Because apartment notifications may affect resident safety, payment compliance, service quality, and building operations, the system needs a formal and structured way for residents to receive notifications from Admin or the Building Management Board assigned to their apartment complex.

The user is facing the following main problems:

* Residents need an official channel to receive apartment-related notifications.
* Residents may currently receive information through phone calls, printed notices, or social chat groups.
* Important announcements may be missed or delayed.
* Residents may receive notifications that are not related to their apartment complex.
* Residents may not know whether a notification is new or already read.
* Building Management may send information manually and inconsistently.
* Admin may need to send system-wide or targeted notifications.
* Building Management must only send notifications within the apartment complex assigned by Admin.
* Residents must only view notifications that belong to their apartment, floor, building, apartment complex, or all-resident group.
* The system needs to prevent residents from accessing unrelated notifications.
* The system needs to track read and unread status separately for each resident.
* The system needs to provide unread notification count for the resident dashboard.
* The system needs structured notification data for future push notification, email, SMS, Zalo OA, reporting, and confirmation features.
* The apartment management process becomes less reliable if notifications are not recorded and controlled inside the system.

---

## 2. Feature Goals

Build a resident notification receiving feature that includes:

* Allow residents to receive notifications from Admin.
* Allow residents to receive notifications from the Building Management Board assigned to their apartment complex.
* Allow Admin to send notifications to all residents or targeted resident groups.
* Allow Building Management to send notifications only within their assigned apartment complex.
* Allow residents to view their notification list.
* Allow residents to view notification details.
* Display notification title, preview, sender, priority, sent time, and read/unread status.
* Display unread notification count on dashboard or notification icon.
* Mark a notification as read when the resident opens the notification detail.
* Store read/unread status separately for each resident.
* Prevent residents from viewing notifications outside their authorized scope.
* Prevent Building Management from sending notifications to unassigned apartment complexes.
* Support notification targeting by all residents, apartment complex, building, floor, or apartment.
* Return clear success and error responses for the frontend.
* Reduce manual communication between residents and Building Management.
* Improve information delivery accuracy.
* Create a reliable foundation for later push notifications, email, SMS, Zalo OA, read confirmation, and notification reports.

---

## 3. Primary Users

### Resident

Resident is the primary user who receives and views notifications.

Resident can:

* Log into the system.
* Open the notification list.
* View notifications sent to their apartment complex.
* View notifications sent to their building.
* View notifications sent to their floor.
* View notifications sent to their apartment.
* View notifications sent to all residents.
* Open notification details.
* See whether a notification is read or unread.
* See unread notification count.
* Have a notification automatically marked as read after opening its detail.

Resident cannot:

* View notifications from another apartment complex.
* View notifications from another building if they are not included in the target scope.
* View notifications from another floor if they are not included in the target scope.
* View notifications from another apartment if they are not included in the target scope.
* Create notifications.
* Edit notifications.
* Delete system notifications.
* Manually change notification sender information.
* Manually override read/unread records of other residents.
* Access notification attachments if attachment support is not included in this phase.
* Reply to notifications through this feature.

### Admin

Admin is the system-level user who can send and manage notifications across the whole apartment management system.

Admin can:

* Send notifications to all residents.
* Send notifications to a specific apartment complex.
* Send notifications to a specific building.
* Send notifications to a specific floor.
* Send notifications to a specific apartment.
* Send high-priority or urgent notifications if priority is supported.
* Supervise notification delivery rules.
* Review notification audit logs if supported.
* Ensure that residents receive correct system announcements.

Admin cannot in this feature:

* Use the resident notification API as a resident.
* Bypass audit logging rules if audit logging is required.
* Confirm that residents have read notifications unless read confirmation is developed as a separate feature.
* Send external SMS, Email, Zalo OA, or Push Notification if those channels are out of scope.

### Building Management Board

Building Management Board is the operational user assigned by Admin to manage one apartment complex.

Building Management Board can:

* Send notifications to residents in the apartment complex assigned by Admin.
* Send notifications to a building, floor, or apartment within their assigned apartment complex.
* Communicate maintenance notices, service updates, payment reminders, or internal building announcements.
* Reduce manual communication through calls, printed notices, or chat groups.

Building Management Board cannot:

* Send notifications to residents outside the apartment complex assigned by Admin.
* Send system-wide notifications to all apartment complexes unless explicitly allowed by Admin.
* Access notification data of unassigned apartment complexes.
* Modify notifications created by Admin unless permission is granted.
* Manage resident read/unread status manually.
* Send SMS, Email, Zalo OA, or Push Notification through this feature.

### System Auditor / Manager

System Auditor or Manager may need to review notification-related records and security events.

This user may need to check:

* Who created the notification.
* Which role created the notification.
* Which target group received the notification.
* When the notification was sent.
* Whether the notification was created successfully.
* Whether unauthorized notification access attempts were blocked.
* Whether Building Management attempted to send notifications outside their assigned apartment complex.
* Whether resident read status was recorded correctly.
* Whether notification access rules worked correctly.
* Whether audit logs were recorded correctly.

---

## 4. Business Constraints

* Residents must be logged in before viewing notifications.

* Residents can only view notifications that match their authorized scope.

* Authorized notification scopes include:

  * All residents
  * Resident’s apartment complex
  * Resident’s building
  * Resident’s floor
  * Resident’s apartment

* Residents cannot view notifications from another apartment complex unless the notification is sent to all residents.

* Residents cannot create, edit, or delete notifications through this feature.

* Admin can send notifications across the whole system.

* Building Management can only send notifications within the apartment complex assigned by Admin.

* The frontend must not be trusted for notification access validation.

* The backend must validate resident access permission before returning notification data.

* The backend must validate Building Management assignment before delivering notifications.

* A notification must contain required fields.

* Required fields include:

  * title
  * content
  * senderId
  * senderRole
  * targetType
  * targetId or all-resident target
  * createdAt

* Supported sender roles include:

  * `ADMIN`
  * `BUILDING_MANAGEMENT`

* Supported target types include:

  * `ALL`
  * `APARTMENT_COMPLEX`
  * `BUILDING`
  * `FLOOR`
  * `APARTMENT`

* Supported notification priorities may include:

  * `LOW`
  * `NORMAL`
  * `HIGH`
  * `URGENT`

* A new notification must be displayed as unread for each receiving resident.

* Read/unread status must be stored separately for each resident.

* If one resident reads a notification, it must not affect the read status of other residents.

* Notification list must be sorted by newest first.

* Notification list must support pagination.

* The system must prevent duplicate resident notification records for the same resident and notification.

* If a resident tries to access an unauthorized notification, the system must reject the request.

* If a notification does not exist, the system must return a clear not-found error.

* If the user is not authenticated, the system must return an unauthorized error.

* This feature only handles resident notification receiving and viewing.

* Notification creation screen, external delivery channels, scheduling, templates, and resident replies are separate features.

---

## 5. Technical Constraints

* APIs must use the project’s standard authentication mechanism.

* Unauthenticated users must not access resident notification APIs.

* Authenticated users without the `RESIDENT` role must not use resident notification APIs unless explicitly allowed.

* The backend must determine the current resident from the logged-in account.

* The backend must determine the resident’s apartment, floor, building, and apartment complex from trusted database records.

* The backend must not trust apartment scope or building scope from the frontend.

* Every request to view notification details must validate notification access permission.

* Every request to mark a notification as read must validate that the notification belongs to the current resident.

* Input parameters must be validated before processing.

* APIs must use Parameterized Queries to prevent SQL Injection.

* Notification list API must support pagination.

* Notification list API should support filtering by read status if required.

* Notification list API should support sorting by created time descending.

* The unread count API should be optimized because it may be called frequently on dashboard load.

* The notification list API should respond within 500ms at p95 under normal traffic.

* The unread count API should respond within 500ms at p95 under normal traffic.

* The system should apply a rate limit of 100 requests per minute per user.

* Creating resident notification records for a large target group should use batch insert or background job processing.

* The system must prevent duplicate delivery records for the same resident and notification.

* The system must store read status in a separate resident notification table.

* A resident notification record should include:

  * notificationId
  * residentId
  * isRead
  * readAt
  * createdAt

* If the user is not authenticated, the system must return:

```text
UNAUTHORIZED
```

* If the authenticated user does not have permission, the system must return:

```text
FORBIDDEN
```

* If the notification ID is invalid, the system must return:

```text
INVALID_NOTIFICATION_ID
```

* If the notification does not exist, the system must return:

```text
NOTIFICATION_NOT_FOUND
```

* If the resident tries to access an unrelated notification, the system must return:

```text
NOTIFICATION_ACCESS_DENIED
```

* If notification data cannot be loaded due to a system error, the system must return:

```text
NOTIFICATION_LOAD_FAILED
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
    "code": "NOTIFICATION_ACCESS_DENIED",
    "message": "You do not have permission to view this notification."
  }
}
```

* When a notification is created, sent, viewed, or marked as read, the system should record audit information if audit logging is enabled.

Audit Log should store:

* notificationId
* residentId if the action is resident-specific
* senderId if the action is sender-specific
* senderRole
* targetType
* targetId
* action type
* result status
* createdAt
* IP address if supported
* user agent if supported

---

## 6. Open Questions to Clarify

### Notification Receiving Flow

* Should residents receive notifications immediately after Admin or Building Management sends them?
* Should notifications be created for each resident at send time or generated dynamically when residents open the notification list?
* Should residents be allowed to delete notifications from their own view?
* Should residents be allowed to archive notifications?
* Should residents be allowed to pin important notifications?
* Should the system show a popup for urgent notifications?
* Should the system show unread notification count on every page header?
* Should residents receive notifications for previous apartments after moving to a new apartment?
* Should residents be able to search notification history?
* Should residents be able to filter notifications by read/unread status?
* Should residents be able to filter notifications by priority or category?

### Sender and Permission Rules

* Should Admin be allowed to send notifications to all apartment complexes?
* Should Building Management be allowed to send notifications only to one assigned apartment complex?
* Can one Building Management user be assigned to more than one apartment complex in the future?
* Should Building Management be able to send notifications to a specific floor or apartment?
* Should Building Management be allowed to edit notifications after sending?
* Should Admin be able to edit notifications created by Building Management?
* Should notification edits be visible to residents?
* Should edited notifications be marked as unread again?
* Should deleted notifications still appear in audit logs?
* Should unauthorized sender attempts trigger an Admin warning?

### Notification Content

* What is the minimum and maximum length for notification title?
* What is the minimum and maximum length for notification content?
* Should notification content support rich text?
* Should notification content support line breaks?
* Should notification content support images or PDF attachments?
* Should notification content support links?
* Should notification content support categories?
* Should notification priority be required or optional?
* Should emergency notifications require a confirmation step before sending?
* Should the system support notification templates?

### Read Status and Confirmation

* Should opening notification detail automatically mark the notification as read?
* Should residents be able to manually mark a notification as unread?
* Should important notifications require residents to confirm that they have read the message?
* Should Admin or Building Management be able to see read rate statistics?
* Should read status be stored forever?
* Should read status be deleted if the notification is deleted?
* Should unread count include archived notifications?
* Should unread count include urgent notifications separately?

### Security

* Should unauthorized notification access return `403 FORBIDDEN` or `404 NOT_FOUND` to avoid exposing notification existence?
* Should failed access attempts be recorded in Audit Log?
* Should repeated unauthorized attempts trigger account protection?
* Should notification detail access be logged?
* Should resident read status update be logged?
* Should notifications contain sensitive data?
* Should confidential notifications have stricter access rules?
* Should attachment URLs expire if attachment support is developed later?

### API Design

* Should notification list and unread count be separate APIs?
* Should notification detail API automatically mark the notification as read?
* Should mark-as-read be a separate endpoint?
* Should the API return sender display name and sender role together?
* Should the API return target information to residents?
* Should the API return display labels together with enum values?
* Should notification priority be returned as enum only or enum plus display label?
* Should the API support cursor pagination instead of page-based pagination?
* Should the API support idempotency for mark-as-read requests?
* Should the system use WebSocket for real-time notification updates in the future?

### Integration With Other Modules

* Will User Management provide resident account and role mapping?
* Will Apartment Management provide apartment, floor, building, and apartment complex relationships?
* Will Building Management Assignment module provide assigned apartment complex data?
* Will Notification Management handle notification creation and delivery?
* Will Audit Log Management record notification-related actions?
* Will File Management handle attachments if supported later?
* Will Payment Management trigger payment reminder notifications?
* Will Maintenance Management trigger repair or maintenance status notifications?
* Will Announcement Management share the same notification infrastructure?
* Will mobile app use the same notification APIs?
* Will Zalo OA, Email, SMS, or Push Notification be integrated in later phases?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Admin notification creation screen.
* Building Management notification creation screen.
* Notification approval workflow.
* Notification scheduling.
* Notification templates.
* Notification attachments.
* Resident replies to notifications.
* Resident comments on notifications.
* Resident reactions to notifications.
* Read confirmation reports.
* Notification analytics dashboard.
* Push notification on mobile app.
* Email notification.
* SMS notification.
* Zalo OA notification.
* WebSocket real-time notification.
* External communication channels.
* Notification translation or multilingual content.
* Advanced notification segmentation.
* Notification category management UI.
* Resident notification archive.
* Resident notification search.
* Notification export to Excel.
* Notification export to PDF.
* Automatic reminder notifications.
* Payment reminder automation.
* Maintenance status notification automation.
* Emergency alert workflow.
* Button-level permissions.
* Multi-Factor Authentication.
* Single Sign-On.
