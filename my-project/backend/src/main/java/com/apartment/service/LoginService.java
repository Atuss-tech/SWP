package com.apartment.service;

import com.apartment.dao.UserDAO;
import com.apartment.dto.LoginRequest;
import com.apartment.dto.LoginResponse;
import com.apartment.dto.SessionUserDTO;
import com.apartment.entity.User;
import com.apartment.exception.AuthenticationException;
import com.apartment.util.PasswordUtil;
import java.time.LocalDateTime;
import java.util.logging.Logger;

/**
 * LoginService - Authentication and login business logic
 */
public class LoginService {
    private static final Logger logger = Logger.getLogger(LoginService.class.getName());
    private static final int MAX_FAILED_ATTEMPTS = 5;
    private static final int LOCKOUT_DURATION_MINUTES = 15;
    
    private UserDAO userDAO;

    public LoginService() {
        this.userDAO = new UserDAO();
    }

    /**
     * Authenticate user with email/phone and password
     */
    public LoginResponse authenticate(LoginRequest request, String clientIp) throws AuthenticationException {
        // Validate input
        if (request == null || !request.isValid()) {
            throw new AuthenticationException("Invalid login credentials");
        }

        // Find user by email or phone
        User user = findUserByIdentifier(request.getIdentifier());
        
        if (user == null) {
            // Generic error to prevent account enumeration
            throw new AuthenticationException("Email/phone or password is incorrect");
        }

        // Check if account is locked
        if (user.isAccountLocked()) {
            throw new AuthenticationException("Account is locked. Please try again later");
        }

        // Check if account is active
        if (!"ACTIVE".equals(user.getStatus())) {
            throw new AuthenticationException("Account is inactive");
        }

        // Verify password
        String passwordInput = request.getPassword();
        String passwordHash = user.getPasswordHash();
        
        logger.info("🔐 Password Verification Debug:");
        logger.info("   Email: " + user.getEmail());
        logger.info("   Password Input Length: " + (passwordInput != null ? passwordInput.length() : "NULL"));
        logger.info("   Password Hash: " + (passwordHash != null ? passwordHash.substring(0, Math.min(20, passwordHash.length())) + "..." : "NULL"));
        logger.info("   Hash Length: " + (passwordHash != null ? passwordHash.length() : "NULL"));
        
        boolean passwordMatches = PasswordUtil.verifyPassword(passwordInput, passwordHash);
        logger.info("   Verification Result: " + passwordMatches);
        
        if (!passwordMatches) {
            handleFailedLogin(user);
            throw new AuthenticationException("Email/phone or password is incorrect");
        }

        // Record successful login
        try {
            userDAO.recordLoginSuccess(user.getId(), clientIp);
        } catch (Exception e) {
            logger.warning("Failed to record login success: " + e.getMessage());
        }

        // Check if user requires 2FA
        if ("ADMIN".equals(user.getRole()) && user.isTwoFactorEnabled()) {
            return LoginResponse.requiresTwoFA(user.getRole());
        }

        // Return successful login response
        SessionUserDTO sessionUser = new SessionUserDTO(
            user.getId(),
            user.getEmail(),
            user.getFullName(),
            user.getRole()
        );

        String dashboardUrl = getDashboardUrlByRole(user.getRole());
        return LoginResponse.success(sessionUser, user.getRole(), dashboardUrl, null);
    }

    /**
     * Find user by email or phone
     */
    private User findUserByIdentifier(String identifier) throws AuthenticationException {
        try {
            // Try email first
            if (identifier.contains("@")) {
                User user = userDAO.findByEmail(identifier);
                if (user != null) {
                    return user;
                }
            }
            
            // Try phone
            User user = userDAO.findByPhone(identifier);
            return user;
        } catch (Exception e) {
            logger.warning("Error finding user: " + e.getMessage());
            return null;
        }
    }

    /**
     * Handle failed login attempt
     */
    private void handleFailedLogin(User user) {
        try {
            int attempts = user.getFailedLoginAttempts() + 1;
            userDAO.updateFailedLoginAttempts(user.getId(), attempts);

            if (attempts >= MAX_FAILED_ATTEMPTS) {
                LocalDateTime lockUntil = LocalDateTime.now().plusMinutes(LOCKOUT_DURATION_MINUTES);
                userDAO.lockAccount(user.getId(), lockUntil);
                logger.info("Account locked for user: " + user.getEmail());
            }
        } catch (Exception e) {
            logger.warning("Error updating failed login attempts: " + e.getMessage());
        }
    }

    /**
     * Get dashboard URL based on user role
     */
    public String getDashboardUrlByRole(String role) {
        switch (role) {
            case "ADMIN":
                return "/admin/dashboard.jsp";
            case "MANAGEMENT":
                return "/management/dashboard";
            case "FINANCE":
                return "/finance/dashboard";
            case "TECHNICIAN":
                return "/technician/dashboard";
            case "GUARD":
                return "/guard/dashboard";
            case "RESIDENT":
                return "/resident/dashboard";
            default:
                return "/dashboard";
        }
    }
}
