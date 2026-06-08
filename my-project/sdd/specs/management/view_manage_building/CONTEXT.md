# CONTEXT.md

# Feature: Management Views And Manages Assigned Building Structure

## 1. User Problem / Pain Points

The apartment management system needs a secure and clearly scoped way for the Building Management Board to view and manage the structure of the building assigned by Admin.

In apartment operations, each Management user should only be responsible for one specific assigned building or apartment complex. If the system does not strictly limit the data scope, a Management user may accidentally view, create, or update floors and rooms that belong to another building.

This creates serious data security and operational risks. Building structure data is the foundation for many other modules such as resident management, service fee management, parking management, contract management, maintenance, security, and reporting. If floor or room data is created or updated incorrectly, many downstream modules may also become inaccurate.

The user is facing the following main problems:

* Management users may view building data that they are not responsible for.
* Management users may accidentally create floors in the wrong building.
* Management users may accidentally create rooms or apartments in the wrong building.
* Management users may update floor information that belongs to another building.
* Management users may update room information that belongs to another building.
* The frontend may send an incorrect or manipulated `buildingId`.
* If the backend trusts `buildingId` from the frontend, unauthorized data access or modification may occur.
* Admin may lose control over which Management user is responsible for which building.
* Data between buildings may become mixed or inconsistent.
* Unauthorized access may be difficult to trace without Audit Log.
* A Management user who has not been assigned a building should not be able to access building structure data.
* The system needs a reliable way to ensure that every floor and room operation is limited to the assigned building only.

---

## 2. Feature Goals

Build an assigned building structure management feature that includes:

* Allow Management users to view only the building assigned by Admin.
* Allow Management users to view the list of floors in their assigned building.
* Allow Management users to view floor details only within their assigned building.
* Allow Management users to create new floors only in their assigned building.
* Allow Management users to update floors only in their assigned building.
* Allow Management users to view the list of rooms or apartments only in their assigned building.
* Allow Management users to view room or apartment details only within their assigned building.
* Allow Management users to create new rooms or apartments only in floors that belong to their assigned building.
* Allow Management users to update rooms or apartments only within their assigned building.
* Prevent Management users from creating, updating, or deleting buildings.
* Prevent Management users from accessing floors or rooms that belong to other buildings.
* Prevent the backend from trusting `buildingId` sent by the frontend.
* Automatically determine the assigned `buildingId` from the logged-in Management account.
* Support searching, filtering, and pagination for room lists.
* Return clear error codes when permission or validation rules fail.
* Record unauthorized access attempts in Audit Log.
* Record important create and update operations in Audit Log for traceability.

---

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and is responsible for assigning buildings to Management users.

Admin can:

* Create and manage buildings.
* Assign one building to each Management user.
* Change the assigned building of a Management user if needed.
* View all buildings in the system.
* Review building structure data across all buildings.
* Review Audit Logs when unauthorized access or incorrect operations occur.
* Control which Management user is responsible for which building.

### Building Management Board / Management

Management is the user responsible for daily apartment operations within the assigned building.

Management can:

* View the building assigned by Admin.
* View the list of floors in the assigned building.
* View floor details in the assigned building.
* Create new floors in the assigned building.
* Update floor information in the assigned building.
* View the list of rooms or apartments in the assigned building.
* Search and filter rooms or apartments in the assigned building.
* View room or apartment details in the assigned building.
* Create new rooms or apartments in floors belonging to the assigned building.
* Update room or apartment information in the assigned building.

Management cannot:

* View buildings that are not assigned to them.
* Create new buildings.
* Update building information.
* Delete buildings.
* Create floors in another building.
* Update floors in another building.
* Create rooms or apartments in another building.
* Update rooms or apartments in another building.
* Delete floors or rooms in this phase.

### Resident

Resident is not a primary user of this feature.

Resident data may depend on room and apartment data in other modules, but residents do not directly manage building structure in this phase.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review building structure changes and unauthorized access attempts.

This user may need to check:

* Who created a floor.
* Who updated a floor.
* Who created a room or apartment.
* Who updated a room or apartment.
* Who attempted to access data from another building.
* When the operation happened.
* What data was changed.
* Whether the operation followed permission rules.

---

## 4. Business Constraints

* Each Management user can only be assigned to one building in this phase.
* Management users can only view data from their assigned building.
* Management users can only create floors in their assigned building.
* Management users can only update floors in their assigned building.
* Management users can only create rooms or apartments in floors that belong to their assigned building.
* Management users can only update rooms or apartments that belong to their assigned building.
* Management users cannot create new buildings.
* Management users cannot update building information.
* Management users cannot delete buildings.
* Management users cannot delete floors in this phase.
* Management users cannot delete rooms or apartments in this phase.
* Management users cannot manage multiple buildings in this phase.
* Management users cannot be assigned by floor-level permission in this phase.
* Management users cannot be assigned by room-level permission in this phase.
* A Management user who has not been assigned to any building must be denied access.
* The system must not allow Management users to access floors from other buildings.
* The system must not allow Management users to access rooms or apartments from other buildings.
* The system must not allow Management users to create or update data by sending arbitrary `buildingId`.
* When creating a floor, the system must automatically assign the floor to the Management user’s assigned building.
* When creating a room or apartment, the selected `floorId` must belong to the Management user’s assigned building.
* When updating a room or apartment and changing `floorId`, the new `floorId` must also belong to the same assigned building.
* Floor numbers must not be duplicated within the same building.
* Room codes must not be duplicated within the same building.
* Unauthorized access and unauthorized modification attempts must be rejected.
* Unauthorized access and unauthorized modification attempts should be recorded in Audit Log.
* Important create and update operations should be recorded in Audit Log.

---

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.

* Request rate limiting is required to prevent abuse, for example 100 requests per minute per user.

* The system must use authenticated sessions or the project’s standard authentication mechanism.

* Unauthenticated users must not access Management building structure APIs.

* Authenticated users without proper permission must be denied access.

* The backend must determine the assigned `buildingId` from the logged-in Management user.

* The backend must not trust `buildingId` sent from the frontend for Management users.

* APIs for Management should not require frontend to send `buildingId`.

* If the frontend sends `buildingId`, the backend should either ignore it or reject the request if it conflicts with the assigned building.

* Every request to view, create, or update floor and room data must validate that the data belongs to the assigned building.

* If the Management user has not been assigned a building, the system must return:

```text
BQL_NOT_ASSIGNED_BUILDING
```

* If the Management user tries to access or modify data from another building, the system must return:

```text
ACCESS_DENIED_BUILDING
```

* If the Management user tries to create, update, or delete a building, the system must return:

```text
PERMISSION_DENIED
```

* List APIs for rooms must support pagination.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Search should support keyword matching by:

  * Room code
  * Room type
  * Floor number
  * Room status

* Filtering should support:

  * Floor
  * Room status
  * Room type
  * Area range

* Sorting should support:

  * Floor number
  * Room code
  * Room status
  * Area
  * Created date
  * Updated date

* Errors must return clear error codes such as:

  * `BQL_NOT_ASSIGNED_BUILDING`
  * `ACCESS_DENIED_BUILDING`
  * `PERMISSION_DENIED`
  * `BUILDING_NOT_FOUND`
  * `FLOOR_NOT_FOUND`
  * `ROOM_NOT_FOUND`
  * `FLOOR_ALREADY_EXISTS`
  * `ROOM_ALREADY_EXISTS`
  * `INVALID_FLOOR_DATA`
  * `INVALID_ROOM_DATA`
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
    "code": "ACCESS_DENIED_BUILDING",
    "message": "You do not have permission to access this building"
  }
}
```

* Passwords, authentication data, and sensitive user data must not be exposed in any building structure API response.

* All unauthorized access attempts should be auditable.

* All create and update operations should store:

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

* Can Admin view and manage all buildings across the system?
* Can each Management user only manage one assigned building?
* Can one Management user manage multiple buildings in the future?
* Can Management users view building information but not update it?
* Can Management users delete floors or rooms in a future phase?
* Should the system support floor-level permission later?
* Should the system support room-level permission later?
* Should permissions be role-based only, or should the system support button-level permissions later?

### Building Assignment

* Who can assign a building to a Management user?
* Can Admin change the assigned building of a Management user?
* If Admin changes the assigned building, should the Management user immediately lose access to the old building?
* Should the system store building assignment history?
* Should the system allow a Management user without an assigned building to log in but see an empty state?
* Should the system show a clear message when the Management user has not been assigned any building?

### Floor Management

* Is `floorNumber` always numeric?
* Should the system support basement floors such as `B1`, `B2`, or `B3`?
* Should the system support special floors such as `G`, `M`, `Rooftop`, or `Penthouse`?
* Should floor numbers be allowed to be negative?
* Should each floor have a separate `floorName` field?
* Can two floors have the same `floorNumber` in the same building?
* Can two floors have the same `floorNumber` in different buildings?
* When updating `floorNumber`, should related room codes be updated automatically?
* Should the floor list support pagination or only the room list?

### Room / Apartment Management

* Is `roomCode` unique within one building?
* Is `roomCode` unique across the whole system?
* Should `roomCode` follow a required format such as `A1001` or `B1205`?
* Should the system auto-generate `roomCode` based on building code and floor number?
* What are the allowed room types?
* What are the allowed room statuses?
* Should room status include `VACANT`, `OCCUPIED`, `MAINTENANCE`, and `RESERVED`?
* Can room area be zero?
* Can room area be negative?
* Should the system store room capacity?
* Should the system store room ownership type, such as rented, owned, or empty?
* When moving a room to another floor, should the system validate the room code again?
* Should room status change history be stored?

### Validation

* What fields are required when creating a floor?
* What fields are required when updating a floor?
* What fields are required when creating a room?
* What fields are required when updating a room?
* Should the system trim spaces from `roomCode`?
* Should the system treat `A1001` and `a1001` as the same room code?
* Should the system validate maximum length for room code, room type, and building name?
* Should the system validate the area value format?
* Should the system allow partial update using PATCH, or only full update using PUT?

### Security

* If frontend sends a `buildingId` that conflicts with the assigned building, should the backend ignore it or return HTTP 403?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should the system rate-limit failed access attempts more strictly?
* Should the system hide whether a floor or room exists if it belongs to another building?
* Should the system return `404 NOT_FOUND` instead of `403 ACCESS_DENIED_BUILDING` to avoid leaking data existence?

### API Design

* Should the Management API path use `/api/v1/bql/...` or `/api/v1/management/...`?
* Should the system use `BQL` in internal error codes or use English naming like `MANAGEMENT_NOT_ASSIGNED_BUILDING`?
* Should the response always contain `success`, `data`, and `error`?
* Should pagination metadata include `page`, `size`, `totalItems`, and `totalPages`?
* Should room list support sorting?
* Should floor list support sorting?
* Should the room list support export to Excel?
* Should the floor list support export to Excel?

### Integration With Other Modules

* Will Resident Management depend on room data from this feature?
* Will Service Fee Management depend on room area or room status?
* Will Parking Management link parking slots to rooms?
* Will Contract Management link contracts to rooms?
* Will Maintenance Management link tickets to rooms?
* Will Security Management use building and room data?
* Will Reporting use floor count and room count?
* Should changes to room structure affect future invoices or only new records?
* Should the system prevent editing a room if it already has residents, contracts, or unpaid fees?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Management creating new buildings.
* Management updating building information.
* Management deleting buildings.
* Management managing multiple buildings.
* Management permission by floor.
* Management permission by room.
* Management deleting floors.
* Management deleting rooms or apartments.
* Resident management inside rooms.
* Service fee management by room.
* Parking management by room.
* Contract management for room rental or sale.
* Maintenance ticket management by room.
* Security guard assignment by building.
* Utility meter management by room.
* Invoice generation by room.
* Payment tracking by room.
* Room ownership transfer.
* Room rental contract workflow.
* Excel import for floors.
* Excel import for rooms.
* Excel export for floor list.
* Excel export for room list.
* Dashboard statistics for building structure.
* Mobile app management flow.
* Multi-building assignment for Management users.
* Internal Audit Log viewing UI.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
