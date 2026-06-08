# CONTEXT.md

## 1. User Problem / Pain Points

The apartment management system needs a centralized place to manage the entire physical structure of an apartment complex, including Buildings, Floors, and Rooms/Apartments.

Currently, if building, floor, and room data is not managed clearly, other functions such as resident management, apartment owner management, service fees, support requests, and residence history may easily become inaccurate or difficult to scale.

The user is facing the following main problems:

* It is difficult to track the entire apartment structure when there are multiple buildings, multiple floors, and many apartments.
* Room/apartment data may be duplicated, use incorrect codes, have incorrect areas, or have incorrect statuses.
* If buildings, floors, or rooms are deleted without checking related data, the system may lose data integrity.
* Other modules such as residents, service fees, parking, technical support, and residence history depend on accurate room data.
* Admin needs a foundational function to create, view, update, and delete the apartment structure safely.

## 2. Feature Goals

Build an apartment structure management feature that includes:

* Building management.
* Floor management under each Building.
* Room/Apartment management under each Floor.
* Allow Admin to perform CRUD operations.
* Ensure data is not duplicated.
* Ensure data that is being used by other modules cannot be deleted.
* Support search, filtering, and pagination for easier management when the data grows large.

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and is responsible for creating and managing the initial apartment structure.

Admin can:

* Create a new building.
* Create floors for each building.
* Create rooms/apartments for each floor.
* Update building, floor, and room information.
* Delete data when no constraints exist.
* View lists and details of the apartment structure.

### Building Management Board

Management uses apartment structure data to operate other functions such as resident management, service fees, support requests, and residence history.

Within the scope of this feature, the Building Management Board mainly uses the data and is not the party responsible for creating or deleting the structure if the system only allows Admin to perform CRUD operations.

## 4. Business Constraints

* Only Admin can create, update, and delete Buildings, Floors, and Rooms.
* Building code must be unique across the entire system.
* Floor number must not be duplicated within the same building.
* Room code must be unique across the entire system.
* Room area must be greater than 0.
* Room area must store a maximum of 2 decimal places.
* A Building cannot be deleted if it still contains Floors.
* A Floor cannot be deleted if it still contains Rooms.
* A Room cannot be deleted if it is linked to residents, apartment owners, service fees, parking, support requests, or residence history.
* When creating a Floor, the system must verify that the parent Building exists.
* When creating a Room, the system must verify that the parent Floor exists.
* All CRUD operations must be recorded in the Audit Log.
* Data lists must support search, filtering, and pagination.

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.

* Request rate limiting is required to prevent spam, for example 100 requests per minute per user.

* List APIs must support pagination when the data grows large.

* Errors must return clear error codes such as:

  * DUPLICATE_BUILDING_CODE
  * BUILDING_NOT_FOUND
  * DUPLICATE_FLOOR_NUMBER
  * FLOOR_NOT_FOUND
  * DUPLICATE_ROOM_CODE
  * INVALID_ROOM_AREA
  * BUILDING_IN_USE
  * FLOOR_IN_USE
  * ROOM_IN_USE
  * REQUIRED_FIELD_MISSING

* The system must use session-based authentication and must not use JWT if this is a general project constraint.

* The system must use the standard roles: ADMIN, MANAGEMENT, FINANCE, TECHNICIAN, GUARD, RESIDENT.

## 6. Open Questions to Clarify

### Permissions

* Can the Building Management Board view all Building/Floor/Room data?
* Can the Building Management Board update room information, or can only Admin update it?
* If each Building Management Board user manages only one apartment complex, does Building/Floor/Room data need to be linked to an Apartment Complex ID?

### Data Model

* Does the system have the concept of “Apartment Complex” above Building?
* Can one Admin manage multiple apartment complexes or only one apartment complex?
* Does each Building belong to a specific apartment complex?
* Does Room need to store additional block/zone information?
* Does Room need to distinguish between apartment, shophouse, office, warehouse, and technical room?

### Room Status

* What is the standard list of room statuses?

  * AVAILABLE
  * OCCUPIED
  * MAINTENANCE
  * RESERVED
  * INACTIVE

* When residents or apartment owners are assigned to a room, should the room status automatically change to OCCUPIED?

* When residents move out, should the room status be automatically updated again?

### Data Deletion

* Should the system use hard delete or soft delete?
* If a room once had residence history but currently has no residents, can it be deleted?
* Is a lock/disable function needed instead of deletion?

### Data Import

* Does Admin need to import the Building/Floor/Room list from Excel?
* If imported data contains duplicate room codes or invalid data, how should the system handle it?
* Is an Excel export function needed for the room list?

### Audit Log

* What information should the Audit Log store?

  * Acting user
  * Action time
  * Action type
  * Data before update
  * Data after update
  * IP address or login device

* Who has permission to view the Audit Log?

### Integration With Other Modules

* Will the resident module link to Room using roomId?
* Will the service fee module calculate fees by Room or by Resident?
* Does the parking module need to be linked to Room?
* Is selecting a Room required when creating a support request?

## 7. Out of Scope for This Phase

This phase does not handle:

* Detailed resident management.
* Detailed apartment owner management.
* Service fee calculation by room.
* Apartment sale or rental contract management.
* Parking management by room.
* Revenue or debt calculation by room.
* Data synchronization with ERP.
* Moving a room from one building to another.
