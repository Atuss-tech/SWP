package com.apartment.entity;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * AuditLog Entity Model - For audit trail
 */
public class AuditLog {
    private UUID id;
    private String entityType; // User, Building, Floor, Room
    private UUID entityId;
    private String action; // CREATE, UPDATE, DELETE, LOGIN, LOGOUT
    private String oldValues; // JSON
    private String newValues; // JSON
    private UUID actorId; // User who performed the action
    private String ipAddress;
    private String userAgent;
    private LocalDateTime createdAt;

    // Constructors
    public AuditLog() {}

    public AuditLog(String entityType, UUID entityId, String action, UUID actorId) {
        this.id = UUID.randomUUID();
        this.entityType = entityType;
        this.entityId = entityId;
        this.action = action;
        this.actorId = actorId;
        this.createdAt = LocalDateTime.now();
    }

    // Getters and Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public String getEntityType() { return entityType; }
    public void setEntityType(String entityType) { this.entityType = entityType; }

    public UUID getEntityId() { return entityId; }
    public void setEntityId(UUID entityId) { this.entityId = entityId; }

    public String getAction() { return action; }
    public void setAction(String action) { this.action = action; }

    public String getOldValues() { return oldValues; }
    public void setOldValues(String oldValues) { this.oldValues = oldValues; }

    public String getNewValues() { return newValues; }
    public void setNewValues(String newValues) { this.newValues = newValues; }

    public UUID getActorId() { return actorId; }
    public void setActorId(UUID actorId) { this.actorId = actorId; }

    public String getIpAddress() { return ipAddress; }
    public void setIpAddress(String ipAddress) { this.ipAddress = ipAddress; }

    public String getUserAgent() { return userAgent; }
    public void setUserAgent(String userAgent) { this.userAgent = userAgent; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    @Override
    public String toString() {
        return "AuditLog{" +
                "id=" + id +
                ", entityType='" + entityType + '\'' +
                ", entityId=" + entityId +
                ", action='" + action + '\'' +
                ", actorId=" + actorId +
                ", createdAt=" + createdAt +
                '}';
    }
}
