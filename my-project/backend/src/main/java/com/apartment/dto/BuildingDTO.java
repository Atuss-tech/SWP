package com.apartment.dto;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * BuildingDTO - Data Transfer Object for Building API
 */
public class BuildingDTO {
    private UUID id;
    private String code;
    private String name;
    private String address;
    private String status;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;

    // Constructors
    public BuildingDTO() {}

    public BuildingDTO(String code, String name, String address) {
        this.code = code;
        this.name = name;
        this.address = address;
        this.status = "ACTIVE";
    }

    // Getters and Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getAddress() { return address; }
    public void setAddress(String address) { this.address = address; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }

    public LocalDateTime getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(LocalDateTime updatedAt) { this.updatedAt = updatedAt; }

    // Validation
    public boolean isValid() {
        return code != null && !code.isEmpty() &&
               name != null && !name.isEmpty();
    }

    @Override
    public String toString() {
        return "BuildingDTO{" +
                "id=" + id +
                ", code='" + code + '\'' +
                ", name='" + name + '\'' +
                ", address='" + address + '\'' +
                ", status='" + status + '\'' +
                '}';
    }
}
