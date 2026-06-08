# Feature: Resident Management

**Status:** Draft | Review | Approved
**Author:** [Name] | **Reviewer:** [Name] | **Date:** [YYYY-MM-DD]
**Priority:** High

---

## 1. Business Context

The system needs to provide a resident management function so that the Admin can centrally track all residence information within the apartment complex. When accessing this function, users can view all residents, search, and filter residents by multiple criteria such as owner, family member, building, floor, room, and residence status.

The Resident Management function helps the Admin understand the residence information of each apartment, including the owner, family members currently living there, apartment location, and current residence status. Resident data is aggregated from user information, apartments, buildings, and apartment members.

In addition to viewing, searching, filtering, and looking up resident information, the system must support the Admin in performing direct management actions on each resident, including adding new residents, updating resident information, updating residence status, and deleting or deactivating residents from the system.

Adding create, update, and delete actions helps proactively update data when new residents move in, residents change personal information, change apartments, move out, or no longer live in the apartment complex. As a result, resident data is always maintained accurately and completely, and can effectively support related operations such as announcements, feedback, maintenance, security, and apartment management.

Within the scope of this function, residents are divided into two main types:

* **Resident:** The representative or owner of an apartment in the system.
* **Family member:** A person living in the same apartment as the resident.

This feature supports the goal of accurate and transparent resident management and improves the operational efficiency of the apartment management system. In addition, the function helps reduce errors when looking up residence information and supports the Admin in quickly handling operations related to announcements, feedback, maintenance, security, and apartment management.

---

## 2. User Stories

### Story 1: View all residents

As an Admin, I want to view all residents when accessing the Resident Management screen so that I can monitor and manage resident information effectively.

### Story 2: View owner details

As an Admin, when selecting an owner, I want to view the building, floor, room, residence status, and list of family members so that I can understand the residence information of the apartment.

### Story 3: Search residents

As an Admin, I want to search for residents by name, phone number, or apartment code so that I can quickly find the resident information that needs to be managed.

### Story 4: Filter residents

As an Admin, I want to filter residents by resident type, building, floor, room, and residence status so that I can view the correct group of residents based on management needs.

### Story 5: Empty list when no matching data exists

As an Admin, when no residents match the search criteria or filters, I want to see an empty list message so that I know there is no matching data.

### Story 6: Access authorization

As an unauthorized user, I want to be blocked from accessing the Resident Management function so that resident data is protected and only displayed to permitted roles.

### Story 7: Add a new resident

As a Building Management/Admin user, I want to add a new resident to the system so that I can record information about residents who newly move into the apartment complex.

### Story 8: Update resident information

As an Admin, I want to update each resident's information so that I can edit personal information, contact information, apartment information, relationship with the owner, or residence status when changes occur.

### Story 9: Delete a resident

As an Admin, I want to delete or deactivate a resident so that I can remove residents who were entered incorrectly or are no longer within the current management scope.

### Story 10: Validate data when adding or editing residents

As an Admin, when entering missing or invalid resident information, I want to receive clear error messages so that I know which data fields need to be corrected.

---

## 3. Acceptance Criteria (EARS)

### View all residents

**WHEN** the user accesses the Resident Management screen
**THE SYSTEM SHALL** automatically display the list of all residents.

**WHEN** the resident list is displayed
**THE SYSTEM SHALL** display basic information including resident code, full name, resident type, building, floor, room, and residence status.

**WHEN** the resident list contains a large number of records
**THE SYSTEM SHALL** display data with pagination.

---

### Search residents

**WHEN** the user enters a search keyword
**THE SYSTEM SHALL** return a list of residents matching the search criteria.

**WHEN** the user searches by full name, phone number, email, or apartment code
**THE SYSTEM SHALL** display residents whose information approximately matches the search keyword.

**WHEN** no residents match the search keyword
**THE SYSTEM SHALL** display an empty list and the message `"No matching residents found"`.

---

### Filter by resident type

**WHEN** the user selects `"Owner"`
**THE SYSTEM SHALL** display the list of owners.

**WHEN** the user selects `"Family member"`
**THE SYSTEM SHALL** display the list of family members.

**WHEN** the user clears the resident type filter
**THE SYSTEM SHALL** display the resident list again according to the remaining filter conditions.

---

### View owner details

**WHEN** the user selects an owner
**THE SYSTEM SHALL** display the following information:

* Owner code
* Owner full name
* Phone number
* Email
* Building
* Floor
* Room
* Residence status
* List of family members

**WHEN** the system displays the list of family members
**THE SYSTEM SHALL** display the full name, resident code, relationship, and residence status of each member.

**WHEN** the owner has no recorded family members
**THE SYSTEM SHALL** display an empty family member list.

**WHEN** the owner does not exist
**THE SYSTEM SHALL** return the error message `"Owner not found"`.

---

### Filter by location

**WHEN** the user selects a Building
**THE SYSTEM SHALL** display residents belonging to the selected Building.

**WHEN** the user selects a Floor
**THE SYSTEM SHALL** display residents belonging to the selected Floor.

**WHEN** the user selects a Room
**THE SYSTEM SHALL** display residents belonging to the selected Room.

**WHEN** the user selects Building, Floor, and Room at the same time
**THE SYSTEM SHALL** display residents belonging to the exact apartment corresponding to the selected conditions.

**WHEN** the selected Building, Floor, or Room has no residents
**THE SYSTEM SHALL** display an empty list and the message `"No residents match the filter"`.

---

### Filter by residence status

**WHEN** the user selects a residence status
**THE SYSTEM SHALL** display residents with the corresponding residence status.

**WHEN** the user selects the `"Currently residing"` status
**THE SYSTEM SHALL** display residents whose `residenceStatus` is `ACTIVE`.

**WHEN** the user selects the `"Moved out"` status
**THE SYSTEM SHALL** display residents whose `residenceStatus` is `MOVED_OUT`.

**WHEN** the user selects the `"Inactive"` status
**THE SYSTEM SHALL** display residents whose `residenceStatus` is `INACTIVE`.

**WHILE** the system is loading resident data
**THE SYSTEM SHALL** prevent duplicate requests and display a loading state.

---

### Add a new resident

**WHEN** a user with the Admin or Building Management role submits a request to add a new resident with valid data
**THE SYSTEM SHALL** create a new resident in the system **AND** return the newly created resident information.

**WHEN** the user adds a resident as an Owner
**THE SYSTEM SHALL** require selecting the corresponding apartment **AND** assign that resident as the owner or representative of the apartment.

**WHEN** the user adds a resident as a Family member
**THE SYSTEM SHALL** require selecting the related apartment or owner **AND** save the resident's relationship with the owner.

**WHEN** the user adds a resident but omits full name, phone number, resident type, apartment, or residence status
**THE SYSTEM SHALL** reject the creation **AND** return HTTP `400` with error code `REQUIRED_FIELD_MISSING`.

**WHEN** the user adds a resident with a phone number or email that already exists in the system
**THE SYSTEM SHALL** reject the creation **AND** return HTTP `409` with error code `RESIDENT_DUPLICATED`.

**WHEN** the user adds a family member to a non-existing apartment
**THE SYSTEM SHALL** reject the creation **AND** return HTTP `404` with error code `APARTMENT_NOT_FOUND`.

---

### Update resident information

**WHEN** a user with the Admin or Building Management role updates resident information with valid data
**THE SYSTEM SHALL** save the new information **AND** return the resident information after the update.

**WHEN** the user updates full name, phone number, email, date of birth, gender, apartment, relationship, or residence status
**THE SYSTEM SHALL** correctly update the submitted fields.

**WHEN** the user updates the resident's apartment
**THE SYSTEM SHALL** verify that the new apartment exists before updating.

**WHEN** the user updates a resident from Currently residing to Moved out
**THE SYSTEM SHALL** update `residenceStatus` to `MOVED_OUT` **AND** save the move-out date if provided.

**WHEN** the user updates a resident who does not exist
**THE SYSTEM SHALL** return HTTP `404` with error code `RESIDENT_NOT_FOUND`.

**WHEN** the user updates an email or phone number that duplicates another resident
**THE SYSTEM SHALL** reject the update **AND** return HTTP `409` with error code `RESIDENT_DUPLICATED`.

**WHEN** the update data is invalid
**THE SYSTEM SHALL** return HTTP `400` with error code `INVALID_RESIDENT_DATA`.

---

### Delete a resident

**WHEN** a user with the Admin or Building Management role deletes a valid resident
**THE SYSTEM SHALL** soft-delete the resident by updating the status to `INACTIVE`.

**WHEN** a resident is soft-deleted
**THE SYSTEM SHALL** not display that resident in the default list.

**WHEN** the user enables the `"Inactive"` status filter
**THE SYSTEM SHALL** display deactivated residents.

**WHEN** the user deletes a resident who does not exist
**THE SYSTEM SHALL** return HTTP `404` with error code `RESIDENT_NOT_FOUND`.

**WHEN** the user deletes an owner who still has active family members residing in the apartment
**THE SYSTEM SHALL** reject the deletion **AND** return HTTP `409` with error code `OWNER_HAS_ACTIVE_MEMBERS`.

**WHEN** the user does not have permission to delete residents
**THE SYSTEM SHALL** deny access **AND** return HTTP `403` with error code `FORBIDDEN`.

---

### Access authorization

**WHEN** an unauthenticated user accesses the Resident Management function
**THE SYSTEM SHALL** deny access and return the `UNAUTHORIZED` error.

**WHEN** an authenticated user does not have the Admin or Building Management role
**THE SYSTEM SHALL** deny access and return the `FORBIDDEN` error.

**WHEN** the user has the Admin or Building Management role
**THE SYSTEM SHALL** allow access to the Resident Management function.

**WHEN** a user without the Admin or Building Management role performs add, update, or delete operations on residents
**THE SYSTEM SHALL** deny the operation and return the `FORBIDDEN` error.

---

## 4. API Contract

### Endpoint: `GET /api/v1/residents`

#### Request Query Parameters

```json
{
  "keyword": "Nguyễn Văn A",
  "residentType": "OWNER",
  "buildingId": "BLD001",
  "floor": "10",
  "room": "1001",
  "residenceStatus": "ACTIVE",
  "page": 1,
  "size": 20,
  "sort": "fullName,asc"
}
```

#### Details

* `keyword`: Search keyword by full name, phone number, email, or apartment code.
* `residentType`: Resident type. Values include `OWNER`, `FAMILY_MEMBER`.
* `buildingId`: Building ID.
* `floor`: Floor.
* `room`: Room number or apartment code.
* `residenceStatus`: Residence status. Values include `ACTIVE`, `MOVED_OUT`, `INACTIVE`.
* `page`: Current page number.
* `size`: Number of records per page.
* `sort`: Data sorting condition.

#### Response 200

```json
{
  "success": true,
  "data": {
    "items": [
      {
        "residentId": "RES001",
        "fullName": "Nguyễn Văn A",
        "phone": "0912345678",
        "email": "nguyenvana@example.com",
        "residentType": "OWNER",
        "buildingId": "BLD001",
        "building": "A",
        "floor": "10",
        "room": "1001",
        "apartmentId": "APT001",
        "residenceStatus": "ACTIVE"
      }
    ],
    "pagination": {
      "page": 1,
      "size": 20,
      "totalItems": 125,
      "totalPages": 7
    }
  }
}
```

#### Response 200 - Empty Data

```json
{
  "success": true,
  "data": {
    "items": [],
    "pagination": {
      "page": 1,
      "size": 20,
      "totalItems": 0,
      "totalPages": 0
    }
  },
  "message": "No matching residents found"
}
```

#### Response 400

```json
{
  "success": false,
  "error": {
    "code": "INVALID_FILTER",
    "message": "Invalid filter condition"
  }
}
```

#### Response 401

```json
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Access is not authorized"
  }
}
```

#### Response 403

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You do not have permission to perform this function"
  }
}
```

#### Response 500

```json
{
  "success": false,
  "error": {
    "code": "INTERNAL_SERVER_ERROR",
    "message": "A system error has occurred"
  }
}
```

---

### Endpoint: `GET /api/v1/residents/owners/{ownerId}`

#### Path Parameters

```json
{
  "ownerId": "OWN001"
}
```

#### Response 200

```json
{
  "success": true,
  "data": {
    "ownerId": "OWN001",
    "residentId": "RES001",
    "fullName": "Nguyễn Văn A",
    "phone": "0912345678",
    "email": "nguyenvana@example.com",
    "residentType": "OWNER",
    "buildingId": "BLD001",
    "building": "A",
    "floor": "10",
    "room": "1001",
    "apartmentId": "APT001",
    "residenceStatus": "ACTIVE",
    "familyMembers": [
      {
        "residentId": "RES002",
        "fullName": "Nguyễn Thị B",
        "relationship": "Wife",
        "residenceStatus": "ACTIVE"
      }
    ]
  }
}
```

#### Response 200 - Owner Has No Family Members

```json
{
  "success": true,
  "data": {
    "ownerId": "OWN001",
    "residentId": "RES001",
    "fullName": "Nguyễn Văn A",
    "phone": "0912345678",
    "email": "nguyenvana@example.com",
    "residentType": "OWNER",
    "buildingId": "BLD001",
    "building": "A",
    "floor": "10",
    "room": "1001",
    "apartmentId": "APT001",
    "residenceStatus": "ACTIVE",
    "familyMembers": []
  }
}
```

#### Response 404

```json
{
  "success": false,
  "error": {
    "code": "OWNER_NOT_FOUND",
    "message": "Owner not found"
  }
}
```

---

### Endpoint: `POST /api/v1/residents`

#### Request Body

```json
{
  "fullName": "Nguyễn Văn A",
  "phone": "0912345678",
  "email": "nguyenvana@example.com",
  "dateOfBirth": "1990-01-15",
  "gender": "MALE",
  "residentType": "OWNER",
  "buildingId": "BLD001",
  "apartmentId": "APT001",
  "relationship": null,
  "residenceStatus": "ACTIVE",
  "moveInDate": "2026-05-31"
}
```

#### Response 201

```json
{
  "success": true,
  "data": {
    "residentId": "RES001",
    "fullName": "Nguyễn Văn A",
    "phone": "0912345678",
    "email": "nguyenvana@example.com",
    "residentType": "OWNER",
    "buildingId": "BLD001",
    "building": "A",
    "floor": "10",
    "room": "1001",
    "apartmentId": "APT001",
    "residenceStatus": "ACTIVE",
    "moveInDate": "2026-05-31"
  },
  "message": "Resident added successfully"
}
```

#### Response 400

```json
{
  "success": false,
  "error": {
    "code": "INVALID_RESIDENT_DATA",
    "message": "Invalid resident data"
  }
}
```

#### Response 400 - Required Field Missing

```json
{
  "success": false,
  "error": {
    "code": "REQUIRED_FIELD_MISSING",
    "message": "Please enter all required information"
  }
}
```

#### Response 404

```json
{
  "success": false,
  "error": {
    "code": "APARTMENT_NOT_FOUND",
    "message": "Apartment not found"
  }
}
```

#### Response 409

```json
{
  "success": false,
  "error": {
    "code": "RESIDENT_DUPLICATED",
    "message": "Phone number or email already exists in the system"
  }
}
```

---

### Endpoint: `PUT /api/v1/residents/{residentId}`

#### Path Parameters

```json
{
  "residentId": "RES001"
}
```

#### Request Body

```json
{
  "fullName": "Nguyễn Văn A",
  "phone": "0987654321",
  "email": "nguyenvana_new@example.com",
  "dateOfBirth": "1990-01-15",
  "gender": "MALE",
  "residentType": "OWNER",
  "buildingId": "BLD001",
  "apartmentId": "APT001",
  "relationship": null,
  "residenceStatus": "ACTIVE",
  "moveInDate": "2026-05-31",
  "moveOutDate": null
}
```

#### Response 200

```json
{
  "success": true,
  "data": {
    "residentId": "RES001",
    "fullName": "Nguyễn Văn A",
    "phone": "0987654321",
    "email": "nguyenvana_new@example.com",
    "residentType": "OWNER",
    "buildingId": "BLD001",
    "building": "A",
    "floor": "10",
    "room": "1001",
    "apartmentId": "APT001",
    "residenceStatus": "ACTIVE",
    "moveInDate": "2026-05-31",
    "moveOutDate": null
  },
  "message": "Resident updated successfully"
}
```

#### Response 400

```json
{
  "success": false,
  "error": {
    "code": "INVALID_RESIDENT_DATA",
    "message": "Invalid resident update data"
  }
}
```

#### Response 404

```json
{
  "success": false,
  "error": {
    "code": "RESIDENT_NOT_FOUND",
    "message": "Resident not found"
  }
}
```

#### Response 409

```json
{
  "success": false,
  "error": {
    "code": "RESIDENT_DUPLICATED",
    "message": "Phone number or email belongs to another resident"
  }
}
```

---

### Endpoint: `PATCH /api/v1/residents/{residentId}/status`

#### Path Parameters

```json
{
  "residentId": "RES001"
}
```

#### Request Body

```json
{
  "residenceStatus": "MOVED_OUT",
  "moveOutDate": "2026-05-31",
  "reason": "The resident has moved out"
}
```

#### Response 200

```json
{
  "success": true,
  "data": {
    "residentId": "RES001",
    "residenceStatus": "MOVED_OUT",
    "moveOutDate": "2026-05-31"
  },
  "message": "Residence status updated successfully"
}
```

#### Response 400

```json
{
  "success": false,
  "error": {
    "code": "INVALID_RESIDENCE_STATUS",
    "message": "Invalid residence status"
  }
}
```

#### Response 404

```json
{
  "success": false,
  "error": {
    "code": "RESIDENT_NOT_FOUND",
    "message": "Resident not found"
  }
}
```

---

### Endpoint: `DELETE /api/v1/residents/{residentId}`

#### Path Parameters

```json
{
  "residentId": "RES001"
}
```

#### Response 200

```json
{
  "success": true,
  "message": "Resident deleted successfully"
}
```

#### Response 404

```json
{
  "success": false,
  "error": {
    "code": "RESIDENT_NOT_FOUND",
    "message": "Resident not found"
  }
}
```

#### Response 409

```json
{
  "success": false,
  "error": {
    "code": "OWNER_HAS_ACTIVE_MEMBERS",
    "message": "Cannot delete the owner while there are still active family members residing in the apartment"
  }
}
```

#### Response 403

```json
{
  "success": false,
  "error": {
    "code": "FORBIDDEN",
    "message": "You do not have permission to perform this function"
  }
}
```

---

## 5. Technical Constraints

* Maximum response time: `500ms` at `p95` for the resident list API.
* Limit: `100 requests/minute/user`.
* The resident list must support pagination.
* By default, each page displays `20` records.
* The maximum number of records per page is `100`.
* The search function must support approximate keyword search.
* Search keywords are applied to full name, phone number, email, and apartment code.
* Only Admin and Building Management roles are allowed to access this function.
* Only Admin and Building Management roles are allowed to add, update, update status, and delete residents.
* Unauthenticated users will be denied access.
* Authenticated users who do not belong to the Admin or Building Management role will be denied access.
* The system must prevent sending multiple duplicate requests while data is loading.
* Returned data must be sorted consistently to avoid duplicate or missing records during pagination.

Valid `residentType` values include:

* `OWNER`: Owner
* `FAMILY_MEMBER`: Family member

Valid `residenceStatus` values include:

* `ACTIVE`: Currently residing

* `MOVED_OUT`: Moved out

* `INACTIVE`: Inactive

* Resident data must be retrieved from tables related to users, apartments, apartment members, and buildings.

* An owner is identified as the representative or owner of an apartment.

* A family member is identified as a person belonging to the same apartment as the owner.

* When adding a new resident, the system must check for duplicate phone numbers and emails.

* When updating a resident, the system must not allow the phone number or email to duplicate another resident.

* When deleting a resident, the system must prioritize soft deletion instead of hard deletion to preserve data history.

* When a resident moves out, the system must update `residenceStatus` to `MOVED_OUT` and save `moveOutDate` if provided.

* When a resident is deactivated, the system must update `residenceStatus` to `INACTIVE`.

* The system must not delete an owner if the apartment still has family members currently residing there, unless the system has already handled all related members.

* The API must return clear errors for cases involving lack of permission, invalid filter data, invalid resident data, duplicate data, owner not found, resident not found, or apartment not found.

* Sensitive resident data must not be displayed if it is not necessary for the Resident Management function.

* The system must ensure that returned data only serves the purposes of viewing, searching, filtering, looking up, adding, updating, and deleting residence information.

---

## 6. Out of Scope

* Exporting resident reports.
* Managing resident information change history.
* Creating login accounts for family members.
* Approving new residents.
* Transferring apartment ownership.
* Moving residents to another apartment through a separate business process.
* Managing apartment purchase or lease contracts.
* Managing resident service fees.
* Managing resident feedback or support requests.
* Sending notifications to residents.
* Importing resident lists from Excel files.
* Exporting resident lists to Excel or PDF files.
* Synchronizing resident data with external systems.
* Viewing resident residence history.
* Viewing resident login history.
