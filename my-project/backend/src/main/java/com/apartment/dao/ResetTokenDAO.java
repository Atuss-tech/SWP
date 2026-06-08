package com.apartment.dao;

import com.apartment.entity.ResetToken;
import com.apartment.util.ConnectionUtil;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.UUID;

public class ResetTokenDAO {
    public void insert(ResetToken token) throws SQLException {
        String sql = "INSERT INTO reset_tokens (id, user_id, token_hash, channel, destination_hash, expires_at, request_ip, user_agent, created_at) " +
                "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, token.getId().toString());
            stmt.setString(2, token.getUserId().toString());
            stmt.setString(3, token.getTokenHash());
            stmt.setString(4, token.getChannel());
            stmt.setString(5, token.getDestinationHash());
            stmt.setTimestamp(6, Timestamp.valueOf(token.getExpiresAt()));
            stmt.setString(7, token.getRequestIp());
            stmt.setString(8, token.getUserAgent());
            stmt.setTimestamp(9, Timestamp.valueOf(token.getCreatedAt()));
            stmt.executeUpdate();
        }
    }

    public ResetToken findByTokenHash(String tokenHash) throws SQLException {
        String sql = "SELECT * FROM reset_tokens WHERE token_hash = ?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, tokenHash);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return map(rs);
            }
        }
        return null;
    }

    public void revokeActiveTokens(UUID userId) throws SQLException {
        String sql = "UPDATE reset_tokens SET revoked_at = ? WHERE user_id = ? AND used_at IS NULL AND revoked_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setTimestamp(1, Timestamp.valueOf(LocalDateTime.now()));
            stmt.setString(2, userId.toString());
            stmt.executeUpdate();
        }
    }

    public void markAsUsed(UUID id) throws SQLException {
        String sql = "UPDATE reset_tokens SET used_at = ? WHERE id = ?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setTimestamp(1, Timestamp.valueOf(LocalDateTime.now()));
            stmt.setString(2, id.toString());
            stmt.executeUpdate();
        }
    }

    private ResetToken map(ResultSet rs) throws SQLException {
        ResetToken token = new ResetToken();
        token.setId(UUID.fromString(rs.getString("id")));
        token.setUserId(UUID.fromString(rs.getString("user_id")));
        token.setTokenHash(rs.getString("token_hash"));
        token.setChannel(rs.getString("channel"));
        token.setDestinationHash(rs.getString("destination_hash"));
        token.setExpiresAt(rs.getTimestamp("expires_at").toLocalDateTime());
        Timestamp usedAt = rs.getTimestamp("used_at");
        if (usedAt != null) token.setUsedAt(usedAt.toLocalDateTime());
        Timestamp revokedAt = rs.getTimestamp("revoked_at");
        if (revokedAt != null) token.setRevokedAt(revokedAt.toLocalDateTime());
        token.setRequestIp(rs.getString("request_ip"));
        token.setUserAgent(rs.getString("user_agent"));
        token.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
        return token;
    }
}
