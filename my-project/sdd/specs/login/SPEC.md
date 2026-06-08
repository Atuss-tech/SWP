  # Feature: System Login — FULL SPECIFICATION
  Status: Draft

  ## 1. Business Context & Goals
  The apartment management system requires the **System Login** feature to authenticate users before they can access functions such as resident management, apartment management, notifications, finance, maintenance, security, and personal profiles.

  The login feature is the first security gateway of the system. It ensures that each user can only access the correct account, role, and authorized data scope.

  This feature is separated from **Forgot Password / Password Reset** because login has its own business rules, Servlet flows, server-side sessions, 2FA, lockout, RBAC, audit logs, and test cases.

  ### Goals

  | Goal | Objective | Success Metric |
  |---|---|---|
  | G1 | Securely authenticate users | 100% of login requests are validated against valid credentials |
  | G2 | Prevent brute-force and credential stuffing attacks | Accounts are locked/rate-limited correctly after failed attempts |
  | G3 | Enforce correct role-based authorization after login | 0 cross-role privilege escalation |
  | G4 | Support login by email/phone number according to role | 100% of valid users can log in with their registered identifier |
  | G5 | Support 2FA for Admin users | 100% of Admin users must complete 2FA before accessing the dashboard |
  | G6 | Provide a fast login experience | P95 login latency < 3s |
  | G7 | Ensure consistent frontend error handling | 100% of errors follow the `{ error_code, message }` schema |

  ## 2. Stakeholders & User Personas

  | Role | Persona | Main Needs | Restrictions |
  |---|---|---|---|
  | Admin | IT Manager | Log in to manage the entire system, users, roles, and configuration | 2FA is mandatory |
  | BQL | Building Manager | Log in to manage residents, apartments, and notifications for assigned buildings | Cannot access other buildings or system configuration |
  | Technician | Maintenance Staff | Log in to receive and update maintenance/repair requests | Cannot view finance or manage residents |
  | Security Guard | Guard at checkpoint | Log in at the checkpoint to control access and record incidents | Cannot view finance or system configuration |
  | Finance Officer | Accountant/Finance Staff | Log in to manage fees, debts, payments, and expenses | Cannot edit resident profiles outside permission scope |
  | Resident | Apartment Resident | Log in to view apartment information, fees, invoices, and submit feedback | Can only view their own data |
  | Frontend Developer | Client Engineer | Needs a clear login contract to display dashboards/errors correctly | Must not guess roles, session state, or error codes |
  | Backend Developer | API Engineer | Needs clear authentication, session, and lockout rules | Must not independently decide security logic |
  | QA Tester | Tester | Needs complete acceptance criteria and test cases for happy/error/edge paths | Cannot test properly if expected results are missing |

  ## 3. User Stories (All Paths)

  ### 3.1 Happy Path — Successful Login

  | ID | User Story |
  |---|---|
  | US-LG-001 | As an Admin, I want to log in using email + password + 2FA so that I can access the system administration dashboard. |
  | US-LG-002 | As a BQL user, I want to log in and only see the data/features of the building assigned to me. |
  | US-LG-003 | As a Technician, I want to log in to view maintenance/repair requests assigned to me. |
  | US-LG-004 | As a Security Guard, I want to log in from the checkpoint device to manage access control during my shift. |
  | US-LG-005 | As a Finance Officer, I want to log in to access the fee, debt, and cashflow modules. |
  | US-LG-006 | As a Resident, I want to log in using email/phone number and password to view apartment information and invoices. |
  | US-LG-007 | As a valid user, after successful login, I want to be redirected to the correct dashboard according to my role. |
  | US-LG-008 | As the frontend, I want the server to create an authenticated HttpSession and return the role, dashboard URL, and user information after successful login. |

  ### 3.2 Error Path — Failed Login

  | ID | User Story |
  |---|---|
  | US-LG-009 | As a user, when I enter an incorrect email/phone number or password, I want to see a clear error message that does not expose sensitive information. |
  | US-LG-010 | As a user, when I enter the wrong password multiple times, I want the system to temporarily lock the account to protect it. |
  | US-LG-011 | As a user, when my account has been disabled by an Admin, I want to see a message telling me to contact BQL/Admin. |
  | US-LG-012 | As an Admin, when I enter an incorrect 2FA code, I want the system to report an error and allow retry attempts within a safe limit. |
  | US-LG-013 | As a user, when my session expires, I want to be redirected to the login page or receive a consistent session-expired response. |
  | US-LG-014 | As a user, when I log out, I want my server-side session to be invalidated so old session state cannot be reused. |

  ### 3.3 Edge Cases

  | ID | User Story |
  |---|---|
  | US-LG-015 | As a non-Admin user, when I log in on a new device, the old session must be revoked if the system applies a single-session policy. |
  | US-LG-016 | As an Admin, I may log in with multiple sessions if the policy allows it, but all sessions must be audit logged. |
  | US-LG-017 | As a BQL user, if the Admin changes my assigned building while I am online, my permissions must be updated after the next request or after reloading the session user context. |
  | US-LG-018 | As a user, if the system detects login from a strange IP/device, I want to receive a security alert. |
  | US-LG-019 | As the system, if abnormal brute-force behavior is detected, I want to rate limit by IP and write an audit log. |
  | US-LG-020 | As the frontend, I want every login error to return a consistent JSON schema so the UI can handle errors consistently. |

  ## 4. Acceptance Criteria (EARS — Exhaustive)

  ### 4.1 Email/Phone and Password Authentication

  | AC-ID | Condition (WHEN) | Action (IF/SHALL) | Expected Result (THEN) |
  |---|---|---|---|
  | AC-LG-001 | When the user submits a valid email/phone and password | The system SHALL authenticate credentials | The user may proceed in the login flow |
  | AC-LG-002 | When the user enters an incorrect email/phone or password | The system SHALL return a generic error | The system does not reveal whether the email/phone exists |
  | AC-LG-003 | When the user enters an incorrect password fewer than 5 times | The system SHALL increment `failed_login_attempts` | Return `401 INVALID_CREDENTIALS` |
  | AC-LG-004 | When the user enters the wrong password for the 5th time | The system SHALL temporarily lock the account for 15 minutes | Return `423 ACCOUNT_LOCKED` |
  | AC-LG-005 | When the account is currently locked | The system SHALL reject login | Return the time when the user can retry |
  | AC-LG-006 | When the lock period expires | The system SHALL allow the user to try logging in again | Reset the lock if login succeeds |
  | AC-LG-007 | When the account is INACTIVE/DISABLED | The system SHALL reject login | Return `403 ACCOUNT_INACTIVE` |
  | AC-LG-008 | When the request lacks email/password | The system SHALL validate input | Return `400 INVALID_INPUT` |
  | AC-LG-009 | When an error occurs at any login endpoint | The system SHALL return the body `{ "error_code": "...", "message": "..." }` | The frontend can map errors by `error_code` |

  ### 4.2 Successful Login and Session Creation

  | AC-ID | Condition (WHEN) | Action (IF/SHALL) | Expected Result (THEN) |
  |---|---|---|---|
  | AC-LG-010 | When a non-Admin user logs in successfully | The system SHALL create a new authenticated HttpSession | Redirect to the correct dashboard by role |
  | AC-LG-011 | When an Admin enters a correct email/password | The system SHALL require 2FA | Store pending 2FA state in the server-side session and return `requires_2fa = true` |
  | AC-LG-012 | When an Admin enters the correct 2FA code | The system SHALL create a new authenticated HttpSession | Admin can access the administration dashboard |
  | AC-LG-013 | When a session is created | The system SHALL set an idle timeout of no more than 30 minutes | Session expires after the configured idle period |
  | AC-LG-014 | When login succeeds | The session SHALL store only non-sensitive current user/session DTO data | Passwords, password hashes, OTP codes, and secrets are not stored in session |
  | AC-LG-015 | When login succeeds | The system SHALL reset `failed_login_attempts` | `failed_login_attempts = 0` |
  | AC-LG-016 | When login succeeds | The system SHALL record `last_login_at` and audit log | A login success log exists |
  | AC-LG-017 | When the role is BQL | The system SHALL return `assigned_buildings` | The frontend only displays the assigned buildings |
  | AC-LG-018 | When the role is Resident | The system SHALL return the personal/apartment data scope | Other residents' data is not returned |

  ### 4.3 Session Expiration and Logout

  | AC-ID | Condition (WHEN) | Action (IF/SHALL) | Expected Result (THEN) |
  |---|---|---|---|
  | AC-LG-020 | When an authenticated user requests a protected page | `AuthenticationFilter` SHALL verify the HttpSession and `currentUser` | The request continues only if the session is valid |
  | AC-LG-021 | When the session is missing or expired | The system SHALL reject protected access | UI requests redirect to `/login`; JSON requests return `401 SESSION_EXPIRED` |
  | AC-LG-022 | When the user logs out | The system SHALL call `session.invalidate()` | Server-side session state is destroyed |
  | AC-LG-023 | When logout succeeds | The system SHALL redirect UI users to `/login` or return `204 No Content` for JSON logout | Old session cannot access protected pages |
  | AC-LG-024 | When single-session policy is enabled | The system SHALL invalidate or supersede the previous active session for that user | Only the newest allowed session remains active |
  | AC-LG-025 | When role or data scope changes | The next protected request SHALL re-check authorization in `RoleFilter` or service layer | Stale permissions are not trusted indefinitely |

  ### 4.4 RBAC After Login

  | AC-ID | Role | SHALL / SHALL NOT |
  |---|---|---|
  | AC-LG-030 | Admin | SHALL access all endpoints; SHALL manage users, roles, and system configuration |
  | AC-LG-031 | Admin | SHALL require 2FA; SHALL have audit logs for all important actions |
  | AC-LG-032 | BQL | SHALL only manage residents/apartments/notifications of assigned buildings; SHALL NOT access system configuration |
  | AC-LG-033 | Technician | SHALL view/update maintenance/repair requests; SHALL NOT view finance |
  | AC-LG-034 | Security Guard | SHALL manage access control/security incidents; SHALL NOT view financial information |
  | AC-LG-035 | Finance Officer | SHALL view/manage fees, payments, expenses, and debts; SHALL NOT edit resident profiles outside permission scope |
  | AC-LG-036 | Resident | SHALL only view their own data; SHALL NOT access admin endpoints |

  ## 5. API Contracts (Full OpenAPI Schema)

  ### 5.0 Common Error Response Schema

  All endpoints in the login feature must use the following common error response structure:

  ```json
  {
    "error_code": "INVALID_CREDENTIALS",
    "message": "Email/phone number or password is incorrect"
  }
  ```

  | Field | Type | Required | Description |
  |---|---|---:|---|
  | error_code | string | YES | Fixed error code for frontend handling |
  | message | string | YES | User-facing message |
  | details | object | NO | Additional information that does not contain sensitive data |
  | trace_id | string | NO | Trace ID for support/logging |

  ### 5.1 POST /api/v1/auth/login

  | Field | Value |
  |---|---|
  | Method & URL | POST /api/v1/auth/login |
  | Description | Authenticate email/phone + password |
  | Auth Required | None |
  | Rate Limit | 10 requests / minute / IP |
  | Request Body | `{ "identifier": "string (email or phone)", "password": "string", "device_id": "string (optional)" }` |
  | Success 200 | `{ "authenticated": true, "role": "...", "dashboard_url": "...", "requires_2fa": false, "user": {...} }`; server sets/uses the HttpSession cookie |
  | Admin 2FA Required 200 | `{ "requires_2fa": true, "expires_in": 300 }`; server stores pending 2FA state in the session |
  | Error Response | `{ "error_code": "...", "message": "..." }` |

  #### Request Example

  ```json
  {
    "identifier": "admin@example.com",
    "password": "Admin@123",
    "device_id": "web-chrome-device-001"
  }
  ```

  #### Success Response Example

  ```json
  {
    "authenticated": true,
    "role": "BQL",
    "dashboard_url": "/dashboard",
    "requires_2fa": false,
    "user": {
      "id": "uuid",
      "name": "Nguyen Van A",
      "email": "manager@example.com",
      "phone": "0987654321",
      "avatar_url": null,
      "assigned_buildings": ["building-uuid-01"]
    }
  }
  ```

  #### Admin 2FA Required Response Example

  ```json
  {
    "requires_2fa": true,
    "expires_in": 300
  }
  ```

  #### Error Responses

  | HTTP | Error Code | When It Occurs |
  |---:|---|---|
  | 400 | INVALID_INPUT | Missing identifier/password or invalid format |
  | 401 | INVALID_CREDENTIALS | Email/phone number or password is incorrect |
  | 403 | ACCOUNT_INACTIVE | Account is disabled |
  | 423 | ACCOUNT_LOCKED | Account is temporarily locked |
  | 429 | LOGIN_RATE_LIMIT | Too many login requests |
  | 500 | AUTH_SERVICE_ERROR | Authentication system error |

  ### 5.2 POST /api/v1/auth/login/2fa

  | Field | Value |
  |---|---|
  | Method & URL | POST /api/v1/auth/login/2fa |
  | Description | Verify Admin 2FA code |
  | Auth Required | None |
  | Rate Limit | 5 requests / 5 minutes / pending 2FA session |
  | Request Body | `{ "totp_code": "string(6)" }` |
  | Success 200 | `{ "authenticated": true, "role": "ADMIN", "dashboard_url": "/admin/dashboard", "requires_2fa": false, "user": {...} }`; server creates the authenticated HttpSession |
  | Error Response | `{ "error_code": "...", "message": "..." }` |

  #### Request Example

  ```json
  {
    "totp_code": "123456"
  }
  ```

  #### Error Responses

  | HTTP | Error Code | When It Occurs |
  |---:|---|---|
  | 400 | INVALID_INPUT | Missing or invalid totp_code format |
  | 401 | TWO_FA_SESSION_INVALID | Pending 2FA session is invalid |
  | 401 | TWO_FA_SESSION_EXPIRED | Pending 2FA session has expired |
  | 401 | TWO_FA_INVALID | 2FA code is incorrect |
  | 429 | TWO_FA_RATE_LIMIT | Too many incorrect 2FA attempts |
  | 500 | AUTH_SERVICE_ERROR | Authentication system error |

  ### 5.3 POST /api/v1/auth/logout

  | Field | Value |
  |---|---|
  | Method & URL | POST /api/v1/auth/logout |
  | Description | Log out user and invalidate the current HttpSession |
  | Auth Required | Valid HttpSession required |
  | Rate Limit | 30 requests / minute / user |
  | Request Body | None |
  | Success 204 | No Content |
  | Error Response | `{ "error_code": "...", "message": "..." }` |

  #### Error Responses

  | HTTP | Error Code | When It Occurs |
  |---:|---|---|
  | 400 | INVALID_INPUT | Invalid request body format |
  | 401 | SESSION_EXPIRED | Session is missing or expired |
  | 500 | AUTH_SERVICE_ERROR | Authentication system error |

  ### 5.4 GET /api/v1/auth/me

  | Field | Value |
  |---|---|
  | Method & URL | GET /api/v1/auth/me |
  | Description | Get current user information after login |
  | Auth Required | Valid HttpSession required |
  | Rate Limit | 60 requests / minute / user |
  | Success 200 | `{ "user": {...}, "role": "...", "permissions": [], "assigned_buildings": [] }` |
  | Error Response | `{ "error_code": "...", "message": "..." }` |

  #### Success Response Example

  ```json
  {
    "user": {
      "id": "uuid",
      "name": "Nguyen Van A",
      "email": "user@example.com",
      "phone": "0987654321",
      "status": "ACTIVE"
    },
    "role": "BQL",
    "permissions": [
      "BUILDING_VIEW",
      "RESIDENT_VIEW",
      "NOTICE_CREATE"
    ],
    "assigned_buildings": [
      "building-uuid-01"
    ]
  }
  ```

  #### Error Responses

  | HTTP | Error Code | When It Occurs |
  |---:|---|---|
  | 401 | SESSION_EXPIRED | Session is missing or expired |
  | 403 | ACCOUNT_INACTIVE | Account is disabled |
  | 500 | AUTH_SERVICE_ERROR | Authentication system error |

  ### 5.5 OpenAPI Schema YAML

  ```yaml
  openapi: 3.0.3
  info:
    title: Login API
    version: 1.0.0
  paths:
    /api/v1/auth/login:
      post:
        summary: Login with identifier and password
        requestBody:
          required: true
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/LoginRequest'
        responses:
          '200':
            description: Login success or 2FA required
            content:
              application/json:
                schema:
                  oneOf:
                    - $ref: '#/components/schemas/LoginSuccessResponse'
                    - $ref: '#/components/schemas/TwoFaRequiredResponse'
          '400':
            description: Invalid input
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
          '401':
            description: Invalid credentials
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
          '403':
            description: Account inactive
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
          '423':
            description: Account locked
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
          '429':
            description: Rate limited
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
    /api/v1/auth/login/2fa:
      post:
        summary: Verify Admin 2FA
        requestBody:
          required: true
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/TwoFaLoginRequest'
        responses:
          '200':
            description: 2FA verified
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/LoginSuccessResponse'
          '400':
            description: Invalid input
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
          '401':
            description: Invalid 2FA or pending 2FA session
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
          '429':
            description: 2FA rate limited
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
    /api/v1/auth/logout:
      post:
        summary: Logout user
        responses:
          '204':
            description: Logout successful
          '401':
            description: Missing or expired session
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
    /api/v1/auth/me:
      get:
        summary: Get current authenticated user
        responses:
          '200':
            description: Current user profile and permissions
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/MeResponse'
          '401':
            description: Missing or expired session
            content:
              application/json:
                schema:
                  $ref: '#/components/schemas/ErrorResponse'
  components:
    schemas:
      LoginRequest:
        type: object
        required: [identifier, password]
        properties:
          identifier:
            type: string
            example: user@example.com
          password:
            type: string
            example: Password@123
          device_id:
            type: string
            example: web-chrome-device-001
      TwoFaLoginRequest:
        type: object
        required: [totp_code]
        properties:
          totp_code:
            type: string
            minLength: 6
            maxLength: 6
      LoginSuccessResponse:
        type: object
        required: [authenticated, role, dashboard_url, requires_2fa, user]
        properties:
          authenticated:
            type: boolean
            example: true
          role:
            type: string
            enum: [ADMIN, BQL, KY_THUAT, BAO_VE, TAI_CHINH, CU_DAN]
          dashboard_url:
            type: string
            example: /dashboard
          requires_2fa:
            type: boolean
            example: false
          user:
            $ref: '#/components/schemas/AuthUser'
      TwoFaRequiredResponse:
        type: object
        required: [requires_2fa, expires_in]
        properties:
          requires_2fa:
            type: boolean
            example: true
          expires_in:
            type: integer
            example: 300
      AuthUser:
        type: object
        required: [id, name, role, status]
        properties:
          id:
            type: string
            format: uuid
          name:
            type: string
          email:
            type: string
            nullable: true
          phone:
            type: string
            nullable: true
          avatar_url:
            type: string
            nullable: true
          assigned_buildings:
            type: array
            items:
              type: string
      MeResponse:
        type: object
        required: [user, role, permissions]
        properties:
          user:
            $ref: '#/components/schemas/AuthUser'
          role:
            type: string
          permissions:
            type: array
            items:
              type: string
          assigned_buildings:
            type: array
            items:
              type: string
      ErrorResponse:
        type: object
        required: [error_code, message]
        properties:
          error_code:
            type: string
            example: INVALID_CREDENTIALS
          message:
            type: string
            example: Email/phone number or password is incorrect
          details:
            type: object
            additionalProperties: true
          trace_id:
            type: string
  ```

  ## 6. Data Models & DB Schema Changes

  ### 6.1 users Table

  | Column | Type | Nullable | Description |
  |---|---|---|---|
  | id | UUID PK | NO | Primary key |
  | email | VARCHAR(255) UNIQUE | YES | Login email |
  | phone | VARCHAR(20) UNIQUE | YES | Login phone number |
  | password_hash | VARCHAR(255) | NO | bcrypt hash, cost factor 12 |
  | role | ENUM | NO | ADMIN, BQL, KY_THUAT, BAO_VE, TAI_CHINH, CU_DAN |
  | status | ENUM | NO | ACTIVE, INACTIVE, LOCKED |
  | failed_login_attempts | INT DEFAULT 0 | NO | Number of failed login attempts |
  | locked_until | TIMESTAMP | YES | Time when temporary lock ends |
  | totp_secret | VARCHAR(255) ENCRYPTED | YES | 2FA secret for Admin users |
  | last_login_at | TIMESTAMP | YES | Most recent login time |
  | password_changed_at | TIMESTAMP | YES | Most recent password change/reset time |
  | force_logout_at | TIMESTAMP | YES | Used to invalidate old sessions |
  | created_at | TIMESTAMP | NO | Auto-generated |
  | updated_at | TIMESTAMP | NO | Auto-generated |

  ### 6.2 user_sessions Table

  | Column | Type | Nullable | Description |
  |---|---|---|---|
  | id | UUID PK | NO | Primary key |
  | user_id | UUID FK users.id | NO | Session owner |
  | session_id_hash | VARCHAR(255) | NO | One-way hash of the servlet session ID for tracking only |
  | device_id | VARCHAR(255) | YES | Device fingerprint |
  | ip_address | VARCHAR(45) | YES | IP that created the session |
  | user_agent | TEXT | YES | Browser/device information |
  | expires_at | TIMESTAMP | NO | Session expiry time |
  | invalidated_at | TIMESTAMP | YES | NULL if active |
  | created_at | TIMESTAMP | NO | Auto-generated |

  ### 6.3 audit_logs Table

  | Column | Type | Nullable | Description |
  |---|---|---|---|
  | id | UUID PK | NO | Primary key |
  | user_id | UUID FK users.id | YES | May be NULL if login failed because the user does not exist |
  | action | VARCHAR(100) | NO | LOGIN_SUCCESS, LOGIN_FAILED, LOGIN_LOCKED, LOGOUT, SESSION_EXPIRED, 2FA_FAILED |
  | ip_address | VARCHAR(45) | YES | Request IP |
  | user_agent | TEXT | YES | Browser/device information |
  | metadata | NVARCHAR(MAX) | YES | Non-sensitive JSON details |
  | created_at | TIMESTAMP | NO | Auto-generated |

  ### 6.4 Indexes / Constraints

  | Index / Constraint | Purpose |
  |---|---|
  | `INDEX idx_users_email (email)` | Optimize user lookup by email |
  | `INDEX idx_users_phone (phone)` | Optimize user lookup by phone |
  | `INDEX idx_users_role_status (role, status)` | Optimize filtering users by role/status |
  | `INDEX idx_user_sessions_session_hash (session_id_hash)` | Optimize session tracking lookup |
  | `INDEX idx_user_sessions_user_active (user_id, invalidated_at)` | Optimize lookup of active user sessions |
  | `INDEX idx_audit_logs_user_created (user_id, created_at)` | Optimize login history lookup |
  | `UNIQUE(email)` | Prevent duplicate emails |
  | `UNIQUE(phone)` | Prevent duplicate phone numbers |
  | `CHECK(role IN ('ADMIN','BQL','KY_THUAT','BAO_VE','TAI_CHINH','CU_DAN'))` | Ensure valid roles |
  | `CHECK(status IN ('ACTIVE','INACTIVE','LOCKED'))` | Ensure valid statuses |

  ## 7. Non-Functional Requirements

  # - Performance: [SLA targets]

  | Metric | Target | Measurement |
  |---|---|---|
  | Login latency P50 | < 500ms | APM tool |
  | Login latency P95 | < 3s | k6/JMeter load test |
  | 2FA verification latency P95 | < 2s | Load test |
  | Session validation latency P95 | < 100ms | APM/load test |
  | Logout latency P95 | < 500ms | APM/load test |
  | Session lookup latency | < 10ms if external session storage is used | Redis latency |
  | Concurrent login users | 500 concurrent users | Stress test |
  | Throughput | 300 login requests/minute | Load test |

  # - Security: [auth, data handling, compliance]

  - Passwords must be stored using bcrypt with cost factor 12. Plaintext passwords must never be stored.
  - Authentication must use server-side HttpSession; JWT and refresh tokens are not part of this feature.
  - Session idle timeout must not exceed 30 minutes.
  - Session cookies must use HttpOnly, Secure in production, and an appropriate SameSite policy.
  - Admin users must use TOTP-based 2FA.
  - TOTP accepts ±1 time window of 30 seconds.
  - After 5 wrong password attempts, the account is locked for 15 minutes.
  - Rate limit `/auth/login`: 10 requests/minute/IP.
  - Rate limit `/auth/login/2fa`: 5 requests/5 minutes/pending 2FA session.
  - Do not return errors that expose user enumeration.
  - Write audit logs for login success, login failed, account locked, logout, session expiration if tracked, and 2FA failed.
  - HTTPS is mandatory, TLS 1.2+.
  - CORS only allows whitelisted domains.
  - Sensitive data such as `totp_secret` must be encrypted at the DB/app layer.
  - Follow personal data protection principles equivalent to PDPA/GDPR-equivalent standards in Vietnam.

  # - Scalability: [expected load]

  | Item | Target |
  |---|---|
  | Concurrent users | 500 users |
  | Login requests | 300 requests/minute |
  | Authenticated session requests | 1000 requests/minute |
  | Rate limit counter | Redis-based counter |
  | Optional session metadata | Redis Cluster or SQL Server |
  | DB connection pool | JDBC connection pool max 100 |
  | Auth service | Compatible with Tomcat session management; clustering requires sticky sessions or shared session storage |

  # - Availability: [uptime requirement]

  | Requirement | Target |
  |---|---|
  | Auth service uptime | 99.9% |
  | Login endpoint availability | Must not depend on resident/finance management modules |
  | Health check | GET /api/v1/health |
  | Redis degraded mode | If Redis fails, the system uses a safe fallback policy |
  | DB degraded mode | Return AUTH_SERVICE_ERROR and do not create a session if the user cannot be verified |
  | Monitoring | Alert when login error rate > 1% for 5 minutes |

  ## 8. Error Handling Matrix

  # [List all error codes, messages, HTTP status, retry behavior]

  ### 8.1 Error Response Structure

  ```json
  {
    "error_code": "INVALID_CREDENTIALS",
    "message": "Email/phone number or password is incorrect"
  }
  ```

  | Field | Required | Description |
  |---|---:|---|
  | error_code | YES | Fixed error code for frontend handling |
  | message | YES | English user-facing message |
  | details | NO | Non-sensitive additional information |
  | trace_id | NO | Trace ID for support |

  ### 8.2 Error Code Matrix

  | Code | HTTP | Error Code | Message (EN) | Retry |
  |---|---:|---|---|---|
  | LG001 | 400 | INVALID_INPUT | Invalid login data | Yes |
  | LG002 | 401 | INVALID_CREDENTIALS | Email/phone number or password is incorrect | Yes |
  | LG003 | 403 | ACCOUNT_INACTIVE | The account has not been activated or has been disabled | Contact BQL/Admin |
  | LG004 | 423 | ACCOUNT_LOCKED | The account is temporarily locked until {time} | After 15 minutes |
  | LG005 | 401 | TWO_FA_SESSION_INVALID | The pending 2FA session is invalid | Log in again |
  | LG006 | 401 | TWO_FA_SESSION_EXPIRED | The pending 2FA session has expired | Log in again |
  | LG007 | 401 | TWO_FA_INVALID | The 2FA verification code is incorrect | Yes |
  | LG008 | 429 | TWO_FA_RATE_LIMIT | Too many incorrect 2FA attempts | After 5 minutes |
  | LG009 | 401 | SESSION_INVALID | Session is invalid | Log in again |
  | LG010 | 401 | SESSION_EXPIRED | Login session has expired | Log in again |
  | LG011 | 401 | SESSION_REVOKED | Login session has been revoked | Log in again |
  | LG012 | 429 | LOGIN_RATE_LIMIT | Too many login requests | After 1 minute |
  | LG013 | 429 | TWO_FA_RATE_LIMIT | Too many 2FA requests | After 5 minutes |
  | LG014 | 500 | AUTH_SERVICE_ERROR | Authentication system error. Please try again | Retry x3 |
  | LG015 | 403 | FORBIDDEN_RESOURCE | You do not have permission to access this resource | No |

  ### 8.3 HTTP Status Mapping by Endpoint

  | Endpoint | 400 | 401 | 403 | 423 | 429 | 500 |
  |---|---|---|---|---|---|---|
  | POST /api/v1/auth/login | LG001 | LG002 | LG003 | LG004 | LG012 | LG014 |
  | POST /api/v1/auth/login/2fa | LG001 | LG005, LG006, LG007 | N/A | N/A | LG008 | LG014 |
  | POST /api/v1/auth/logout | LG001 | LG009, LG010 | N/A | N/A | N/A | LG014 |
  | GET /api/v1/auth/me | N/A | LG009, LG010 | LG003, LG015 | N/A | N/A | LG014 |

  ## 9. Edge Cases & Corner Cases

  | # | Scenario | Expected Handling |
  |---|---|---|
  | EC-LG-01 | Email/phone number does not exist | Return INVALID_CREDENTIALS just like wrong password to prevent user enumeration |
  | EC-LG-02 | Wrong password 5 times | Lock the account for 15 minutes |
  | EC-LG-03 | User is locked but continues logging in | Return ACCOUNT_LOCKED and do not increment the counter further |
  | EC-LG-04 | Admin enters correct password but wrong 2FA multiple times | Rate limit 2FA and write audit log |
  | EC-LG-05 | Pending 2FA session expires | Force Admin to log in again from the email/password step |
  | EC-LG-06 | Non-Admin logs in on a new device | Revoke old session if single-session policy is applied |
  | EC-LG-07 | Session ID is suspected to be compromised | Invalidate the affected session and require login again |
  | EC-LG-08 | User role is changed while online | The next protected request re-checks authorization or reloads current user context |
  | EC-LG-09 | BQL user is unassigned from a building while online | The next request no longer grants access to that building |
  | EC-LG-10 | Redis fails while checking rate-limit/session metadata | Use a safe fallback policy and do not create new sessions if state cannot be verified |
  | EC-LG-11 | Database is down during login | Return AUTH_SERVICE_ERROR and do not create a session |
  | EC-LG-12 | Small TOTP clock drift | Accept ±1 time window of 30 seconds |
  | EC-LG-13 | TOTP clock drift greater than 90 seconds | Reject 2FA and ask the user to synchronize the device time |
  | EC-LG-14 | User changes/resets password | Old sessions are invalidated using `force_logout_at` |
  | EC-LG-15 | Login from a strange IP/device | Login may still succeed, but a security alert is sent if policy is enabled |

  ## 10. Dependencies & Integration Points

  | Service | Type | Description |
  |---|---|---|
  | SQL Server | Internal DB | Stores users, optional user_sessions, audit_logs |
  | Redis Cluster | Optional Internal | Rate limit counter and optional shared session metadata |
  | Email Service | External/Internal | Sends strange-login alerts and account lock notifications if needed |
  | Auth Service | Internal | Authenticates credentials and creates server-side sessions |
  | Audit Log Service | Internal | Records login/logout/session/2FA logs |
  | 2FA/TOTP Library | Library | Generates and verifies TOTP for Admin users |
  | API Gateway | Internal | Rate limiting, CORS, request tracing |
  | Monitoring/APM | Internal | Monitors latency, error rate, suspicious login |
  | Frontend Web App | Client | Uses JSP/Servlet flows and calls login/2FA/logout/me APIs where JSON is needed |
  | Mobile App, if any | Client | Requires a separate approved auth contract; this spec is session-based for the web app |

  ## 11. Testing Requirements

  # [Unit / Integration / E2E test requirements]

  ### Unit Tests

  - Validate email/phone identifier.
  - Validate required password.
  - Compare password using bcrypt.
  - Create an authenticated HttpSession after successful login.
  - Store only a safe current-user/session DTO in session.
  - Verify session timeout and logout invalidation behavior.
  - Validate account status ACTIVE/INACTIVE/LOCKED.
  - Account lockout logic: 5 wrong attempts → locked_until.
  - Reset `failed_login_attempts` after successful login.
  - Create pending 2FA session state for Admin 2FA.
  - Verify correct/incorrect/expired TOTP code.
  - Build correct error response schema `{ error_code, message }`.
  - RBAC permission mapping by role.

  ### Integration Tests

  - POST /auth/login with valid credentials for each role.
  - POST /auth/login with wrong password → 401 INVALID_CREDENTIALS.
  - POST /auth/login with non-existing email → response same as wrong password.
  - POST /auth/login wrong 5 times → 423 ACCOUNT_LOCKED.
  - POST /auth/login with INACTIVE account → 403 ACCOUNT_INACTIVE.
  - POST /auth/login Admin correct password → `requires_2fa = true`.
  - POST /auth/login/2fa with correct code → creates authenticated HttpSession.
  - POST /auth/login/2fa with wrong code → 401 TWO_FA_INVALID.
  - POST /auth/logout → current HttpSession is invalidated.
  - GET /auth/me with valid session → returns correct user/role/permissions.
  - GET /auth/me with missing/expired session → 401 SESSION_EXPIRED.
  - Verify audit logs are written for login success/fail/logout/session expiration/2FA fail.
  - Verify error codes LG001–LG015 return correct HTTP status and JSON body.

  ### E2E Tests

  - Admin login → enter password → enter 2FA → access Admin dashboard.
  - BQL login → access BQL dashboard → only see assigned buildings.
  - Technician login → only see assigned tickets/maintenance tasks.
  - Security Guard login → only see security/access control module.
  - Finance Officer login → only see fees, debts, payments, and expenses modules.
  - Resident login → only see own apartment information and invoices.
  - User enters wrong password 5 times → account locked → after 15 minutes → login works again.
  - Session concurrency: non-Admin logs in on a new device → old session is revoked if policy is enabled.
  - Session expires → protected page redirects to login.
  - Logout → return to login screen → old session cannot access protected pages.

  ### Security Tests

  - User enumeration test: existing and non-existing email return the same error.
  - SQL injection on identifier/password.
  - Brute-force login rate limit.
  - Credential stuffing simulation.
  - Session fixation test: pre-login session ID is not reused after successful login.
  - Session cookie flag test: HttpOnly, Secure in production, and SameSite are configured.
  - Session reuse after logout test.
  - 2FA brute-force test.
  - CORS whitelist test.
  - Verify password_hash, session ID, and totp_secret are not logged in plaintext.

  ### Load / Stress Tests

  - Load test: simulate 300 login requests/minute and verify P95 < 3s.
  - Load test: simulate 100 concurrent Admin 2FA verifications and verify P95 < 2s.
  - Load test: simulate 1000 authenticated session requests/minute and verify P95 < 500ms.
  - Stress test: 500 concurrent users with mixed login/session traffic for 10 minutes.
  - Rate limit test: spam login from the same IP and verify 429 LOGIN_RATE_LIMIT.
  - DB index test: verify queries by email/phone/session_id_hash use indexes if `user_sessions` is enabled.
  - Redis latency test: rate-limit/session metadata lookup < 10ms if Redis is used.

  ## 12. Rollout Plan

  # [Feature flag? Gradual rollout? Migration plan?]

  ### Phase 1 — Internal Testing

  - Deploy to staging.
  - Internal test with all roles: Admin, BQL, Technician, Security Guard, Finance Officer, Resident.
  - Feature flag: `LOGIN_V2_ENABLED = false` by default.
  - Secondary feature flag: `ADMIN_2FA_REQUIRED = true`.

  ### Phase 2 — Soft Launch

  - Enable for Admin and BQL first.
  - Monitor login success rate, 2FA success rate, error rate, and latency.
  - Criteria to continue: error rate < 0.1%, P95 login < 3s, and no cross-role data leak.

  ### Phase 3 — Full Rollout

  - Enable for all roles.
  - Monitor continuously for 48 hours.
  - Enable alerts if login failed rate increases abnormally.
  - Deprecate login v1 after 30 days if the old login flow still exists.

  ### Rollback Plan

  - Turn off feature flag `LOGIN_V2_ENABLED = false`.
  - Keep existing users/password_hash unchanged.
  - Invalidate sessions created by login v2 if a security issue is detected.
  - Do not roll back migrations if new tables/columns do not cause errors.

  ### Migration Plan

  - Ensure the users table contains the following columns: failed_login_attempts, locked_until, totp_secret, last_login_at.
  - Create the `user_sessions` table only if session tracking or single-session policy is required.
  - Create the audit_logs table if it does not already exist.
  - Add required indexes.
  - Password migration: keep the existing hash if bcrypt is already used.
  - Session migration: old sessions may be invalidated once when the session model changes.

  ## 13. Open Questions (Must Resolve Before Implementation)

  # Q1: Should Residents be allowed to log in using both email and phone number? — Owner: Product Owner — Due: 2026-06-05

  # Q2: Should single-session be applied to all non-Admin users? — Owner: Security Lead — Due: 2026-06-05

  # Q3: Can Admin users log in on multiple devices at the same time? — Owner: Security Lead — Due: 2026-06-07

  # Q4: What session idle timeout is suitable for Security Guards working by shift? — Owner: Product Owner — Due: 2026-06-07

  # Q5: Should 2FA be mandatory for Finance users? — Owner: Security Lead — Due: 2026-06-10

  # Q6: When a user's role is changed, should active sessions be invalidated immediately or updated on the next request? — Owner: Tech Lead — Due: 2026-06-10

  # Q7: Should the system send email/SMS alerts when login happens from a strange device? — Owner: Product Owner — Due: 2026-06-10

  # Q8: Should Admin login be restricted by IP whitelist? — Owner: Security Lead — Due: 2026-06-10



