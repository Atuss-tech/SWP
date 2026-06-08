# CONTEXT.md

# Feature: Building Management Board Sends Notifications To Residents In Assigned Building

## 1. User Problem / Pain Points

The apartment management system needs a secure and clearly scoped way for the Building Management Board to create and send official notifications to residents in the building assigned by Admin.

In daily apartment operations, Building Management Board users often need to notify residents about maintenance schedules, service fee reminders, apartment regulations, technical issues, operational updates, emergency announcements, and other important building information.

If the system does not provide a structured notification feature, the Building Management Board may need to communicate manually through phone calls, paper notices, chat groups, or unofficial channels. This can cause delayed communication, missing information, duplicate messages, wrong recipients, and difficulty tracking who created or sent the notification.

Because each Building Management Board user is assigned to only one building in this phase, the system must strictly ensure that every notification operation is limited to the assigned building only. If the system allows a Management user to manually select or override `buildingId`, they may accidentally or intentionally send notifications to residents in another building.

This creates serious operational and data security risks. Notifications may contain sensitive or important building information, and sending them to the wrong residents can create confusion, complaints, privacy issues, and loss of trust in the management system.

The user is facing the following main problems:

* Building Management Board users need to send official notifications quickly and accurately.
* Residents may miss important announcements if communication is manual.
* Residents may receive notifications that are not related to their building, floor, or apartment.
* Building Management Board users may accidentally send notifications to the wrong building.
* Building Management Board users may accidentally send notifications to the wrong floor.
* Building Management Board users may accidentally send notifications to the wrong apartment.
* The frontend may send an incorrect or manipulated `buildingId`.
* If the backend trusts `buildingId` from the frontend, unauthorized notification sending may occur.
* The system may send notifications to residents outside the Management user’s assigned scope.
* Emergency or urgent notifications may not be handled consistently.
* There may be no clear record of who created, updated, or deleted a notification.
* Unauthorized attempts to send notifications outside the assigned building may be difficult to trace without Audit Log.
* The notification list may show data from other buildings if building scope is not enforced.
* The system needs a reliable way to ensure that every notification operation is limited to the assigned building only.

---

## 2. Feature Goals

Build an assigned building notification management feature that includes:

* Allow Building Management Board users to create notifications only for their assigned building.
* Allow Building Management Board users to send notifications to all active residents in their assigned building.
* Allow Building Management Board users to send notifications to residents on a selected floor within their assigned building.
* Allow Building Management Board users to send notifications to residents of a selected apartment within their assigned building.
* Allow Building Management Board users to view only notifications created within their assigned building.
* Prevent Building Management Board users from sending notifications to another building.
* Prevent Building Management Board users from manually selecting or overriding `buildingId`.
* Automatically determine the assigned `buildingId` from the logged-in Building Management Board account.
* Validate that the selected floor belongs to the assigned building.
* Validate that the selected apartment belongs to the assigned building.
* Validate required notification fields such as title, content, target type, floor number, and apartment ID.
* Support notification priority such as `LOW`, `NORMAL`, `HIGH`, and `URGENT`.
* Return clear error codes when permission or validation rules fail.
* Record unauthorized notification access or sending attempts in Audit Log.
* Record important create, update, and delete notification operations in Audit Log for traceability.
* Ensure that residents only receive notifications relevant to their building, floor, or apartment.
* Keep the feature simple in this phase by excluding SMS, Email, Zalo, real-time push, read/unread tracking, and notification analytics.

---

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and is responsible for assigning buildings to Building Management Board users.

Admin can:

* Create and manage buildings.
* Assign one building to each Building Management Board user.
* Change the assigned building of a Building Management Board user if needed.
* View notification data across buildings if Admin notification management is supported in another phase.
* Review Audit Logs when unauthorized notification access or sending attempts occur.
* Control which Building Management Board user is responsible for which building.

Admin cannot in this phase:

* Create system-wide notifications through this feature.
* Send notifications to all buildings through this feature.
* Use this feature as a global notification broadcast tool.

### Building Management Board / Management

Building Management Board is the primary user of this feature.

Management can:

* Create notifications in the building assigned by Admin.
* Send notifications to all active residents in the assigned building.
* Send notifications to residents on a selected floor in the assigned building.
* Send notifications to residents of a selected apartment in the assigned building.
* View notification list within the assigned building.
* Update notification information if update is included in implementation.
* Delete or deactivate notification records if delete is included in implementation.
* Use notification priority to mark importance.
* Manage official building communication within their assigned scope.

Management cannot:

* Send notifications to another building.
* View notifications from another building.
* Manually change their assigned building.
* Assign a building to themselves.
* Override `buildingId` from the frontend.
* Create notifications for all buildings.
* Send system-wide notifications.
* Send notifications by SMS, Email, or Zalo in this phase.
* Use real-time push notifications in this phase.
* View read/unread status in this phase.
* View notification analytics in this phase.
* Manage resident complaints through this feature.
* Chat directly with residents through this feature.

### Resident

Resident is the receiver of notifications.

Resident may receive notifications about:

* Maintenance schedules
* Service fee notices
* Apartment regulations
* Technical issues
* Operational updates
* Emergency announcements
* General building announcements

Resident cannot in this phase:

* Create notifications.
* Update notifications.
* Delete notifications.
* Manage notification recipients.
* View notification analytics.
* Reply to notifications through chat.
* Send feedback or complaints through this feature.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review notification-related actions and unauthorized access attempts.

This user may need to check:

* Who created a notification.
* Who updated a notification.
* Who deleted a notification.
* Who attempted to send a notification outside the assigned building.
* Which building the notification belonged to.
* Which target type was used.
* Which floor or apartment was selected.
* When the operation happened.
* What data was changed.
* Whether the operation followed permission rules.
* Whether unauthorized access was blocked correctly.

---

## 4. Business Constraints

* Each Building Management Board user can only be assigned to one building in this phase.
* Building Management Board users can only create notifications for their assigned building.
* Building Management Board users can only view notifications from their assigned building.
* Building Management Board users can only send notifications to residents in their assigned building.
* Building Management Board users can only send floor notifications to floors that belong to their assigned building.
* Building Management Board users can only send apartment notifications to apartments that belong to their assigned building.
* Building Management Board users cannot send notifications to another building.
* Building Management Board users cannot create system-wide notifications.
* Building Management Board users cannot manually select or override `buildingId`.
* Building Management Board users cannot assign buildings to themselves.
* Building Management Board users cannot manage multiple buildings in this phase.
* Building Management Board users cannot send notifications by floor-level permission outside their assigned building.
* Building Management Board users cannot send notifications by apartment-level permission outside their assigned building.
* A Building Management Board user who has not been assigned to any building must be denied access.
* The system must not allow Building Management Board users to access notifications from other buildings.
* The system must not allow Building Management Board users to create notifications by sending arbitrary `buildingId`.
* When creating a notification, the system must automatically determine `buildingId` from the authenticated Building Management Board account.
* When sending to `ALL`, the system must target only active residents in the assigned building.
* When sending to `FLOOR`, the selected floor must exist in the assigned building.
* When sending to `APARTMENT`, the selected apartment must exist in the assigned building.
* `title` is required.
* `content` is required.
* `targetType` is required.
* `targetType` must be one of `ALL`, `FLOOR`, or `APARTMENT`.
* `floorNumber` is required when `targetType = FLOOR`.
* `apartmentId` is required when `targetType = APARTMENT`.
* `priority` is optional and defaults to `NORMAL`.
* `priority` must be one of `LOW`, `NORMAL`, `HIGH`, or `URGENT`.
* Unauthorized access and unauthorized notification sending attempts must be rejected.
* Unauthorized access and unauthorized notification sending attempts should be recorded in Audit Log.
* Important create, update, and delete notification operations should be recorded in Audit Log.

---

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.

* Request rate limiting is required to prevent abuse, for example 100 requests per minute per user.

* The system must use authenticated sessions or the project’s standard authentication mechanism.

* Unauthenticated users must not access Management notification APIs.

* Authenticated users without proper permission must be denied access.

* The backend must determine the assigned `buildingId` from the logged-in Building Management Board user.

* The backend must not trust `buildingId` sent from the frontend for Building Management Board users.

* APIs for Management should not require frontend to send `buildingId`.

* If the frontend sends `buildingId`, the backend should either ignore it or reject the request if it conflicts with the assigned building.

* Every request to view, create, update, or delete notification data must validate that the notification belongs to the assigned building.

* Every request to send a notification by floor must validate that the selected floor belongs to the assigned building.

* Every request to send a notification by apartment must validate that the selected apartment belongs to the assigned building.

* If the Building Management Board user has not been assigned a building, the system must return:

```text
BQL_NOT_ASSIGNED_BUILDING
```

* If the Building Management Board user tries to access or modify notification data from another building, the system must return:

```text
ACCESS_DENIED_BUILDING
```

* If the Building Management Board user tries to access or modify a notification outside their assigned building, the system must return:

```text
NOTIFICATION_OUT_OF_SCOPE
```

* If the Building Management Board user tries to send a notification to a floor outside their assigned building, the system must return:

```text
FLOOR_OUT_OF_SCOPE
```

* If the Building Management Board user tries to send a notification to an apartment outside their assigned building, the system must return:

```text
APARTMENT_OUT_OF_SCOPE
```

* If the selected floor does not exist in the assigned building, the system must return:

```text
FLOOR_NOT_FOUND
```

* If the selected apartment does not exist in the assigned building, the system must return:

```text
APARTMENT_NOT_FOUND
```

* If the notification title is empty, the system must return:

```text
NOTIFICATION_TITLE_REQUIRED
```

* If the notification title exceeds the maximum length, the system must return:

```text
NOTIFICATION_TITLE_TOO_LONG
```

* If the notification content is empty, the system must return:

```text
NOTIFICATION_CONTENT_REQUIRED
```

* If the notification content exceeds the maximum length, the system must return:

```text
NOTIFICATION_CONTENT_TOO_LONG
```

* If the target type is missing, the system must return:

```text
NOTIFICATION_TARGET_REQUIRED
```

* If the target type is invalid, the system must return:

```text
NOTIFICATION_TARGET_INVALID
```

* If `targetType = FLOOR` but `floorNumber` is missing, the system must return:

```text
FLOOR_NUMBER_REQUIRED
```

* If `targetType = APARTMENT` but `apartmentId` is missing, the system must return:

```text
APARTMENT_ID_REQUIRED
```

* List APIs for notifications must support pagination.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Search should support keyword matching by:

  * Notification title
  * Notification content
  * Priority
  * Target type

* Filtering should support:

  * Target type
  * Priority
  * Created date
  * Created by
  * Floor number
  * Apartment
  * Notification status if status is implemented

* Sorting should support:

  * Created date
  * Updated date
  * Priority
  * Target type
  * Title

* Errors must return clear error codes such as:

  * `BQL_NOT_ASSIGNED_BUILDING`
  * `ACCESS_DENIED_BUILDING`
  * `PERMISSION_DENIED`
  * `NOTIFICATION_OUT_OF_SCOPE`
  * `FLOOR_OUT_OF_SCOPE`
  * `APARTMENT_OUT_OF_SCOPE`
  * `NOTIFICATION_NOT_FOUND`
  * `FLOOR_NOT_FOUND`
  * `APARTMENT_NOT_FOUND`
  * `NOTIFICATION_TITLE_REQUIRED`
  * `NOTIFICATION_TITLE_TOO_LONG`
  * `NOTIFICATION_CONTENT_REQUIRED`
  * `NOTIFICATION_CONTENT_TOO_LONG`
  * `NOTIFICATION_TARGET_REQUIRED`
  * `NOTIFICATION_TARGET_INVALID`
  * `FLOOR_NUMBER_REQUIRED`
  * `APARTMENT_ID_REQUIRED`
  * `INVALID_NOTIFICATION_DATA`
  * `INVALID_PRIORITY`
  * `INVALID_FILTER_VALUE`
  * `REQUIRED_FIELD_MISSING`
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
    "code": "NOTIFICATION_OUT_OF_SCOPE",
    "message": "You do not have permission to access this notification"
  }
}
```

* Passwords, authentication data, and sensitive resident data must not be exposed in any notification management API response.

* Notification responses should not expose unnecessary resident personal information.

* All unauthorized access attempts should be auditable.

* All create, update, and delete operations should store:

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
  * Target type
  * Target floor, if applicable
  * Target apartment, if applicable
  * Old value
  * New value
  * Action time
  * IP address
  * User agent
  * Result status

---

## 6. Open Questions to Clarify

### Permissions

* Can Admin view and manage all notifications across the system?
* Can Admin create system-wide notifications in a future phase?
* Can each Building Management Board user only manage one assigned building?
* Can one Building Management Board user manage multiple buildings in the future?
* Can Building Management Board users view all notifications in their assigned building?
* Can Building Management Board users update sent notifications?
* Can Building Management Board users delete sent notifications?
* Should Building Management Board users only soft delete notifications?
* Should Building Management Board users be allowed to send urgent notifications without approval?
* Should urgent notifications require Admin approval?
* Should permissions be role-based only, or should the system support button-level permissions later?

### Building Assignment

* Who can assign a building to a Building Management Board user?
* Can Admin change the assigned building of a Building Management Board user?
* If Admin changes the assigned building, should the Building Management Board user immediately lose access to old building notifications?
* Should the system store building assignment history?
* Should the system allow a Building Management Board user without an assigned building to log in but see an empty state?
* Should the system show a clear message when the Building Management Board user has not been assigned any building?

### Notification Creation

* What fields are required when creating a notification?
* Should title and content support rich text, or plain text only?
* Should notification content support images or attachments?
* Should notification content support links?
* Should the system sanitize HTML content to prevent XSS?
* Should the system support notification templates?
* Should the system support draft notifications?
* Should the system support scheduled notifications?
* Should the system support recurring notifications?
* Should notification code be auto-generated by the system?
* Should notification priority affect display order?

### Notification Targeting

* When sending to `ALL`, should the system send to apartment owners only, tenants only, or both?
* If one apartment has multiple residents, should all residents receive the notification?
* Should inactive residents be excluded automatically?
* Should residents who moved out still see old notifications?
* Should `floorNumber` support basement, mezzanine, or special floor names?
* Should the system allow sending to multiple floors at once?
* Should the system allow sending to multiple apartments at once?
* Should the system support resident groups in the future?
* Should the system show estimated receiver count before sending?
* Should the system prevent sending if there are no active residents in the selected target?

### Notification Lifecycle

* Does a notification need status such as `DRAFT`, `SENT`, `CANCELLED`, or `ARCHIVED`?
* Can Building Management Board users edit a notification after sending?
* Can Building Management Board users cancel a notification after sending?
* Can Building Management Board users delete a sent notification?
* Should deleted notifications be soft-deleted or permanently deleted?
* Should the system store notification version history?
* Should notification status history be stored?
* Should the system record the exact send time separately from created time?

### Delivery And Viewing

* Since resident viewing is out of scope, where will sent notifications be stored for future resident access?
* Should the system prepare a recipient table even if resident viewing is not implemented yet?
* Should the system prepare data structure for read/unread tracking even if it is out of scope now?
* Should notifications support push delivery in the future?
* Should notifications support SMS delivery in the future?
* Should notifications support Email delivery in the future?
* Should notifications support Zalo OA delivery in the future?
* Should urgent notifications have different behavior later, such as push notification or SMS?
* Should the system retry failed delivery attempts when external channels are added later?

### Validation

* Should the system trim spaces from title and content?
* Should the system reject title that contains only spaces?
* Should the system reject content that contains only spaces?
* Should title support emoji or special characters?
* Should content support emoji or special characters?
* Should the system validate maximum length for title and content?
* Should the system prevent duplicate notifications with the same title and content in a short time?
* Should `priority` be required or optional?
* Should invalid priority return `INVALID_PRIORITY` or `INVALID_NOTIFICATION_DATA`?
* Should the system allow partial update using PATCH, or only full update using PUT?

### Security

* If frontend sends a `buildingId` that conflicts with the assigned building, should the backend ignore it or return HTTP 403?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should the system rate-limit failed access attempts more strictly?
* Should the system hide whether a notification exists if the notification belongs to another building?
* Should the system return `404 NOT_FOUND` instead of `403 NOTIFICATION_OUT_OF_SCOPE` to avoid leaking data existence?
* Which notification fields are considered sensitive?
* Should notification content be encrypted if it contains sensitive information?
* Should Management users be allowed to include personal resident information inside notification content?

### API Design

* Should the Management API path use `/api/v1/bql/...` or `/api/v1/management/...`?
* Should the system use `BQL` in internal error codes or use English naming like `MANAGEMENT_NOT_ASSIGNED_BUILDING`?
* Should the response always contain `success`, `data`, and `error`?
* Should pagination metadata include `page`, `size`, `totalItems`, and `totalPages`?
* Should notification list support sorting?
* Should notification list support export to Excel?
* Should notification detail and recipient list be returned in one API or separated into two APIs?
* Should soft delete use `DELETE` endpoint or `PATCH status = ARCHIVED` endpoint?
* Should creating and sending a notification be one endpoint or separated into create draft and send endpoints?

### Integration With Other Modules

* Will Resident Management provide the list of active residents for notification targeting?
* Will Apartment Management provide floor and apartment validation?
* Will Service Fee Management create fee reminder notifications automatically?
* Will Maintenance Management create maintenance schedule notifications automatically?
* Will Parking Management send vehicle-related notices?
* Will Security Management send emergency notices?
* Will Reporting use notification count by building, floor, priority, or time range?
* Will Audit Log Management allow Admin to review notification actions?
* Should changes to resident status affect future notification recipients?
* Should the system prevent sending notification to residents with inactive or moved-out status?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Admin creating system-wide notifications.
* Admin sending notifications to all buildings.
* Management viewing notifications from other buildings.
* Management creating notifications for other buildings.
* Management updating notifications from other buildings.
* Management deleting notifications from other buildings.
* Management changing assigned building by themselves.
* Management assigning building permission to themselves or others.
* Management managing multiple buildings.
* Management permission by floor.
* Management permission by room.
* Resident creating notifications.
* Resident updating notifications.
* Resident deleting notifications.
* Resident replying to notifications.
* Resident complaint or request management.
* Chat between residents and Building Management Board.
* SMS notification delivery.
* Email notification delivery.
* Zalo OA notification delivery.
* Real-time push notifications.
* Read/unread notification tracking.
* Notification view-rate statistics.
* Notification delivery-rate statistics.
* Notification templates.
* AI-assisted notification content generation.
* Scheduled notifications.
* Recurring notifications.
* Notification attachments.
* Notification images.
* Notification comments.
* Notification reactions.
* Export notification list to Excel.
* Export notification list to PDF.
* Dashboard statistics for notifications.
* Mobile app notification management flow.
* Multi-building assignment for Management users.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
