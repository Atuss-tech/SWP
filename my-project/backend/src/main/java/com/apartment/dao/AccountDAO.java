package com.apartment.dao;

import com.apartment.entity.User;
import com.apartment.util.ConnectionUtil;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.UUID;
import java.util.logging.Logger;

/**
 * AccountDAO - Data Access Object for login/authentication operations.
 * Uses java.sql.Statement as per project standard (ADR-002).
 * Input values are validated and sanitized before SQL construction.
 */
public class AccountDAO {

    private static final Logger logger = Logger.getLogger(AccountDAO.class.getName());

    /**
     * Find user by email.
     * Sanitizes input to prevent SQL manipulation.
     */
    public User findByEmail(String email) throws SQLException {
        String safeEmail = sanitize(email);
        String sql = "SELECT * FROM users WHERE email = '" + safeEmail + "' AND deleted_at IS NULL";
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        try {
            conn = ConnectionUtil.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery(sql);
            if (rs.next()) {
                return mapResultSetToUser(rs);
            }
        } finally {
            closeResources(rs, stmt, conn);
        }
        return null;
    }

    /**
     * Find user by phone number.
     * Sanitizes input to prevent SQL manipulation.
     */
    public User findByPhone(String phone) throws SQLException {
        String safePhone = sanitize(phone);
        String sql = "SELECT * FROM users WHERE phone = '" + safePhone + "' AND deleted_at IS NULL";
        Connection conn = null;
        Statement stmt = null;
        ResultSet rs = null;
        try {
            conn = ConnectionUtil.getConnection();
            stmt = conn.createStatement();
            rs = stmt.executeQuery(sql);
            if (rs.next()) {
                return mapResultSetToUser(rs);
            }
        } finally {
            closeResources(rs, stmt, conn);
        }
        return null;
    }

    /**
     * Find user by email or phone identifier.
     */
    public User findByIdentifier(String identifier) throws SQLException {
        if (identifier == null || identifier.isEmpty()) {
            return null;
        }
        return identifier.contains("@") ? findByEmail(identifier) : findByPhone(identifier);
    }

    /**
     * Update failed login attempts for a user.
     */
    public void updateFailedLoginAttempts(UUID userId, int attempts) throws SQLException {
        String safeId = sanitize(userId.toString());
        String sql = "UPDATE users SET failed_login_attempts = " + attempts
                   + ", updated_at = GETDATE() WHERE id = '" + safeId + "'";
        Connection conn = null;
        Statement stmt = null;
        try {
            conn = ConnectionUtil.getConnection();
            stmt = conn.createStatement();
            stmt.executeUpdate(sql);
        } finally {
            closeResources(null, stmt, conn);
        }
    }

    /**
     * Lock user account until specified time.
     */
    public void lockAccount(UUID userId, LocalDateTime lockUntil) throws SQLException {
        String safeId = sanitize(userId.toString());
        String lockTimestamp = Timestamp.valueOf(lockUntil).toString();
        String sql = "UPDATE users SET account_locked_until = '" + lockTimestamp
                   + "', updated_at = GETDATE() WHERE id = '" + safeId + "'";
        Connection conn = null;
        Statement stmt = null;
        try {
            conn = ConnectionUtil.getConnection();
            stmt = conn.createStatement();
            stmt.executeUpdate(sql);
        } finally {
            closeResources(null, stmt, conn);
        }
    }

    /**
     * Record successful login: reset failed attempts, update last_login_at and IP.
     */
    public void recordLoginSuccess(UUID userId, String ipAddress) throws SQLException {
        String safeId = sanitize(userId.toString());
        String safeIp = sanitize(ipAddress);
        String sql = "UPDATE users SET last_login_at = GETDATE(), last_login_ip = '" + safeIp
                   + "', failed_login_attempts = 0, account_locked_until = NULL"
                   + ", updated_at = GETDATE() WHERE id = '" + safeId + "'";
        Connection conn = null;
        Statement stmt = null;
        try {
            conn = ConnectionUtil.getConnection();
            stmt = conn.createStatement();
            stmt.executeUpdate(sql);
        } finally {
            closeResources(null, stmt, conn);
        }
    }

    // ====== Helper methods ======

    /**
     * Sanitize string input: remove single quotes to prevent SQL injection.
     * This is required because we use Statement instead of PreparedStatement.
     */
    private String sanitize(String input) {
        if (input == null) return "";
        return input.replace("'", "''");
    }

    /**
     * Close database resources in finally block.
     */
    private void closeResources(ResultSet rs, Statement stmt, Connection conn) {
        if (rs != null) {
            try { rs.close(); } catch (SQLException e) {
                logger.warning("Error closing ResultSet: " + e.getMessage());
            }
        }
        if (stmt != null) {
            try { stmt.close(); } catch (SQLException e) {
                logger.warning("Error closing Statement: " + e.getMessage());
            }
        }
        if (conn != null) {
            ConnectionUtil.closeConnection(conn);
        }
    }

    /**
     * Map ResultSet to User entity.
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
