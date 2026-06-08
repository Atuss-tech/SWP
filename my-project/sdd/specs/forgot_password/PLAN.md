# Forgot Password / Reset Password — Implementation Plan

**Status:** Design Phase  
**Version:** 1.0  
**Date:** June 4, 2026  
**Architecture:** Java 17 + Jakarta Servlet 6.0 + JDBC + JSP/JSTL + SQL Server 2019

---

## 1. Design Proposal

### 1.1 High-Level Architecture

The forgot/reset password feature follows a **single-use token + OTP** pattern with the following components:

```
┌─────────────────────────────────────────────────────────────────────┐
│                      ARCHITECTURE COMPONENTS                         │
├─────────────────────────────────────────────────────────────────────┤
│                                                                     │
│  Client Layer (JSP/JSTL)                                            │
│  ├─ forgot-password.jsp (form: email or phone)                     │
│  ├─ forgot-password-result.jsp (confirmation message)             │
│  ├─ reset-password.jsp (form: token, new password)                │
│  └─ reset-password-result.jsp (success/error)                     │
│                                                                     │
│  Servlet Layer (Request Handler)                                    │
│  ├─ ForgotPasswordServlet (GET/POST)                               │
│  ├─ ResetPasswordServlet (GET/POST)                                │
│  ├─ ResendOTPServlet (POST)                                        │
│  └─ SessionInvalidationFilter (Post-reset session cleanup)         │
│                                                                     │
│  Service Layer (Business Logic)                                     │
│  ├─ ForgotPasswordService                                           │
│  │  ├─ validateInput()                                              │
│  │  ├─ findUserByEmailOrPhone()                                     │
│  │  ├─ generateResetToken()                                         │
│  │  ├─ sendResetInstructions()                                      │
│  │  └─ checkRateLimit()                                             │
│  ├─ ResetPasswordService                                            │
│  │  ├─ validateToken()                                              │
│  │  ├─ validatePassword()                                           │
│  │  ├─ updatePassword()                                             │
│  │  ├─ invalidateSessions()                                         │
│  │  └─ sendNotification()                                           │
│  └─ ProviderService (SMS/Email fallback logic)                     │
│                                                                     │
│  Data Access Layer (DAO)                                            │
│  ├─ UserDAO (find user, update password)                           │
│  ├─ ResetTokenDAO (create, validate, mark used)                    │
│  ├─ OTPTokenDAO (create, validate, expire)                         │
│  ├─ AuditLogDAO (insert audit entries)                             │
│  └─ SessionDAO (invalidate user sessions)                          │
│                                                                     │
│  Database Layer (SQL Server 2019)                                   │
│  ├─ users (email, phone, password_hash, password_changed_at)      │
│  ├─ reset_tokens (token_hash, user_id, expiry, used_at)           │
│  ├─ otp_tokens (otp_hash, user_id, channel, expiry, used_at)      │
│  ├─ audit_logs (user_id, action, ip_address, timestamp)           │
│  └─ sessions (user_id, session_id, force_logout_at)               │
│                                                                     │
│  External Services                                                  │
│  ├─ Email Provider (SendGrid/AWS SES)                              │
│  ├─ SMS Provider (Twilio/AWS SNS)                                  │
│  └─ Notification Service (send recovery notifications)             │
│                                                                     │
└─────────────────────────────────────────────────────────────────────┘
```

### 1.2 Core Design Decisions

| Decision | Choice | Rationale |
|----------|--------|-----------|
| **Token Format** | 32-byte random hex string | Sufficient entropy, collision-resistant |
| **Token Storage** | SHA-256 hash (bcrypt) | Never store plaintext tokens in DB |
| **OTP Format** | 6-digit numeric | Standard TOTP format, resistant to guessing |
| **Token Lifetime** | 30 minutes | Balance between security and UX |
| **OTP Lifetime** | 10 minutes | Shorter due to nature of OTP delivery |
| **Rate Limiting** | Sliding window (5 req/15 min/IP) | Prevent brute force and DoS |
| **Session Invalidation** | Force logout via `force_logout_at` | Prevent session fixation attacks |
| **Channel Priority** | Email first, SMS fallback | Email more reliable for long-term recovery |
| **Error Hiding** | Generic response for non-existent accounts | Prevent account enumeration |
| **Audit Level** | All actions logged | Support forensic investigation |

### 1.3 Technology Stack

```
Frontend:
  - JSP/JSTL (view layer)
  - Bootstrap 5 (styling, alerts)
  - HTML5 form validation
  - AJAX/Fetch (optional for async resend)

Backend:
  - Java 17 (language)
  - Jakarta Servlet 6.0 (HTTP handling)
  - JDBC (SQL access without ORM)
  - Connection Pool (HikariCP, 10 connections)
  - Cryptography: bcrypt (password), SHA-256 (tokens)

Database:
  - SQL Server 2019
  - T-SQL procedures for token operations
  - Indexes on: user_email, user_phone, token_hash
  - Constraints: UNIQUE(email), UNIQUE(phone)

Security Libraries:
  - commons-codec (hashing utilities)
  - java.security (SecureRandom)
  - javax.servlet (sanitization, encoding)

External Services:
  - Email API (SendGrid or AWS SES)
  - SMS API (Twilio or AWS SNS)
  - Rate limiting service (Redis or in-memory cache)
```

### 1.4 API Contracts

#### Endpoint 1: GET /forgot-password
- **Purpose**: Display forgot password form
- **Auth**: None
- **Response**: JSP page with form (email/phone input)

#### Endpoint 2: POST /forgot-password
- **Purpose**: Initiate password reset
- **Auth**: None
- **Rate Limit**: 5 requests per 15 minutes per IP
- **Request**:
  ```json
  {
    "email_or_phone": "user@example.com",
    "channel": "EMAIL" // or SMS
  }
  ```
- **Response (Success)**: 200 OK, forward to forgot-password-result.jsp
- **Response (Error)**: 400/429/500, set request attributes `error_code` and `message`

#### Endpoint 3: GET /reset-password?token=xxx
- **Purpose**: Validate token and display password reset form
- **Auth**: None
- **Response**: JSP page with form (new password input) or error message

#### Endpoint 4: POST /reset-password
- **Purpose**: Update password with token
- **Auth**: None
- **Request**:
  ```json
  {
    "token": "generated_token_from_email",
    "new_password": "NewPassword123!",
    "confirm_password": "NewPassword123!"
  }
  ```
- **Response (Success)**: 200 OK, show success page, invalidate all user sessions
- **Response (Error)**: 400/410 (token expired), set request attributes

#### Endpoint 5: POST /resend-otp
- **Purpose**: Resend OTP/reset link
- **Auth**: None
- **Rate Limit**: 3 resends per day per user
- **Request**:
  ```json
  {
    "email_or_phone": "user@example.com",
    "channel": "EMAIL"
  }
  ```

### 1.5 Session & Cookie Strategy

```
┌──────────────────────────────────────────────────────────────┐
│              SESSION INVALIDATION STRATEGY                   │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│ WHEN: User successfully resets password                      │
│                                                              │
│ ACTION 1: Database Update                                    │
│   UPDATE users SET                                           │
│     password_hash = bcrypt(new_password),                    │
│     password_changed_at = NOW(),                             │
│     force_logout_at = NOW()                                  │
│   WHERE user_id = ?                                          │
│                                                              │
│ ACTION 2: Session Cleanup Filter                             │
│   On every request, check:                                   │
│   IF force_logout_at > session_created_at THEN              │
│     Invalidate session (remove from sessions table)          │
│     Clear cookies (JSESSIONID)                               │
│     Redirect to login page                                   │
│                                                              │
│ ACTION 3: Distributed Cache (Redis if applicable)            │
│   SET logout_token:user_id = NOW()                           │
│   Cache invalidates all session IDs for user_id              │
│                                                              │
│ RESULT:                                                       │
│   - All old sessions become invalid                          │
│   - User must log in again                                   │
│   - No active session survives password reset                │
│                                                              │
└──────────────────────────────────────────────────────────────┘
```

---

## 2. Data Flow

### 2.1 Happy Path: Successful Forgot Password → Reset

```
SEQUENCE DIAGRAM: Forgot Password + Reset Password Flow

User                Servlet              Service              DAO              DB               Provider
 │                   │                     │                  │                │                 │
 ├─ GET /forgot-password ──────────────────┼──────────────────┼────────────────┼────────────────┤
 │                   │                     │                  │                │                 │
 │                   └──[1] render form───┤                  │                │                 │
 │◄──────────────────────── forgot-password.jsp ─────────────┘                │                 │
 │                   │                     │                  │                │                 │
 │ [2] fill form     │                     │                  │                │                 │
 │ (email/phone)     │                     │                  │                │                 │
 │                   │                     │                  │                │                 │
 ├─ POST /forgot-password ───────────────────┼─────────────────┼────────────────┼────────────────┤
 │ (email_or_phone,  │                     │                  │                │                 │
 │  channel)         │                     │                  │                │                 │
 │                   │                     │                  │                │                 │
 │                   └─[3] validateInput()──┼──────────────────┼────────────────┼────────────────┤
 │                   │◄────DTO valid───────┘                  │                │                 │
 │                   │                     │                  │                │                 │
 │                   └─[4] checkRateLimit()──┼──────────────────┼────────────────┼────────────────┤
 │                   │◄─── pass ───────────┘                  │                │                 │
 │                   │                     │                  │                │                 │
 │                   └─[5] findUser(email)──┼──────────────────┼────────────────┼────────────────┤
 │                   │ (if exists)          │                  │                │                 │
 │                   │◄────user object ────┘                  │                │                 │
 │                   │                     │                  │                │                 │
 │                   │ [6] generateToken() ──┼──────────────────┼────────────────┼────────────────┤
 │                   │ (32 bytes random)     │                  │                │                 │
 │                   │◄─ token (hex) ───────┘                  │                │                 │
 │                   │                     │                  │                │                 │
 │                   └─[7] saveToken()──────┼──────────────────┼────────────────┼────────────────┤
 │                   │ (token_hash, exp)    │                  │   INSERT      │                 │
 │                   │                      │◄────DONE─────────┘                │                 │
 │                   │                     │                  │                │                 │
 │                   └─[8] sendEmail()──────┼──────────────────┼────────────────┼────────────────┤
 │                   │ (reset link with     │                  │                │   POST email   │
 │                   │  token)              │                  │                ├─────────────────┤
 │                   │                      │                  │                │  Delivery OK    │
 │                   │◄─────────────────────┼──────────────────┼────────────────┼───[9] OK ──────┤
 │                   │                     │                  │                │                 │
 │                   └─[10] auditLog()──────┼──────────────────┼────────────────┼────────────────┤
 │                   │ (FP_INITIATED)       │                  │   INSERT      │                 │
 │                   │◄────DONE─────────────┘                  │                │                 │
 │                   │                     │                  │                │                 │
 │◄──────────────────────forgot-password-result.jsp ─────────┘                │                 │
 │ "If account exists, reset instructions sent"                               │                 │
 │                   │                     │                  │                │                 │
 │ [11] Check email  │                     │                  │                │                 │
 │ for reset link    │                     │                  │                │                 │
 │                   │                     │                  │                │                 │
 ├─ Click reset link (GET /reset-password?token=xxx) ────────────────────────────────────────────┤
 │                   │                     │                  │                │                 │
 │                   └─[12] validateToken()──┼──────────────────┼────────────────┼────────────────┤
 │                   │ (token_hash, exp)    │                  │   SELECT      │                 │
 │                   │                      │◄─── valid ───────┘                │                 │
 │                   │                     │                  │                │                 │
 │◄──────────────────────── reset-password.jsp ──────────────┘                │                 │
 │ (prefilled token, form for new password)                                   │                 │
 │                   │                     │                  │                │                 │
 │ [13] Enter new    │                     │                  │                │                 │
 │ password + confirm│                     │                  │                │                 │
 │                   │                     │                  │                │                 │
 ├─ POST /reset-password ──────────────────┼──────────────────┼────────────────┼────────────────┤
 │ (token, newPass,  │                     │                  │                │                 │
 │  confirmPass)     │                     │                  │                │                 │
 │                   │                     │                  │                │                 │
 │                   └─[14] validateToken()──┼──────────────────┼────────────────┼────────────────┤
 │                   │                     │                  │                │                 │
 │                   └─[15] validatePassword()──┼──────────────┼────────────────┼────────────────┤
 │                   │ (min 8 chars, special)  │                │                │                 │
 │                   │◄── password OK ───────┘                 │                │                 │
 │                   │                     │                  │                │                 │
 │                   └─[16] updatePassword()──┼──────────────────┼────────────────┼────────────────┤
 │                   │ (bcrypt hash)        │                  │   UPDATE      │                 │
 │                   │ + invalidate sessions│                  │   + UPDATE    │                 │
 │                   │                      │◄────DONE─────────┘                │                 │
 │                   │                     │                  │                │                 │
 │                   └─[17] sendNotification()──┼──────────────┼────────────────┼────────────────┤
 │                   │ (password changed)      │                  │                │   POST email   │
 │                   │                         │                  │                ├─────────────────┤
 │                   │                         │                  │                │  Sent OK        │
 │                   │◄────────────────────────┼──────────────────┼────────────────┼───OK ──────────┤
 │                   │                     │                  │                │                 │
 │                   └─[18] auditLog()──────┼──────────────────┼────────────────┼────────────────┤
 │                   │ (RP_SUCCESS)         │                  │   INSERT      │                 │
 │                   │◄────DONE─────────────┘                  │                │                 │
 │                   │                     │                  │                │                 │
 │◄──────────────────────── reset-password-result.jsp ─────────┘                │                 │
 │ "Password successfully reset. Please log in."                               │                 │
 │                   │                     │                  │                │                 │
 │ [19] Old sessions │                     │                  │                │                 │
 │ (other devices)   │     [20] Next request triggers ────────┼──────────────────┼────────────────┤
 │ next request:     │     SessionInvalidationFilter:         │                │                 │
 │ 401 Unauthorized  │     Check force_logout_at > session_created_at          │                 │
 │ or redirect to    │     YES -> Invalidate session           │                │                 │
 │ login             │                     │                  │                │                 │
 │                   │                     │                  │                │                 │
 └───────────────────┴─────────────────────┴──────────────────┴────────────────┴─────────────────┘
```

### 2.2 Error Flows

#### Flow A: Token Expired
```
GET /reset-password?token=xxx_expired
├─ validateToken()
│  ├─ Query: SELECT * FROM reset_tokens WHERE token_hash = SHA256(xxx)
│  ├─ Check: NOW() > expiry_time  → TRUE (EXPIRED)
│  └─ Return: RESET_TOKEN_EXPIRED
├─ Servlet catches error
├─ Set request.setAttribute("error_code", "RESET_TOKEN_EXPIRED")
├─ Set request.setAttribute("message", "Reset link has expired. Please request a new one.")
├─ Forward to reset-password.jsp or error page
└─ JSP displays Bootstrap alert
```

#### Flow B: Rate Limit Exceeded
```
POST /forgot-password (6th request in 15 minutes)
├─ checkRateLimit()
│  ├─ Query rate limit cache (Redis or in-memory)
│  ├─ Sliding window: count requests from (NOW - 15 min) to NOW
│  ├─ Check: count > 5  → TRUE
│  └─ Return: RESET_RATE_LIMIT
├─ Servlet returns 429 Too Many Requests
├─ Set error attributes
├─ Forward to forgot-password.jsp with message
└─ JSP displays: "Too many requests. Please wait before trying again."
```

#### Flow C: SMS Delivery Fails, Fallback to Email
```
POST /forgot-password (channel=SMS)
├─ generateResetToken()
├─ sendSMS() → FAIL (provider timeout, invalid number, etc.)
├─ Retry SMS 2 times (exponential backoff)
├─ If still fails: check if email exists
├─ sendEmail() with reset link
├─ auditLog("FALLBACK_SMS_TO_EMAIL")
├─ Return 200 OK with generic message
└─ User receives email instead of SMS
```

---

## 3. Risk Assessment

### 3.1 Security Risks & Mitigations

| Risk | Severity | Mitigation |
|------|----------|-----------|
| **Token Brute Force** | CRITICAL | Token as 32-byte hex (128 bits), rate limiting, 30-min expiry, token marked used after first use |
| **Token Storage Plaintext** | CRITICAL | Store token_hash (SHA-256), never plaintext. Compare using bcrypt when validating. |
| **Session Fixation** | HIGH | Invalidate all old sessions after reset using `force_logout_at`. Check on every request. |
| **Account Enumeration** | HIGH | Return same generic response whether email exists or not (e.g., "If account exists, link sent"). |
| **Rate Limit Bypass** | HIGH | Use IP + email as composite key, implement sliding window cache, log violations. |
| **Weak Password Reset** | MEDIUM | Enforce minimum 8 chars, mixed case, numbers, special chars. Show password policy on form. |
| **OTP Reuse** | HIGH | Mark OTP as used immediately after first validation, check used_at before accepting. |
| **Email/SMS Spoofing** | MEDIUM | Use official domain/sender ID, implement SPF/DKIM, SMPP security for SMS. |
| **Provider Outage** | MEDIUM | Implement fallback channels (SMS→Email), retry logic with exponential backoff, queue failed notifications. |

### 3.2 Data Privacy Risks & Mitigations

| Risk | Severity | Mitigation |
|------|----------|-----------|
| **Logs Expose Sensitive Data** | HIGH | Never log passwords, tokens, or OTPs. Log only hashes/IDs. Restrict audit log access to Admin/Security roles. |
| **Unauthorized Session Access** | HIGH | Use secure HTTP-only cookies, SameSite=Strict. Bind session to IP/User-Agent (optional). |
| **Token in URL (History)** | MEDIUM | Consider time-limited URL vs. bearer token in form. Clear browser history guidance. Implement CSRF token in form. |
| **Provider Stores Data** | MEDIUM | Use email/SMS providers with data residency guarantees. Minimize data sent to third parties. |

### 3.3 Operational Risks & Mitigations

| Risk | Severity | Mitigation |
|------|----------|-----------|
| **Database Connection Exhaustion** | HIGH | Use connection pool (HikariCP), set max pool size (10), implement timeout (10s). Monitor active connections. |
| **Long-Running Queries** | HIGH | Add indexes on: user_email, user_phone, token_hash. Set query timeout (30s). Monitor query execution time. |
| **Email/SMS Provider Latency** | MEDIUM | Implement async sending (message queue), set timeout (5s per attempt), retry up to 3 times. Monitor delivery time. |
| **Audit Log Size** | MEDIUM | Implement log rotation/archival after 90 days. Index by user_id, timestamp. Partition table if > 1M rows. |
| **Session Cleanup Delay** | LOW | Run scheduled task to mark old sessions as expired (cron job every 5 min). Fall back to session listener. |

### 3.4 Business Continuity Risks

| Risk | Severity | Mitigation |
|------|----------|-----------|
| **Admin Cannot Reset Password** | CRITICAL | Implement super-admin manual reset capability (stored procedure). Document emergency recovery process. |
| **Mass Reset Attack** | HIGH | Implement CAPTCHA after 3 failed attempts. Alert monitoring on suspicious reset patterns (10+ in 1 hour). |
| **Backup & Disaster Recovery** | HIGH | Backup reset_tokens and otp_tokens tables daily. Document recovery procedures for corrupted tokens. |

### 3.5 Compliance Risks (GDPR, CCPA, PCI-DSS if applicable)

| Risk | Severity | Mitigation |
|------|----------|-----------|
| **Right to Delete (GDPR Art. 17)** | MEDIUM | Allow user to request account deletion. Archive reset/audit logs before deletion (90 days retention). |
| **Data Access Audit (GDPR Art. 15)** | MEDIUM | Export audit logs for user upon request. Show all reset attempts for that user. |
| **PCI-DSS Compliance** | LOW (if payment data) | Never store passwords in logs. Use bcrypt (PBKDF2/scrypt equally valid). Encrypt data in transit. |

---

## 4. Implementation Approach

### 4.1 Database Schema Changes

```sql
-- New tables to add/modify:

1. reset_tokens
   - token_id (PK, int, auto-increment)
   - user_id (FK, int, not null)
   - token_hash (varchar(256), not null, unique index)
   - created_at (datetime, default now)
   - expires_at (datetime, default now+30min)
   - used_at (datetime, nullable)
   - channel (varchar(10), 'EMAIL' or 'SMS')
   - ip_address (varchar(45))
   - user_agent (varchar(500))
   - Index: (user_id, expires_at) for cleanup

2. otp_tokens
   - otp_id (PK, int, auto-increment)
   - user_id (FK, int, not null)
   - otp_hash (varchar(256), not null)
   - created_at (datetime, default now)
   - expires_at (datetime, default now+10min)
   - used_at (datetime, nullable)
   - channel (varchar(10), 'EMAIL' or 'SMS')
   - ip_address (varchar(45))
   - Index: (user_id, expires_at)

3. audit_logs (new columns)
   - action_type (varchar(50), 'FP_REQUEST', 'FP_TOKEN_SENT', 'RP_SUCCESS', etc.)
   - target_user_id (FK, can be NULL for non-existent users)
   - ip_address (varchar(45))
   - user_agent (varchar(500))
   - timestamp (datetime, default now)
   - details (json, for additional context)
   - Index: (target_user_id, timestamp)

4. users table modifications
   - password_changed_at (datetime, nullable)
   - force_logout_at (datetime, nullable)
```

### 4.2 Java Classes to Create/Modify

```
src/main/java/com/apartment/
├── servlet/
│   ├── ForgotPasswordServlet.java
│   ├── ResetPasswordServlet.java
│   └── ResendOTPServlet.java
├── service/
│   ├── ForgotPasswordService.java
│   ├── ResetPasswordService.java
│   └── ProviderService.java
├── dao/
│   ├── UserDAO.java (modify)
│   ├── ResetTokenDAO.java
│   ├── OTPTokenDAO.java
│   ├── AuditLogDAO.java
│   └── SessionDAO.java
├── model/
│   ├── ResetToken.java
│   ├── OTPToken.java
│   └── AuditLog.java
├── util/
│   ├── TokenGenerator.java
│   ├── PasswordValidator.java
│   ├── RateLimiter.java
│   └── EmailTemplate.java
├── filter/
│   └── SessionInvalidationFilter.java
└── constant/
    └── ErrorCode.java
```

### 4.3 JSP Pages to Create

```
/WEB-INF/views/auth/
├── forgot-password.jsp (form: email/phone, channel selector)
├── forgot-password-result.jsp (confirmation message)
├── reset-password.jsp (form: token field, new password, confirm)
├── reset-password-result.jsp (success/error message)
└── reset-password-expired.jsp (token expired, resend option)
```

---

## 5. Success Criteria

- [ ] All 6 user roles can reset their password securely
- [ ] 100% of reset tokens are single-use and expire within 30 min
- [ ] Rate limiting prevents > 5 requests per 15 min per IP
- [ ] All old sessions invalidated after password reset
- [ ] Audit logs record all forgot/reset password actions
- [ ] Account enumeration prevented (same response for existing/non-existing accounts)
- [ ] Email/SMS fallback works when one provider fails
- [ ] All error messages display clearly on JSP pages
- [ ] Password policy enforced (8+ chars, mixed case, number, special char)
- [ ] System handles database connection pool exhaustion gracefully
- [ ] Response time < 2 seconds for happy path

