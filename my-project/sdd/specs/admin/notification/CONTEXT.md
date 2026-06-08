# CONTEXT.md

## 1. User Problem / Pain Points

The apartment management system needs a centralized notification function so that the Admin and Building Management Board can quickly deliver official information to residents.

Currently, if notifications are not managed clearly, important information such as maintenance schedules, service fee notices, apartment regulations, technical incidents, or emergency announcements may not reach the correct residents in time.

The user is facing the following main problems:

* It is difficult to send official announcements to all residents in a centralized and organized way.
* Manual notification methods may be slow, inconsistent, and difficult to track.
* Residents may miss important information related to maintenance, service fees, apartment regulations, technical issues, or emergencies.
* Admin needs to send notifications to specific groups such as all residents, one building, one floor, or one apartment.
* Notifications may be sent to the wrong target audience if building, floor, or apartment targeting is not validated.
* Incomplete notification data such as missing title, content, or target audience may cause unclear or invalid announcements.
* Unauthorized users must not be allowed to create, update, or delete notifications.
* Residents should only view notifications that are applicable to their own scope.
* Notification actions need to be recorded for auditing and operational transparency.

## 2. Feature Goals

Build a resident notification management feature that includes:

* Creating notifications.
* Sending notifications to all active residents.
* Sending notifications by Building.
* Sending notifications by Floor.
* Sending notifications by Apartment.
* Allow Admin and Building Management users to create notifications.
* Allow Residents to view notifications applicable to them.
* Validate required notification information before sending.
* Validate that the selected target audience exists before sending.
* Prevent unauthorized users from creating, updating, or deleting notifications.
* Store notification creation information such as `createdAt` and `createdBy`.
* Support priority levels for notifications.
* Record create, update, and delete actions in the Audit Log.
* Return clear error messages and error codes when validation or permission rules fail.

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and is responsible for creating and sending official notifications to residents.

Admin can:

* Create a new notification.
* Send notifications to all active residents.
* Send notifications to residents in a specific Building.
* Send notifications to residents on a specific Floor.
* Send notifications to residents in a specific Apartment.
* Set notification priority.
* View notification list.
* Manage notification content according to system rules.
* Ensure notifications are sent to the correct target audience.

### Building Management Board

The Building Management Board uses the notification function to communicate operational information to residents.

Depending on system permission rules, the Building Management Board can:

* Create official apartment management notifications.
* Send maintenance notices.
* Send service fee notices.
* Send apartment regulation announcements.
* Send technical incident notices.
* Send emergency announcements.
* Send notifications to selected resident groups based on Building, Floor, or Apartment.
* View sent notifications if permission is granted.

### Resident

Resident is the receiver of notifications.

Resident can:

* View notifications applicable to their own scope.
* View notifications sent to all residents.
* View notifications sent to their Building.
* View notifications sent to their Floor.
* View notifications sent to their Apartment.

Resident cannot:

* Create notifications.
* Update notifications.
* Delete notifications.
* Send notifications to other residents.

### Finance Staff

Finance Staff may need to create or request service fee-related notices if permission is granted.

Within the scope of this feature, Finance Staff is not allowed to create notifications unless the system explicitly grants notification creation permission.

### Technician

Technician may need to view or request technical incident notices if permission is granted.

Within the scope of this feature, Technician is not allowed to create notifications unless the system explicitly grants notification creation permission.

### Security Guard

Security Guard may need to view emergency or security-related notices if permission is granted.

Within the scope of this feature, Security Guard is not allowed to create notifications unless the system explicitly grants notification creation permission.

## 4. Business Constraints

* Only Admin and authorized Building Management users can create notifications.

* Residents can only view notifications applicable to their own scope.

* Residents cannot create, update, or delete notifications.

* Users without Admin or Building Management permission cannot create notifications.

* Unauthenticated users cannot access notification APIs.

* A notification title is required.

* A notification title must not exceed 255 characters.

* Notification content is required.

* Notification content must not exceed 2000 characters.

* Notification target audience is required.

* Valid `targetType` values include:

  * `ALL`
  * `BUILDING`
  * `FLOOR`
  * `APARTMENT`

* When `targetType = ALL`, the notification must be sent to all active residents.

* When `targetType = BUILDING`, `buildingId` is required.

* When `targetType = FLOOR`, both `buildingId` and `floorNumber` are required.

* When `targetType = APARTMENT`, `apartmentId` is required.

* The system must validate that the selected Building exists before sending a Building notification.

* The system must validate that the selected Floor exists before sending a Floor notification.

* The system must validate that the selected Apartment exists before sending an Apartment notification.

* The system must reject notification creation if the target audience does not exist.

* The system must only send notifications to active residents.

* Notification priority must use predefined system values only.

* Valid priority values include:

  * `LOW`
  * `NORMAL`
  * `HIGH`
  * `URGENT`

* The system must store `createdAt` and `createdBy`.

* Create, update, and delete actions must be recorded in the Audit Log.

* The system must prevent duplicate notification creation requests while processing.

* API responses must use consistent success and error structures.

* Sensitive resident data must not be exposed through notification APIs.

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.

* Request rate limiting is required to prevent spam, for example 100 requests per minute per user.

* All APIs must require authentication.

* The system must use session-based authentication and must not use JWT if this is a general project constraint.

* Notification creation APIs must check role-based permissions before processing.

* The system must use the standard roles:

  * `ADMIN`
  * `MANAGEMENT`
  * `FINANCE`
  * `TECHNICIAN`
  * `GUARD`
  * `RESIDENT`

* Only `ADMIN` and `MANAGEMENT` roles are allowed to create notifications in this phase.

* `RESIDENT` role can only view applicable notifications.

* Notification list APIs should support pagination if the number of notifications grows large.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Notification list should be sorted by creation date in descending order by default.

* Filtering should support:

  * Target type
  * Priority
  * Created date
  * Building
  * Floor
  * Apartment

* Search should support keyword matching by:

  * Notification title
  * Notification content

* Errors must return clear error codes such as:

  * `NOTIFICATION_INVALID_DATA`
  * `NOTIFICATION_TITLE_REQUIRED`
  * `NOTIFICATION_CONTENT_REQUIRED`
  * `NOTIFICATION_TARGET_REQUIRED`
  * `NOTIFICATION_TARGET_NOT_FOUND`
  * `INVALID_NOTIFICATION_PRIORITY`
  * `INVALID_TARGET_TYPE`
  * `NOTIFICATION_NOT_FOUND`
  * `UNAUTHORIZED`
  * `FORBIDDEN`
  * `INTERNAL_SERVER_ERROR`

* Empty notification title must return HTTP 400 with error code `NOTIFICATION_TITLE_REQUIRED`.

* Empty notification content must return HTTP 400 with error code `NOTIFICATION_CONTENT_REQUIRED`.

* Missing target audience must return HTTP 400 with error code `NOTIFICATION_TARGET_REQUIRED`.

* Non-existing Building, Floor, or Apartment target must return HTTP 400 with error code `NOTIFICATION_TARGET_NOT_FOUND`.

* Unauthenticated users must receive HTTP 401 with error code `UNAUTHORIZED`.

* Users without permission must receive HTTP 403 with error code `FORBIDDEN`.

* Invalid notification data must return HTTP 400 with error code `NOTIFICATION_INVALID_DATA`.

* Notification data must be linked to resident scope through Building, Floor, Apartment, or all active residents.

* Residents must only receive or view notifications matching their current apartment scope.

* Create, update, and delete actions must be auditable.

* The system must store at least:

  * Notification title
  * Notification content
  * Target type
  * Target reference
  * Priority
  * Created time
  * Created by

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
    "code": "NOTIFICATION_TARGET_NOT_FOUND",
    "message": "Notification target not found"
  }
}
```

## 6. Open Questions to Clarify

### Permissions

* Can only Admin create notifications, or can Building Management users also create notifications?
* Can Finance Staff create service fee-related notifications?
* Can Technician create technical incident notifications?
* Can Security Guard create emergency or security-related notifications?
* Can Building Management users send notifications only to the apartment complex they manage?
* Can Residents view only their own notifications, or can they view public building-wide announcements?
* Should notification permissions be role-based only, or should the system support button-level permissions later?

### Notification Targeting

* Should `ALL` mean all active residents in the entire system or only one apartment complex?
* If the system supports multiple apartment complexes, should notification targeting require `apartmentComplexId`?
* When sending by Floor, should `buildingId` always be required to avoid duplicate floor numbers across buildings?
* Should notifications support targeting by resident type, such as Owner or Family Member?
* Should notifications support targeting by residence status?
* Should inactive or moved-out residents receive notifications?
* Should residents who recently moved out still be able to view old notifications?

### Notification Content

* Should the notification support attachments?
* Should the notification support images?
* Should the notification support rich text formatting?
* Should the notification support links?
* Should the content be plain text only in this phase?
* Should the system provide templates for common notices such as maintenance, service fee, or emergency notices?
* Should Admin be able to save draft notifications before sending?

### Notification Priority

* What is the final standard list of notification priorities?

  * `LOW`
  * `NORMAL`
  * `HIGH`
  * `URGENT`

* Should `URGENT` notifications be displayed differently in the resident interface?

* Should emergency notifications require additional confirmation before sending?

* Should urgent notifications bypass normal ordering and always appear at the top?

### Notification Lifecycle

* Can Admin update a notification after it has been sent?
* Can Admin delete a notification after it has been sent?
* Should deletion be hard delete or soft delete?
* Should expired notifications be hidden automatically?
* Should the system support scheduled notifications?
* Should notifications have an expiration date?
* Should notifications have a publish status such as Draft, Sent, Cancelled, or Archived?

### Read Status

* Should the system track read/unread status in a later phase?
* Should the system show how many residents have viewed a notification?
* Should each resident have a separate notification-read record?
* Should Admin be able to remind residents who have not read an important notification?

### Audit Log

* What information should the Audit Log store?

  * Acting user
  * Action time
  * Action type
  * Entity type
  * Entity ID
  * Target audience
  * Data before update
  * Data after update
  * IP address
  * Login device

* Who has permission to view notification-related Audit Logs?

* How long should notification Audit Logs be retained?

* Should Audit Logs be exportable?

### Integration With Other Modules

* Will the Resident module provide the list of active residents?
* Will the Apartment Structure module provide Building, Floor, and Apartment targeting data?
* Will the Service Fee module automatically create fee notices?
* Will the Maintenance module automatically create maintenance schedule notices?
* Will the Support Request module create technical incident notices?
* Will the Security module create emergency alerts?
* Should notifications be shown inside the Resident mobile app or web portal?
* Will future phases integrate SMS, Email, Zalo, or push notification services?

## 7. Out of Scope for This Phase

This phase does not handle:

* Tracking read/unread status.
* Statistics on the percentage of residents who viewed the notification.
* Sending SMS messages.
* Sending Email messages.
* Sending Zalo messages.
* Real-time push notifications.
* Chat between residents and the Building Management Board.
* Managing resident requests or feedback.
* AI-assisted notification content generation.
* Notification templates.
* Draft notifications.
* Scheduled notifications.
* Notification expiration.
* Notification attachments.
* Rich text notification editor.
* Resident reply or comment on notifications.
* Automatic notification generation from service fees.
* Automatic notification generation from maintenance schedules.
* Automatic notification generation from support requests.
* Advanced notification analytics.
* Advanced Audit Log viewing.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
