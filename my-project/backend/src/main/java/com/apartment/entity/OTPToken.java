package com.apartment.entity;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * OTPToken Entity Model - For 2FA and OTP verification
 */
public class OTPToken {
    private UUID id;
    private UUID userId;
    private String otpHash;
    private String channel; // EMAIL, SMS
    private String destinationHash;
    private LocalDateTime expiresAt;
    private LocalDateTime usedAt;
    private LocalDateTime revokedAt;
    private int attemptCount;
    private LocalDateTime lastAttemptAt;
    private String requestIp;
    private LocalDateTime createdAt;

    // Constructors
    public OTPToken() {}

    public OTPToken(UUID userId, String otpHash, String channel, LocalDateTime expiresAt) {
        this.id = UUID.randomUUID();
        this.userId = userId;
        this.otpHash = otpHash;
        this.channel = channel;
        this.expiresAt = expiresAt;
        this.attemptCount = 0;
        this.createdAt = LocalDateTime.now();
    }

    // Getters and Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public UUID getUserId() { return userId; }
    public void setUserId(UUID userId) { this.userId = userId; }

    public String getOtpHash() { return otpHash; }
    public void setOtpHash(String otpHash) { this.otpHash = otpHash; }

    public String getChannel() { return channel; }
    public void setChannel(String channel) { this.channel = channel; }

    public String getDestinationHash() { return destinationHash; }
    public void setDestinationHash(String destinationHash) { this.destinationHash = destinationHash; }

    public LocalDateTime getExpiresAt() { return expiresAt; }
    public void setExpiresAt(LocalDateTime expiresAt) { this.expiresAt = expiresAt; }

    public LocalDateTime getUsedAt() { return usedAt; }
    public void setUsedAt(LocalDateTime usedAt) { this.usedAt = usedAt; }

    public LocalDateTime getRevokedAt() { return revokedAt; }
    public void setRevokedAt(LocalDateTime revokedAt) { this.revokedAt = revokedAt; }

    public int getAttemptCount() { return attemptCount; }
    public void setAttemptCount(int attemptCount) { this.attemptCount = attemptCount; }

    public LocalDateTime getLastAttemptAt() { return lastAttemptAt; }
    public void setLastAttemptAt(LocalDateTime lastAttemptAt) { this.lastAttemptAt = lastAttemptAt; }

    public String getRequestIp() { return requestIp; }
    public void setRequestIp(String requestIp) { this.requestIp = requestIp; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    // Business methods
    public boolean isValid() {
        return usedAt == null && revokedAt == null && expiresAt.isAfter(LocalDateTime.now());
    }

    public boolean isExpired() {
        return expiresAt.isBefore(LocalDateTime.now());
    }

    public boolean isTooManyAttempts() {
        return attemptCount >= 5; // Max 5 attempts
    }

    @Override
    public String toString() {
        return "OTPToken{" +
                "id=" + id +
                ", userId=" + userId +
                ", channel='" + channel + '\'' +
                ", isValid=" + isValid() +
                ", attemptCount=" + attemptCount +
                '}';
    }
}
