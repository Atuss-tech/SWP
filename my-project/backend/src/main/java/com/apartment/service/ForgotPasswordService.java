package com.apartment.service;

import com.apartment.dao.AuditLogDAO;
import com.apartment.dao.ResetTokenDAO;
import com.apartment.dao.UserDAO;
import com.apartment.dto.PasswordResetResult;
import com.apartment.entity.ResetToken;
import com.apartment.entity.User;
import com.apartment.util.RateLimiter;
import com.apartment.util.TokenUtil;
import java.time.Duration;
import java.time.LocalDateTime;
import java.util.UUID;
import java.util.logging.Logger;

public class ForgotPasswordService {
    private static final Logger logger = Logger.getLogger(ForgotPasswordService.class.getName());
    private static final String GENERIC_MESSAGE = "If the account exists, reset password instructions have been sent.";
    private static final RateLimiter RATE_LIMITER = new RateLimiter(5, Duration.ofMinutes(15));
    private final UserDAO userDAO = new UserDAO();
    private final ResetTokenDAO resetTokenDAO = new ResetTokenDAO();
    private final AuditLogDAO auditLogDAO = new AuditLogDAO();
    private final ProviderService providerService = new ProviderService();

    public PasswordResetResult requestReset(String identifier, String channel, String ipAddress, String userAgent) {
        try {
            if (identifier == null || identifier.isBlank()) {
                return PasswordResetResult.error("INVALID_INPUT", "Email or phone is required");
            }
            if (!RATE_LIMITER.allow(ipAddress + ":forgot-password")) {
                return PasswordResetResult.error("RESET_RATE_LIMIT", "Too many password reset requests. Please try again later.");
            }

            User user = userDAO.findByEmailOrPhone(identifier.trim());
            if (user == null) {
                auditLogDAO.insert("PASSWORD_RESET", null, "FP_REQUEST_UNKNOWN", "{\"channel\":\"" + safeChannel(channel) + "\"}", null, ipAddress, userAgent);
                return PasswordResetResult.success(GENERIC_MESSAGE);
            }

            resetTokenDAO.revokeActiveTokens(user.getId());
            String plainToken = TokenUtil.generateToken();
            ResetToken token = new ResetToken();
            token.setId(UUID.randomUUID());
            token.setUserId(user.getId());
            token.setTokenHash(TokenUtil.hashToken(plainToken));
            token.setChannel(safeChannel(channel));
            token.setDestinationHash(TokenUtil.hashDestination(identifier));
            token.setExpiresAt(LocalDateTime.now().plusMinutes(15));
            token.setRequestIp(ipAddress);
            token.setUserAgent(userAgent);
            token.setCreatedAt(LocalDateTime.now());
            resetTokenDAO.insert(token);
            providerService.sendResetInstructions(user, plainToken, token.getChannel());
            auditLogDAO.insert("PASSWORD_RESET", user.getId(), "FP_TOKEN_CREATED", "{\"channel\":\"" + token.getChannel() + "\"}", user.getId(), ipAddress, userAgent);
            return PasswordResetResult.successWithToken(GENERIC_MESSAGE, plainToken);
        } catch (Exception e) {
            logger.warning("Forgot password failed: " + e.getMessage());
            return PasswordResetResult.error("RESET_SERVICE_ERROR", "Password reset system error. Please try again.");
        }
    }

    private String safeChannel(String channel) {
        return "SMS".equalsIgnoreCase(channel) ? "SMS" : "EMAIL";
    }
}
