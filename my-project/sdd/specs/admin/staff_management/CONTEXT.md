# CONTEXT.md

## 1. User Problem / Pain Points

The apartment management system needs a centralized place to manage the entire physical structure of an apartment complex, including Buildings, Floors, and Rooms/Apartments.

Currently, if building, floor, and room data is not managed clearly, other functions such as resident management, apartment owner management, service fees, parking management, technical support requests, and residence history may easily become inaccurate, inconsistent, or difficult to scale.

The user is facing the following main problems:

* It is difficult to track the entire apartment structure when there are multiple buildings, multiple floors, and many apartments.
* Building, floor, and room data may be duplicated, use incorrect codes, have incorrect areas, or have incorrect statuses.
* If buildings, floors, or rooms are deleted without checking related data, the system may lose data integrity.
* Other modules such as residents, apartment owners, service fees, parking, technical support, and residence history depend on accurate room data.
* Admin needs a foundational function to create, view, update, and delete the apartment structure safely.
* The system needs clear access control so that only authorized users can manage apartment structure data.
* The system needs reliable validation rules to prevent invalid data from being created or updated.
* The system needs search, filtering, and pagination to support large apartment complexes.

## 2. Feature Goals

Build an apartment structure management feature that includes:

* Building management.
* Floor management under each Building.
* Room/Apartment management under each Floor.
* Allow Admin to perform CRUD operations.
* Allow authorized users to view apartment structure data.
* Ensure building codes, floor numbers, and room codes are not duplicated.
* Ensure data that is being used by other modules cannot be deleted.
* Support search, filtering, sorting, and pagination for easier management when the data grows large.
* Maintain data integrity between Buildings, Floors, and Rooms.
* Record all create, update, and delete operations in the Audit Log.
* Provide clear error messages and error codes when validation or business rules fail.

## 3. Primary Users

### Admin

Admin is the user with the highest permission level in the system and is responsible for creating and managing the initial apartment structure.

Admin can:

* Create a new Building.
* View the list of Buildings.
* View Building details.
* Update Building information.
* Delete a Building when no related Floors exist.
* Create Floors for each Building.
* View the list of Floors under a Building.
* View Floor details.
* Update Floor information.
* Delete a Floor when no related Rooms exist.
* Create Rooms/Apartments for each Floor.
* View the list of Rooms/Apartments.
* View Room/Apartment details.
* Update Room/Apartment information.
* Delete a Room/Apartment when it is not linked to other modules.
* Search, filter, sort, and paginate Building/Floor/Room data.
* Review apartment structure data before other modules use it.

### Building Management Board

The Building Management Board uses apartment structure data to operate other functions such as resident management, apartment owner management, service fees, support requests, parking management, and residence history.

Within the scope of this feature, the Building Management Board mainly uses the data and is not the party responsible for creating or deleting the structure if the system only allows Admin to perform CRUD operations.

The Building Management Board can:

* View Building information.
* View Floor information.
* View Room/Apartment information.
* Use Room/Apartment data when managing residents, owners, fees, support requests, parking, and residence history.

### Finance Staff

Finance Staff may need to view Room/Apartment data when calculating service fees, room-based charges, payment records, and debt information.

Within this feature, Finance Staff can only view related structure data if permission is granted.

### Technician

Technician may need to view Building, Floor, and Room information when handling maintenance requests or technical support tickets.

Within this feature, Technician can only view structure data that is necessary for assigned support tasks.

### Security Guard

Security Guard may need to view Building, Floor, and Room information when supporting resident verification, visitor control, or incident reporting.

Within this feature, Security Guard can only view structure data if permission is granted.

## 4. Business Constraints

* Only Admin can create, update, and delete Buildings, Floors, and Rooms.
* Building Management Board can view Building/Floor/Room data if the system grants view permission.
* Building code must be unique across the entire system.
* Building name should not be empty.
* Floor number must not be duplicated within the same Building.
* Floor must belong to an existing Building.
* Room code must be unique across the entire system.
* Room must belong to an existing Floor.
* Room area must be greater than 0.
* Room area must store a maximum of 2 decimal places.
* Room status must use predefined system values only.
* A Building cannot be deleted if it still contains Floors.
* A Floor cannot be deleted if it still contains Rooms.
* A Room cannot be deleted if it is linked to residents, apartment owners, service fees, parking records, support requests, or residence history.
* When creating a Floor, the system must verify that the parent Building exists.
* When creating a Room, the system must verify that the parent Floor exists.
* When updating a Room, the system must validate room code uniqueness, area, status, and related Floor information.
* All CRUD operations must be recorded in the Audit Log.
* Data lists must support search, filtering, sorting, and pagination.
* The system must prevent duplicate requests while processing create, update, or delete actions.
* Unauthenticated users must not access apartment structure management.
* Authenticated users without permission must be denied access.
* The system must protect data integrity across all related modules.

## 5. Technical Constraints

* APIs must respond quickly, with a target p95 response time not exceeding 500ms.

* Request rate limiting is required to prevent spam, for example 100 requests per minute per user.

* List APIs must support pagination when the data grows large.

* Default page size should be 20 records.

* Maximum page size should be 100 records.

* Search should support keyword matching by:

  * Building code
  * Building name
  * Floor number
  * Room code
  * Room type
  * Room status

* Filtering should support:

  * Building
  * Floor
  * Room status
  * Room type
  * Area range

* Sorting should support:

  * Created date
  * Updated date
  * Building code
  * Floor number
  * Room code
  * Room area

* Errors must return clear error codes such as:

  * `DUPLICATE_BUILDING_CODE`
  * `BUILDING_NOT_FOUND`
  * `BUILDING_IN_USE`
  * `DUPLICATE_FLOOR_NUMBER`
  * `FLOOR_NOT_FOUND`
  * `FLOOR_IN_USE`
  * `DUPLICATE_ROOM_CODE`
  * `ROOM_NOT_FOUND`
  * `ROOM_IN_USE`
  * `INVALID_ROOM_AREA`
  * `INVALID_ROOM_STATUS`
  * `INVALID_ROOM_TYPE`
  * `REQUIRED_FIELD_MISSING`
  * `UNAUTHORIZED`
  * `FORBIDDEN`

* The system must use session-based authentication and must not use JWT if this is a general project constraint.

* The system must use the standard roles:

  * `ADMIN`
  * `MANAGEMENT`
  * `FINANCE`
  * `TECHNICIAN`
  * `GUARD`
  * `RESIDENT`

* Passwords and authentication data must not be exposed in any Building/Floor/Room API response.

* All write operations must be protected by permission checks.

* All write operations must be auditable.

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
    "code": "BUILDING_NOT_FOUND",
    "message": "Building not found"
  }
}
```

## 6. Open Questions to Clarify

### Permissions

* Can the Building Management Board view all Building/Floor/Room data?
* Can the Building Management Board update Room information, or can only Admin update it?
* Can Finance Staff view Room information for fee calculation?
* Can Technician view Room information for technical support requests?
* Can Security Guard view Room information for resident or visitor verification?
* Should permissions be role-based only, or should the system support button-level permissions later?
* If each Building Management Board user manages only one apartment complex, does Building/Floor/Room data need to be linked to an Apartment Complex ID?

### Data Model

* Does the system have the concept of “Apartment Complex” above Building?
* Can one Admin manage multiple apartment complexes or only one apartment complex?
* Does each Building belong to a specific Apartment Complex?
* Does Room need to store additional block/zone information?
* Does Room need to distinguish between apartment, shophouse, office, warehouse, and technical room?
* Does Room need to store number of bedrooms, bathrooms, balcony, direction, or furniture status?
* Does Room need to store ownership status separately from occupancy status?
* Should Room code be globally unique, or only unique within the same Building?
* Should Floor number allow special values such as Basement, Ground Floor, Mezzanine, Rooftop, or Technical Floor?

### Room Status

* What is the standard list of Room statuses?

  * `AVAILABLE`
  * `OCCUPIED`
  * `MAINTENANCE`
  * `RESERVED`
  * `INACTIVE`

* When residents or apartment owners are assigned to a Room, should the Room status automatically change to `OCCUPIED`?

* When residents move out, should the Room status be automatically updated again?

* Can a Room be `OCCUPIED` and `MAINTENANCE` at the same time?

* Should inactive Rooms be hidden from normal selection lists?

### Room Type

* What is the standard list of Room types?

  * `APARTMENT`
  * `SHOPHOUSE`
  * `OFFICE`
  * `WAREHOUSE`
  * `TECHNICAL_ROOM`
  * `PARKING_AREA`
  * `OTHER`

* Should Room type affect service fee calculation?

* Should Room type affect available actions in other modules?

### Data Deletion

* Should the system use hard delete or soft delete?
* If a Room once had residence history but currently has no residents, can it be deleted?
* Is a lock/disable function needed instead of deletion?
* Should deleted Buildings/Floors/Rooms be restorable?
* Should Admin be allowed to delete draft data before it is used by other modules?

### Data Import

* Does Admin need to import the Building/Floor/Room list from Excel?
* If imported data contains duplicate Room codes or invalid data, how should the system handle it?
* Should the import process reject the whole file or only reject invalid rows?
* Is an Excel export function needed for the Room list?
* Should the system provide an Excel template for importing apartment structure data?

### Audit Log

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

* Who has permission to view the Audit Log?

* How long should Audit Log data be retained?

* Should Audit Log data be exportable?

### Integration With Other Modules

* Will the Resident module link to Room using `roomId`?
* Will the Apartment Owner module link to Room using `roomId`?
* Will the Service Fee module calculate fees by Room or by Resident?
* Does the Parking module need to be linked to Room?
* Is selecting a Room required when creating a support request?
* Does residence history need to track Room changes over time?
* Should the system prevent changing Room code after the Room has been used in invoices, fees, or history?
* Should Room area be used to calculate service fees automatically?

## 7. Out of Scope for This Phase

This phase does not handle:

* Detailed resident management.
* Detailed apartment owner management.
* Service fee calculation by Room.
* Apartment sale or rental contract management.
* Parking management by Room.
* Revenue or debt calculation by Room.
* Data synchronization with ERP.
* Moving a Room from one Building to another.
* Moving a Room from one Floor to another.
* Excel import for Building/Floor/Room data.
* Excel export for Building/Floor/Room data.
* Advanced room ownership history.
* Advanced residence history.
* Floor plan visualization.
* Interactive apartment map.
* QR code generation for Rooms.
* Room-level IoT device management.
* Detailed maintenance scheduling.
* Internal Audit Log viewing.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
