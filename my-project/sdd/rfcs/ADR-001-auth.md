# ADR-001 — Why Session-Based Authentication Was Chosen Instead of JWT

**Status:** Accepted
**Date:** 2026-06-04
**Decision Makers:** Tech Lead

---

# Context

The HomeX Apartment Management System is designed as:

* Internal Web Application
* Browser-based access
* Java Servlet/JSP architecture
* Moderate number of users
* No Mobile Application
* No Microservices
* No API Gateway

During architecture planning, the team evaluated two authentication approaches:

1. Session-Based Authentication
2. JWT-Based Authentication

---

# Decision

The project adopts:

**Session-Based Authentication**

and

**DOES NOT use JWT**

throughout the system.

---

# Reasons

## 1. Better Fit for the Current Architecture

The application is built with:

* Servlet
* JSP
* Server-Side Rendering (SSR)

This architecture naturally integrates with HttpSession.

Example:

```java
session.setAttribute("user", account);
```

Retrieve current user:

```java
Account user =
(Account) session.getAttribute("user");
```

No token generation or validation is required.

---

## 2. Simpler Implementation

Session Authentication requires:

* Login
* Create session
* Logout
* Destroy session

JWT Authentication typically requires:

* Access Token
* Refresh Token
* Token Rotation
* Token Revocation
* Token Blacklist

This introduces additional complexity that is unnecessary for the current project scope.

---

## 3. Immediate Logout

With Session Authentication:

```java
session.invalidate();
```

The user is logged out instantly.

With JWT:

* Tokens remain valid until expiration.
* Immediate logout requires token blacklisting or revocation mechanisms.

This increases implementation and maintenance complexity.

---

## 4. Easier Account Suspension

When an administrator disables an account:

```sql
status = 'INACTIVE'
```

The next request can invalidate the user's session:

```java
session.invalidate();
```

Access is revoked immediately.

With JWT, the system would require:

* Token blacklist
* Token revocation strategy

or

* Very short token lifetimes

to achieve similar behavior.

---

## 5. Simpler RBAC Integration

The system uses predefined roles:

* Admin
* Manager
* Receptionist
* Accountant
* Resident

Role information can be stored directly in the session:

```java
session.setAttribute("role", role);
```

Authorization checks become straightforward:

```java
if(role != ADMIN)
```

No token parsing or claim extraction is required.

---

## 6. No Requirement for Stateless Authentication

JWT is most beneficial in environments involving:

* Mobile Applications
* Single Page Applications (SPA)
* Microservices
* Public APIs
* Distributed Authentication Systems

The current project does not have these requirements.

---

## 7. Reduced Security Complexity

JWT implementations commonly introduce risks such as:

* Insecure LocalStorage usage
* Token leakage
* Refresh token compromise
* Improper token revocation

Session Authentication combined with:

```http
HttpOnly
Secure
SameSite
```

provides a simpler and safer solution for an internal web application.

---

# Consequences

## Advantages

* Simpler architecture
* Easier maintenance
* Easier debugging
* Immediate logout support
* Straightforward RBAC implementation
* Lower development cost

## Disadvantages

* Requires server-side session storage
* Less suitable for horizontal scaling
* Not ideal for mobile-first architectures
* Not ideal for large distributed systems

These trade-offs are acceptable within the project's scope.

---

# Rules For AI Agents

AI MUST:

* Use Session-Based Authentication
* Use HttpSession
* Use Authorization Filter or Interceptor
* Implement Role-Based Access Control (RBAC)
* Follow the authentication architecture defined in this ADR

AI MUST NOT:

* Recommend JWT Authentication
* Recommend Access Tokens
* Recommend Refresh Tokens
* Recommend OAuth2 as the primary authentication mechanism
* Recommend Stateless Authentication

unless a newer ADR explicitly supersedes this decision.

---

# References

* ADR-000: Technology Stack Selection
* CONSTITUTION.md
* Architecture Decision Log
