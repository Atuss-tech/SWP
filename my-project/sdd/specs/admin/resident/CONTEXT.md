# CONTEXT.md

## 1. User Problem / Pain Points

The apartment management system needs a centralized place to manage all resident information within the apartment complex, including apartment owners, representatives, and family members living in each apartment.

Currently, if resident data is not managed clearly, other functions such as apartment management, service fees, notifications, support requests, maintenance, security control, and residence history may easily become inaccurate or difficult to operate.

The user is facing the following main problems:

* It is difficult to track all residents when there are many buildings, floors, rooms, apartment owners, and family members.
* Resident information may be duplicated, outdated, incomplete, or linked to the wrong apartment.
* Admin and Building Management users need to quickly search and filter residents by name, phone number, email, apartment, building, floor, resident type, and residence status.
* If resident status is not updated when residents move in, move out, or become inactive, the system may show incorrect occupancy information.
* If residents are deleted without checking related data, the system may lose important history or break relationships with other modules.
* Other modules such as announcements, support requests, maintenance, security, apartment ownership, and service fees depend on accurate resident data.
* The system needs clear access control so that only authorized users can view or manage resident information.
* Admin and Building Management users need a safe way to create, view, update, deactivate, and manage resident records.

## 2. Feature Goals

Build a resident management feature that includes:

* Resident list management.
* Apartment owner management.
* Family member management under each apartment owner or apartment.
* Allow Admin and authorized Building Management users to view resident data.
* Allow Admin and authorized Building Management users to create, update, update status, and deactivate residents.
* Support viewing owner details together with building, floor, room, residence status, and family members.
* Support search, filtering, sorting, and pagination for easier management when the data grows large.
* Ensure resident phone numbers and emails are not duplicated.
* Ensure residents are linked to valid apartments.
* Ensure resident status is managed clearly when residents are active, moved out, or inactive.
* Ensure owners cannot be deleted if active family members still exist under the same apartment.
* Use soft delete instead of hard delete to preserve historical data.
* Return clear validation messages and error codes when business rules fail.

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and is responsible for managing resident data across the apartment management system.

Admin can:

* View the complete resident list.
* Search residents by full name, phone number, email, or apartment code.
* Filter residents by resident type, building, floor, room, and residence status.
* View apartment owner details.
* View family members under an apartment owner.
* Create a new resident.
* Create a new apartment owner.
* Create a new family member.
* Update resident personal information.
* Update resident contact information.
* Update resident apartment information.
* Update resident relationship information.
* Update resident residence status.
* Mark a resident as moved out.
* Deactivate a resident.
* Soft delete a resident.
* Manage resident data safely according to validation and permission rules.

### Building Management Board

The Building Management Board uses resident data to operate daily apartment management activities such as announcements, support requests, maintenance coordination, security verification, and apartment operations.

Depending on system permission rules, the Building Management Board can:

* View resident information.
* Search and filter resident data.
* View apartment owner details.
* View family members living in an apartment.
* Add new residents when residents move in.
* Update resident information when changes occur.
* Update residence status when residents move out.
* Deactivate resident records if they are no longer valid.
* Use resident information for operational tasks such as support, maintenance, and security.

### Finance Staff

Finance Staff may need to view resident and apartment information when checking service fee records, payment status, invoices, or debt information.

Within the scope of this feature, Finance Staff can only view resident data if permission is granted.

### Technician

Technician may need to view resident contact and apartment location information when handling support requests or maintenance tasks.

Within the scope of this feature, Technician can only view necessary resident information related to assigned tasks if permission is granted.

### Security Guard

Security Guard may need to view resident and apartment information for visitor control, resident verification, incident reporting, or security operations.

Within the scope of this feature, Security Guard can only view resident data if permission is granted.

## 4. Business Constraints

* Only Admin and authorized Building Management users can access the Resident Management feature.

* Only Admin and authorized Building Management users can create, update, update status, or deactivate residents.

* Unauthenticated users cannot access resident management.

* Authenticated users without permission cannot access resident management.

* Resident type must use predefined system values only.

* Valid resident types include:

  * `OWNER`
  * `FAMILY_MEMBER`

* Residence status must use predefined system values only.

* Valid residence statuses include:

  * `ACTIVE`
  * `MOVED_OUT`
  * `INACTIVE`

* A resident must be linked to a valid apartment.

* An apartment owner must be linked to an apartment.

* A family member must be linked to an apartment or to an apartment owner.

* When creating a resident, the system must verify that the selected apartment exists.

* When updating a resident's apartment, the system must verify that the new apartment exists.

* Full name, phone number, resident type, apartment, and residence status are required fields.

* Phone number must be unique across resident records.

* Email must be unique across resident records if email is provided.

* The system must reject duplicate phone numbers or duplicate emails.

* A resident cannot be updated if the resident does not exist.

* A resident cannot be deleted if the resident does not exist.

* A resident should be soft deleted by updating status to `INACTIVE`.

* Soft-deleted residents must not appear in the default resident list.

* Soft-deleted residents may appear when the user filters by `INACTIVE`.

* When a resident moves out, the system must update residence status to `MOVED_OUT`.

* When a resident moves out, the system should store `moveOutDate` if provided.

* An owner cannot be deleted or deactivated if the apartment still has active family members.

* The system must prevent duplicate requests while create, update, delete, or status update actions are processing.

* Resident data must be protected because it may contain personal information.

* Sensitive resident data must not be displayed unless necessary for the management function.

* Data lists must support search, filtering, sorting, and pagination.

* API responses must use consistent success and error structures.

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms for resident list APIs.

* Request rate limiting is required to prevent spam, for example 100 requests per minute per user.

* List APIs must support pagination when the data grows large.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Search must support fuzzy matching by:

  * Full name
  * Phone number
  * Email
  * Apartment code

* Filtering must support:

  * Resident type
  * Building
  * Floor
  * Room
  * Apartment
  * Residence status

* Sorting should support:

  * Full name
  * Created date
  * Updated date
  * Building
  * Floor
  * Room
  * Residence status

* Errors must return clear error codes such as:

  * `INVALID_FILTER`
  * `REQUIRED_FIELD_MISSING`
  * `INVALID_RESIDENT_DATA`
  * `INVALID_RESIDENCE_STATUS`
  * `RESIDENT_NOT_FOUND`
  * `OWNER_NOT_FOUND`
  * `APARTMENT_NOT_FOUND`
  * `RESIDENT_DUPLICATED`
  * `OWNER_HAS_ACTIVE_MEMBERS`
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

* Only `ADMIN` and `MANAGEMENT` roles are allowed to manage residents in this phase.

* User roles without permission must receive HTTP 403 with error code `FORBIDDEN`.

* Unauthenticated users must receive HTTP 401 with error code `UNAUTHORIZED`.

* Duplicate resident creation or update must return HTTP 409 with error code `RESIDENT_DUPLICATED`.

* Missing required fields must return HTTP 400 with error code `REQUIRED_FIELD_MISSING`.

* Invalid resident data must return HTTP 400 with error code `INVALID_RESIDENT_DATA`.

* Invalid residence status must return HTTP 400 with error code `INVALID_RESIDENCE_STATUS`.

* Missing apartment references must return HTTP 404 with error code `APARTMENT_NOT_FOUND`.

* Missing resident records must return HTTP 404 with error code `RESIDENT_NOT_FOUND`.

* Missing owner records must return HTTP 404 with error code `OWNER_NOT_FOUND`.

* Owner deletion with active family members must return HTTP 409 with error code `OWNER_HAS_ACTIVE_MEMBERS`.

* Resident list responses must be sorted consistently to avoid duplicate or missing records during pagination.

* The system must prevent duplicate requests while data is loading or a write operation is being processed.

* Resident data must be retrieved from related user, apartment, building, floor, room, and apartment member tables.

* Data returned by the API must only serve the purpose of viewing, searching, filtering, creating, updating, updating status, and deactivating resident information.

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
    "code": "RESIDENT_NOT_FOUND",
    "message": "Resident not found"
  }
}
```

## 6. Open Questions to Clarify

### Permissions

* Can the Building Management Board create, update, and delete all resident records, or only residents in the apartment complex they manage?
* Can Finance Staff view resident data for fee calculation?
* Can Technician view resident phone numbers when handling support requests?
* Can Security Guard view resident phone numbers for verification?
* Can residents view their own family member information?
* Can residents request updates to their own personal information?
* Should permission be role-based only, or should the system support button-level permissions later?
* Should Admin be the only role allowed to permanently delete or restore resident records?

### Resident Type

* Is `OWNER` always the apartment owner, or can it also mean apartment representative?
* Can one apartment have more than one owner?
* Can one apartment have one representative but multiple legal owners?
* Can a resident be both an owner in one apartment and a family member in another apartment?
* Should tenant/renter be added as a separate resident type?
* Should staff living in the apartment be treated as residents or staff?

### Data Model

* Does resident data come from the user account table, a resident profile table, or both?
* Does every resident need a login account?
* Do family members need login accounts?
* Should phone number be required for family members?
* Should email be required or optional?
* Should resident identity documents be stored in this phase?
* Should date of birth and gender be required or optional?
* Should the system store emergency contact information?
* Should the system store nationality, permanent address, or temporary residence documents?
* Should resident records be linked directly to `roomId` or `apartmentId`?
* Should building, floor, and room data be read from the apartment structure module instead of being stored again in resident records?

### Apartment Relationship

* Can one apartment have multiple active owners?
* Can one apartment have multiple active family members?
* Can an owner exist without any family members?
* Can a family member exist without an owner?
* When adding a family member, is selecting an apartment enough, or must the user select an owner?
* Should the system validate relationship values such as spouse, child, parent, sibling, tenant, or other?
* Should relationship values be predefined or free text?

### Residence Status

* What is the final standard list of residence statuses?

  * `ACTIVE`
  * `MOVED_OUT`
  * `INACTIVE`

* Should `PENDING_APPROVAL` be added for newly registered residents?

* Should `TEMPORARY_ABSENT` be added for residents temporarily away?

* When a resident moves out, should the apartment occupancy status be recalculated automatically?

* When all residents move out of an apartment, should the room status change to `AVAILABLE`?

* When an owner moves out but family members remain active, what should happen?

* Can a moved-out resident be reactivated later?

* Can an inactive resident be restored?

### Data Deletion

* Should the system only support soft delete for residents?
* Is hard delete ever allowed for incorrectly created resident records?
* Who can restore inactive residents?
* Should deleted or inactive residents remain visible in historical reports?
* Can a resident be deleted if they have support requests, payment records, parking records, or residence history?
* Should the system block deletion if the resident is linked to important records?

### Data Import

* Does Admin need to import resident data from Excel?
* If imported data contains duplicate phone numbers or emails, should the system reject the whole file or only invalid rows?
* Should the system provide an Excel template for resident import?
* Is an Excel export function needed for the resident list?
* Should exported resident data hide sensitive fields?

### Audit Log

* Should all create, update, status update, and delete actions be recorded in the Audit Log?

* What information should the Audit Log store?

  * Acting user
  * Action time
  * Action type
  * Entity type
  * Entity ID
  * Data before update
  * Data after update
  * IP address
  * Login device
  * Reason for change

* Who has permission to view resident-related Audit Logs?

* How long should resident Audit Logs be retained?

* Should Audit Logs be exportable?

### Integration With Other Modules

* Will the Apartment Structure module provide `buildingId`, `floorId`, `roomId`, and `apartmentId`?
* Will the Service Fee module calculate fees by Room, Resident, or Apartment?
* Will the Notification module send announcements to residents by apartment, building, or resident type?
* Will the Support Request module require selecting a Resident and Room?
* Will the Maintenance module need resident contact information?
* Will the Security module use resident data for visitor verification?
* Will the Parking module link parking cards or vehicles to residents or apartments?
* Will residence history be stored in this feature or in a separate Residence History module?

## 7. Out of Scope for This Phase

This phase does not handle:

* Exporting resident reports.
* Importing resident lists from Excel.
* Exporting resident lists to Excel or PDF.
* Detailed residence history management.
* Viewing resident login history.
* Creating login accounts for family members.
* Resident self-registration.
* Resident approval workflow.
* Transfer of apartment ownership.
* Moving residents to another apartment using a separate business workflow.
* Apartment sale contract management.
* Apartment rental contract management.
* Service fee calculation by resident.
* Debt calculation by resident.
* Parking management by resident.
* Resident vehicle management.
* Resident card management.
* Notification sending to residents.
* Support request management.
* Maintenance request management.
* Synchronization with external systems.
* Advanced Audit Log viewing.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
