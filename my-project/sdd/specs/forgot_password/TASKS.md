# Forgot Password / Reset Password — Implementation Tasks

**Status:** Task Breakdown  
**Version:** 1.0  
**Date:** June 4, 2026  
**Estimated Total Duration:** 8-10 working days (40-50 hours)

---

## Task Breakdown Overview

| Phase | Tasks | Duration | Dependencies |
|-------|-------|----------|--------------|
| **Phase 1: Foundation** | Database schema, Models, Utilities | 8 hours | None |
| **Phase 2: Data Access** | DAOs, Connection management | 6 hours | Phase 1 |
| **Phase 3: Business Logic** | Services, Validation, Rate limiting | 8 hours | Phase 1, 2 |
| **Phase 4: Servlet Layer** | ForgotPasswordServlet, ResetPasswordServlet | 8 hours | Phase 3 |
| **Phase 5: Frontend** | JSP pages, Bootstrap alerts, forms | 8 hours | Phase 4 |
| **Phase 6: External Integration** | Email/SMS providers, Notifications | 6 hours | Phase 3 |
| **Phase 7: Security & Testing** | Filters, Audit logging, Unit/Integration tests | 10 hours | Phase 4, 6 |
| **Phase 8: Deployment & Documentation** | DB scripts, Deployment guide, User docs | 4 hours | All phases |

---

## Phase 1: Foundation (8 hours) — Database & Models

### Task 1.1: Database Schema Migration (3 hours)
**Assignee:** Backend Lead / DBA  
**Acceptance Criteria:**
- [ ] `reset_tokens` table created with token_hash unique index
- [ ] `otp_tokens` table created with otp_hash index
- [ ] `audit_logs` table extended (or new table created) with action_type, ip_address, user_agent
- [ ] `users` table modified to add `password_changed_at`, `force_logout_at` columns
- [ ] All indexes created for query optimization
- [ ] Migration script can be rolled back
- [ ] Connection pool configured (HikariCP, max 10 connections)

**Subtasks:**
1. Write SQL DDL for reset_tokens table (with expires_at index for cleanup)
2. Write SQL DDL for otp_tokens table
3. Write SQL script to add columns to users and audit_logs tables
4. Create indexes on (user_id, expires_at), (token_hash), (otp_hash)
5. Write rollback script
6. Test migration on staging environment
7. Document column meanings and constraints

**Deliverables:**
- [db/migrations/001_forgot_password_schema.sql](file:///path/to/001_forgot_password_schema.sql)
- [db/rollback/001_forgot_password_schema.sql](file:///path/to/001_forgot_password_schema.sql)

---

### Task 1.2: Create Model Classes (2 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] `ResetToken.java` class with getters, setters, isExpired(), isUsed()
- [ ] `OTPToken.java` class with getters, setters, isExpired(), isUsed()
- [ ] `AuditLog.java` class with all fields (user_id, action_type, ip_address, timestamp)
- [ ] All models have toString() and equals() methods
- [ ] Models follow JavaBean conventions

**Code Structure:**
```java
public class ResetToken {
  private int tokenId;
  private int userId;
  private String tokenHash;
  private LocalDateTime createdAt;
  private LocalDateTime expiresAt;
  private LocalDateTime usedAt;
  private String channel; // EMAIL, SMS
  private String ipAddress;
  private String userAgent;
  
  public boolean isExpired() { /* check expiresAt */ }
  public boolean isUsed() { /* check usedAt != null */ }
}
```

**Deliverables:**
- src/main/java/com/apartment/model/ResetToken.java
- src/main/java/com/apartment/model/OTPToken.java
- src/main/java/com/apartment/model/AuditLog.java

---

### Task 1.3: Create Utility Classes (3 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] `TokenGenerator.java` generates 32-byte random hex tokens
- [ ] `PasswordValidator.java` validates password policy (8+ chars, mixed case, number, special)
- [ ] `RateLimiter.java` implements sliding window rate limiting
- [ ] `ErrorCode.java` enum with all error codes (RESET_TOKEN_EXPIRED, PASSWORD_WEAK, etc.)
- [ ] All utilities have unit tests (at least 3 test cases each)
- [ ] No hardcoded values; use constants

**Code Samples:**

**TokenGenerator.java**
```java
public class TokenGenerator {
  public static String generateToken() {
    // 32 bytes = 256 bits, hex encoded = 64 chars
    SecureRandom random = new SecureRandom();
    byte[] bytes = new byte[32];
    random.nextBytes(bytes);
    return bytesToHex(bytes);
  }
  
  public static String hashToken(String token) {
    return BCrypt.hashpw(token, BCrypt.gensalt(12));
  }
  
  public static boolean verifyToken(String token, String hash) {
    return BCrypt.checkpw(token, hash);
  }
}
```

**PasswordValidator.java**
```java
public class PasswordValidator {
  private static final String PASSWORD_POLICY = 
    "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[@$!%*?&]).{8,}$";
  
  public static ValidationResult validate(String password) {
    if (!password.matches(PASSWORD_POLICY)) {
      return ValidationResult.WEAK("Password must be 8+ chars with uppercase, lowercase, number, special char");
    }
    return ValidationResult.OK();
  }
}
```

**RateLimiter.java**
```java
public class RateLimiter {
  // Sliding window: max 5 requests per 15 minutes per IP
  private static final int MAX_REQUESTS = 5;
  private static final long WINDOW_MINUTES = 15;
  
  public boolean isLimited(String ipAddress) {
    // Check cache (Redis or ConcurrentHashMap)
    // If count > MAX_REQUESTS within WINDOW_MINUTES, return true
  }
  
  public void recordRequest(String ipAddress) {
    // Add request to cache with timestamp
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/util/TokenGenerator.java + unit tests
- src/main/java/com/apartment/util/PasswordValidator.java + unit tests
- src/main/java/com/apartment/util/RateLimiter.java + unit tests
- src/main/java/com/apartment/constant/ErrorCode.java

---

## Phase 2: Data Access Layer (6 hours) — DAOs

### Task 2.1: Create ResetTokenDAO (2 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] `insert()` method saves reset token with token_hash, expires_at
- [ ] `findByTokenHash()` retrieves token by hash
- [ ] `markAsUsed()` updates used_at timestamp
- [ ] `deleteExpired()` removes tokens older than expires_at
- [ ] All methods use prepared statements (no SQL injection)
- [ ] All methods have error handling and logging

**Methods:**
```java
public class ResetTokenDAO {
  public void insert(ResetToken token) throws SQLException { }
  public ResetToken findByTokenHash(String tokenHash) throws SQLException { }
  public void markAsUsed(int tokenId) throws SQLException { }
  public void deleteExpired() throws SQLException { }
  public int getTokenCountByUser(int userId, LocalDateTime since) throws SQLException { }
}
```

**Deliverables:**
- src/main/java/com/apartment/dao/ResetTokenDAO.java

---

### Task 2.2: Create OTPTokenDAO (2 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] `insert()` method saves OTP with otp_hash, expires_at
- [ ] `findByOTPHash()` retrieves token by hash
- [ ] `markAsUsed()` updates used_at timestamp
- [ ] `deleteExpired()` removes old OTPs
- [ ] `getResendCount()` counts resends in last 24 hours

**Methods:** Same pattern as ResetTokenDAO

**Deliverables:**
- src/main/java/com/apartment/dao/OTPTokenDAO.java

---

### Task 2.3: Create AuditLogDAO & Modify UserDAO (2 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] `AuditLogDAO.insert()` logs all forgot/reset password actions
- [ ] `UserDAO.updatePassword()` updates password_hash, password_changed_at, force_logout_at
- [ ] `UserDAO.findByEmailOrPhone()` finds user by email or phone
- [ ] `SessionDAO.invalidateUserSessions()` marks all sessions for user as expired
- [ ] All methods use transactions for consistency

**Deliverables:**
- src/main/java/com/apartment/dao/AuditLogDAO.java
- src/main/java/com/apartment/dao/UserDAO.java (modified)
- src/main/java/com/apartment/dao/SessionDAO.java

---

## Phase 3: Business Logic (8 hours) — Services

### Task 3.1: Create ForgotPasswordService (3 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] `validateInput()` checks email/phone format
- [ ] `checkRateLimit()` prevents > 5 requests per 15 min
- [ ] `findUserByEmailOrPhone()` queries user (prevents account enumeration)
- [ ] `generateAndSaveToken()` creates token, hashes it, saves to DB
- [ ] `sendResetInstructions()` calls ProviderService
- [ ] `recordAuditLog()` logs all actions
- [ ] All methods return structured response (success/error with code)

**Code Structure:**
```java
public class ForgotPasswordService {
  public ForgotPasswordResponse handleRequest(String emailOrPhone, String channel, String ipAddress) {
    // 1. Validate input format
    // 2. Check rate limit
    // 3. Try to find user (returns null if not found, that's OK)
    // 4. If user found: generate token, save to DB
    // 5. Send email/SMS with reset link/OTP
    // 6. Log action
    // 7. Return generic success response (always same for enumeration prevention)
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/service/ForgotPasswordService.java

---

### Task 3.2: Create ResetPasswordService (3 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] `validateToken()` checks token existence, expiry, usage
- [ ] `validatePassword()` enforces password policy
- [ ] `updatePassword()` hashes new password, sets password_changed_at, force_logout_at
- [ ] `invalidateOldSessions()` calls SessionDAO to mark old sessions
- [ ] `sendSecurityNotification()` emails user about password change
- [ ] All methods return structured response
- [ ] Transaction handling for password update + session invalidation

**Code Structure:**
```java
public class ResetPasswordService {
  public ResetPasswordResponse handleReset(String token, String newPassword, String ipAddress) {
    // 1. Validate token (exists, not expired, not used)
    // 2. Validate password (meets policy)
    // 3. Find user from token
    // 4. In transaction:
    //    a. Update user password_hash, password_changed_at, force_logout_at
    //    b. Mark token as used
    //    c. Invalidate all old sessions for user
    // 5. Send security notification
    // 6. Log action
    // 7. Return success response
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/service/ResetPasswordService.java

---

### Task 3.3: Create ProviderService (Email/SMS) (2 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] `sendEmail()` method using SendGrid/AWS SES (with timeout, retry)
- [ ] `sendSMS()` method using Twilio/AWS SNS (with timeout, retry)
- [ ] Fallback logic: if SMS fails, try email
- [ ] Template rendering for email body (reset link, token)
- [ ] Error handling with provider-specific exceptions

**Code Structure:**
```java
public class ProviderService {
  public SendResult sendResetEmail(String email, String resetToken, String channel) {
    String resetLink = "https://app.com/reset-password?token=" + resetToken;
    String emailBody = renderTemplate("reset-email.html", resetLink);
    try {
      return emailProvider.send(email, emailBody, 5000); // 5s timeout
    } catch (Exception e) {
      logger.error("Email send failed", e);
      return SendResult.FAILED(e.getMessage());
    }
  }
  
  public SendResult sendOTP(String phoneOrEmail, String otp, String channel) {
    if ("SMS".equals(channel)) {
      try {
        return smsProvider.send(phoneOrEmail, "Your OTP: " + otp, 5000);
      } catch (Exception e) {
        logger.warn("SMS failed, fallback to email");
        return sendOTPEmail(phoneOrEmail, otp);
      }
    } else {
      return sendOTPEmail(phoneOrEmail, otp);
    }
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/service/ProviderService.java

---

## Phase 4: Servlet Layer (8 hours) — Request Handlers

### Task 4.1: Create ForgotPasswordServlet (2.5 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] GET handler renders forgot-password.jsp form
- [ ] POST handler:
  - [ ] Validates request parameters (email_or_phone, channel)
  - [ ] Calls ForgotPasswordService.handleRequest()
  - [ ] On success: forwards to forgot-password-result.jsp
  - [ ] On error: sets request attributes (error_code, message), forwards to forgot-password.jsp
  - [ ] Rate limit error returns 429 status code
- [ ] CSRF token validation on POST
- [ ] Request/response logging

**Code Skeleton:**
```java
@WebServlet("/forgot-password")
public class ForgotPasswordServlet extends HttpServlet {
  private ForgotPasswordService forgotService;
  
  protected void doGet(HttpServletRequest req, HttpServletResponse res) 
      throws ServletException, IOException {
    req.getRequestDispatcher("/WEB-INF/views/auth/forgot-password.jsp")
        .forward(req, res);
  }
  
  protected void doPost(HttpServletRequest req, HttpServletResponse res)
      throws ServletException, IOException {
    String emailOrPhone = req.getParameter("email_or_phone");
    String channel = req.getParameter("channel"); // or default
    String ipAddress = getClientIP(req);
    
    ForgotPasswordResponse response = forgotService.handleRequest(
        emailOrPhone, channel, ipAddress);
    
    if (response.isSuccess()) {
      req.getRequestDispatcher("/WEB-INF/views/auth/forgot-password-result.jsp")
          .forward(req, res);
    } else {
      req.setAttribute("error_code", response.getErrorCode());
      req.setAttribute("message", response.getMessage());
      if ("RESET_RATE_LIMIT".equals(response.getErrorCode())) {
        res.setStatus(429); // Too Many Requests
      }
      req.getRequestDispatcher("/WEB-INF/views/auth/forgot-password.jsp")
          .forward(req, res);
    }
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/servlet/ForgotPasswordServlet.java

---

### Task 4.2: Create ResetPasswordServlet (2.5 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] GET handler validates token in URL parameter, pre-fills form if valid
- [ ] GET handler shows error page if token invalid/expired
- [ ] POST handler:
  - [ ] Validates token, new password, confirm password
  - [ ] Calls ResetPasswordService.handleReset()
  - [ ] On success: shows success page, redirects to login
  - [ ] On error: sets request attributes, forwards to reset-password.jsp
- [ ] CSRF token validation
- [ ] Logs all attempts (success and failure)

**Code Skeleton:**
```java
@WebServlet("/reset-password")
public class ResetPasswordServlet extends HttpServlet {
  private ResetPasswordService resetService;
  
  protected void doGet(HttpServletRequest req, HttpServletResponse res) 
      throws ServletException, IOException {
    String token = req.getParameter("token");
    if (token == null || token.isEmpty()) {
      res.sendError(400, "Token is missing");
      return;
    }
    
    // Validate token (check if exists and not expired)
    ResetToken rt = resetService.validateToken(token);
    if (rt == null) {
      req.setAttribute("error_code", "RESET_TOKEN_INVALID");
      req.getRequestDispatcher("/WEB-INF/views/auth/reset-password-error.jsp")
          .forward(req, res);
      return;
    }
    
    if (rt.isExpired()) {
      req.setAttribute("error_code", "RESET_TOKEN_EXPIRED");
      req.setAttribute("email_or_phone", rt.getUser().getEmail());
      req.getRequestDispatcher("/WEB-INF/views/auth/reset-password-expired.jsp")
          .forward(req, res);
      return;
    }
    
    // Show form with token pre-filled
    req.setAttribute("token", token);
    req.getRequestDispatcher("/WEB-INF/views/auth/reset-password.jsp")
        .forward(req, res);
  }
  
  protected void doPost(HttpServletRequest req, HttpServletResponse res)
      throws ServletException, IOException {
    String token = req.getParameter("token");
    String newPassword = req.getParameter("new_password");
    String confirmPassword = req.getParameter("confirm_password");
    String ipAddress = getClientIP(req);
    
    ResetPasswordResponse response = resetService.handleReset(
        token, newPassword, confirmPassword, ipAddress);
    
    if (response.isSuccess()) {
      // Invalidate all sessions for this user
      // Redirect to success page then login
      req.getRequestDispatcher("/WEB-INF/views/auth/reset-password-success.jsp")
          .forward(req, res);
    } else {
      // Show error and form again
      req.setAttribute("token", token);
      req.setAttribute("error_code", response.getErrorCode());
      req.setAttribute("message", response.getMessage());
      req.getRequestDispatcher("/WEB-INF/views/auth/reset-password.jsp")
          .forward(req, res);
    }
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/servlet/ResetPasswordServlet.java

---

### Task 4.3: Create ResendOTPServlet & Filters (3 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] ResendOTPServlet POST handler
- [ ] Check resend cooldown (60 seconds)
- [ ] Check resend limit (3 per day)
- [ ] Generate new token, revoke old one
- [ ] Send via new channel or same channel
- [ ] SessionInvalidationFilter checks force_logout_at on every request
- [ ] If force_logout_at > session_created_at, invalidate session

**Code Skeleton:**
```java
@WebServlet("/resend-otp")
public class ResendOTPServlet extends HttpServlet {
  protected void doPost(HttpServletRequest req, HttpServletResponse res)
      throws ServletException, IOException {
    String emailOrPhone = req.getParameter("email_or_phone");
    String channel = req.getParameter("channel");
    
    // Check cooldown: if last resend < 60 seconds ago, reject
    // Check daily limit: if resend count today >= 3, reject
    // Otherwise: generate new token, revoke old one, send
  }
}

@WebFilter("/*")
public class SessionInvalidationFilter implements Filter {
  public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
      throws IOException, ServletException {
    HttpServletRequest httpReq = (HttpServletRequest) req;
    HttpSession session = httpReq.getSession(false);
    
    if (session != null) {
      User user = (User) session.getAttribute("user");
      if (user != null) {
        // Check if force_logout_at > session_created_at
        if (userDAO.shouldForceLogout(user.getId(), session.getCreationTime())) {
          session.invalidate();
          httpRes.sendRedirect("/login");
          return;
        }
      }
    }
    
    chain.doFilter(req, res);
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/servlet/ResendOTPServlet.java
- src/main/java/com/apartment/filter/SessionInvalidationFilter.java

---

## Phase 5: Frontend (8 hours) — JSP Pages & UI

### Task 5.1: Create Forgot Password JSP Pages (3 hours)
**Assignee:** Frontend Developer  
**Acceptance Criteria:**
- [ ] `forgot-password.jsp`: Form with email/phone input, channel selector (Email/SMS)
- [ ] Form validation (HTML5 + client-side)
- [ ] Submit button, loading state
- [ ] `forgot-password-result.jsp`: Generic success message with timer (redirect to login after 3s)
- [ ] Use Bootstrap 5 alerts, forms, responsive layout
- [ ] CSRF token in form (hidden input)
- [ ] Accessible (labels, ARIA attributes)

**forgot-password.jsp Structure:**
```html
<%@ page contentType="text/html" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<div class="container mt-5">
  <h2>Reset Password</h2>
  
  <c:if test="${not empty error_code}">
    <div class="alert alert-danger alert-dismissible fade show">
      ${message}
      <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
  </c:if>
  
  <form method="POST" action="/forgot-password">
    <input type="hidden" name="csrf_token" value="${sessionScope.csrf_token}" />
    
    <div class="mb-3">
      <label for="email_or_phone">Email or Phone Number</label>
      <input type="text" class="form-control" id="email_or_phone" 
             name="email_or_phone" placeholder="user@example.com or +1234567890" required>
    </div>
    
    <div class="mb-3">
      <label for="channel">Preferred Channel</label>
      <select class="form-select" id="channel" name="channel">
        <option value="EMAIL">Email</option>
        <option value="SMS">SMS</option>
      </select>
    </div>
    
    <button type="submit" class="btn btn-primary">Send Reset Link</button>
  </form>
</div>
```

**forgot-password-result.jsp:**
```html
<div class="alert alert-info">
  If an account with that email/phone exists, reset instructions have been sent.
  Redirecting to login in 3 seconds...
</div>
<script>
  setTimeout(() => window.location.href = '/login', 3000);
</script>
```

**Deliverables:**
- /WEB-INF/views/auth/forgot-password.jsp
- /WEB-INF/views/auth/forgot-password-result.jsp

---

### Task 5.2: Create Reset Password JSP Pages (2.5 hours)
**Assignee:** Frontend Developer  
**Acceptance Criteria:**
- [ ] `reset-password.jsp`: Form with token (hidden), new password, confirm password
- [ ] Password strength meter (visual feedback on policy compliance)
- [ ] Client-side validation (passwords match, policy compliance)
- [ ] Submit button with loading state
- [ ] `reset-password-success.jsp`: Success message, redirect link to login
- [ ] `reset-password-expired.jsp`: Token expired message, resend link
- [ ] Bootstrap 5, responsive, accessible

**reset-password.jsp Structure:**
```html
<form method="POST" action="/reset-password">
  <input type="hidden" name="csrf_token" value="${sessionScope.csrf_token}" />
  <input type="hidden" name="token" value="${param.token}" />
  
  <div class="mb-3">
    <label for="new_password">New Password</label>
    <input type="password" class="form-control" id="new_password" 
           name="new_password" required 
           oninput="checkPasswordStrength(this.value)">
    <small class="form-text text-muted">
      Must contain 8+ characters, uppercase, lowercase, number, special character
    </small>
    <div id="password_strength" class="mt-2"></div>
  </div>
  
  <div class="mb-3">
    <label for="confirm_password">Confirm Password</label>
    <input type="password" class="form-control" id="confirm_password" 
           name="confirm_password" required>
  </div>
  
  <button type="submit" class="btn btn-primary">Reset Password</button>
</form>
```

**Deliverables:**
- /WEB-INF/views/auth/reset-password.jsp
- /WEB-INF/views/auth/reset-password-success.jsp
- /WEB-INF/views/auth/reset-password-expired.jsp
- /WEB-INF/views/auth/reset-password-error.jsp

---

### Task 5.3: Create AJAX Components (2.5 hours)
**Assignee:** Frontend Developer  
**Acceptance Criteria:**
- [ ] JavaScript utility for AJAX POST to resend OTP
- [ ] Cooldown timer (60 seconds before resend enabled)
- [ ] Loading state on button
- [ ] Error/success toast notifications
- [ ] Client-side validation before submit

**Code Structure:**
```javascript
// forgot-password.js
function handleResend() {
  const emailOrPhone = document.getElementById('email_or_phone').value;
  const channel = document.getElementById('channel').value;
  
  fetch('/resend-otp', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: `email_or_phone=${emailOrPhone}&channel=${channel}`
  })
  .then(res => res.json())
  .then(data => {
    if (data.success) {
      showToast('OTP resent successfully', 'success');
      startCooldown(60);
    } else {
      showToast(data.message, 'error');
    }
  });
}

function startCooldown(seconds) {
  let remaining = seconds;
  const btn = document.getElementById('resend_btn');
  btn.disabled = true;
  const interval = setInterval(() => {
    btn.textContent = `Resend in ${remaining}s`;
    remaining--;
    if (remaining < 0) {
      clearInterval(interval);
      btn.disabled = false;
      btn.textContent = 'Resend OTP';
    }
  }, 1000);
}
```

**Deliverables:**
- /WEB-INF/js/forgot-password.js
- /WEB-INF/js/reset-password.js
- /WEB-INF/css/auth-pages.css

---

## Phase 6: External Integration (6 hours) — Email/SMS Providers

### Task 6.1: Email Provider Integration (2 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] SendGrid or AWS SES integration configured
- [ ] Template rendering (HTML email with reset link)
- [ ] Retry logic (exponential backoff, max 3 retries)
- [ ] Timeout (5 seconds per request)
- [ ] Error logging and monitoring alerts
- [ ] Configuration externalized (env vars or config file)

**Code:**
```java
public class EmailProvider {
  private final SendGridClient client; // or SES client
  
  public SendResult send(String to, String subject, String htmlBody, long timeoutMs) {
    try {
      Mail mail = new Mail(
          new Email("noreply@apartment.com", "Apartment Management"),
          subject,
          new Email(to),
          new Content("text/html", htmlBody)
      );
      
      Request request = new Request();
      request.setMethod(Method.POST);
      request.setEndpoint("mail/send");
      request.setBody(mail.build());
      
      Response response = client.api(request);
      return SendResult.SUCCESS();
    } catch (IOException e) {
      logger.error("Email send failed", e);
      return SendResult.FAILED(e.getMessage());
    }
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/provider/EmailProvider.java
- src/main/resources/email-templates/reset-password.html

---

### Task 6.2: SMS Provider Integration (2 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] Twilio or AWS SNS integration configured
- [ ] SMS template (short OTP message)
- [ ] Retry logic (max 2 retries)
- [ ] Timeout (5 seconds)
- [ ] Fallback to email if SMS fails
- [ ] Configuration externalized

**Code:**
```java
public class SMSProvider {
  private final TwilioClient client; // or SNS client
  
  public SendResult send(String phoneNumber, String message, long timeoutMs) {
    try {
      Message sms = Message.creator(
          new PhoneNumber("+1" + phoneNumber),  // To number
          new PhoneNumber(Config.get("twilio.from.phone")),  // From number
          message
      ).create();
      
      return SendResult.SUCCESS();
    } catch (Exception e) {
      logger.error("SMS send failed for: " + phoneNumber, e);
      return SendResult.FAILED(e.getMessage());
    }
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/provider/SMSProvider.java

---

### Task 6.3: Notification Service (2 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] NotificationService sends security alerts after password reset
- [ ] Sends "Password Changed" email to user
- [ ] Includes "Don't recognize this activity?" link
- [ ] Uses templates for consistency
- [ ] Handles failures gracefully (log, don't block reset flow)

**Code:**
```java
public class NotificationService {
  public void sendPasswordChangedNotification(User user, String ipAddress) {
    String subject = "Password Changed";
    String templateContent = renderTemplate("password-changed.html", 
        new HashMap<String, String>() {{
          put("user_name", user.getFullName());
          put("timestamp", LocalDateTime.now().toString());
          put("ip_address", ipAddress);
          put("device", getDeviceInfo(ipAddress));
        }});
    
    emailProvider.send(user.getEmail(), subject, templateContent, 5000);
  }
}
```

**Deliverables:**
- src/main/java/com/apartment/service/NotificationService.java
- src/main/resources/email-templates/password-changed.html

---

## Phase 7: Security & Testing (10 hours) — Hardening & QA

### Task 7.1: Audit Logging & Monitoring (2 hours)
**Assignee:** Backend Developer  
**Acceptance Criteria:**
- [ ] All forgot/reset password actions logged to audit_logs table
- [ ] Includes: user_id (if known), action_type, ip_address, user_agent, timestamp, details (JSON)
- [ ] Never logs passwords, tokens, or OTPs (only hashes)
- [ ] Structured logging (JSON format for analysis)
- [ ] Log aggregation configured (ELK, Splunk, CloudWatch)
- [ ] Alerts for suspicious patterns (10+ resets/hour, repeated token failures)

**Audit Log Actions:**
- `FP_REQUEST` - User initiates forgot password
- `FP_TOKEN_SENT_EMAIL` - Reset link sent via email
- `FP_TOKEN_SENT_SMS` - OTP sent via SMS
- `FP_RATE_LIMIT` - Rate limit exceeded
- `RP_SUCCESS` - Password reset successful
- `RP_TOKEN_EXPIRED` - Token validation failed (expired)
- `RP_TOKEN_INVALID` - Token validation failed (invalid/used)
- `RP_PASSWORD_WEAK` - Password validation failed
- `FALLBACK_SMS_TO_EMAIL` - SMS failed, email fallback used

**Deliverables:**
- src/main/java/com/apartment/aspect/AuditLoggingAspect.java (or Filter)

---

### Task 7.2: Unit Tests (3 hours)
**Assignee:** QA / Backend Developer  
**Acceptance Criteria:**
- [ ] TokenGenerator: test token generation, hashing, verification
- [ ] PasswordValidator: test weak/strong passwords, edge cases
- [ ] RateLimiter: test sliding window, limits
- [ ] ForgotPasswordService: test happy path, rate limit, user not found
- [ ] ResetPasswordService: test token expiry, password mismatch, success
- [ ] At least 50 test cases total, 80%+ code coverage

**Test Examples:**
```java
public class PasswordValidatorTest {
  @Test
  public void testValidPasswordAccepted() {
    ValidationResult result = PasswordValidator.validate("MyPassword123!");
    assertTrue(result.isValid());
  }
  
  @Test
  public void testWeakPasswordRejected() {
    ValidationResult result = PasswordValidator.validate("weak");
    assertFalse(result.isValid());
  }
  
  @Test
  public void testMissingSpecialCharRejected() {
    ValidationResult result = PasswordValidator.validate("MyPassword123");
    assertFalse(result.isValid());
  }
}
```

**Deliverables:**
- src/test/java/com/apartment/util/TokenGeneratorTest.java
- src/test/java/com/apartment/util/PasswordValidatorTest.java
- src/test/java/com/apartment/util/RateLimiterTest.java
- src/test/java/com/apartment/service/ForgotPasswordServiceTest.java
- src/test/java/com/apartment/service/ResetPasswordServiceTest.java

---

### Task 7.3: Integration Tests (3 hours)
**Assignee:** QA / Backend Developer  
**Acceptance Criteria:**
- [ ] Test full flow: forgot password → email received → reset password → login
- [ ] Test session invalidation after reset
- [ ] Test rate limiting (5 requests, then blocked)
- [ ] Test token expiry (set clock forward)
- [ ] Test account enumeration (same response for existing/non-existing)
- [ ] Test fallback (SMS fail → email)
- [ ] At least 15 integration test cases

**Test Scenarios:**
```java
public class ForgotPasswordIntegrationTest extends BaseIntegrationTest {
  @Test
  public void testCompleteFlow() throws Exception {
    // 1. POST /forgot-password
    mockMvc.perform(post("/forgot-password")
        .param("email_or_phone", "user@test.com"))
        .andExpect(status().is3xxRedirection());
    
    // 2. Verify email sent (mock provider)
    verify(emailProvider).send(eq("user@test.com"), contains("reset"));
    
    // 3. Extract token from email
    String token = capturedEmail.extractToken();
    
    // 4. GET /reset-password?token=xxx
    mockMvc.perform(get("/reset-password").param("token", token))
        .andExpect(status().isOk());
    
    // 5. POST /reset-password
    mockMvc.perform(post("/reset-password")
        .param("token", token)
        .param("new_password", "NewPass123!")
        .param("confirm_password", "NewPass123!"))
        .andExpect(status().isOk());
    
    // 6. Verify password changed
    User user = userDAO.findByEmail("user@test.com");
    assertTrue(bcrypt.checkpw("NewPass123!", user.getPasswordHash()));
    
    // 7. Verify old session invalidated
    assertEquals(1, invalidatedSessions.size());
  }
}
```

**Deliverables:**
- src/test/java/com/apartment/integration/ForgotPasswordFlowTest.java
- src/test/java/com/apartment/integration/ResetPasswordFlowTest.java
- src/test/java/com/apartment/integration/SessionInvalidationTest.java

---

### Task 7.4: Security Testing (2 hours)
**Assignee:** Backend Developer / Security Tester  
**Acceptance Criteria:**
- [ ] Test CSRF protection (missing token rejected)
- [ ] Test SQL injection (special chars in email input)
- [ ] Test XSS prevention (malicious script in error message doesn't execute)
- [ ] Test account enumeration (same response for valid/invalid email)
- [ ] Test token reuse (second attempt fails)
- [ ] Test token brute force (timing attack resistant)

**Security Test Cases:**
```java
@Test
public void testCSRFProtection() throws Exception {
  mockMvc.perform(post("/forgot-password")
      .param("email_or_phone", "test@test.com")
      // No csrf_token parameter
      )
      .andExpect(status().is(403)); // Forbidden
}

@Test
public void testSQLInjectionPrevention() throws Exception {
  mockMvc.perform(post("/forgot-password")
      .param("email_or_phone", "' OR '1'='1"))
      .andExpect(status().isOk()); // Generic response, no error
}

@Test
public void testAccountEnumeration() throws Exception {
  MvcResult result1 = mockMvc.perform(post("/forgot-password")
      .param("email_or_phone", "existing@test.com"))
      .andReturn();
  
  MvcResult result2 = mockMvc.perform(post("/forgot-password")
      .param("email_or_phone", "nonexisting@test.com"))
      .andReturn();
  
  // Response should be identical
  assertEquals(result1.getResponse().getContentAsString(),
      result2.getResponse().getContentAsString());
}

@Test
public void testTokenReuse() throws Exception {
  // 1. Get token
  String token = getResetToken("user@test.com");
  
  // 2. Reset password successfully
  resetPassword(token, "NewPass123!");
  
  // 3. Try reuse same token
  MvcResult result = mockMvc.perform(post("/reset-password")
      .param("token", token)
      .param("new_password", "AnotherPass123!"))
      .andReturn();
  
  // Should fail
  assertTrue(result.getResponse().getContentAsString()
      .contains("RESET_TOKEN_USED"));
}
```

**Deliverables:**
- src/test/java/com/apartment/security/SecurityTest.java

---

## Phase 8: Deployment & Documentation (4 hours)

### Task 8.1: Database Migration & Deployment (1 hour)
**Assignee:** DBA / Backend Lead  
**Acceptance Criteria:**
- [ ] Migration script tested on staging
- [ ] Rollback script tested
- [ ] Backup taken before migration
- [ ] Migration runs within maintenance window
- [ ] Zero-downtime deployment strategy documented
- [ ] Validation queries run post-migration

**Deliverables:**
- db/migrations/001_forgot_password_schema.sql
- db/rollback/001_forgot_password_schema.sql
- DEPLOYMENT.md

---

### Task 8.2: Configuration & Environment Setup (1 hour)
**Assignee:** DevOps / Backend Lead  
**Acceptance Criteria:**
- [ ] Email provider credentials configured (SendGrid API key)
- [ ] SMS provider credentials configured (Twilio API key)
- [ ] Database connection pool settings (10 connections, 10s timeout)
- [ ] Rate limiter cache configured (Redis or in-memory)
- [ ] Audit log settings (retention, aggregation)
- [ ] Environment-specific configs (dev, staging, prod)

**Configuration Files:**
- application.properties (or environment variables)
- application-dev.properties
- application-prod.properties

**Deliverables:**
- config/application.properties.example
- config/application-prod.properties.example
- CONFIGURATION.md

---

### Task 8.3: Documentation (1.5 hours)
**Assignee:** Tech Lead / Technical Writer  
**Acceptance Criteria:**
- [ ] User guide: How to reset password (step-by-step with screenshots)
- [ ] Admin guide: How to manually reset user password (super-admin feature)
- [ ] API documentation: All endpoints, request/response examples
- [ ] Architecture diagram: Component interactions
- [ ] Deployment guide: How to deploy to production
- [ ] Troubleshooting guide: Common issues and solutions

**Deliverables:**
- docs/USER_GUIDE.md
- docs/ADMIN_GUIDE.md
- docs/API_DOCUMENTATION.md
- docs/ARCHITECTURE.md
- docs/DEPLOYMENT.md
- docs/TROUBLESHOOTING.md

---

### Task 8.4: Post-Launch Monitoring (1.5 hours)
**Assignee:** DevOps / Backend Lead  
**Acceptance Criteria:**
- [ ] Monitoring dashboard created (reset counts, error rates, response times)
- [ ] Alerts configured (rate limit violations, email failures, token expiry issues)
- [ ] Log aggregation running (ELK, Splunk, CloudWatch)
- [ ] Metrics collected (success rate, average response time, error breakdown)
- [ ] Health check endpoint created
- [ ] Run book documented

**Deliverables:**
- MONITORING.md
- RUN_BOOK.md

---

## Summary

| Phase | Duration | Assignee(s) | Status |
|-------|----------|-------------|--------|
| 1. Foundation | 8 hrs | Backend Dev | Not Started |
| 2. Data Access | 6 hrs | Backend Dev | Not Started |
| 3. Business Logic | 8 hrs | Backend Dev | Not Started |
| 4. Servlet Layer | 8 hrs | Backend Dev | Not Started |
| 5. Frontend | 8 hrs | Frontend Dev | Not Started |
| 6. Integration | 6 hrs | Backend Dev | Not Started |
| 7. Security & Testing | 10 hrs | QA + Backend | Not Started |
| 8. Deployment & Docs | 4 hrs | Tech Lead + DevOps | Not Started |
| **TOTAL** | **58 hours (~7-8 days)** | **Team** | **Not Started** |

---

## Risk Mitigations

| Risk | Mitigation |
|------|-----------|
| **Database schema migration failure** | Test on staging first, backup before migration, rollback script ready |
| **Email/SMS provider outage** | Implement fallback, queue failed notifications, retry with exponential backoff |
| **High volume of reset requests** | Rate limiting, distributed cache, database connection pool management |
| **Session invalidation delay** | Use SessionInvalidationFilter on every request, schedule cleanup job every 5 min |
| **Token collision** | Use 32-byte random (256-bit entropy), negligible probability |
| **Weak password bypass** | Enforce strict regex, client + server validation, regular password audits |

