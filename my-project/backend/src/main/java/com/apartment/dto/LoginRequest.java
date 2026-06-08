package com.apartment.dto;

import java.util.UUID;

/**
 * LoginRequest DTO - Data Transfer Object for login API
 */
public class LoginRequest {
    private String identifier; // Can be email or phone
    private String password;
    private String deviceId; // Optional

    // Constructors
    public LoginRequest() {}

    public LoginRequest(String identifier, String password) {
        this.identifier = identifier;
        this.password = password;
    }

    // Getters and Setters
    public String getIdentifier() { return identifier; }
    public void setIdentifier(String identifier) { this.identifier = identifier; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getDeviceId() { return deviceId; }
    public void setDeviceId(String deviceId) { this.deviceId = deviceId; }

    // Validation
    public boolean isValid() {
        return identifier != null && !identifier.isEmpty() &&
               password != null && !password.isEmpty();
    }

    @Override
    public String toString() {
        return "LoginRequest{" +
                "identifier='" + identifier + '\'' +
                ", deviceId='" + deviceId + '\'' +
                '}';
    }
}
