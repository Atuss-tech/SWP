package com.apartment.dao;

import com.apartment.entity.Building;
import com.apartment.util.ConnectionUtil;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * BuildingDAO - Data Access Object for Building entity
 */
public class BuildingDAO {

    public Building findById(UUID id) throws SQLException {
        String sql = "SELECT * FROM buildings WHERE id = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, id.toString());
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToBuilding(rs);
            }
        }
        return null;
    }

    public Building findByCode(String code) throws SQLException {
        String sql = "SELECT * FROM buildings WHERE code = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, code);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToBuilding(rs);
            }
        }
        return null;
    }

    public List<Building> findAll() throws SQLException {
        String sql = "SELECT * FROM buildings WHERE deleted_at IS NULL ORDER BY created_at DESC";
        List<Building> buildings = new ArrayList<>();
        try (Connection conn = ConnectionUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                buildings.add(mapResultSetToBuilding(rs));
            }
        }
        return buildings;
    }

    public boolean existsByCodeExceptId(String code, UUID excludedId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM buildings WHERE code = ? AND id <> ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, code);
            stmt.setString(2, excludedId.toString());
            ResultSet rs = stmt.executeQuery();
            return rs.next() && rs.getInt(1) > 0;
        }
    }

    public int countFloors(UUID buildingId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM floors WHERE building_id = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, buildingId.toString());
            ResultSet rs = stmt.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public void insert(Building building) throws SQLException {
        String sql = "INSERT INTO buildings (id, code, name, address, status, created_by, created_at) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, building.getId().toString());
            stmt.setString(2, building.getCode());
            stmt.setString(3, building.getName());
            stmt.setString(4, building.getAddress());
            stmt.setString(5, building.getStatus());
            stmt.setString(6, building.getCreatedBy().toString());
            stmt.setTimestamp(7, Timestamp.valueOf(LocalDateTime.now()));
            stmt.executeUpdate();
        }
    }

    public void update(Building building) throws SQLException {
        String sql = "UPDATE buildings SET name=?, address=?, status=?, updated_by=?, updated_at=? " +
                    "WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, building.getName());
            stmt.setString(2, building.getAddress());
            stmt.setString(3, building.getStatus());
            stmt.setString(4, building.getUpdatedBy().toString());
            stmt.setTimestamp(5, Timestamp.valueOf(LocalDateTime.now()));
            stmt.setString(6, building.getId().toString());
            stmt.executeUpdate();
        }
    }

    public void delete(UUID id) throws SQLException {
        String sql = "UPDATE buildings SET deleted_at=?, updated_at=? WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            LocalDateTime now = LocalDateTime.now();
            stmt.setTimestamp(1, Timestamp.valueOf(now));
            stmt.setTimestamp(2, Timestamp.valueOf(now));
            stmt.setString(3, id.toString());
            stmt.executeUpdate();
        }
    }

    private Building mapResultSetToBuilding(ResultSet rs) throws SQLException {
        Building building = new Building();
        building.setId(UUID.fromString(rs.getString("id")));
        building.setCode(rs.getString("code"));
        building.setName(rs.getString("name"));
        building.setAddress(rs.getString("address"));
        building.setStatus(rs.getString("status"));
        building.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
        
        String createdBy = rs.getString("created_by");
        if (createdBy != null) {
            building.setCreatedBy(UUID.fromString(createdBy));
        }
        
        return building;
    }
}
