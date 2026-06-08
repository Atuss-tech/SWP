package com.apartment.dao;

import com.apartment.entity.Room;
import com.apartment.util.ConnectionUtil;
import com.apartment.dto.RoomDTO;
import java.sql.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * RoomDAO - Data Access Object for Room entity
 */
public class RoomDAO {

    public Room findById(UUID id) throws SQLException {
        String sql = "SELECT * FROM rooms WHERE id = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, id.toString());
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToRoom(rs);
            }
        }
        return null;
    }

    public Room findByCode(String code) throws SQLException {
        String sql = "SELECT * FROM rooms WHERE code = ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, code);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToRoom(rs);
            }
        }
        return null;
    }

    public List<Room> findByFloorId(UUID floorId) throws SQLException {
        String sql = "SELECT * FROM rooms WHERE floor_id = ? AND deleted_at IS NULL ORDER BY code";
        List<Room> rooms = new ArrayList<>();
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, floorId.toString());
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                rooms.add(mapResultSetToRoom(rs));
            }
        }
        return rooms;
    }

    public List<Room> findAll() throws SQLException {
        String sql = "SELECT * FROM rooms WHERE deleted_at IS NULL ORDER BY code";
        List<Room> rooms = new ArrayList<>();
        try (Connection conn = ConnectionUtil.getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            while (rs.next()) {
                rooms.add(mapResultSetToRoom(rs));
            }
        }
        return rooms;
    }

    public List<RoomDTO> findAllWithDetails(UUID buildingId, UUID floorId, String status, String keyword) throws SQLException {
        StringBuilder sql = new StringBuilder(
            "SELECT r.*, f.number AS floor_number, b.id AS building_id, b.code AS building_code, b.name AS building_name " +
            "FROM rooms r JOIN floors f ON r.floor_id = f.id JOIN buildings b ON f.building_id = b.id " +
            "WHERE r.deleted_at IS NULL AND f.deleted_at IS NULL AND b.deleted_at IS NULL ");
        List<Object> params = new ArrayList<>();
        if (buildingId != null) {
            sql.append("AND b.id = ? ");
            params.add(buildingId.toString());
        }
        if (floorId != null) {
            sql.append("AND f.id = ? ");
            params.add(floorId.toString());
        }
        if (status != null && !status.isBlank()) {
            sql.append("AND r.status = ? ");
            params.add(status);
        }
        if (keyword != null && !keyword.isBlank()) {
            sql.append("AND (r.code LIKE ? OR r.name LIKE ?) ");
            params.add("%" + keyword + "%");
            params.add("%" + keyword + "%");
        }
        sql.append("ORDER BY b.code, f.number, r.code");

        List<RoomDTO> rooms = new ArrayList<>();
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                stmt.setObject(i + 1, params.get(i));
            }
            ResultSet rs = stmt.executeQuery();
            while (rs.next()) {
                rooms.add(mapResultSetToRoomDTO(rs));
            }
        }
        return rooms;
    }

    public RoomDTO findDetailsById(UUID id) throws SQLException {
        String sql = "SELECT r.*, f.number AS floor_number, b.id AS building_id, b.code AS building_code, b.name AS building_name " +
                "FROM rooms r JOIN floors f ON r.floor_id = f.id JOIN buildings b ON f.building_id = b.id " +
                "WHERE r.id = ? AND r.deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, id.toString());
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return mapResultSetToRoomDTO(rs);
            }
        }
        return null;
    }

    public boolean existsByCodeExceptId(String code, UUID excludedId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM rooms WHERE code = ? AND id <> ? AND deleted_at IS NULL";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, code);
            stmt.setString(2, excludedId.toString());
            ResultSet rs = stmt.executeQuery();
            return rs.next() && rs.getInt(1) > 0;
        }
    }

    public void insert(Room room) throws SQLException {
        String sql = "INSERT INTO rooms (id, floor_id, code, name, area, room_type, status, created_by, created_at) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, room.getId().toString());
            stmt.setString(2, room.getFloorId().toString());
            stmt.setString(3, room.getCode());
            stmt.setString(4, room.getName());
            stmt.setBigDecimal(5, room.getArea());
            stmt.setString(6, room.getRoomType());
            stmt.setString(7, room.getStatus());
            stmt.setString(8, room.getCreatedBy().toString());
            stmt.setTimestamp(9, Timestamp.valueOf(LocalDateTime.now()));
            stmt.executeUpdate();
        }
    }

    public void update(Room room) throws SQLException {
        String sql = "UPDATE rooms SET code=?, name=?, area=?, room_type=?, status=?, updated_by=?, updated_at=? " +
                    "WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, room.getCode());
            stmt.setString(2, room.getName());
            stmt.setBigDecimal(3, room.getArea());
            stmt.setString(4, room.getRoomType());
            stmt.setString(5, room.getStatus());
            stmt.setString(6, room.getUpdatedBy().toString());
            stmt.setTimestamp(7, Timestamp.valueOf(LocalDateTime.now()));
            stmt.setString(8, room.getId().toString());
            stmt.executeUpdate();
        }
    }

    public void delete(UUID id) throws SQLException {
        String sql = "UPDATE rooms SET deleted_at=?, updated_at=? WHERE id=?";
        try (Connection conn = ConnectionUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            LocalDateTime now = LocalDateTime.now();
            stmt.setTimestamp(1, Timestamp.valueOf(now));
            stmt.setTimestamp(2, Timestamp.valueOf(now));
            stmt.setString(3, id.toString());
            stmt.executeUpdate();
        }
    }

    private Room mapResultSetToRoom(ResultSet rs) throws SQLException {
        Room room = new Room();
        room.setId(UUID.fromString(rs.getString("id")));
        room.setFloorId(UUID.fromString(rs.getString("floor_id")));
        room.setCode(rs.getString("code"));
        room.setName(rs.getString("name"));
        room.setArea(rs.getBigDecimal("area"));
        room.setRoomType(rs.getString("room_type"));
        room.setStatus(rs.getString("status"));
        room.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
        
        String createdBy = rs.getString("created_by");
        if (createdBy != null) {
            room.setCreatedBy(UUID.fromString(createdBy));
        }
        
        return room;
    }

    private RoomDTO mapResultSetToRoomDTO(ResultSet rs) throws SQLException {
        RoomDTO room = new RoomDTO();
        room.setId(UUID.fromString(rs.getString("id")));
        room.setFloorId(UUID.fromString(rs.getString("floor_id")));
        room.setBuildingId(UUID.fromString(rs.getString("building_id")));
        room.setBuildingCode(rs.getString("building_code"));
        room.setBuildingName(rs.getString("building_name"));
        room.setFloorNumber(rs.getInt("floor_number"));
        room.setCode(rs.getString("code"));
        room.setName(rs.getString("name"));
        room.setArea(rs.getBigDecimal("area"));
        room.setRoomType(rs.getString("room_type"));
        room.setStatus(rs.getString("status"));
        room.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
        Timestamp updatedAt = rs.getTimestamp("updated_at");
        if (updatedAt != null) {
            room.setUpdatedAt(updatedAt.toLocalDateTime());
        }
        return room;
    }
}
