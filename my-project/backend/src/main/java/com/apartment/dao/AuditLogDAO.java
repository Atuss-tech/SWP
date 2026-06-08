package com.apartment.dao;

import com.apartment.util.ConnectionUtil;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.UUID;

public class AuditLogDAO {
    public void insert(String entityType, UUID entityId, String action, String newValues, UUID actorId, String ipAddress, String userAgent) throws SQLException {
        String sql = "INSERT INTO audit_logs (id, entity_type, entity_id, action, new_values, actor_id, ip_address, user_agent, created_at) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, UUID.randomUUID().toString());
            stmt.setString(2, entityType);
            stmt.setString(3, entityId == null ? null : entityId.toString());
            stmt.setString(4, action);
            stmt.setString(5, newValues);
            stmt.setString(6, actorId == null ? null : actorId.toString());
            stmt.setString(7, ipAddress);
            stmt.setString(8, userAgent);
            stmt.setTimestamp(9, Timestamp.valueOf(LocalDateTime.now()));
            stmt.executeUpdate();
        }
    }
}
