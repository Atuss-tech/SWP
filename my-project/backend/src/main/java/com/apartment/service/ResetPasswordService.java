package com.apartment.service;

import com.apartment.dao.AuditLogDAO;
import com.apartment.dao.ResetTokenDAO;
import com.apartment.dao.UserDAO;
import com.apartment.dto.PasswordResetResult;
import com.apartment.entity.ResetToken;
import com.apartment.entity.User;
import com.apartment.util.PasswordUtil;
import com.apartment.util.RateLimiter;
import com.apartment.util.TokenUtil;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.logging.Logger;

public class ResetPasswordService {
    private static final Logger logger = Logger.getLogger(ResetPasswordService.class.getName());
    private static final RateLimiter RATE_LIMITER = new RateLimiter(10, Duration.ofMinutes(15));
    private final ResetTokenDAO resetTokenDAO = new ResetTokenDAO();
    private final UserDAO userDAO = new UserDAO();
    private final AuditLogDAO auditLogDAO = new AuditLogDAO();
    private final ProviderService providerService = new ProviderService();

    public PasswordResetResult validateToken(String plainToken) {
        try {
            ResetToken token = findToken(plainToken);
            if (token == null) return PasswordResetResult.error("RESET_TOKEN_INVALID", "Reset password token is invalid");
            if (token.getUsedAt() != null) return PasswordResetResult.error("RESET_TOKEN_USED", "Reset password token has already been used");
            if (token.getRevokedAt() != null) return PasswordResetResult.error("RESET_TOKEN_INVALID", "Reset password token is invalid");
            if (token.getExpiresAt().isBefore(LocalDateTime.now())) return PasswordResetResult.error("RESET_TOKEN_EXPIRED", "Reset password token has expired");
            return PasswordResetResult.success("Token is valid");
        } catch (Exception e) {
            logger.warning("Token validation failed: " + e.getMessage());
            return PasswordResetResult.error("RESET_SERVICE_ERROR", "Password reset system error. Please try again.");
        }
    }

    public PasswordResetResult reset(String plainToken, String newPassword, String confirmPassword, String ipAddress, String userAgent) {
        try {
            if (!RATE_LIMITER.allow(ipAddress + ":reset-password")) {
                return PasswordResetResult.error("RESET_RATE_LIMIT", "Too many reset attempts. Please try again later.");
            }
            if (plainToken == null || plainToken.isBlank() || newPassword == null || confirmPassword == null) {
                return PasswordResetResult.error("INVALID_INPUT", "Required field is missing");
            }
            if (!newPassword.equals(confirmPassword)) {
                return PasswordResetResult.error("PASSWORD_MISMATCH", "Confirmation password does not match");
            }
            if (!PasswordUtil.isPasswordStrong(newPassword)) {
                return PasswordResetResult.error("PASSWORD_WEAK", PasswordUtil.getPasswordStrengthFeedback(newPassword));
            }

            ResetToken token = findToken(plainToken);
            PasswordResetResult validation = validateToken(plainToken);
            if (!validation.isSuccess()) {
                return validation;
            }
            User user = userDAO.findById(token.getUserId());
            if (user == null) {
                return PasswordResetResult.error("RESET_TOKEN_INVALID", "Reset password token is invalid");
            }
            if (PasswordUtil.verifyPassword(newPassword, user.getPasswordHash())) {
                return PasswordResetResult.error("PASSWORD_REUSED", "New password must not be the same as the current password");
            }

            String passwordHash = PasswordUtil.hashPassword(newPassword);
            userDAO.updatePassword(user.getId(), passwordHash);
            resetTokenDAO.markAsUsed(token.getId());
            auditLogDAO.insert("PASSWORD_RESET", user.getId(), "RP_SUCCESS", "{}", user.getId(), ipAddress, userAgent);
            providerService.sendPasswordChangedNotification(user);
            return PasswordResetResult.success("Password reset successfully. Please log in again using your new password.");
        } catch (Exception e) {
            logger.warning("Reset password failed: " + e.getMessage());
            return PasswordResetResult.error("RESET_SERVICE_ERROR", "Password reset system error. Please try again.");
        }
    }

    private ResetToken findToken(String plainToken) throws Exception {
        if (plainToken == null || plainToken.isBlank()) {
            return null;
        }
        return resetTokenDAO.findByTokenHash(TokenUtil.hashToken(plainToken));
    }
}
