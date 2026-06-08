package com.apartment.dao;

import com.apartment.entity.User;
import com.apartment.util.ConnectionUtil;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * UserDAO - Data Access Object for User entity
 * Handles all database operations for users
 */
public class UserDAO {

    /**
     * Find user by email
     */
    public User findByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM users WHERE email = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, email);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToUser(rs);
            }
        }
        return null;
    }

    /**
     * Find user by phone
     */
    public User findByPhone(String phone) throws SQLException {
        String sql = "SELECT * FROM users WHERE phone = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, phone);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToUser(rs);
            }
        }
        return null;
    }

    public User findByEmailOrPhone(String identifier) throws SQLException {
        if (identifier == null) {
            return null;
        }
        return identifier.contains("@") ? findByEmail(identifier) : findByPhone(identifier);
    }

    /**
     * Find user by ID
     */
    public User findById(UUID id) throws SQLException {
        String sql = "SELECT * FROM users WHERE id = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, id.toString());
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToUser(rs);
            }
        }
        return null;
    }

    /**
     * Find all active users
     */
    public List<User> findAll() throws SQLException {
        String sql = "SELECT * FROM users WHERE deleted_at IS NULL ORDER BY created_at DESC";
        List<User> users = new ArrayList<>();
        try (Connection conn = ConnectionUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                users.add(mapResultSetToUser(rs));
            }
        }
        return users;
    }

    /**
     * Insert new user
     */
    public void insert(User user) throws SQLException {
        String sql = "INSERT INTO users (id, email, phone, password_hash, first_name, last_name, " +
                    "role, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, user.getId().toString());
            stmt.setString(2, user.getEmail());
            stmt.setString(3, user.getPhone());
            stmt.setString(4, user.getPasswordHash());
            stmt.setString(5, user.getFirstName());
            stmt.setString(6, user.getLastName());
            stmt.setString(7, user.getRole());
            stmt.setString(8, user.getStatus());
            stmt.setTimestamp(9, Timestamp.valueOf(LocalDateTime.now()));
            stmt.executeUpdate();
        }
    }

    /**
     * Update user
     */
    public void update(User user) throws SQLException {
        String sql = "UPDATE users SET email=?, phone=?, first_name=?, last_name=?, role=?, " +
                    "status=?, updated_at=? WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, user.getEmail());
            stmt.setString(2, user.getPhone());
            stmt.setString(3, user.getFirstName());
            stmt.setString(4, user.getLastName());
            stmt.setString(5, user.getRole());
            stmt.setString(6, user.getStatus());
            stmt.setTimestamp(7, Timestamp.valueOf(LocalDateTime.now()));
            stmt.setString(8, user.getId().toString());
            stmt.executeUpdate();
        }
    }

    /**
     * Update password
     */
    public void updatePassword(UUID userId, String newPasswordHash) throws SQLException {
        String sql = "UPDATE users SET password_hash=?, password_changed_at=?, " +
                    "force_logout_at=?, updated_at=?, failed_login_attempts=0, " +
                    "account_locked_until=NULL WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            LocalDateTime now = LocalDateTime.now();
            stmt.setString(1, newPasswordHash);
            stmt.setTimestamp(2, Timestamp.valueOf(now));
            stmt.setTimestamp(3, Timestamp.valueOf(now));
            stmt.setTimestamp(4, Timestamp.valueOf(now));
            stmt.setString(5, userId.toString());
            stmt.executeUpdate();
        }
    }

    /**
     * Update failed login attempts
     */
    public void updateFailedLoginAttempts(UUID userId, int attempts) throws SQLException {
        String sql = "UPDATE users SET failed_login_attempts=?, updated_at=? WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, attempts);
            stmt.setTimestamp(2, Timestamp.valueOf(LocalDateTime.now()));
            stmt.setString(3, userId.toString());
            stmt.executeUpdate();
        }
    }

    /**
     * Lock user account
     */
    public void lockAccount(UUID userId, LocalDateTime lockUntil) throws SQLException {
        String sql = "UPDATE users SET account_locked_until=?, updated_at=? WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setTimestamp(1, Timestamp.valueOf(lockUntil));
            stmt.setTimestamp(2, Timestamp.valueOf(LocalDateTime.now()));
            stmt.setString(3, userId.toString());
            stmt.executeUpdate();
        }
    }

    /**
     * Record successful login
     */
    public void recordLoginSuccess(UUID userId, String ipAddress) throws SQLException {
        String sql = "UPDATE users SET last_login_at=?, last_login_ip=?, " +
                    "failed_login_attempts=0, account_locked_until=NULL, updated_at=? WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            LocalDateTime now = LocalDateTime.now();
            stmt.setTimestamp(1, Timestamp.valueOf(now));
            stmt.setString(2, ipAddress);
            stmt.setTimestamp(3, Timestamp.valueOf(now));
            stmt.setString(4, userId.toString());
            stmt.executeUpdate();
        }
    }

    /**
     * Delete user (soft delete)
     */
    public void delete(UUID id) throws SQLException {
        String sql = "UPDATE users SET deleted_at=?, updated_at=? WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            LocalDateTime now = LocalDateTime.now();
            stmt.setTimestamp(1, Timestamp.valueOf(now));
            stmt.setTimestamp(2, Timestamp.valueOf(now));
            stmt.setString(3, id.toString());
            stmt.executeUpdate();
        }
    }

    /**
     * Map ResultSet to User object
     */
    private User mapResultSetToUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(UUID.fromString(rs.getString("id")));
        user.setEmail(rs.getString("email"));
        user.setPhone(rs.getString("phone"));
        user.setPasswordHash(rs.getString("password_hash"));
        user.setFirstName(rs.getString("first_name"));
        user.setLastName(rs.getString("last_name"));
        user.setRole(rs.getString("role"));
        user.setStatus(rs.getString("status"));
        user.setTwoFactorSecret(rs.getString("two_factor_secret"));
        user.setTwoFactorEnabled(rs.getBoolean("two_factor_enabled"));
        
        Timestamp lastLoginAt = rs.getTimestamp("last_login_at");
        if (lastLoginAt != null) {
            user.setLastLoginAt(lastLoginAt.toLocalDateTime());
        }
        
        user.setLastLoginIp(rs.getString("last_login_ip"));
        user.setFailedLoginAttempts(rs.getInt("failed_login_attempts"));
        
        Timestamp accountLockedUntil = rs.getTimestamp("account_locked_until");
        if (accountLockedUntil != null) {
            user.setAccountLockedUntil(accountLockedUntil.toLocalDateTime());
        }
        
        Timestamp passwordChangedAt = rs.getTimestamp("password_changed_at");
        if (passwordChangedAt != null) {
            user.setPasswordChangedAt(passwordChangedAt.toLocalDateTime());
        }

        Timestamp forceLogoutAt = rs.getTimestamp("force_logout_at");
        if (forceLogoutAt != null) {
            user.setForceLogoutAt(forceLogoutAt.toLocalDateTime());
        }
        
        user.setAssignedBuildings(rs.getString("assigned_buildings"));
        user.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
        
        String createdBy = rs.getString("created_by");
        if (createdBy != null) {
            user.setCreatedBy(UUID.fromString(createdBy));
        }
        
        return user;
    }
}
