package com.apartment.entity;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.UUID;

/**
 * Room Entity Model
 */
public class Room {
    private UUID id;
    private UUID floorId;
    private String code;
    private String name;
    private BigDecimal area;
    private String roomType; // BEDROOM, LIVINGROOM, KITCHEN, BATHROOM, etc.
    private String status; // ACTIVE, INACTIVE
    private LocalDateTime createdAt;
    private UUID createdBy;
    private LocalDateTime updatedAt;
    private UUID updatedBy;
    private LocalDateTime deletedAt;

    // Constructors
    public Room() {}

    public Room(UUID floorId, String code, String name, BigDecimal area, String roomType) {
        this.id = UUID.randomUUID();
        this.floorId = floorId;
        this.code = code;
        this.name = name;
        this.area = area;
        this.roomType = roomType;
        this.status = "ACTIVE";
        this.createdAt = LocalDateTime.now();
    }

    // Getters and Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public UUID getFloorId() { return floorId; }
    public void setFloorId(UUID floorId) { this.floorId = floorId; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public BigDecimal getArea() { return area; }
    public void setArea(BigDecimal area) { this.area = area; }

    public String getRoomType() { return roomType; }
    public void setRoomType(String roomType) { this.roomType = roomType; }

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
        return "Room{" +
                "id=" + id +
                ", floorId=" + floorId +
                ", code='" + code + '\'' +
                ", name='" + name + '\'' +
                ", area=" + area +
                ", roomType='" + roomType + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
}
