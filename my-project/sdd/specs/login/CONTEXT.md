# Login Feature — User Pain Points, Business Constraints & Open Questions

**Feature:** System Login
**Status:** Analysis Draft
**Author:** [Tên]
**Date:** [YYYY-MM-DD]

---

# 1. Purpose

This document captures:

* User pain points and business problems that the Login feature must solve.
* Business constraints that limit design and implementation decisions.
* Open questions that must be resolved before development begins.

This document complements the Login Functional Specification and serves as a business-analysis reference for Product Owner, Business Analyst, Technical Lead, Frontend, Backend, QA, and Security teams.

---

# 2. User Pain Points

## 2.1 Admin

### AP-01 — Risk of Unauthorized Access

**Problem**

Admin accounts have the highest privileges in the system. If credentials are compromised, attackers may gain access to all buildings, residents, financial information, and system configuration.

**Expected Outcome**

* Mandatory 2FA.
* Login anomaly detection.
* Complete audit trail.
* Optional IP whitelist support.

---

### AP-02 — Lack of Login Visibility

**Problem**

Administrators need visibility into who logged in, when, and from where.

**Expected Outcome**

* Login history.
* Device tracking.
* Audit logs.
* Security alerts for suspicious activity.

---

## 2.2 Management

### BP-01 — Exposure to Unauthorized Building Data

**Problem**

A MANAGEMENT user must only access buildings assigned to them.

**Expected Outcome**

* Strict building-level authorization.
* Assigned building filtering at backend level.

---

### BP-02 — Permission Changes While Online

**Problem**

Administrators may reassign buildings or revoke permissions while a manager is already logged in.

**Expected Outcome**

* Permission changes take effect on the next request or after reloading the session user context.
* No manual logout required.

---

## 2.3 Technician

### TP-01 — Difficulty Accessing Assigned Tasks

**Problem**

Technicians need quick access to maintenance requests without navigating unrelated modules.

**Expected Outcome**

* Simplified dashboard.
* Direct access to assigned tasks.
* No visibility into finance or administration modules.

---

## 2.4 Security Guard

### SP-01 — Slow Login During Shift Changes

**Problem**

Security guards frequently change shifts and often use shared checkpoint devices.

**Expected Outcome**

* Fast login process.
* Minimal authentication friction.

---

### SP-02 — Session Expiration During Active Duty

**Problem**

Unexpected session expiration can interrupt access-control operations.

**Expected Outcome**

* Stable session management.
* Clear session timeout and re-login behavior.

---

## 2.5 Finance Officer

### FP-01 — Access Outside Financial Scope

**Problem**

Finance officers should not accidentally gain access to resident management or system administration functions.

**Expected Outcome**

* Strong RBAC enforcement.
* Finance-only permissions.

---

## 2.6 Resident

### RP-01 — Forgetting Registered Email

**Problem**

Residents often remember their phone number but not the email used during registration.

**Expected Outcome**

* Login using email or phone number.

---

### RP-02 — Confusing Login Errors

**Problem**

Residents may not understand why login failed.

**Expected Outcome**

* Clear and user-friendly messages.
* Consistent error handling.

---

### RP-03 — Privacy Concerns

**Problem**

Residents expect complete separation of personal, apartment, and billing information.

**Expected Outcome**

* Strict data isolation.
* No access to other residents' information.

---

## 2.7 Frontend Team

### FE-01 — Inconsistent Error Responses

**Problem**

Different endpoints may return different error structures.

**Expected Outcome**

All authentication endpoints return:

```json
{
  "error_code": "...",
  "message": "..."
}
```

---

### FE-02 — Unknown Post-Login Navigation

**Problem**

Frontend must know which dashboard should be displayed after login.

**Expected Outcome**

The login servlet stores `currentUser` in `HttpSession` and redirects to the correct role-based dashboard.

---

## 2.8 Backend Team

### BE-01 — Ambiguous Security Rules

**Problem**

Developers may implement different security logic if requirements are unclear.

**Expected Outcome**

* Explicit lockout rules.
* Explicit session timeout.
* Explicit authentication flow.

---

### BE-02 — Undefined Session Policy

**Problem**

The system has not finalized multi-device and concurrent-session rules.

**Expected Outcome**

Session policy must be approved before implementation.

---

## 2.9 QA Team

### QA-01 — Missing Expected Results

**Problem**

Testing is difficult when expected behavior is not clearly defined.

**Expected Outcome**

Complete Acceptance Criteria.

---

### QA-02 — Missing Edge Cases

**Problem**

Critical scenarios may be overlooked.

**Expected Outcome**

Comprehensive edge-case coverage.

---

# 3. Business Constraints & Assumptions

## BC-01 — Single Primary Role

Each account SHALL belong to exactly one primary role:

* ADMIN
* MANAGEMENT
* FINANCE
* TECHNICIAN
* GUARD
* RESIDENT

Multi-role support is out of scope.

---

## BC-02 — Mandatory Admin 2FA

Admin users SHALL require TOTP-based 2FA.

---

## BC-03 — Session-Based Authentication Standard

The system SHALL use Jakarta Servlet `HttpSession`.

After successful login, the Servlet SHALL store only a safe session DTO:

```java
session.setAttribute("currentUser", userSessionDTO);
```

The session SHALL NOT store plaintext password, password hash, OTP code, or authentication secrets.

JWT, access tokens, and refresh tokens are out of scope for the web login flow.

---

## BC-04 — Session Cookie Security

Session cookies SHALL use `HttpOnly`, `Secure` in production, and an appropriate `SameSite` policy.

Logout SHALL invalidate the current `HttpSession`.

---

## BC-05 — Backend-Enforced RBAC

Authorization SHALL be enforced by backend services.

Frontend restrictions are not considered a security boundary.

---

## BC-06 — Temporary Account Lockout

Accounts SHALL be locked for 15 minutes after 5 consecutive failed login attempts.

---

## BC-07 — Multi-Building Support

Authorization SHALL support future multi-building expansion.

---

## BC-08 — Audit Logging Requirement

The following events SHALL be logged:

* LOGIN_SUCCESS
* LOGIN_FAILED
* LOGIN_LOCKED
* LOGOUT
* SESSION_EXPIRED
* TWO_FA_FAILED

---

## BC-09 — Scalability Requirement

Authentication services SHALL support:

* 500 concurrent users
* 300 login requests/minute
* 1000 authenticated session requests/minute

---

# 4. Open Questions

| ID  | Question                                                                                                    | Owner         |
| --- | ----------------------------------------------------------------------------------------------------------- | ------------- |
| Q1  | Should Residents be allowed to log in using both email and phone number?                                    | Product Owner |
| Q2  | Should single-session be applied to all non-Admin users?                                                    | Security Lead |
| Q3  | Can Admin users log in on multiple devices at the same time?                                                | Security Lead |
| Q4  | What session idle timeout is suitable for Security Guards working by shift?                                 | Product Owner |
| Q5  | Should 2FA be mandatory for Finance users?                                                                  | Security Lead |
| Q6  | When a user's role is changed, should active sessions be invalidated immediately or updated on the next request? | Tech Lead     |
| Q7  | Should the system send email/SMS alerts when login happens from a strange device?                           | Product Owner |
| Q8  | Should Admin login be restricted by IP whitelist?                                                           | Security Lead |
| Q9  | Should username-based login be supported in addition to email/phone?                                        | Product Owner |
| Q10 | Must Residents verify email/phone before first login?                                                       | Product Owner |
| Q11 | Can Admin manually unlock a locked account before timeout?                                                  | Security Lead |
| Q12 | Should CAPTCHA be enabled after repeated login failures?                                                    | Security Lead |
| Q13 | Should the system support Remember Me functionality?                                                        | Product Owner |
| Q14 | When login occurs from a new device, should additional verification be required?                            | Security Lead |
| Q15 | When a password is changed, should all active sessions be revoked immediately?                              | Tech Lead     |
| Q16 | Should IP whitelist restrictions apply only to Admin users or also Finance and BQL users?                   | Security Lead |

---

# 5. Approval

| Role             | Name | Status  |
| ---------------- | ---- | ------- |
| Product Owner    |      | Pending |
| Business Analyst |      | Pending |
| Tech Lead        |      | Pending |
| Security Lead    |      | Pending |
| QA Lead          |      | Pending |
