package com.apartment.dao;

import com.apartment.entity.Floor;
import com.apartment.util.ConnectionUtil;
import com.apartment.dto.FloorDTO;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * FloorDAO - Data Access Object for Floor entity
 */
public class FloorDAO {

    public Floor findById(UUID id) throws SQLException {
        String sql = "SELECT * FROM floors WHERE id = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, id.toString());
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToFloor(rs);
            }
        }
        return null;
    }

    public List<Floor> findByBuildingId(UUID buildingId) throws SQLException {
        String sql = "SELECT * FROM floors WHERE building_id = ? AND deleted_at IS NULL ORDER BY number";
        List<Floor> floors = new ArrayList<>();
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, buildingId.toString());
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                floors.add(mapResultSetToFloor(rs));
            }
        }
        return floors;
    }

    public List<FloorDTO> findAllWithDetails(UUID buildingId) throws SQLException {
        String sql = "SELECT f.*, b.code AS building_code, b.name AS building_name, " +
                "(SELECT COUNT(*) FROM rooms r WHERE r.floor_id = f.id AND r.deleted_at IS NULL) AS room_count " +
                "FROM floors f JOIN buildings b ON f.building_id = b.id " +
                "WHERE f.deleted_at IS NULL AND b.deleted_at IS NULL " +
                (buildingId != null ? "AND f.building_id = ? " : "") +
                "ORDER BY b.code, f.number";
        List<FloorDTO> floors = new ArrayList<>();
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            if (buildingId != null) {
                stmt.setString(1, buildingId.toString());
            }
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                floors.add(mapResultSetToFloorDTO(rs));
            }
        }
        return floors;
    }

    public Floor findByBuildingAndNumber(UUID buildingId, int number) throws SQLException {
        String sql = "SELECT * FROM floors WHERE building_id = ? AND number = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, buildingId.toString());
            stmt.setInt(2, number);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToFloor(rs);
            }
        }
        return null;
    }

    public boolean existsByBuildingAndNumberExceptId(UUID buildingId, int number, UUID excludedId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM floors WHERE building_id = ? AND number = ? AND id <> ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, buildingId.toString());
            stmt.setInt(2, number);
            stmt.setString(3, excludedId.toString());
            ResultSet rs = stmt.executeQuery();
            return rs.next() && rs.getInt(1) > 0;
        }
    }

    public int countRooms(UUID floorId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM rooms WHERE floor_id = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, floorId.toString());
            ResultSet rs = stmt.executeQuery();
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public void insert(Floor floor) throws SQLException {
        String sql = "INSERT INTO floors (id, building_id, number, name, status, created_by, created_at) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, floor.getId().toString());
            stmt.setString(2, floor.getBuildingId().toString());
            stmt.setInt(3, floor.getNumber());
            stmt.setString(4, floor.getName());
            stmt.setString(5, floor.getStatus());
            stmt.setString(6, floor.getCreatedBy().toString());
            stmt.setTimestamp(7, Timestamp.valueOf(LocalDateTime.now()));
            stmt.executeUpdate();
        }
    }

    public void update(Floor floor) throws SQLException {
        String sql = "UPDATE floors SET number=?, name=?, status=?, updated_by=?, updated_at=? WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, floor.getNumber());
            stmt.setString(2, floor.getName());
            stmt.setString(3, floor.getStatus());
            stmt.setString(4, floor.getUpdatedBy().toString());
            stmt.setTimestamp(5, Timestamp.valueOf(LocalDateTime.now()));
            stmt.setString(6, floor.getId().toString());
            stmt.executeUpdate();
        }
    }

    public void delete(UUID id) throws SQLException {
        String sql = "UPDATE floors SET deleted_at=?, updated_at=? WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            LocalDateTime now = LocalDateTime.now();
            stmt.setTimestamp(1, Timestamp.valueOf(now));
            stmt.setTimestamp(2, Timestamp.valueOf(now));
            stmt.setString(3, id.toString());
            stmt.executeUpdate();
        }
    }

    private Floor mapResultSetToFloor(ResultSet rs) throws SQLException {
        Floor floor = new Floor();
        floor.setId(UUID.fromString(rs.getString("id")));
        floor.setBuildingId(UUID.fromString(rs.getString("building_id")));
        floor.setNumber(rs.getInt("number"));
        floor.setName(rs.getString("name"));
        floor.setStatus(rs.getString("status"));
        floor.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
        
        String createdBy = rs.getString("created_by");
        if (createdBy != null) {
            floor.setCreatedBy(UUID.fromString(createdBy));
        }
        
        return floor;
    }

    private FloorDTO mapResultSetToFloorDTO(ResultSet rs) throws SQLException {
        FloorDTO floor = new FloorDTO();
        floor.setId(UUID.fromString(rs.getString("id")));
        floor.setBuildingId(UUID.fromString(rs.getString("building_id")));
        floor.setBuildingCode(rs.getString("building_code"));
        floor.setBuildingName(rs.getString("building_name"));
        floor.setNumber(rs.getInt("number"));
        floor.setName(rs.getString("name"));
        floor.setStatus(rs.getString("status"));
        floor.setRoomCount(rs.getInt("room_count"));
        floor.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
        Timestamp updatedAt = rs.getTimestamp("updated_at");
        if (updatedAt != null) {
            floor.setUpdatedAt(updatedAt.toLocalDateTime());
        }
        return floor;
    }
}
