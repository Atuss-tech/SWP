# Feature: Update Resident Personal Information

## 1. User Problem / Pain Points

The apartment management system allows residents to access their own accounts and use resident-related services.

However, in real apartment operations, resident personal information may change over time. A resident may change their phone number, email address, contact address, or other basic personal information. If the system does not allow residents to update their own personal information, they may need to contact the Building Management Board manually through phone calls, messages, emails, or direct communication.

This manual process can cause delays, outdated information, incorrect resident records, and extra workload for the Building Management Board. If resident information is not accurate, the Building Management Board may have difficulty contacting residents, sending announcements, handling requests, supporting emergency cases, sending fee notifications, or resolving resident issues.

Because resident profile data belongs to each resident account, a resident should only be able to update their own personal information. If the system allows a resident to manually select or override `residentId`, the resident may accidentally or intentionally update another resident’s profile.

This creates privacy and security risks. Resident personal information may include full name, date of birth, gender, phone number, email, and contact address. If the information is updated incorrectly or by the wrong person, it may affect communication, resident support, apartment operations, and data reliability.

The user is facing the following main problems:

* Residents need a formal way to update their own personal information.
* Residents may change their phone number, email, or contact address.
* Residents may need to contact the Building Management Board manually for small profile updates.
* The Building Management Board may spend extra time updating resident information manually.
* Resident data may become outdated if updates are not handled quickly.
* Incorrect phone numbers or emails may cause failed communication.
* Important announcements may not reach the correct resident.
* Resident support requests may be delayed due to inaccurate contact information.
* The system may contain duplicate email addresses or phone numbers if uniqueness is not validated.
* A resident may try to update another resident’s profile.
* A resident may try to manually change `residentId` to bypass ownership rules.
* A resident may try to update management-controlled fields such as apartment unit, building, floor, resident code, role, or residence status.
* The system needs a reliable way to ensure that every profile update belongs to the currently logged-in resident.
* The Building Management Board needs resident profile data to stay accurate and up to date.

---

## 2. Feature Goals

Build a resident personal information update feature that includes:

* Allow residents to update their own basic personal information.
* Allow residents to update full name, date of birth, gender, phone number, email, and contact address.
* Ensure residents can only update their own profile.
* Prevent residents from updating another resident’s profile.
* Prevent the frontend from controlling or overriding `residentId`.
* Determine the current resident from the authenticated user account.
* Validate all submitted profile information before saving.
* Validate that full name is not empty.
* Validate that date of birth is not a future date.
* Validate that gender is within the allowed values.
* Validate that phone number follows the required format.
* Validate that email follows the required format.
* Validate that email and phone number are unique in the system.
* Prevent residents from updating management-controlled information.
* Update the resident profile only after all validations pass.
* Return clear error messages when submitted data is invalid.
* Update the `updatedAt` timestamp after a successful profile update.
* Keep enough activity history for debugging and security review if supported.
* Reduce manual profile update requests sent to the Building Management Board.
* Improve resident data accuracy and communication reliability.

---

## 3. Primary Users

### Resident

Resident is the primary user who updates their own personal information.

Resident can:

* Log into the system.
* Access the “My Profile” or “Personal Information” screen.
* View their current personal information.
* Edit allowed personal information fields.
* Update full name.
* Update date of birth.
* Update gender.
* Update phone number.
* Update email.
* Update contact address.
* Submit the updated information.
* Receive validation error messages if the submitted data is invalid.
* See the updated profile information after a successful update.

Resident cannot:

* Update another resident’s profile.
* Select or manually change `residentId`.
* Update management-controlled fields.
* Change resident code.
* Change apartment unit.
* Change building.
* Change floor.
* Change account role.
* Change account status.
* Change residence status.
* Delete their own account through this feature.
* Change password through this feature.
* Upload or change avatar through this feature.
* Verify email or phone number using OTP through this feature.

### Building Management Board

Building Management Board is the group that uses resident information for apartment operations and resident support.

Building Management Board may need to:

* Use updated resident information for communication.
* Send announcements to the correct phone number or email.
* Contact residents in emergency or service-related cases.
* Support resident requests using accurate profile data.
* Reduce manual work caused by basic profile update requests.
* Review profile update activity if supported by the system.

Building Management Board cannot in this feature:

* Update resident profiles through this resident self-service feature.
* Approve or reject resident profile changes unless a separate approval feature exists.
* Change resident apartment information through this feature.
* Use this feature as the main resident management feature.
* Change account roles or residence status through this feature.

### Admin

Admin may supervise resident account data and system rules depending on project permission design.

Admin may need to:

* Ensure that resident profile update rules are correctly enforced.
* Monitor failed update attempts if audit logging is supported.
* Check duplicate email or phone number issues.
* Confirm that residents cannot update restricted fields.
* Maintain system-level data integrity.

Admin cannot in this feature:

* Use this resident self-service API to update a resident profile.
* Bypass validation rules through this feature.
* Change apartment assignment through this feature.
* Change resident code through this feature.
* Change residence status through this feature.

### System Auditor / Manager

System Auditor or higher-level Manager may need to review profile update records and unauthorized access attempts.

This user may need to check:

* Who updated the resident profile.
* Which resident profile was updated.
* When the update happened.
* Whether the update was successful or failed.
* Whether unauthorized access attempts were blocked.
* Whether a resident attempted to update another resident’s profile.
* Whether restricted fields were submitted in the request.
* Whether email or phone number duplication was prevented.

---

## 4. Business Constraints

* Residents can only update personal information for their own account.
* Residents cannot update another resident’s profile.
* Residents cannot manually change `residentId`.
* The system must not allow the frontend to control or override `residentId`.
* The backend must determine the current resident from the authenticated user account.
* The update request API should not require the frontend to send `residentId`.
* The resident must be logged in before updating personal information.
* The resident account must exist and be active.
* The resident profile must exist before it can be updated.
* Only basic personal information can be updated by the resident.
* Full name can be updated if it passes validation.
* Date of birth can be updated if it is valid and not in the future.
* Gender can be updated only using allowed values.
* Phone number can be updated only if it has a valid format.
* Email can be updated only if it has a valid format.
* Email must be unique in the system.
* Phone number must be unique in the system.
* Contact address must not exceed the maximum allowed length.
* Residents cannot update resident code.
* Residents cannot update apartment unit.
* Residents cannot update building.
* Residents cannot update floor.
* Residents cannot update role.
* Residents cannot update account status.
* Residents cannot update residence status.
* Residents cannot change ownership or rental relationship through this feature.
* If the submitted data is invalid, the system must reject the update.
* If the update succeeds, the updated data must be reflected in the resident profile screen.
* If the update fails, the original profile data must remain unchanged.
* The system should reduce manual communication between residents and the Building Management Board.
* The system should prevent confusion caused by outdated or incorrect resident information.

---

## 5. Technical Constraints

* APIs must use the project’s standard authentication mechanism.

* Unauthenticated users must not access resident profile update APIs.

* Authenticated users without the `RESIDENT` role must not update resident personal information through this feature.

* The backend must determine the current resident from the logged-in account.

* The backend must not trust `residentId` sent from the frontend.

* The update profile API should not require the frontend to send `residentId`.

* Every request to update resident personal information must validate that the profile belongs to the current resident.

* Every request to update resident personal information must validate input fields before saving.

* Every request to update resident personal information must validate that `fullName` is not empty.

* Every request to update resident personal information must validate that `fullName` length is within the allowed range.

* Every request to update resident personal information must validate that `dateOfBirth` is not a future date.

* Every request to update resident personal information must validate that `gender` is one of the allowed values.

* Every request to update resident personal information must validate that `phoneNumber` has a valid format.

* Every request to update resident personal information must validate that `email` has a valid format.

* Every request to update resident personal information must validate that `phoneNumber` is unique.

* Every request to update resident personal information must validate that `email` is unique.

* Every request to update resident personal information must validate that `contactAddress` does not exceed the maximum allowed length.

* The backend must ignore or reject restricted fields submitted in the request body.

* Restricted fields include `residentCode`, `apartmentId`, `buildingId`, `floor`, `role`, `accountStatus`, and `residenceStatus`.

* Updating resident profile data must be handled in a transaction.

* If profile update fails, the resident profile must not be partially updated.

* If the update succeeds, the system must update the `updatedAt` field.

* If the update succeeds, the updated information must be reflected in the resident profile API.

* If the user is not authenticated, the system must return:

```text
UNAUTHORIZED
```

* If the authenticated user is not a Resident, the system must return:

```text
FORBIDDEN
```

* If the resident profile does not exist, the system must return:

```text
RESIDENT_PROFILE_NOT_FOUND
```

* If the submitted full name is empty or invalid, the system must return:

```text
INVALID_FULL_NAME
```

* If the submitted date of birth is invalid, the system must return:

```text
INVALID_DATE_OF_BIRTH
```

* If the submitted gender is invalid, the system must return:

```text
INVALID_GENDER
```

* If the submitted phone number is missing, the system must return:

```text
PHONE_NUMBER_REQUIRED
```

* If the submitted phone number format is invalid, the system must return:

```text
INVALID_PHONE_NUMBER
```

* If the submitted phone number is already used by another account, the system must return:

```text
PHONE_NUMBER_ALREADY_EXISTS
```

* If the submitted email is missing, the system must return:

```text
EMAIL_REQUIRED
```

* If the submitted email format is invalid, the system must return:

```text
INVALID_EMAIL
```

* If the submitted email is already used by another account, the system must return:

```text
EMAIL_ALREADY_EXISTS
```

* If the submitted contact address exceeds the maximum allowed length, the system must return:

```text
ADDRESS_TOO_LONG
```

* If the request contains restricted fields, the system must return:

```text
RESTRICTED_FIELD_NOT_ALLOWED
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
    "code": "INVALID_EMAIL",
    "message": "Email format is invalid"
  }
}
```

* Resident profile responses should not expose unnecessary personal information.

* Passwords, authentication data, and sensitive system data must not be exposed in resident profile API responses.

* Important profile update actions should be auditable.

* Audit Log should store unauthorized attempts with:

  * Acting user
  * Action type
  * Target entity
  * Target entity ID
  * Resident ID
  * Result status
  * Action time
  * IP address
  * User agent

---

## 6. Open Questions to Clarify

### Profile Update Flow

* Should changing email require OTP or email verification?
* Should changing phone number require SMS OTP verification?
* Should the Building Management Board need to approve profile changes before they become active?
* Should the request go directly to update after resident submission?
* Should residents be allowed to update their full name freely?
* Should full name changes require Building Management Board approval?
* Should residents receive a confirmation message after updating their profile?
* Should residents be notified by email after profile information is changed?
* Should the system show the last updated time on the profile screen?

### Data Ownership Rule

* Should the backend reject the request if `residentId` is included in the request body?
* Should restricted fields be ignored or rejected if submitted?
* Should the resident profile be linked directly to the authenticated user account?
* Should residents be allowed to update contact address separately from apartment address?
* Should contact address be optional or required?
* Should email and phone number be unique across all users or only across residents?
* Should inactive resident accounts be allowed to update personal information?
* Should blocked or suspended resident accounts be allowed to update personal information?

### Validation

* What is the minimum and maximum length for full name?
* Should full name allow numbers or special characters?
* Which phone number format should be accepted?
* Should the phone number be limited to Vietnamese phone numbers only?
* Should the email field be required?
* Should the phone number field be required?
* Should date of birth be required?
* Should the system validate minimum resident age?
* Should gender include only `MALE`, `FEMALE`, and `OTHER`?
* Should address support multiple lines?
* Should address have a maximum length of 255 characters?

### Security

* Should unauthorized access return `403 FORBIDDEN` or `404 NOT_FOUND` to avoid exposing profile existence?
* Should failed permission checks be recorded in Audit Log?
* Should repeated unauthorized attempts trigger Admin notification?
* Should the system store old and new values after profile updates?
* Should the system mask email or phone number in API responses?
* Should password, token, or authentication fields always be excluded from the response?
* Should residents be required to re-enter password before changing email or phone number?
* Should the system notify the resident when email or phone number is changed?

### API Design

* Should the update profile API use `/api/v1/residents/me/profile`?
* Should the profile detail API use `/api/v1/residents/me/profile`?
* Should the update API use `PUT` or `PATCH`?
* Should partial updates be allowed?
* Should the API return the full updated profile or only the changed fields?
* Should the API return display labels together with enum values?
* Should the API use the same response format as other modules?
* Should restricted fields be omitted from the response?
* Should the API support optimistic locking to prevent update conflicts?

### Integration With Other Modules

* Will User Management provide resident account and role mapping?
* Will Apartment Management provide apartment unit, building, and floor information?
* Will Building Management Board use the updated phone number and email for communication?
* Will Notification Management send profile update confirmation?
* Will Audit Log Management record profile update actions?
* Will Request/Complaint Management use updated resident contact information?
* Will Service Fee Management use updated resident email or phone number for fee notifications?
* Will Maintenance Management use updated resident contact information?
* Will Reporting show resident profile update history?
* Will mobile app use the same profile update API?

---

## 7. Out of Scope for This Phase

This phase does not handle:

* Admin creating resident accounts.
* Admin updating resident profiles.
* Building Management Board updating resident profiles.
* Resident account registration.
* Resident account deletion.
* Resident password change.
* Resident forgot password.
* Uploading avatar.
* Changing profile avatar.
* Email OTP verification.
* SMS OTP verification.
* Two-factor authentication.
* Social login linking.
* Google account linking.
* Facebook account linking.
* Zalo account linking.
* Changing resident code.
* Changing apartment unit.
* Changing building.
* Changing floor.
* Changing ownership relationship.
* Changing rental relationship.
* Changing residence status.
* Changing account role.
* Changing account status.
* Updating household member information.
* Updating emergency contact information.
* Updating vehicle information.
* Updating pet information.
* Service fee management.
* Maintenance request management.
* Complaint/request management.
* Announcement management.
* Notification sending.
* Push notification.
* SMS notification.
* Email notification.
* Zalo OA notification.
* Advanced audit log viewing UI.
* Exporting resident profile history to Excel.
* Exporting resident profile history to PDF.
* Mobile app-specific profile update flow.
* Button-level permissions.
* Single Sign-On.
* Multi-Factor Authentication.
