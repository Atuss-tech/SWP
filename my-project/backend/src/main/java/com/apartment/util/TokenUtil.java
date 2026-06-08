package com.apartment.util;

import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.util.HexFormat;

/**
 * TokenUtil - Token generation and hashing utilities
 */
public class TokenUtil {
    private static final SecureRandom secureRandom = new SecureRandom();
    private static final int TOKEN_LENGTH = 32; // 256-bit token

    /**
     * Generate a random token
     */
    public static String generateToken(int length) {
        byte[] randomBytes = new byte[length];
        secureRandom.nextBytes(randomBytes);
        return HexFormat.of().formatHex(randomBytes);
    }

    /**
     * Generate a default length token (32 bytes = 256 bits)
     */
    public static String generateToken() {
        return generateToken(TOKEN_LENGTH);
    }

    /**
     * Generate a numeric OTP (6 digits)
     */
    public static String generateOTP() {
        int otp = 100000 + secureRandom.nextInt(900000);
        return String.valueOf(otp);
    }

    /**
     * Hash a token using SHA-256
     * Never store plaintext tokens in database - always store hash
     */
    public static String hashToken(String token) {
        if (token == null) {
            return null;
        }
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            byte[] hash = digest.digest(token.getBytes());
            return HexFormat.of().formatHex(hash);
        } catch (NoSuchAlgorithmException e) {
            throw new RuntimeException("SHA-256 algorithm not available", e);
        }
    }

    /**
     * Verify a token against its hash
     */
    public static boolean verifyToken(String plainToken, String tokenHash) {
        if (plainToken == null || tokenHash == null) {
            return false;
        }
        String computedHash = hashToken(plainToken);
        return computedHash.equals(tokenHash);
    }

    /**
     * Hash an email/phone for destination hash (for security)
     */
    public static String hashDestination(String destination) {
        if (destination == null) {
            return null;
        }
        // Hash only last 4 characters + full length for privacy
        String toHash = destination.toLowerCase();
        if (toHash.length() > 4) {
            toHash = toHash.substring(toHash.length() - 4);
        }
        return hashToken(toHash);
    }
}
