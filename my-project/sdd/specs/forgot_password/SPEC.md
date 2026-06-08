# Feature: Forgot Password / Reset Password — FULL SPECIFICATION

Status: Draft  
Author: | Tech Lead Approval: | Date:

---

## 1. Business Context & Goals

The apartment management system needs a **Forgot Password / Reset Password** feature so users can recover access to their accounts when they forget their password, while still protecting resident data, financial data, and role-based access permissions.

This feature is separated from the main login flow because it has its own business rules, servlet endpoints, security rules, error handling, audit logging, and test cases. With the current architecture using **Java 17 + Jakarta Servlet 6.0 + JDBC + JSP/JSTL + SQL Server 2019 + Session-Based Authentication + bcrypt**, the forgot/reset password flow must be specified independently so Backend, Frontend, and QA can implement it consistently.

### Goals

| Goal | Objective | Success Metric |
|---|---|---|
| G1 | Allow users to recover accounts securely | 100% of reset tokens/OTPs can only be used once |
| G2 | Prevent account enumeration | Same response for existing and non-existing email/phone |
| G3 | Prevent forgot password request spam | Rate limit works correctly 100% of the time |
| G4 | Invalidate old sessions after password reset | 100% of old sessions become invalid |
| G5 | Provide a clear user experience on JSP pages | User can complete reset password flow clearly |
| G6 | Ensure consistent frontend error handling | 100% of errors are displayed using standard code/message |

---

## 2. Stakeholders & User Personas

| Role | Persona | Main Need | Restriction |
|---|---|---|---|
| ADMIN | System Administrator | Recover password securely with strong verification | Must log in again after reset |
| MANAGEMENT | Building Management Staff | Reset password to continue managing assigned building | Cannot access other buildings after reset |
| FINANCE | Finance Officer | Recover account to manage fees, payments, and debts | Should require stronger security verification |
| TECHNICIAN | Maintenance Staff | Recover account to process repair requests | Cannot view finance/resident data outside permission |
| GUARD | Security Guard | Recover account to log in at the security checkpoint | Cannot view system configuration |
| RESIDENT | Resident | Receive OTP/link to reset password | Can only view personal data |
| Backend Developer | Java Servlet Engineer | Needs clear servlet contract, request parameters, and session handling | Must not use JWT/refresh-token logic incorrectly |
| Frontend Developer | JSP/JSTL Engineer | Needs JSP form flow, Bootstrap alerts, and clear messages | Must not guess error behavior |
| QA Tester | Tester | Needs clear AC and test cases to verify all flows | Cannot test properly without AC/API details |

---

## 3. User Stories (all paths)

### 3.1 Happy Path — Successful Forgot Password Request

| ID | User Story |
|---|---|
| US-FP-001 | As a user, I want to click “Forgot Password” on the JSP login page and enter my registered email or phone number. |
| US-FP-002 | As a user, I want to receive an OTP or reset link to verify my identity. |
| US-FP-003 | As a user, I want to enter a new password and confirm it to reset my password. |
| US-FP-004 | As a user, after successfully resetting my password, I want to log in using the new password. |
| US-FP-005 | As an ADMIN, after resetting my password, I must log in again so the system can create a new session. |

### 3.2 Error Path — Failed Forgot Password Flow

| ID | User Story |
|---|---|
| US-FP-006 | As a user, when I enter a non-existing email/phone, I still receive a generic message to prevent account enumeration. |
| US-FP-007 | As a user, when the OTP/reset token expires, I want to see a clear message and be able to request a new one. |
| US-FP-008 | As a user, when the confirmation password does not match, I want the system to show the correct error. |
| US-FP-009 | As a user, when the new password is too weak, I want the system to show the password policy. |
| US-FP-010 | As a user, when I send too many requests, I want the system to tell me to wait before trying again. |

### 3.3 Edge Cases

| ID | User Story |
|---|---|
| US-FP-011 | As a user, when a reset token has already been used once, I cannot reuse it. |
| US-FP-012 | As a user, after successfully resetting my password, all old login sessions must be invalidated. |
| US-FP-013 | As a user, if I reset my password while logged in on another device, that old device must be required to log in again. |
| US-FP-014 | As a RESIDENT, if SMS OTP delivery fails, I want to resend OTP and have a fallback option through email OTP/reset link. |
| US-FP-015 | As the system, if abnormal reset requests are detected, I want to write an audit log and temporarily block requests. |
| US-FP-016 | As a user, if I do not receive the OTP/link, I want to click “Resend” after a 60-second cooldown. |
| US-FP-017 | As a Frontend Developer, I want forgot/reset password errors to be forwarded to JSP with clear messages so Bootstrap alerts can display them. |

---

## 4. Acceptance Criteria (EARS — exhaustive)

### 4.1 Forgot Password Request

| AC-ID | Condition (WHEN) | Action (IF/SHALL) | Expected Result (THEN) |
|---|---|---|---|
| AC-FP-001 | When the user enters email/phone into the forgot password form | The system SHALL validate the input format in the Servlet | If valid, continue processing the request |
| AC-FP-002 | When the email/phone exists in SQL Server | The system SHALL generate a reset token/OTP | Send reset instructions through email/SMS |
| AC-FP-003 | When the email/phone does not exist | The system SHALL return a generic response | Do not reveal whether the account exists |
| AC-FP-004 | When the user sends more than 5 requests within 15 minutes | The system SHALL block the request | Return a rate limit error and display it on JSP |
| AC-FP-005 | When a reset token/OTP is generated | The system SHALL store the token as a hash | Plaintext token must not be stored in SQL Server |
| AC-FP-006 | When OTP/reset link is sent successfully | The system SHALL write an audit log | Log includes user_id if available, IP, user_agent, and timestamp |
| AC-FP-007 | When any forgot/reset endpoint error occurs | The system SHALL set request attributes error_code and message | JSP can display the error using Bootstrap alert |

### 4.2 Reset Password

| AC-ID | Condition (WHEN) | Action (IF/SHALL) | Expected Result (THEN) |
|---|---|---|---|
| AC-FP-010 | When the user enters a valid reset token and valid new password | The system SHALL update password_hash using bcrypt | Password is changed successfully |
| AC-FP-011 | When the reset token is expired | The system SHALL reject the reset | Return RESET_TOKEN_EXPIRED |
| AC-FP-012 | When the reset token does not exist or is incorrect | The system SHALL reject the reset | Return RESET_TOKEN_INVALID |
| AC-FP-013 | When the reset token has already been used | The system SHALL reject the reset | Return RESET_TOKEN_USED |
| AC-FP-014 | When new password and confirmation password do not match | The system SHALL reject the reset | Return PASSWORD_MISMATCH |
| AC-FP-015 | When the new password does not meet password policy | The system SHALL reject the reset | Return PASSWORD_WEAK |
| AC-FP-016 | When password reset succeeds | The system SHALL update password_changed_at and force_logout_at | Old sessions become invalid |
| AC-FP-017 | When password reset succeeds | The system SHALL send an email/SMS security notification | User receives a password changed notification |
| AC-FP-018 | When the new password is the same as the current password | The system SHOULD reject it if password reuse is not allowed | Return PASSWORD_REUSED |

### 4.3 Resend OTP / Reset Link and Fallback Channel

| AC-ID | Condition (WHEN) | Action (IF/SHALL) | Expected Result (THEN) |
|---|---|---|---|
| AC-FP-020 | When the user clicks “Resend OTP/link” before 60 seconds | The system SHALL reject resend | Return RESEND_TOO_SOON |
| AC-FP-021 | When the user clicks “Resend OTP/link” after 60 seconds | The system SHALL create a new OTP/link and revoke the old token | New OTP/link is sent if provider is available |
| AC-FP-022 | When SMS OTP delivery fails | The system SHALL retry according to provider policy | If still failed, fallback to email if user has email |
| AC-FP-023 | When fallback from SMS to email succeeds | The system SHALL return a generic success response | User is not blocked due to SMS provider failure |
| AC-FP-024 | When both SMS and Email fail | The system SHALL write an audit log and return provider error | Return EMAIL_PROVIDER_ERROR or SMS_PROVIDER_ERROR |
| AC-FP-025 | When resend exceeds 3 times/day/user | The system SHALL block resend | Return RESEND_LIMIT_EXCEEDED |

---

## 5. Servlet Contracts / Request & Response Flow

### 5.0 Common Error Response Structure

With the **JSP + Servlet** stack, errors can be handled in two ways:

1. Forward back to JSP and pass errors through `request.setAttribute`.
2. Return JSON if the request comes from AJAX/fetch.

Standard error structure:

```json
{
  "error_code": "PASSWORD_WEAK",
  "message": "Password must contain at least 8 characters, including uppercase, lowercase, number, and special character"
}
```

| Field | Type | Required | Description |
|---|---|---:|---|
| error_code | string | YES | Machine-readable error code, e.g. `PASSWORD_WEAK`, `RESET_TOKEN_EXPIRED` |
| message | string | YES | Error message displayed to user or mapped by frontend |
| details | object | NO | Additional information for debug/client validation, without sensitive data |
| trace_id | string | NO | Trace ID for support/logging |

### 5.1 GET /forgot-password

| Field | Value |
|---|---|
| Method & URL | GET /forgot-password |
| Servlet | ForgotPasswordServlet#doGet |
| Description | Display forgot password form |
| Auth Required | None |
| View | /WEB-INF/views/auth/forgot-password.jsp |
| Response | JSP page |

### 5.2 POST /forgot-password

| Field | Value |
|---|---|
| Method & URL | POST /forgot-password |
| Servlet | ForgotPasswordServlet#doPost |
| Description | Process forgot password request |
| Auth Required | None |
| Rate Limit | 5 requests / 15 minutes / IP |
| Request Parameters | email_or_phone, channel |
| Success View | /WEB-INF/views/auth/forgot-password-result.jsp |
| Error View | /WEB-INF/views/auth/forgot-password.jsp |

#### Request Parameters

| Parameter | Required | Description |
|---|---:|---|
| email_or_phone | YES | Registered email or phone number |
| channel | NO | EMAIL or SMS |

#### Success Message

```text
If the account exists, reset password instructions have been sent.
```

#### Error Responses

| HTTP | Error Code | When it happens |
|---:|---|---|
| 400 | INVALID_INPUT | Invalid email/phone format |
| 429 | RESET_RATE_LIMIT | More than 5 requests / 15 minutes / IP |
| 502 | SMS_PROVIDER_ERROR | Cannot send OTP through SMS and fallback is not available |
| 502 | EMAIL_PROVIDER_ERROR | Cannot send reset link/email |
| 500 | RESET_SERVICE_ERROR | System error |

### 5.3 GET /reset-password

| Field | Value |
|---|---|
| Method & URL | GET /reset-password?token=... |
| Servlet | ResetPasswordServlet#doGet |
| Description | Validate token and display new password form |
| Auth Required | None |
| View | /WEB-INF/views/auth/reset-password.jsp |
| Error View | /WEB-INF/views/auth/reset-password-invalid.jsp |

#### Request Parameters

| Parameter | Required | Description |
|---|---:|---|
| token | YES | Reset token from email/link |

### 5.4 POST /reset-password

| Field | Value |
|---|---|
| Method & URL | POST /reset-password |
| Servlet | ResetPasswordServlet#doPost |
| Description | Set new password |
| Auth Required | None |
| Rate Limit | 10 requests / 15 minutes / IP |
| Request Parameters | reset_token, new_password, confirm_password |
| Success View | /WEB-INF/views/auth/reset-password-success.jsp |
| Error View | /WEB-INF/views/auth/reset-password.jsp |

#### Request Parameters

| Parameter | Required | Description |
|---|---:|---|
| reset_token | YES | Reset password token |
| new_password | YES | New password |
| confirm_password | YES | Confirm new password |

#### Success Message

```text
Password reset successfully. Please log in again using your new password.
```

#### Error Responses

| HTTP | Error Code | When it happens |
|---:|---|---|
| 400 | INVALID_INPUT | Required field is missing |
| 400 | PASSWORD_WEAK | Password does not meet policy |
| 400 | PASSWORD_MISMATCH | Confirmation password does not match |
| 400 | PASSWORD_REUSED | New password is the same as old password if policy disallows reuse |
| 401 | RESET_TOKEN_INVALID | Invalid token |
| 401 | RESET_TOKEN_EXPIRED | Expired token |
| 401 | RESET_TOKEN_USED | Token already used |
| 429 | RESET_RATE_LIMIT | Too many reset attempts |
| 500 | RESET_SERVICE_ERROR | System error |

### 5.5 POST /resend-reset

| Field | Value |
|---|---|
| Method & URL | POST /resend-reset |
| Servlet | ResendResetServlet#doPost |
| Description | Resend OTP or reset link |
| Auth Required | None |
| Rate Limit | 3 resend / day / user or 5 requests / 15 minutes / IP |
| Request Parameters | email_or_phone, channel |
| Success View | /WEB-INF/views/auth/forgot-password-result.jsp |
| Error View | /WEB-INF/views/auth/forgot-password.jsp |

#### Error Responses

| HTTP | Error Code | When it happens |
|---:|---|---|
| 400 | INVALID_INPUT | Invalid email/phone format |
| 429 | RESEND_TOO_SOON | User resends before 60 seconds |
| 429 | RESEND_LIMIT_EXCEEDED | More than 3 resends/day/user |
| 429 | RESET_RATE_LIMIT | Too many requests from IP |
| 502 | SMS_PROVIDER_ERROR | SMS error and fallback is not available |
| 502 | EMAIL_PROVIDER_ERROR | Email error |
| 500 | RESET_SERVICE_ERROR | System error |

---

## 6. Data Models & DB Schema Changes

### 6.1 Table: password_reset_tokens

Using **SQL Server 2019**.

| Column | Type | Nullable | Description |
|---|---|---|---|
| id | UNIQUEIDENTIFIER PK | NO | Primary key |
| user_id | INT or UNIQUEIDENTIFIER FK users.id | NO | User who requested password reset |
| token_hash | NVARCHAR(255) | NO | SHA-256 hash of reset token/OTP |
| channel | NVARCHAR(20) | NO | EMAIL, SMS |
| destination_hash | NVARCHAR(255) | NO | Hash of email/phone receiving reset |
| expires_at | DATETIME2 | NO | Token expiration time, recommended 10–15 minutes |
| used_at | DATETIME2 | YES | NULL if not used |
| revoked_at | DATETIME2 | YES | NULL if not revoked |
| resend_count | INT DEFAULT 0 | NO | Number of resend attempts for token/request |
| request_ip | VARCHAR(45) | YES | Request IP address |
| user_agent | NVARCHAR(500) | YES | Browser/device user agent |
| created_at | DATETIME2 DEFAULT SYSDATETIME() | NO | Creation timestamp |

### 6.2 Indexes / Constraints for password_reset_tokens

| Index / Constraint | Purpose |
|---|---|
| INDEX idx_password_reset_tokens_token_hash (token_hash) | Optimize verify/reset query by token_hash |
| INDEX idx_password_reset_tokens_user_used (user_id, used_at) | Optimize finding active/unused tokens by user |
| INDEX idx_password_reset_tokens_user_created (user_id, created_at) | Optimize resend/rate limit checks by user |
| INDEX idx_password_reset_tokens_expires_at (expires_at) | Optimize cleanup job for expired tokens |
| UNIQUE(token_hash) | Prevent duplicate token hash |
| CHECK(channel IN ('EMAIL', 'SMS')) | Ensure valid channel |

### 6.3 Update users Table

| Column | Type | Nullable | Description |
|---|---|---|---|
| password_changed_at | DATETIME2 | YES | Last password change/reset time |
| force_logout_at | DATETIME2 | YES | Used to invalidate old sessions |

### 6.4 Data Relationships

| Relationship | Description |
|---|---|
| users 1-n password_reset_tokens | One user can have many password reset requests |
| password_reset_tokens.user_id → users.id | Each reset token belongs to one user |
| successful reset → users.force_logout_at updated | Old sessions become invalid |
| new token created → old token may be revoked_at | Prevent multiple active tokens causing confusion |

### 6.5 Standard Role Values

The system uses the following standard role values in the `users` table:

| Role | Description |
|---|---|
| ADMIN | System administrator with full system permissions |
| MANAGEMENT | Building management staff assigned to manage apartment/building operations |
| FINANCE | Finance staff responsible for fees, payments, debts, and financial records |
| TECHNICIAN | Maintenance staff responsible for repair tickets and technical tasks |
| GUARD | Security guard responsible for checkpoint/security-related tasks |
| RESIDENT | Resident account with access to personal apartment-related information |

The `role` column in the `users` table should only allow these values:

```sql
CHECK (role IN ('ADMIN', 'MANAGEMENT', 'FINANCE', 'TECHNICIAN', 'GUARD', 'RESIDENT'))
```

Recommended SQL Server column definition:

```sql
role NVARCHAR(30) NOT NULL,
CONSTRAINT CK_users_role CHECK (role IN (
    'ADMIN',
    'MANAGEMENT',
    'FINANCE',
    'TECHNICIAN',
    'GUARD',
    'RESIDENT'
))
```

---

## 7. Non-Functional Requirements

### Performance: SLA targets

| Metric | Target | Measurement |
|---|---|---|
| Forgot password request latency P50 | < 500ms | Servlet logs / APM |
| Forgot password request latency P95 | < 3s | JMeter load test |
| Resend reset latency P95 | < 3s | JMeter load test |
| Reset password latency P95 | < 3s | JMeter load test |
| Token verification latency | < 100ms | SQL Server query time |
| Email/SMS queue response | < 1s | Queue/job monitoring |
| Throughput | 100 requests/minute | JMeter load test |

### Security: auth, data handling, compliance

- Do not return direct errors such as “email does not exist”.
- Reset token/OTP can only be used once.
- Reset token/OTP expires after 10–15 minutes.
- Reset token must be stored as a hash, never plaintext.
- New password must be hashed using bcrypt.
- After successful password reset, update `password_changed_at` and `force_logout_at`.
- Each authenticated request must verify whether the session is still valid.
- If a session was created before `force_logout_at`, the system must invalidate the session and require login again.
- Send security notification through email/SMS after password change.
- Rate limit forgot-password, resend-reset, and reset-password endpoints.
- Write audit logs for all forgot/reset/resend requests.
- HTTPS is required in production deployment.
- Session cookie should use `HttpOnly`, `Secure`, and `SameSite=Lax` or `Strict`.
- Do not log plaintext password, OTP, or reset token.
- Follow personal data protection principles equivalent to PDPA/GDPR-equivalent VN.

### Password Policy

| Rule | Requirement |
|---|---|
| Minimum length | 8 characters |
| Maximum length | 72 characters to fit bcrypt input limit |
| Uppercase | At least 1 character A-Z |
| Lowercase | At least 1 character a-z |
| Number | At least 1 character 0-9 |
| Special character | At least 1 special character, e.g. `!@#$%^&*` |
| Not allowed | All spaces, containing email/phone/username, common passwords such as `12345678`, `Password@123` |
| Reuse policy | SHOULD reject using the current password again |

Standard message for `PASSWORD_WEAK`:

```json
{
  "error_code": "PASSWORD_WEAK",
  "message": "Password must be 8–72 characters long and include at least 1 uppercase letter, 1 lowercase letter, 1 number, and 1 special character; it must not contain email/phone/username or be a common password"
}
```

### Scalability: expected load

| Item | Target |
|---|---|
| Concurrent forgot-password requests | 100 requests/minute |
| Concurrent resend-reset requests | 100 requests/minute |
| Email/SMS delivery | Can be handled asynchronously through background job |
| Token storage | SQL Server table password_reset_tokens |
| Rate limit counter | SQL Server table or in-memory cache depending on scale |
| Token cleanup job | Scheduled periodically using ServletContextListener/Scheduled Job or Windows Task Scheduler calling an internal endpoint |

### Availability: uptime requirement

| Requirement | Target |
|---|---|
| Auth module uptime | 99.9% |
| Forgot password endpoint | Independent from resident management module |
| Email/SMS failure handling | Retry and fallback channel available |
| Health check | Monitor email/SMS provider status |
| Provider degraded mode | If SMS fails, fallback to email when valid email exists |

---

## 8. Error Handling Matrix

### 8.1 Error Response Structure

```json
{
  "error_code": "RESET_TOKEN_EXPIRED",
  "message": "The reset password token has expired"
}
```

In JSP, errors are passed through:

```java
request.setAttribute("error_code", "RESET_TOKEN_EXPIRED");
request.setAttribute("message", "The reset password token has expired");
request.getRequestDispatcher("/WEB-INF/views/auth/reset-password.jsp").forward(request, response);
```

| Field | Required | Description |
|---|---:|---|
| error_code | YES | Fixed error code for frontend handling |
| message | YES | English message |
| details | NO | Additional non-sensitive information |
| trace_id | NO | Trace ID for support |

### 8.2 Error Code Matrix

| Code | HTTP | Error Code | Message (EN) | Retry |
|---|---:|---|---|---|
| FP001 | 400 | INVALID_INPUT | Email, phone number, or input data is invalid | Yes |
| FP002 | 400 | PASSWORD_WEAK | Password must be 8–72 characters and include uppercase, lowercase, number, and special character | Yes |
| FP003 | 400 | PASSWORD_MISMATCH | Confirmation password does not match | Yes |
| FP004 | 401 | RESET_TOKEN_INVALID | Reset password token is invalid | No |
| FP005 | 401 | RESET_TOKEN_EXPIRED | Reset password token has expired | Request again |
| FP006 | 401 | RESET_TOKEN_USED | Reset password token has already been used | Request again |
| FP007 | 429 | RESET_RATE_LIMIT | Too many password reset requests | After 15 minutes |
| FP008 | 500 | RESET_SERVICE_ERROR | Password reset system error. Please try again | Retry x3 |
| FP009 | 502 | SMS_PROVIDER_ERROR | Unable to send OTP through SMS | Fallback email |
| FP010 | 502 | EMAIL_PROVIDER_ERROR | Unable to send reset password email | Async retry |
| FP011 | 429 | RESEND_TOO_SOON | Please wait 60 seconds before resending OTP/link | After 60 seconds |
| FP012 | 429 | RESEND_LIMIT_EXCEEDED | You have exceeded the daily OTP/link resend limit | Next day or contact management |
| FP013 | 400 | PASSWORD_REUSED | New password must not be the same as the current password | Yes |

### 8.3 HTTP Status Mapping by Servlet Endpoint

| Endpoint | 400 | 401 | 429 | 500 | 502 |
|---|---|---|---|---|---|
| POST /forgot-password | FP001 | N/A | FP007 | FP008 | FP009, FP010 |
| GET /reset-password | FP001 | FP004, FP005, FP006 | FP007 | FP008 | N/A |
| POST /reset-password | FP001, FP002, FP003, FP013 | FP004, FP005, FP006 | FP007 | FP008 | N/A |
| POST /resend-reset | FP001 | N/A | FP007, FP011, FP012 | FP008 | FP009, FP010 |

---

## 9. Edge Cases & Corner Cases

| # | Scenario | Expected Handling |
|---|---|---|
| EC-FP-01 | Email/phone does not exist | Still return a generic success message |
| EC-FP-02 | Reset token is used for the second time | Return RESET_TOKEN_USED |
| EC-FP-03 | Reset token has expired | Return RESET_TOKEN_EXPIRED |
| EC-FP-04 | User spams forgot-password | Rate limit 429 |
| EC-FP-05 | User resets password on device A while device B is still logged in | Device B is logged out because old session becomes invalid |
| EC-FP-06 | SMS OTP cannot be delivered | Allow resend after 60 seconds and fallback to email if SMS provider fails |
| EC-FP-07 | Email service is slow | Request should not be blocked for too long; use background job if available |
| EC-FP-08 | User changes email/phone before using reset token | Old reset token is invalidated |
| EC-FP-09 | ADMIN resets password | Next login must create a new session |
| EC-FP-10 | Multiple reset tokens are active | When a new token is created, old tokens are revoked |
| EC-FP-11 | User repeatedly resends before 60 seconds | Return RESEND_TOO_SOON |
| EC-FP-12 | User resends more than 3 times/day | Return RESEND_LIMIT_EXCEEDED |
| EC-FP-13 | New password contains email/phone/username | Return PASSWORD_WEAK |
| EC-FP-14 | DB query by token_hash has high load | Index `idx_password_reset_tokens_token_hash` is required |

---

## 10. Dependencies & Integration Points

| Service | Type | Description |
|---|---|---|
| Email Service | External API/SMTP | Send reset link, resend link, and password changed notification |
| SMS Gateway | External API | Send OTP and resend OTP for phone-based users |
| SQL Server 2019 | Internal DB | Store users, password_reset_tokens, audit_logs, and session invalidation fields |
| JDBC Driver | Backend dependency | Connect Java Servlet application to SQL Server |
| Audit Log Service/Table | Internal | Log forgot-password, resend-reset, reset-password, and invalid token events |
| Auth Servlet/Service | Internal | Verify token, hash password, invalidate session |
| JSP/JSTL Views | Frontend | Display forgot/reset password forms and messages |
| Bootstrap 5 | Frontend UI | Display forms, alerts, and validation messages |
| Apache Tomcat 10.1 | Server | Run Jakarta Servlet 6.0 application |

---

## 11. Testing Requirements

### Unit Tests

- Validate email/phone input.
- Generate reset token/OTP.
- Hash reset token using SHA-256.
- Validate token as valid/expired/used.
- Validate password strength according to policy: 8–72 characters, uppercase, lowercase, number, special character.
- Validate password does not contain email/phone/username.
- Validate `confirm_password` matches `new_password`.
- Validate password reuse if policy blocks using current password again.
- Hash new password using bcrypt.
- Update password_changed_at and force_logout_at after password reset.
- Do not reveal user enumeration.
- Build error response using `{ error_code, message }`.

### Integration Tests

- POST /forgot-password with existing email.
- POST /forgot-password with non-existing email but same success response.
- GET /reset-password with valid token.
- GET /reset-password with expired token.
- POST /reset-password with valid token.
- POST /reset-password with used token.
- POST /reset-password with weak password → return FP002/PASSWORD_WEAK.
- POST /resend-reset after 60 seconds → send new OTP/link and revoke old token.
- POST /resend-reset before 60 seconds → return FP011/RESEND_TOO_SOON.
- POST /resend-reset more than 3 times/day → return FP012/RESEND_LIMIT_EXCEEDED.
- Verify old session is invalidated after reset.
- Verify audit log is written correctly.
- Verify SMS provider failure → fallback email.
- Verify email/SMS provider failure and retry/fallback.
- Verify error codes FP001–FP013 return correct HTTP status and JSP message.

### E2E Tests

- User clicks “Forgot Password” → enters email → receives link → sets new password → logs in again.
- User enters OTP through SMS → sets new password → logs in again.
- User does not receive OTP → waits 60 seconds → clicks resend → receives new OTP/link.
- SMS fails → system falls back to email → user resets using email link.
- After password reset, old session on another device is logged out.
- User spams forgot-password → blocked by rate limit.
- ADMIN resets password → next login creates a new session.

### Role-Based Access Tests

- ADMIN can reset password and log in again with full administrator permissions.
- MANAGEMENT can reset password and still only access assigned building data.
- FINANCE can reset password and still only access financial modules according to permission.
- TECHNICIAN can reset password and still only access assigned repair/maintenance tasks.
- GUARD can reset password and still only access security-related functions.
- RESIDENT can reset password and still only access personal apartment-related information.
- A password reset must not change the user role.
- A password reset must not expand permissions beyond the existing role.

### Security Tests

- User enumeration test: existing and non-existing email must return the same response.
- Token replay attack: used token cannot be reused.
- Token tampering: modified token must return 401.
- Brute-force OTP/reset token.
- Rate limit bypass test.
- SQL injection on email_or_phone.
- XSS test on messages displayed in JSP.
- Password policy bypass test.
- Verify token is never stored in plaintext in DB/logs.
- Verify session cookie has HttpOnly, Secure in production, and proper SameSite setting.
- Verify session fixation: after login/reset, create a new session if needed.

### Load / Stress Tests

- Load test: simulate 100 concurrent forgot-password requests, verify P95 < 3s.
- Load test: simulate 100 concurrent resend-reset requests, verify P95 < 3s.
- Load test: simulate 100 concurrent reset-password requests with mixed valid/invalid tokens, verify P95 < 3s.
- Stress test: 500 requests/minute for 5 minutes; system must rate limit correctly and SQL Server must not be overloaded.
- Provider degraded test: simulate SMS Gateway failure rate of 50%, verify email fallback works and request does not block beyond SLA.
- DB index test: verify queries by `token_hash` and `user_id, used_at` use indexes in execution plan.

---

## 12. Rollout Plan

### Phase 1 — Internal Testing

- Deploy to staging Tomcat 10.1.
- Test internally with all roles: ADMIN, MANAGEMENT, FINANCE, TECHNICIAN, GUARD, RESIDENT.
- Feature flag: `FORGOT_PASSWORD_ENABLED = false` by default.
- Secondary feature flag: `FORGOT_PASSWORD_RESEND_ENABLED = false` by default.
- Verify JDBC connection pool, SQL Server schema migration, and JSP rendering.

### Phase 2 — Soft Launch

- Enable for RESIDENT and MANAGEMENT first.
- Enable resend-reset for a small group after forgot/reset is stable.
- Monitor error rate, email/SMS delivery rate, and reset success rate.
- Continue condition: error rate < 0.1%, delivery success > 98%, P95 < 3s.

### Phase 3 — Full Rollout

- Enable for all roles: ADMIN, MANAGEMENT, FINANCE, TECHNICIAN, GUARD, RESIDENT.
- Monitor continuously for 48 hours.
- Enable alerts if forgot password or resend requests increase abnormally.
- Check Tomcat logs, SQL Server performance, and audit logs.

### Rollback Plan

- Turn off feature flag `FORGOT_PASSWORD_ENABLED = false`.
- Turn off feature flag `FORGOT_PASSWORD_RESEND_ENABLED = false` if only resend has issues.
- Keep current login flow unchanged.
- Do not rollback `password_reset_tokens` table if it does not affect the system.
- Invalidate all unused reset tokens if a security issue is detected.

### Migration Plan

- Add `password_reset_tokens` table in SQL Server.
- Add indexes: `idx_password_reset_tokens_token_hash`, `idx_password_reset_tokens_user_used`, `idx_password_reset_tokens_user_created`, `idx_password_reset_tokens_expires_at`.
- Add columns `password_changed_at`, `force_logout_at` to `users` table.
- Add or verify `role` constraint in the `users` table:
  - ADMIN
  - MANAGEMENT
  - FINANCE
  - TECHNICIAN
  - GUARD
  - RESIDENT
- Verify JDBC DAO for users and password_reset_tokens.
- Do not require users to change password immediately after deployment.
- Current sessions are only invalidated when the user successfully resets password.

---

## 13. Open Questions (must resolve before implementation)

Q1: Should the system prioritize Email, SMS, or allow both options? — Owner: Product Owner — Due: 2026-06-05

Q2: Should the reset token expire after 10 minutes or 15 minutes? — Owner: Security Lead — Due: 2026-06-05

Q3: Should FINANCE users require stronger security verification after password reset? — Owner: Security Lead — Due: 2026-06-07

Q4: Should users be allowed to reset to the same old password? — Owner: Tech Lead — Due: 2026-06-07

Q5: Should MANAGEMENT/ADMIN be notified when a RESIDENT resets password? — Owner: Product Owner — Due: 2026-06-10

Q6: Should reset tokens be stored only in SQL Server or combined with in-memory cache for rate limit optimization? — Owner: Tech Lead — Due: 2026-06-10

Q7: Should the system store the last 3 password hashes to prevent password reuse? — Owner: Security Lead — Due: 2026-06-10

Q8: Is a maximum of 3 OTP/link resend attempts per day per user appropriate? — Owner: Product Owner — Due: 2026-06-10

Q9: Should forgot/reset forms use AJAX JSON or traditional JSP form submission? — Owner: Frontend Lead — Due: 2026-06-10

Q10: After password reset succeeds, should the system invalidate all sessions stored in server memory, or only check `force_logout_at` on each request? — Owner: Tech Lead — Due: 2026-06-10

Q11: Should role-based password reset policies be different for ADMIN, MANAGEMENT, FINANCE, TECHNICIAN, GUARD, and RESIDENT? — Owner: Security Lead — Due: 2026-06-10
