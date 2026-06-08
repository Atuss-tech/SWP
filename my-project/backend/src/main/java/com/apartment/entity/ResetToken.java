package com.apartment.entity;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * ResetToken Entity Model - For password reset functionality
 */
public class ResetToken {
    private UUID id;
    private UUID userId;
    private String tokenHash;
    private String channel; // EMAIL, SMS
    private String destinationHash;
    private LocalDateTime expiresAt;
    private LocalDateTime usedAt;
    private LocalDateTime revokedAt;
    private String requestIp;
    private String userAgent;
    private LocalDateTime createdAt;

    // Constructors
    public ResetToken() {}

    public ResetToken(UUID userId, String tokenHash, String channel, LocalDateTime expiresAt) {
        this.id = UUID.randomUUID();
        this.userId = userId;
        this.tokenHash = tokenHash;
        this.channel = channel;
        this.expiresAt = expiresAt;
        this.createdAt = LocalDateTime.now();
    }

    // Getters and Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public UUID getUserId() { return userId; }
    public void setUserId(UUID userId) { this.userId = userId; }

    public String getTokenHash() { return tokenHash; }
    public void setTokenHash(String tokenHash) { this.tokenHash = tokenHash; }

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

    public String getRequestIp() { return requestIp; }
    public void setRequestIp(String requestIp) { this.requestIp = requestIp; }

    public String getUserAgent() { return userAgent; }
    public void setUserAgent(String userAgent) { this.userAgent = userAgent; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    // Business methods
    public boolean isValid() {
        return usedAt == null && revokedAt == null && expiresAt.isAfter(LocalDateTime.now());
    }

    public boolean isExpired() {
        return expiresAt.isBefore(LocalDateTime.now());
    }

    @Override
    public String toString() {
        return "ResetToken{" +
                "id=" + id +
                ", userId=" + userId +
                ", channel='" + channel + '\'' +
                ", isValid=" + isValid() +
                '}';
    }
}
