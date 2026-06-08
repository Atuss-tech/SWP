```md
# Feature: Management Board Manages Residents In Assigned Building

Status: Draft
Author: [Name] | Reviewer: [Name] | Date: [YYYY-MM-DD]
Priority: High

## 1. Business Context

This feature needs to exist so that the Management Board can view and manage resident information in the exact building assigned by the Admin. The Management Board is not allowed to view, add, edit, or delete residents belonging to other buildings in order to ensure data security and clear permission control in the system.

This feature is directly linked to the business goal of accurate resident management, limiting the operation scope by each building, avoiding incorrect data manipulation, and helping the Management Board take responsibility within the assigned scope.

The Management Board can perform main operations including viewing the resident list, viewing owner details, searching, filtering, creating, updating information, updating residence status, and soft deleting residents in the assigned building.

## 2. User Stories

# Story 1 (Happy Path):
As a Management Board, I want to view the list of residents belonging to the building assigned by the Admin so that I can monitor and manage resident information within my correct responsibility scope.

# Story 2 (Happy Path):
As a Management Board, I want to view owner details in the assigned building so that I can understand the owner information, apartment, residence status, and family member list.

# Story 3 (Happy Path):
As a Management Board, I want to search residents by name, phone number, email, or apartment code so that I can quickly find the resident I need to manage in my building.

# Story 4 (Happy Path):
As a Management Board, I want to filter residents by resident type, floor, room, and residence status so that I can view the correct resident group according to management needs.

# Story 5 (Happy Path):
As a Management Board, I want to add a new resident to an apartment belonging to the assigned building so that I can record information of a new resident moving in.

# Story 6 (Happy Path):
As a Management Board, I want to update resident information belonging to the assigned building so that I can edit personal information, contact information, apartment, relationship with the household owner, or residence status when changes occur.

# Story 7 (Happy Path):
As a Management Board, I want to soft delete residents belonging to the assigned building so that I can deactivate incorrectly entered residents or residents who no longer live there while still keeping data history.

# Story 8 (Edge Case):
As a Management Board, when I try to access residents belonging to another building, I want to be blocked by the system so that resident data of other buildings is secured.

# Story 9 (Edge Case):
As a Management Board, when I have not been assigned a building by the Admin, I want to be unable to view resident data so that the system avoids displaying the wrong management scope.

# Story 10 (Edge Case):
As a Management Board, when I enter missing or incorrect resident information, I want to receive a clear error message so that I know which data field needs to be corrected.

## 3. Acceptance Criteria (EARS)

# View resident list

WHEN Management Board accesses the Resident Management screen
THE SYSTEM SHALL automatically identify the building assigned to the Management Board by the Admin.

WHEN Management Board has been assigned a valid building
THE SYSTEM SHALL only display the list of residents belonging to that building.

WHEN the resident list is displayed
THE SYSTEM SHALL display basic information including resident code, full name, phone number, resident type, building, floor, room, and residence status.

WHEN the resident list has a large number of records
THE SYSTEM SHALL display data with pagination.

WHEN Management Board has not been assigned a building by the Admin
THE SYSTEM SHALL not display resident data AND return HTTP 403 with error code MANAGEMENT_BUILDING_NOT_ASSIGNED.

# View owner details

WHEN Management Board selects an owner belonging to the building assigned by the Admin
THE SYSTEM SHALL display the following information:
- Owner code
- Owner full name
- Phone number
- Email
- Building
- Floor
- Room
- Residence status
- Family member list

WHEN the system displays the family member list
THE SYSTEM SHALL display full name, resident code, relationship, and residence status of each member.

WHEN the owner does not have any recorded family members
THE SYSTEM SHALL display an empty family member list.

WHEN Management Board selects an owner not belonging to the building assigned by the Admin
THE SYSTEM SHALL deny access AND return HTTP 403 with error code OWNER_OUT_OF_SCOPE.

WHEN the owner does not exist
THE SYSTEM SHALL return HTTP 404 with error code OWNER_NOT_FOUND.

# Search residents

WHEN Management Board enters a search keyword
THE SYSTEM SHALL search residents within the scope of the building assigned by the Admin.

WHEN Management Board searches by full name, phone number, email, or apartment code
THE SYSTEM SHALL display the list of residents whose information approximately matches the search keyword.

WHEN there is no resident matching the search keyword
THE SYSTEM SHALL display an empty list AND return message "No matching resident found".

WHEN the search keyword matches a resident belonging to another building
THE SYSTEM SHALL not display that resident.

# Filter residents

WHEN Management Board selects resident type as OWNER
THE SYSTEM SHALL display the list of owners belonging to the assigned building.

WHEN Management Board selects resident type as FAMILY_MEMBER
THE SYSTEM SHALL display the list of family members belonging to the assigned building.

WHEN Management Board selects a floor
THE SYSTEM SHALL display residents belonging to the selected floor in the assigned building.

WHEN Management Board selects a room
THE SYSTEM SHALL display residents belonging to the selected room in the assigned building.

WHEN Management Board selects residence status ACTIVE
THE SYSTEM SHALL display residents currently living in the assigned building.

WHEN Management Board selects residence status MOVED_OUT
THE SYSTEM SHALL display residents who have moved out in the assigned building.

WHEN Management Board selects residence status INACTIVE
THE SYSTEM SHALL display inactive residents in the assigned building.

WHEN the filter has no matching data
THE SYSTEM SHALL display an empty list AND return message "No residents match the filter".

# Add new resident

WHEN Management Board submits resident creation form with valid data
THE SYSTEM SHALL create a new resident in the system AND return HTTP 201 with resident data.

WHEN Management Board adds a resident as Owner
THE SYSTEM SHALL require selecting an apartment belonging to the assigned building AND assign that resident as the owner or representative of the apartment.

WHEN Management Board adds a resident as Family Member
THE SYSTEM SHALL require selecting an apartment or owner belonging to the assigned building AND save the resident's relationship with the owner.

WHEN Management Board adds a resident to an apartment belonging to another building
THE SYSTEM SHALL reject the creation AND return HTTP 403 with error code APARTMENT_OUT_OF_SCOPE.

WHEN Management Board submits resident creation form missing full name, phone number, resident type, apartment, or residence status
THE SYSTEM SHALL return HTTP 400 with error code REQUIRED_FIELD_MISSING.

WHEN Management Board submits resident creation form with phone number or email already existing
THE SYSTEM SHALL return HTTP 409 with error code RESIDENT_DUPLICATED.

WHEN Management Board adds a resident to a non-existing apartment
THE SYSTEM SHALL return HTTP 404 with error code APARTMENT_NOT_FOUND.

# Update resident information

WHEN Management Board submits update form for a resident belonging to the assigned building with valid data
THE SYSTEM SHALL update resident information AND return HTTP 200 with updated resident data.

WHEN Management Board updates full name, phone number, email, date of birth, gender, apartment, relationship, or residence status
THE SYSTEM SHALL update the exact information fields sent in the request.

WHEN Management Board updates the resident's apartment
THE SYSTEM SHALL check that the new apartment exists AND belongs to the assigned building.

WHEN Management Board updates a resident to an apartment belonging to another building
THE SYSTEM SHALL reject the update AND return HTTP 403 with error code APARTMENT_OUT_OF_SCOPE.

WHEN Management Board updates a resident belonging to another building
THE SYSTEM SHALL reject the update AND return HTTP 403 with error code RESIDENT_OUT_OF_SCOPE.

WHEN Management Board updates a non-existing resident
THE SYSTEM SHALL return HTTP 404 with error code RESIDENT_NOT_FOUND.

WHEN Management Board updates email or phone number duplicated with another resident
THE SYSTEM SHALL return HTTP 409 with error code RESIDENT_DUPLICATED.

WHEN Management Board submits update resident form with invalid data
THE SYSTEM SHALL return HTTP 400 with error code INVALID_RESIDENT_DATA.

# Update residence status

WHEN Management Board updates the residence status of a resident belonging to the assigned building
THE SYSTEM SHALL save the new residence status AND return HTTP 200 with updated status data.

WHEN Management Board updates residence status from ACTIVE to MOVED_OUT
THE SYSTEM SHALL update residenceStatus to MOVED_OUT AND save moveOutDate if provided.

WHEN Management Board updates residence status to INACTIVE
THE SYSTEM SHALL deactivate the resident from the default list.

WHEN Management Board updates the status of a resident belonging to another building
THE SYSTEM SHALL reject the action AND return HTTP 403 with error code RESIDENT_OUT_OF_SCOPE.

WHEN residence status is invalid
THE SYSTEM SHALL return HTTP 400 with error code INVALID_RESIDENCE_STATUS.

# Soft delete resident

WHEN Management Board deletes a resident belonging to the assigned building
THE SYSTEM SHALL soft delete the resident by updating residenceStatus to INACTIVE AND return HTTP 200.

WHEN the resident is soft deleted
THE SYSTEM SHALL not display that resident in the default list.

WHEN Management Board enables the INACTIVE status filter
THE SYSTEM SHALL display deactivated residents belonging to the assigned building.

WHEN Management Board deletes a resident belonging to another building
THE SYSTEM SHALL reject the action AND return HTTP 403 with error code RESIDENT_OUT_OF_SCOPE.

WHEN Management Board deletes a non-existing resident
THE SYSTEM SHALL return HTTP 404 with error code RESIDENT_NOT_FOUND.

WHEN Management Board deletes an owner who still has active family members in the apartment
THE SYSTEM SHALL reject the deletion AND return HTTP 409 with error code OWNER_HAS_ACTIVE_MEMBERS.

# Access permission

WHEN unauthenticated user accesses Resident Management feature
THE SYSTEM SHALL deny access AND return HTTP 401 with error code UNAUTHORIZED.

WHEN authenticated user does not have Management Board or Admin role
THE SYSTEM SHALL deny access AND return HTTP 403 with error code FORBIDDEN.

WHEN user has Management Board role but has not been assigned a building by the Admin
THE SYSTEM SHALL deny access to resident data AND return HTTP 403 with error code MANAGEMENT_BUILDING_NOT_ASSIGNED.

WHEN Management Board performs any action with resident data outside the assigned building
THE SYSTEM SHALL reject the action AND return HTTP 403 with error code OUT_OF_ASSIGNED_BUILDING_SCOPE.

WHILE the system is loading resident data
THE SYSTEM SHALL prevent duplicate requests AND display loading state.

## 4. API Contract

# Endpoint: GET /api/v1/management/residents

Request Query Parameters:
{
  "keyword": "Nguyen Van A",
  "residentType": "OWNER",
  "floor": "10",
  "room": "1001",
  "residenceStatus": "ACTIVE",
  "page": 1,
  "size": 20,
  "sort": "fullName,asc"
}

Note:
- Management Board is not allowed to pass buildingId freely.
- The system automatically gets assignedBuildingId from the logged-in Management Board account.
- The returned list only includes residents belonging to assignedBuildingId.

Response 200:
{
  "success": true,
  "data": {
    "assignedBuilding": {
      "buildingId": "BLD001",
      "buildingName": "Building A"
    },
    "items": [
      {
        "residentId": "RES001",
        "fullName": "Nguyen Van A",
        "phone": "0912345678",
        "email": "nguyenvana@example.com",
        "residentType": "OWNER",
        "buildingId": "BLD001",
        "building": "Building A",
        "floor": "10",
        "room": "1001",
        "apartmentId": "APT001",
        "residenceStatus": "ACTIVE"
      }
    ],
    "pagination": {
      "page": 1,
      "size": 20,
      "totalItems": 50,
      "totalPages": 3
    }
  }
}

Response 200 - Empty Data:
{
  "success": true,
  "data": {
    "assignedBuilding": {
      "buildingId": "BLD001",
      "buildingName": "Building A"
    },
    "items": [],
    "pagination": {
      "page": 1,
      "size": 20,
      "totalItems": 0,
      "totalPages": 0
    }
  },
  "message": "No matching resident found"
}

Response 400:
{
  "success": false,
  "error": {
    "code": "INVALID_FILTER",
    "message": "Invalid filter condition"
  }
}

Response 401:
{
  "success": false,
  "error": {
    "code": "UNAUTHORIZED",
    "message": "No access permission"
  }
}

Response 403:
{
  "success": false,
  "error": {
    "code": "MANAGEMENT_BUILDING_NOT_ASSIGNED",
    "message": "You have not been assigned a building to manage"
  }
}

# Endpoint: GET /api/v1/management/residents/owners/{ownerId}

Path Parameters:
{
  "ownerId": "OWN001"
}

Response 200:
{
  "success": true,
  "data": {
    "ownerId": "OWN001",
    "residentId": "RES001",
    "fullName": "Nguyen Van A",
    "phone": "0912345678",
    "email": "nguyenvana@example.com",
    "residentType": "OWNER",
    "buildingId": "BLD001",
    "building": "Building A",
    "floor": "10",
    "room": "1001",
    "apartmentId": "APT001",
    "residenceStatus": "ACTIVE",
    "familyMembers": [
      {
        "residentId": "RES002",
        "fullName": "Nguyen Thi B",
        "relationship": "Wife",
        "residenceStatus": "ACTIVE"
      }
    ]
  }
}

Response 403:
{
  "success": false,
  "error": {
    "code": "OWNER_OUT_OF_SCOPE",
    "message": "You do not have permission to view an owner belonging to another building"
  }
}

Response 404:
{
  "success": false,
  "error": {
    "code": "OWNER_NOT_FOUND",
    "message": "Owner not found"
  }
}

# Endpoint: POST /api/v1/management/residents

Request:
{
  "fullName": "Nguyen Van A",
  "phone": "0912345678",
  "email": "nguyenvana@example.com",
  "dateOfBirth": "1990-01-15",
  "gender": "MALE",
  "residentType": "OWNER",
  "apartmentId": "APT001",
  "relationship": null,
  "residenceStatus": "ACTIVE",
  "moveInDate": "2026-05-31"
}

Response 201:
{
  "success": true,
  "data": {
    "residentId": "RES001",
    "fullName": "Nguyen Van A",
    "phone": "0912345678",
    "email": "nguyenvana@example.com",
    "residentType": "OWNER",
    "buildingId": "BLD001",
    "building": "Building A",
    "floor": "10",
    "room": "1001",
    "apartmentId": "APT001",
    "residenceStatus": "ACTIVE",
    "moveInDate": "2026-05-31"
  },
  "message": "Resident created successfully"
}

Response 400:
{
  "success": false,
  "error": {
    "code": "INVALID_RESIDENT_DATA",
    "message": "Invalid resident data"
  }
}

Response 403:
{
  "success": false,
  "error": {
    "code": "APARTMENT_OUT_OF_SCOPE",
    "message": "You do not have permission to add a resident to an apartment belonging to another building"
  }
}

Response 404:
{
  "success": false,
  "error": {
    "code": "APARTMENT_NOT_FOUND",
    "message": "Apartment not found"
  }
}

Response 409:
{
  "success": false,
  "error": {
    "code": "RESIDENT_DUPLICATED",
    "message": "Phone number or email already exists in the system"
  }
}

# Endpoint: PUT /api/v1/management/residents/{residentId}

Request:
{
  "fullName": "Nguyen Van A",
  "phone": "0987654321",
  "email": "nguyenvana_new@example.com",
  "dateOfBirth": "1990-01-15",
  "gender": "MALE",
  "residentType": "OWNER",
  "apartmentId": "APT001",
  "relationship": null,
  "residenceStatus": "ACTIVE",
  "moveInDate": "2026-05-31",
  "moveOutDate": null
}

Response 200:
{
  "success": true,
  "data": {
    "residentId": "RES001",
    "fullName": "Nguyen Van A",
    "phone": "0987654321",
    "email": "nguyenvana_new@example.com",
    "residentType": "OWNER",
    "buildingId": "BLD001",
    "building": "Building A",
    "floor": "10",
    "room": "1001",
    "apartmentId": "APT001",
    "residenceStatus": "ACTIVE",
    "moveInDate": "2026-05-31",
    "moveOutDate": null
  },
  "message": "Resident updated successfully"
}

Response 400:
{
  "success": false,
  "error": {
    "code": "INVALID_RESIDENT_DATA",
    "message": "Invalid resident update data"
  }
}

Response 403:
{
  "success": false,
  "error": {
    "code": "RESIDENT_OUT_OF_SCOPE",
    "message": "You do not have permission to update a resident belonging to another building"
  }
}

Response 404:
{
  "success": false,
  "error": {
    "code": "RESIDENT_NOT_FOUND",
    "message": "Resident not found"
  }
}

Response 409:
{
  "success": false,
  "error": {
    "code": "RESIDENT_DUPLICATED",
    "message": "Phone number or email already belongs to another resident"
  }
}

# Endpoint: PATCH /api/v1/management/residents/{residentId}/status

Request:
{
  "residenceStatus": "MOVED_OUT",
  "moveOutDate": "2026-05-31",
  "reason": "Resident has moved out"
}

Response 200:
{
  "success": true,
  "data": {
    "residentId": "RES001",
    "residenceStatus": "MOVED_OUT",
    "moveOutDate": "2026-05-31"
  },
  "message": "Residence status updated successfully"
}

Response 400:
{
  "success": false,
  "error": {
    "code": "INVALID_RESIDENCE_STATUS",
    "message": "Invalid residence status"
  }
}

Response 403:
{
  "success": false,
  "error": {
    "code": "RESIDENT_OUT_OF_SCOPE",
    "message": "You do not have permission to update the status of a resident belonging to another building"
  }
}

Response 404:
{
  "success": false,
  "error": {
    "code": "RESIDENT_NOT_FOUND",
    "message": "Resident not found"
  }
}

# Endpoint: DELETE /api/v1/management/residents/{residentId}

Response 200:
{
  "success": true,
  "message": "Resident deleted successfully"
}

Response 403:
{
  "success": false,
  "error": {
    "code": "RESIDENT_OUT_OF_SCOPE",
    "message": "You do not have permission to delete a resident belonging to another building"
  }
}

Response 404:
{
  "success": false,
  "error": {
    "code": "RESIDENT_NOT_FOUND",
    "message": "Resident not found"
  }
}

Response 409:
{
  "success": false,
  "error": {
    "code": "OWNER_HAS_ACTIVE_MEMBERS",
    "message": "Cannot delete the owner while there are still active family members living in the apartment"
  }
}

## 5. Technical Constraints

- Max response time: 500ms p95 for resident list API.
- Rate limit: 100 requests/minute per user.
- Resident list must support pagination.
- Default page size is 20 records.
- Maximum page size is 100 records.
- Management Board can only view, add, edit, update status, and delete residents belonging to the building assigned by the Admin.
- The system must not trust buildingId sent from frontend for Management Board accounts.
- assignedBuildingId must be retrieved from the logged-in account or Management Board permission assignment table.
- All Management Board APIs must automatically filter data by assignedBuildingId.
- If Management Board has not been assigned a building, the system must return MANAGEMENT_BUILDING_NOT_ASSIGNED error.
- If Management Board manipulates residents or apartments belonging to another building, the system must return 403 error.
- Search function must support approximate search by full name, phone number, email, and apartment code.
- When creating a new resident, the system must check duplicate phone number and email.
- When updating a resident, the system must not allow phone number or email duplicated with another resident.
- When deleting a resident, the system must prioritize soft delete by updating residenceStatus to INACTIVE.
- The system must not delete an owner if the apartment still has active family members.
- When a resident moves out, the system must update residenceStatus to MOVED_OUT and save moveOutDate if provided.
- Returned data must be sorted stably to avoid duplicated or missing records during pagination.
- The system must prevent multiple duplicate requests while data is loading.
- Sensitive resident data must not be displayed if it is not necessary for management operation.
- Create, update, and delete operations by Management Board should be recorded in audit log for later inspection.

## 6. Out of Scope

- Management Board views all residents in the system.
- Management Board views residents belonging to another building.
- Management Board changes the assigned building by itself.
- Management Board assigns building permission to itself or another user.
- Management Board transfers residents to another building.
- Transfer apartment ownership by a separate business process.
- Export resident reports.
- Import resident list from Excel file.
- Export resident list to Excel or PDF.
- Approve new residents.
- Create login account for family members.
- Manage apartment sale or rental contracts.
- Manage resident service fees.
- Manage resident feedback or support requests.
- Send notifications to residents.
- Synchronize resident data with external system.
- View resident residence history.
- View resident login history.
```
