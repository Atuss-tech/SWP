package com.apartment.dto;

import java.util.UUID;

/**
 * SessionUserDTO - User info stored in HttpSession
 */
public class SessionUserDTO {
    private UUID id;
    private String email;
    private String name;
    private String role;

    // Constructors
    public SessionUserDTO() {}

    public SessionUserDTO(UUID id, String email, String name, String role) {
        this.id = id;
        this.email = email;
        this.name = name;
        this.role = role;
    }

    // Getters and Setters
    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    // Business methods
    public boolean isAdmin() {
        return "ADMIN".equals(role);
    }

    public boolean isManagement() {
        return "MANAGEMENT".equals(role);
    }

    @Override
    public String toString() {
        return "SessionUserDTO{" +
                "id=" + id +
                ", email='" + email + '\'' +
                ", name='" + name + '\'' +
                ", role='" + role + '\'' +
                '}';
    }
}
