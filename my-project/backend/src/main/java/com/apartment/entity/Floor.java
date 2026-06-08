package com.apartment.entity;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * Floor Entity Model
 */
public class Floor {
    private UUID id;
    private UUID buildingId;
    private int number;
    private String name;
    private String status; // ACTIVE, INACTIVE
    private LocalDateTime createdAt;
    private UUID createdBy;
    private LocalDateTime updatedAt;
    private UUID updatedBy;
    private LocalDateTime deletedAt;

    // Constructors
    public Floor() {}

    public Floor(UUID buildingId, int number, String name) {
        this.id = UUID.randomUUID();
        this.buildingId = buildingId;
        this.number = number;
        this.name = name;
        this.status = "ACTIVE";
        this.createdAt = LocalDateTime.now();
    }

    // Getters and Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public UUID getBuildingId() { return buildingId; }
    public void setBuildingId(UUID buildingId) { this.buildingId = buildingId; }

    public int getNumber() { return number; }
    public void setNumber(int number) { this.number = number; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public UUID getCreatedBy() { return createdBy; }
    public void setCreatedBy(UUID createdBy) { this.createdBy = createdBy; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    public UUID getUpdatedBy() { return updatedBy; }
    public void setUpdatedBy(UUID updatedBy) { this.updatedBy = updatedBy; }

    public LocalDateTime getDeletedAt() { return deletedAt; }
    public void setDeletedAt(LocalDateTime deletedAt) { this.deletedAt = deletedAt; }

    // Business methods
    public boolean isActive() {
        return "ACTIVE".equals(this.status) && this.deletedAt == null;
    }

    @Override
    public String toString() {
        return "Floor{" +
                "id=" + id +
                ", buildingId=" + buildingId +
                ", number=" + number +
                ", name='" + name + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
}
