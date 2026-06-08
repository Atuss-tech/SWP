package com.apartment.dto;

import java.util.List;

/**
 * LoginResponse DTO - Response for login API
 */
public class LoginResponse {
    private boolean authenticated;
    private String role;
    private String dashboardUrl;
    private boolean requires2FA;
    private long expiresIn; // in seconds
    private SessionUserDTO user;
    private List<String> assignedBuildings;
    private String message;

    // Constructors
    public LoginResponse() {}

    private LoginResponse(boolean authenticated, String role, String dashboardUrl,
                         boolean requires2FA, long expiresIn, SessionUserDTO user,
                         List<String> assignedBuildings, String message) {
        this.authenticated = authenticated;
        this.role = role;
        this.dashboardUrl = dashboardUrl;
        this.requires2FA = requires2FA;
        this.expiresIn = expiresIn;
        this.user = user;
        this.assignedBuildings = assignedBuildings;
        this.message = message;
    }

    // Factory methods
    public static LoginResponse success(SessionUserDTO user, String role, String dashboardUrl,
                                       List<String> assignedBuildings) {
        return new LoginResponse(true, role, dashboardUrl, false, 30*60, user, assignedBuildings,
                               "Login successful");
    }

    public static LoginResponse requiresTwoFA(String role) {
        return new LoginResponse(false, role, null, true, 5*60, null, null,
                               "2FA verification required");
    }

    public static LoginResponse error(String message) {
        return new LoginResponse(false, null, null, false, 0, null, null, message);
    }

    // Getters and Setters
    public boolean isAuthenticated() { return authenticated; }
    public void setAuthenticated(boolean authenticated) { this.authenticated = authenticated; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public String getDashboardUrl() { return dashboardUrl; }
    public void setDashboardUrl(String dashboardUrl) { this.dashboardUrl = dashboardUrl; }

    public boolean isRequires2FA() { return requires2FA; }
    public void setRequires2FA(boolean requires2FA) { this.requires2FA = requires2FA; }

    public long getExpiresIn() { return expiresIn; }
    public void setExpiresIn(long expiresIn) { this.expiresIn = expiresIn; }

    public SessionUserDTO getUser() { return user; }
    public void setUser(SessionUserDTO user) { this.user = user; }

    public List<String> getAssignedBuildings() { return assignedBuildings; }
    public void setAssignedBuildings(List<String> assignedBuildings) { this.assignedBuildings = assignedBuildings; }

    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }

    @Override
    public String toString() {
        return "LoginResponse{" +
                "authenticated=" + authenticated +
                ", requires2FA=" + requires2FA +
                ", role='" + role + '\'' +
                ", message='" + message + '\'' +
                '}';
    }
}
