# Security Standards for API Development

Version: 1.0
Status: ACTIVE

---

# Purpose

This document defines mandatory security requirements for all AI-generated and manually written APIs, Servlets, Controllers, Services, Repositories, DAOs, and SQL queries.

The AI MUST assume that user input is untrusted and that access control must be explicitly verified.

---

# SEC-01: Authentication Verification

Before implementing any API, verify:

* Does the endpoint require authentication?
* Who is the current user?
* Is there a valid authenticated session?

Forbidden:

```java
doGet(...) {
    // Process request immediately
}
```

Required:

```java
User currentUser = SessionUtil.getCurrentUser(request);

if (currentUser == null) {
    response.sendError(HttpServletResponse.SC_UNAUTHORIZED);
    return;
}
```

---

# SEC-02: Authorization Verification

The AI MUST identify:

* Which roles are allowed to access the endpoint.
* Which roles are forbidden.
* Whether additional business restrictions apply.

Example:

Endpoint:

```text
GET /staff/accounts
```

Access Matrix:

| Role             | Access  |
| ---------------- | ------- |
| ADMIN            | Allowed |
| BUILDING_MANAGER | Denied  |
| RESIDENT         | Denied  |

Authorization checks MUST be implemented before business logic execution.

---

# SEC-03: Data Scope Verification

Role validation alone is not sufficient.

The AI MUST verify whether the user has permission to access the requested resource.

Forbidden:

```java
updateApartment(apartmentId);
```

Required:

```java
Verify that the apartment belongs to a building
managed by the current user.
```

Example:

* Building Manager A may manage Building A.
* Building Manager A must not access Building B.

---

# SEC-04: Prevent IDOR (Insecure Direct Object Reference)

The AI MUST NOT trust identifiers received from:

* Query parameters
* Form fields
* Request bodies
* URLs

Forbidden:

```java
int residentId =
    Integer.parseInt(request.getParameter("id"));

residentDAO.findById(residentId);
```

Required:

```java
Verify that residentId belongs to a resource
accessible by the current user.
```

Every object lookup must include an authorization check.

---

# SEC-05: SQL Injection Prevention

All database access MUST use parameterized queries.

Required:

```java
PreparedStatement
```

Forbidden:

```java
String sql =
    "SELECT * FROM users WHERE username='"
    + username + "'";
```

Forbidden:

```java
Statement statement = connection.createStatement();
```

Rules:

* Never concatenate user input into SQL.
* Never build dynamic SQL using raw request values.
* Always bind parameters.

---

# SEC-06: Input Validation

The AI MUST validate all external input.

Validation includes:

* Null checks
* Empty checks
* Length constraints
* Data type validation
* Range validation
* Business rule validation

Examples:

```java
buildingId > 0
```

```java
email format validation
```

```java
password length >= 8
```

Invalid input must be rejected before business processing.

---

# SEC-07: Never Trust Client Data

The AI MUST treat all client-provided data as untrusted.

Do not trust:

* Hidden fields
* Cookies
* Query parameters
* Request bodies
* Frontend role values

Permissions must be verified using:

* Session data
* Database records
* Server-side authorization rules

---

# SEC-08: Sensitive Data Protection

The AI MUST prevent exposure of sensitive information.

Do not expose:

* Password hashes
* Reset tokens
* Internal system identifiers
* Security answers
* Authentication secrets

API responses must return only necessary fields.

Use DTOs when appropriate.

---

# SEC-09: Security Self-Review

Before generating code, the AI MUST answer:

1. Does this endpoint require authentication?
2. Which roles may access it?
3. Is resource ownership verified?
4. Is there any IDOR risk?
5. Is SQL Injection possible?
6. Are parameterized queries used?
7. Is input validation implemented?
8. Could sensitive data be exposed?
9. Is the principle of least privilege respected?

If any risk exists, redesign the implementation before generating code.

---

# SEC-10: Mandatory Security Review Output

After generating API-related code, provide:

## Security Review

Authentication:

* Required / Not Required

Authorized Roles:

* List allowed roles

Data Scope Validation:

* Describe ownership or scope verification

SQL Injection Protection:

* PreparedStatement / Parameterized Query

IDOR Protection:

* Implemented / Not Implemented

Input Validation:

* Implemented / Not Implemented

Sensitive Data Exposure:

* None

Risk Level:

* Low / Medium / High

---

# Pull Request Review Checklist

Every API-related pull request must verify:

* Authentication is enforced.
* Authorization is enforced.
* Resource ownership is verified.
* SQL Injection is prevented.
* IDOR vulnerabilities are prevented.
* Input validation exists.
* Sensitive data is protected.
* Least-privilege access is respected.

Any violation must be fixed before merge.
