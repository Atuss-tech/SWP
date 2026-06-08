````md
# CONTEXT.md

# Feature: Management Board Views And Manages Residents In Assigned Building

## 1. User Problem / Pain Points

The apartment management system needs a secure and clearly scoped way for the Building Management Board to view and manage residents in the building assigned by Admin.

In apartment operations, each Management user should only be responsible for one specific assigned building or apartment complex. If the system does not strictly limit the data scope, a Management user may accidentally view, create, update, or delete resident information that belongs to another building.

This creates serious data security and operational risks. Resident data is sensitive and is directly related to many other modules such as apartment management, service fee management, parking management, contract management, maintenance, security, notifications, and reporting. If resident data is created or updated incorrectly, many downstream modules may also become inaccurate.

The user is facing the following main problems:

* Management users may view resident data that they are not responsible for.
* Management users may accidentally create residents in the wrong building.
* Management users may accidentally create family members in the wrong apartment.
* Management users may update resident information that belongs to another building.
* Management users may update residence status of residents from another building.
* Management users may delete or deactivate residents outside their assigned building.
* The frontend may send an incorrect or manipulated `buildingId`.
* If the backend trusts `buildingId` from the frontend, unauthorized data access or modification may occur.
* Admin may lose control over which Management user is responsible for which building.
* Resident data between buildings may become mixed or inconsistent.
* Unauthorized access may be difficult to trace without Audit Log.
* A Management user who has not been assigned a building should not be able to access resident data.
* The system needs a reliable way to ensure that every resident operation is limited to the assigned building only.

---

## 2. Feature Goals

Build an assigned resident management feature that includes:

* Allow Management users to view only residents in the building assigned by Admin.
* Allow Management users to view the resident list only within their assigned building.
* Allow Management users to view owner details only within their assigned building.
* Allow Management users to view family members of an owner only within their assigned building.
* Allow Management users to search residents only within their assigned building.
* Allow Management users to filter residents only within their assigned building.
* Allow Management users to create new residents only in apartments that belong to their assigned building.
* Allow Management users to create family members only in apartments that belong to their assigned building.
* Allow Management users to update resident information only within their assigned building.
* Allow Management users to update residence status only for residents in their assigned building.
* Allow Management users to soft delete residents only within their assigned building.
* Prevent Management users from accessing residents that belong to other buildings.
* Prevent Management users from creating residents in apartments that belong to other buildings.
* Prevent Management users from updating or deleting residents that belong to other buildings.
* Prevent the backend from trusting `buildingId` sent by the frontend.
* Automatically determine the assigned `buildingId` from the logged-in Management account.
* Support searching, filtering, and pagination for resident lists.
* Return clear error codes when permission or validation rules fail.
* Record unauthorized access attempts in Audit Log.
* Record important create, update, status update, and delete operations in Audit Log for traceability.

---

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and is responsible for assigning buildings to Management users.

Admin can:

* Create and manage buildings.
* Assign one building to each Management user.
* Change the assigned building of a Management user if needed.
* View all residents in the system.
* Manage residents across all buildings.
* Review resident data across all buildings.
* Review Audit Logs when unauthorized access or incorrect operations occur.
* Control which Management user is responsible for which building.

### Building Management Board / Management

Management is the user responsible for daily apartment operations within the assigned building.

Management can:

* View the building assigned by Admin.
* View the list of residents in the assigned building.
* View resident details in the assigned building.
* View owner details in the assigned building.
* View family members of an owner in the assigned building.
* Search residents in the assigned building.
* Filter residents in the assigned building.
* Create new residents in apartments belonging to the assigned building.
* Create family members in apartments belonging to the assigned building.
* Update resident information in the assigned building.
* Update residence status of residents in the assigned building.
* Soft delete residents in the assigned building.

Management cannot:

* View residents that are not assigned to their building.
* Create residents in another building.
* Create family members in another building.
* Update residents in another building.
* Update residence status of residents in another building.
* Delete or deactivate residents in another building.
* Manually change their assigned building.
* Assign a building to themselves.
* Manage residents across all buildings.
* Hard delete residents in this phase.
* Transfer residents to another building in this phase.

### Resident

Resident is not a primary user of this feature.

Resident data is managed by Admin or Management, but residents do not directly manage this feature in this phase.

Resident data may be used by other modules such as service fee management, maintenance, notification, parking, and security.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review resident data changes and unauthorized access attempts.

This user may need to check:

* Who created a resident.
* Who updated a resident.
* Who updated residence status.
* Who soft deleted a resident.
* Who attempted to access resident data from another building.
* When the operation happened.
* What data was changed.
* Whether the operation followed permission rules.
* Whether unauthorized access was blocked correctly.

---

## 4. Business Constraints

* Each Management user can only be assigned to one building in this phase.
* Management users can only view residents from their assigned building.
* Management users can only create residents in apartments belonging to their assigned building.
* Management users can only create family members in apartments belonging to their assigned building.
* Management users can only update residents in their assigned building.
* Management users can only update residence status of residents in their assigned building.
* Management users can only soft delete residents in their assigned building.
* Management users cannot view residents from other buildings.
* Management users cannot create residents in another building.
* Management users cannot update residents in another building.
* Management users cannot delete or deactivate residents in another building.
* Management users cannot hard delete residents in this phase.
* Management users cannot transfer residents to another building in this phase.
* Management users cannot manage multiple buildings in this phase.
* Management users cannot be assigned by floor-level permission in this phase.
* Management users cannot be assigned by room-level permission in this phase.
* A Management user who has not been assigned to any building must be denied access.
* The system must not allow Management users to access residents from other buildings.
* The system must not allow Management users to create or update data by sending arbitrary `buildingId`.
* When creating a resident, the system must automatically validate that the selected apartment belongs to the Management user’s assigned building.
* When creating a family member, the selected apartment or owner must belong to the Management user’s assigned building.
* When updating a resident and changing `apartmentId`, the new apartment must also belong to the same assigned building.
* Resident phone number must not be duplicated if the business rule requires unique phone numbers.
* Resident email must not be duplicated if the business rule requires unique emails.
* Owner cannot be deleted if there are still active family members in the apartment.
* Unauthorized access and unauthorized modification attempts must be rejected.
* Unauthorized access and unauthorized modification attempts should be recorded in Audit Log.
* Important create, update, status update, and delete operations should be recorded in Audit Log.

---

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.

* Request rate limiting is required to prevent abuse, for example 100 requests per minute per user.

* The system must use authenticated sessions or the project’s standard authentication mechanism.

* Unauthenticated users must not access Management resident APIs.

* Authenticated users without proper permission must be denied access.

* The backend must determine the assigned `buildingId` from the logged-in Management user.

* The backend must not trust `buildingId` sent from the frontend for Management users.

* APIs for Management should not require frontend to send `buildingId`.

* If the frontend sends `buildingId`, the backend should either ignore it or reject the request if it conflicts with the assigned building.

* Every request to view, create, update, update status, or delete resident data must validate that the resident belongs to the assigned building.

* Every request to create or update a resident must validate that the selected apartment belongs to the assigned building.

* If the Management user has not been assigned a building, the system must return:

```text
BQL_NOT_ASSIGNED_BUILDING
````

* If the Management user tries to access or modify resident data from another building, the system must return:

```text
ACCESS_DENIED_BUILDING
```

* If the Management user tries to access or modify a resident outside their assigned building, the system must return:

```text
RESIDENT_OUT_OF_SCOPE
```

* If the Management user tries to create or update a resident in an apartment outside their assigned building, the system must return:

```text
APARTMENT_OUT_OF_SCOPE
```

* List APIs for residents must support pagination.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Search should support keyword matching by:

  * Resident full name
  * Phone number
  * Email
  * Apartment code
  * Room code

* Filtering should support:

  * Resident type
  * Floor
  * Room
  * Apartment
  * Residence status

* Sorting should support:

  * Full name
  * Floor
  * Room
  * Resident type
  * Residence status
  * Created date
  * Updated date

* Errors must return clear error codes such as:

  * `BQL_NOT_ASSIGNED_BUILDING`
  * `ACCESS_DENIED_BUILDING`
  * `PERMISSION_DENIED`
  * `RESIDENT_OUT_OF_SCOPE`
  * `OWNER_OUT_OF_SCOPE`
  * `APARTMENT_OUT_OF_SCOPE`
  * `RESIDENT_NOT_FOUND`
  * `OWNER_NOT_FOUND`
  * `APARTMENT_NOT_FOUND`
  * `RESIDENT_DUPLICATED`
  * `OWNER_HAS_ACTIVE_MEMBERS`
  * `INVALID_RESIDENT_DATA`
  * `INVALID_RESIDENCE_STATUS`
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
    "code": "RESIDENT_OUT_OF_SCOPE",
    "message": "You do not have permission to access this resident"
  }
}
```

* Passwords, authentication data, and sensitive user data must not be exposed in any resident management API response.

* All unauthorized access attempts should be auditable.

* All create, update, status update, and delete operations should store:

  * `createdAt`
  * `createdBy`
  * `updatedAt`
  * `updatedBy`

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

* Can Admin view and manage all residents across the system?
* Can each Management user only manage one assigned building?
* Can one Management user manage multiple buildings in the future?
* Can Management users view all residents in their assigned building?
* Can Management users create new residents directly, or should new residents require Admin approval?
* Can Management users delete residents, or only deactivate them?
* Should Management users be allowed to view sensitive resident fields?
* Should the system support floor-level resident management permission later?
* Should the system support room-level resident management permission later?
* Should permissions be role-based only, or should the system support button-level permissions later?

### Building Assignment

* Who can assign a building to a Management user?
* Can Admin change the assigned building of a Management user?
* If Admin changes the assigned building, should the Management user immediately lose access to residents in the old building?
* Should the system store building assignment history?
* Should the system allow a Management user without an assigned building to log in but see an empty state?
* Should the system show a clear message when the Management user has not been assigned any building?

### Resident Management

* What fields are required when creating a resident?
* What fields are required when updating a resident?
* Should resident phone number be globally unique across the whole system?
* Should resident email be globally unique across the whole system?
* Should resident phone number and email be unique only within one building?
* Should family members require unique phone numbers and emails?
* Should resident code be auto-generated by the system?
* Should resident code be unique across the whole system?
* Should the system allow two owners in one apartment?
* Should the system allow one resident to belong to multiple apartments?
* Should Management users be allowed to move a resident from one apartment to another within the same building?
* Should moving a resident to another building be handled by Admin only?
* Should resident creation automatically create a login account?
* Should family members have login accounts?
* Should resident profile include identity card or citizen ID information?
* Should resident profile include vehicle information?
* Should resident profile include emergency contact information?

### Owner And Family Member Rules

* What is the exact difference between Owner and Family Member?
* Can a Family Member become an Owner?
* Can an Owner be changed to a Family Member?
* Can one apartment have multiple family members?
* Can one apartment have no owner?
* Can one owner have no family members?
* Should deleting an owner automatically affect family members?
* Should the system block owner deletion until family members are handled manually?
* Should family members be moved out automatically when the owner moves out?
* Should each family member have a relationship field?
* What are the allowed relationship values?

### Residence Status

* What are the allowed residence statuses?
* Should residence status include `ACTIVE`, `MOVED_OUT`, and `INACTIVE`?
* Should the system support temporary residence status?
* Should the system support tenant status?
* Should the system support owner-occupied and rented status separately?
* Should inactive residents be visible by default or only when the INACTIVE filter is enabled?
* When a resident moves out, is `moveOutDate` required?
* Should the system store move-in date and move-out date?
* Should the system store residence status history?

### Validation

* Should the system trim spaces from full name, phone number, and email?
* Should the system validate phone number format?
* Should the system validate email format?
* Should the system validate maximum length for full name, email, and phone number?
* Should the system validate date of birth?
* Should the system prevent future date of birth?
* Should the system validate move-in date and move-out date?
* Should move-out date be greater than or equal to move-in date?
* Should the system allow partial update using PATCH, or only full update using PUT?

### Security

* If frontend sends a `buildingId` that conflicts with the assigned building, should the backend ignore it or return HTTP 403?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should the system rate-limit failed access attempts more strictly?
* Should the system hide whether a resident exists if the resident belongs to another building?
* Should the system return `404 NOT_FOUND` instead of `403 RESIDENT_OUT_OF_SCOPE` to avoid leaking data existence?
* Which resident fields are considered sensitive?
* Should Management users be allowed to view ID card number, date of birth, or personal documents?

### API Design

* Should the Management API path use `/api/v1/bql/...` or `/api/v1/management/...`?
* Should the system use `BQL` in internal error codes or use English naming like `MANAGEMENT_NOT_ASSIGNED_BUILDING`?
* Should the response always contain `success`, `data`, and `error`?
* Should pagination metadata include `page`, `size`, `totalItems`, and `totalPages`?
* Should resident list support sorting?
* Should resident list support export to Excel?
* Should owner details and family member list be returned in one API or separated into two APIs?
* Should soft delete use `DELETE` endpoint or `PATCH status = INACTIVE` endpoint?

### Integration With Other Modules

* Will Service Fee Management depend on resident data from this feature?
* Will Parking Management link vehicles to residents?
* Will Contract Management link contracts to residents?
* Will Maintenance Management link tickets to residents?
* Will Notification Management send messages to residents?
* Will Security Management use resident data for access control?
* Will Reporting use resident count by building, floor, or room?
* Should changes to resident data affect future invoices or only new records?
* Should the system prevent deleting a resident if they have unpaid fees, active contracts, vehicles, or open maintenance tickets?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Management viewing all residents in the system.
* Management viewing residents in other buildings.
* Management creating residents in other buildings.
* Management updating residents in other buildings.
* Management deleting residents in other buildings.
* Management changing assigned building by themselves.
* Management assigning building permission to themselves or others.
* Management managing multiple buildings.
* Management permission by floor.
* Management permission by room.
* Hard delete residents.
* Transfer residents to another building.
* Transfer apartment ownership by a separate business process.
* Resident approval workflow.
* Resident self-registration.
* Resident login account creation.
* Family member login account creation.
* Resident identity document management.
* Resident vehicle management.
* Resident service fee management.
* Resident feedback or support request management.
* Resident notification management.
* Apartment sale or rental contract management.
* Excel import for residents.
* Excel export for resident list.
* PDF export for resident list.
* Dashboard statistics for residents.
* Mobile app resident management flow.
* Multi-building assignment for Management users.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.

```
```
