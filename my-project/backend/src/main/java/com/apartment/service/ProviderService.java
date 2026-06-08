package com.apartment.service;

import com.apartment.entity.User;
import java.util.logging.Logger;

public class ProviderService {
    private static final Logger logger = Logger.getLogger(ProviderService.class.getName());

    public void sendResetInstructions(User user, String resetToken, String channel) {
        logger.info("Password reset instructions prepared for user: " + user.getEmail() + " via " + channel);
    }

    public void sendPasswordChangedNotification(User user) {
        logger.info("Password changed notification prepared for user: " + user.getEmail());
    }
}
