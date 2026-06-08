# Forgot Password / Reset Password Feature — User Pain Points, Business Constraints & Open Questions

**Feature:** Forgot Password / Reset Password
**Status:** Analysis Draft

---

# 1. Purpose

This document captures:

* User pain points and business problems that the Forgot Password / Reset Password feature must solve.
* Business constraints that limit design and implementation decisions.
* Open questions that must be resolved before development begins.

This document complements the Forgot Password / Reset Password Functional Specification and serves as a business-analysis reference for Product Owner, Business Analyst, Technical Lead, Frontend, Backend, QA, and Security teams.

---

# 2. User Pain Points

## 2.1 Admin

### AP-01 — Risk of Account Takeover During Password Reset

**Problem**

Admin accounts have the highest privileges in the system. If a reset token, OTP, or email account is compromised, attackers may reset the Admin password and gain access to all buildings, residents, financial data, user accounts, and system configuration.

**Expected Outcome**

* Reset token/OTP can only be used once.
* Reset token/OTP must expire within a short time.
* Reset token/OTP must be stored as a hash, not plaintext.
* All old Admin sessions must be invalidated after password reset.
* Security notification must be sent after successful password reset.
* Audit logs must record all forgot/reset password actions.

---

### AP-02 — Lack of Visibility Into Reset Activities

**Problem**

Administrators need to know when password reset activities happen, especially for privileged accounts or abnormal reset attempts.

**Expected Outcome**

* Complete audit trail for forgot password, resend OTP/link, successful reset, failed reset, expired token, used token, and invalid token.
* Log includes user ID if available, IP address, user agent, timestamp, and action result.
* Security alerts for suspicious or repeated reset attempts.

---

## 2.2 Management

### BP-01 — Unable to Access Building Management Functions

**Problem**

A MANAGEMENT user who forgets their password cannot access building-related operations such as managing residents, notifications, tickets, and assigned building information.

**Expected Outcome**

* Management users can reset their password using registered email or phone number.
* After password reset, the user can log in again normally.
* Assigned building access must remain unchanged.
* Password reset must not expand permissions beyond assigned buildings.

---

### BP-02 — Security Risk When Management Account Is Shared or Misused

**Problem**

Management accounts may access sensitive building and resident information. If another person gets the reset link or OTP, they may gain unauthorized access.

**Expected Outcome**

* Reset token/OTP must be single-use.
* Old sessions must be invalidated after reset.
* Password reset action must be logged.
* Reset password does not change role, building assignment, or permission scope.

---

## 2.3 Finance Officer

### FP-01 — High Risk Because Finance Handles Sensitive Data

**Problem**

Finance users manage fees, debts, payments, and financial records. If a Finance account is taken over through password reset, attackers may view or manipulate financial data.

**Expected Outcome**

* Strong password policy.
* Possible stronger verification for Finance users.
* Password reset must not change Finance permissions.
* Audit logs must record reset attempts and successful resets.
* Old sessions must be invalidated after successful password reset.

---

### FP-02 — Business Interruption When Finance Cannot Log In

**Problem**

If a Finance user forgets the password, payment processing, fee management, and debt tracking may be delayed.

**Expected Outcome**

* Clear and reliable reset flow.
* Email/SMS fallback when one delivery channel fails.
* Clear error messages when token expires, password is weak, or confirmation password does not match.

---

## 2.4 Technician

### TP-01 — Cannot Access Assigned Maintenance Tasks

**Problem**

Technicians need access to repair tickets and maintenance schedules. If they forget their password, they may not be able to process resident requests on time.

**Expected Outcome**

* Simple password reset flow.
* Fast recovery through OTP or reset link.
* After reset, technicians can only access assigned repair and maintenance functions.
* No access to finance, admin, or resident-private data outside their role.

---

## 2.5 Security Guard

### SP-01 — Cannot Log In During Active Duty

**Problem**

Security guards may need access to checkpoint or security-related functions during shifts. Forgetting the password may interrupt building security operations.

**Expected Outcome**

* Fast reset flow.
* Clear resend OTP/link option.
* Stable login after password reset.
* Guard role and permissions remain unchanged after reset.

---

### SP-02 — Difficulty Receiving OTP During Shift

**Problem**

Security guards may not always have access to email during duty, while SMS delivery may also fail due to provider issues.

**Expected Outcome**

* Support email or SMS channel.
* Allow resend after cooldown.
* Provide fallback from SMS to email if SMS fails.
* Show clear messages when delivery fails.

---

## 2.6 Resident

### RP-01 — Forgetting Password and Losing Access to Personal Apartment Information

**Problem**

Residents may forget their password and cannot view apartment information, bills, notifications, or submit service requests.

**Expected Outcome**

* Resident can reset password using registered email or phone number.
* Reset process is easy to understand.
* Resident can log in again using the new password.
* Resident can only access personal apartment-related data after reset.

---

### RP-02 — Not Receiving OTP or Reset Link

**Problem**

Residents may not receive OTP/link because of SMS provider failure, email delivery delay, spam folder, or wrong selected channel.

**Expected Outcome**

* Resend OTP/link after 60 seconds.
* Maximum resend limit to prevent spam.
* Fallback channel when SMS or email fails.
* Clear message telling the resident what to do next.

---

### RP-03 — Confusing Reset Password Errors

**Problem**

Residents may not understand why password reset fails, especially when the token expires, the password is weak, or confirmation password does not match.

**Expected Outcome**

* Clear error messages.
* Consistent error codes.
* JSP pages display errors using Bootstrap alerts.
* User knows whether to retry, request a new link, or contact support.

---

## 2.7 Frontend Team

### FE-01 — Inconsistent Error Handling on JSP Pages

**Problem**

If backend returns different error structures, Frontend developers cannot display messages consistently on JSP pages.

**Expected Outcome**

All forgot/reset password endpoints return or forward a standard error structure:

```json
{
  "error_code": "...",
  "message": "..."
}
```

For traditional JSP form submission, Servlet should forward errors using:

```java
request.setAttribute("error_code", "...");
request.setAttribute("message", "...");
```

---

### FE-02 — Unclear Page Flow

**Problem**

Frontend needs to know which JSP page to show for forgot password request, reset password form, success page, invalid token page, and resend flow.

**Expected Outcome**

* `GET /forgot-password` displays forgot password form.
* `POST /forgot-password` processes email/phone and shows result page.
* `GET /reset-password?token=...` validates token and displays new password form.
* `POST /reset-password` updates password and shows success page.
* `POST /resend-reset` handles resend OTP/link flow.

---

## 2.8 Backend Team

### BE-01 — Ambiguous Token and OTP Rules

**Problem**

Developers may implement reset token, OTP, expiration, reuse, and revocation differently if the rules are not clearly defined.

**Expected Outcome**

* Token/OTP expiration time is clearly defined.
* Token/OTP can only be used once.
* Token/OTP is stored as hash.
* Old active tokens are revoked when a new token is created.
* Used, expired, invalid, and revoked tokens return clear error codes.

---

### BE-02 — Undefined Session Invalidation Policy

**Problem**

After password reset, the system must decide how to invalidate old sessions. If not defined clearly, old devices may remain logged in.

**Expected Outcome**

* Update `password_changed_at`.
* Update `force_logout_at`.
* Each authenticated request checks whether the current session is still valid.
* Sessions created before `force_logout_at` must be invalidated.

---

## 2.9 QA Team

### QA-01 — Missing Expected Results for Error Cases

**Problem**

QA cannot fully test the feature if expected results for expired token, used token, weak password, provider failure, and resend limits are not clearly defined.

**Expected Outcome**

* Complete Acceptance Criteria.
* Error Handling Matrix.
* Unit, integration, E2E, security, and load test cases.
* Clear expected error codes and HTTP statuses.

---

### QA-02 — Missing Security Edge Cases

**Problem**

Password reset is a security-sensitive feature. If edge cases are missed, attackers may exploit token reuse, brute-force OTP, account enumeration, or session hijacking.

**Expected Outcome**

* Account enumeration test.
* Token replay attack test.
* Token tampering test.
* Rate limit bypass test.
* SQL injection test.
* XSS test on JSP error messages.
* Session invalidation test after password reset.

---

# 3. Business Constraints & Assumptions

## BC-01 — Account Enumeration Must Be Prevented

The system SHALL NOT reveal whether an email or phone number exists.

For both existing and non-existing accounts, the system SHALL return the same generic message:

```text
If the account exists, reset password instructions have been sent.
```

---

## BC-02 — Reset Token/OTP Must Be Single-Use

Each reset token or OTP SHALL be usable only once.

After successful password reset, the token record SHALL be marked as used by updating `used_at`.

---

## BC-03 — Reset Token/OTP Must Expire

Reset token/OTP SHALL expire after a short period.

Recommended expiration time is 10–15 minutes.

Expired tokens SHALL return:

```text
RESET_TOKEN_EXPIRED
```

---

## BC-04 — Reset Token/OTP Must Not Be Stored in Plaintext

The system SHALL store only the hash of the reset token or OTP in SQL Server.

Plaintext token, OTP, password, password hash, or authentication secrets SHALL NOT be written to application logs.

---

## BC-05 — New Password Must Be Hashed Using bcrypt

The new password SHALL be hashed using bcrypt before being stored in the `users` table.

Plaintext passwords SHALL never be stored.

---

## BC-06 — Password Policy Must Be Enforced

The new password SHALL follow the system password policy:

* 8–72 characters.
* At least 1 uppercase letter.
* At least 1 lowercase letter.
* At least 1 number.
* At least 1 special character.
* Must not contain email, phone, or username.
* Must not be a common password.
* Should not be the same as the current password if reuse is disallowed.

---

## BC-07 — Old Sessions Must Be Invalidated After Password Reset

After successful password reset, the system SHALL update:

```text
password_changed_at
force_logout_at
```

Any session created before `force_logout_at` SHALL be treated as invalid.

---

## BC-08 — Password Reset Must Not Change Role or Permission

Password reset SHALL NOT change the user role, assigned building, apartment relationship, or permission scope.

The user keeps the same role after reset:

* ADMIN
* MANAGEMENT
* FINANCE
* TECHNICIAN
* GUARD
* RESIDENT

---

## BC-09 — Rate Limit Is Required

The system SHALL apply rate limits to prevent spam, brute-force attacks, and provider abuse.

Required limits:

* Forgot password: 5 requests / 15 minutes / IP.
* Reset password: 10 requests / 15 minutes / IP.
* Resend OTP/link: 3 resend attempts / day / user.
* Resend before 60 seconds SHALL be rejected.

---

## BC-10 — Email/SMS Provider Failure Must Be Handled

The system SHALL support error handling for email and SMS provider failures.

If SMS fails, the system SHOULD fallback to email when the user has a registered email.

If both email and SMS fail, the system SHALL return a provider error and write an audit log.

---

## BC-11 — Audit Logging Is Mandatory

The following events SHALL be logged:

* FORGOT_PASSWORD_REQUESTED
* RESET_LINK_SENT
* OTP_SENT
* RESEND_RESET_REQUESTED
* RESET_TOKEN_INVALID
* RESET_TOKEN_EXPIRED
* RESET_TOKEN_USED
* PASSWORD_RESET_SUCCESS
* PASSWORD_RESET_FAILED
* SMS_PROVIDER_ERROR
* EMAIL_PROVIDER_ERROR
* RESET_RATE_LIMITED

Audit log should include:

* User ID if available.
* IP address.
* User agent.
* Timestamp.
* Channel.
* Action result.

---

## BC-12 — Session-Based Authentication Standard

The system SHALL use Jakarta Servlet `HttpSession`.

JWT, access tokens, and refresh tokens are out of scope for the web forgot/reset password flow.

---

## BC-13 — JSP/Servlet Error Handling Standard

For JSP form submission, errors SHALL be forwarded using:

```java
request.setAttribute("error_code", "...");
request.setAttribute("message", "...");
```

For AJAX/fetch requests, the system MAY return JSON:

```json
{
  "error_code": "...",
  "message": "..."
}
```

---

## BC-14 — Database Schema Change Is Required

The system SHALL add a new table:

```text
password_reset_tokens
```

The system SHALL add the following columns to the `users` table:

```text
password_changed_at
force_logout_at
```

---

## BC-15 — Performance and Scalability Requirements

The forgot/reset password module SHALL support:

* 100 forgot-password requests/minute.
* 100 resend-reset requests/minute.
* P95 latency under 3 seconds.
* Token verification query under 100ms.
* Indexed token lookup by `token_hash`.

---

# 4. Open Questions

| ID  | Question                                                                                                                                          | Owner         |
| --- | ------------------------------------------------------------------------------------------------------------------------------------------------- | ------------- |
| Q1  | Should the system prioritize Email, SMS, or allow both options for password reset?                                                                | Product Owner |
| Q2  | Should reset token/OTP expire after 10 minutes or 15 minutes?                                                                                     | Security Lead |
| Q3  | Should FINANCE users require stronger security verification after password reset?                                                                 | Security Lead |
| Q4  | Should ADMIN users require stronger verification than other roles during password reset?                                                          | Security Lead |
| Q5  | Should users be allowed to reset to the same old password?                                                                                        | Tech Lead     |
| Q6  | Should the system store the last 3 password hashes to prevent password reuse?                                                                     | Security Lead |
| Q7  | Should MANAGEMENT/ADMIN be notified when a RESIDENT resets password?                                                                              | Product Owner |
| Q8  | Should users receive email/SMS security notification after every successful password reset?                                                       | Product Owner |
| Q9  | Should reset tokens be stored only in SQL Server or combined with in-memory cache for rate limit optimization?                                    | Tech Lead     |
| Q10 | Is a maximum of 3 OTP/link resend attempts per day per user appropriate?                                                                          | Product Owner |
| Q11 | Should resend OTP/link cooldown be exactly 60 seconds or configurable by system setting?                                                          | Product Owner |
| Q12 | Should forgot/reset forms use AJAX JSON or traditional JSP form submission?                                                                       | Frontend Lead |
| Q13 | After password reset succeeds, should the system invalidate all sessions stored in server memory or only check `force_logout_at` on each request? | Tech Lead     |
| Q14 | Should password reset policies be different for ADMIN, MANAGEMENT, FINANCE, TECHNICIAN, GUARD, and RESIDENT?                                      | Security Lead |
| Q15 | Should CAPTCHA be enabled after repeated forgot-password or reset-password attempts?                                                              | Security Lead |
| Q16 | Should the system temporarily block password reset if abnormal reset behavior is detected from the same IP/device?                                | Security Lead |
| Q17 | Should SMS fallback to email happen automatically or should users manually choose another channel?                                                | Product Owner |
| Q18 | Should expired and used reset tokens be deleted automatically or kept for audit/security investigation?                                           | Tech Lead     |
| Q19 | How long should password reset audit logs be retained?                                                                                            | Security Lead |
| Q20 | Should support staff be allowed to manually trigger a password reset link for users?                                                              | Product Owner |

---

# 5. Approval

| Role             | Name | Status  |
| ---------------- | ---- | ------- |
| Product Owner    |      | Pending |
| Business Analyst |      | Pending |
| Tech Lead        |      | Pending |
| Security Lead    |      | Pending |
| QA Lead          |      | Pending |
