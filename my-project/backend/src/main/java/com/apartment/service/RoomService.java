package com.apartment.service;

import com.apartment.dao.FloorDAO;
import com.apartment.dao.RoomDAO;
import com.apartment.dto.RoomDTO;
import com.apartment.entity.Floor;
import com.apartment.entity.Room;
import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;
import java.util.logging.Logger;

public class RoomService {
    private static final Logger logger = Logger.getLogger(RoomService.class.getName());
    private final FloorDAO floorDAO = new FloorDAO();
    private final RoomDAO roomDAO = new RoomDAO();

    public List<RoomDTO> list(UUID buildingId, UUID floorId, String status, String keyword) throws Exception {
        return roomDAO.findAllWithDetails(buildingId, floorId, status, keyword);
    }

    public RoomDTO get(UUID id) throws Exception {
        RoomDTO room = roomDAO.findDetailsById(id);
        if (room == null) {
            throw new IllegalArgumentException("ROOM_NOT_FOUND");
        }
        return room;
    }

    public Room create(RoomDTO dto, UUID actorId) throws Exception {
        validate(dto);
        Floor floor = floorDAO.findById(dto.getFloorId());
        if (floor == null) {
            throw new IllegalArgumentException("FLOOR_NOT_FOUND");
        }
        if (roomDAO.findByCode(dto.getCode()) != null) {
            throw new IllegalArgumentException("DUPLICATE_ROOM_CODE");
        }
        Room room = new Room(dto.getFloorId(), dto.getCode(), dto.getName(), normalizeArea(dto.getArea()), dto.getRoomType());
        room.setStatus(dto.getStatus() == null || dto.getStatus().isBlank() ? "ACTIVE" : dto.getStatus());
        room.setCreatedBy(actorId);
        roomDAO.insert(room);
        logger.info("Room created: " + room.getId());
        return room;
    }

    public Room update(UUID id, RoomDTO dto, UUID actorId) throws Exception {
        Room room = roomDAO.findById(id);
        if (room == null) {
            throw new IllegalArgumentException("ROOM_NOT_FOUND");
        }
        if (dto.getCode() != null && !dto.getCode().isBlank() && !dto.getCode().equals(room.getCode()) &&
                roomDAO.existsByCodeExceptId(dto.getCode(), id)) {
            throw new IllegalArgumentException("DUPLICATE_ROOM_CODE");
        }
        if (dto.getArea() != null && dto.getArea().compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("INVALID_ROOM_AREA");
        }
        if (dto.getCode() != null && !dto.getCode().isBlank()) room.setCode(dto.getCode());
        if (dto.getName() != null && !dto.getName().isBlank()) room.setName(dto.getName());
        if (dto.getArea() != null) room.setArea(normalizeArea(dto.getArea()));
        if (dto.getRoomType() != null && !dto.getRoomType().isBlank()) room.setRoomType(dto.getRoomType());
        if (dto.getStatus() != null && !dto.getStatus().isBlank()) room.setStatus(dto.getStatus());
        room.setUpdatedBy(actorId);
        roomDAO.update(room);
        return room;
    }

    public void delete(UUID id) throws Exception {
        Room room = roomDAO.findById(id);
        if (room == null) {
            throw new IllegalArgumentException("ROOM_NOT_FOUND");
        }
        roomDAO.delete(id);
    }

    private void validate(RoomDTO dto) {
        if (dto == null || dto.getFloorId() == null || dto.getCode() == null || dto.getCode().isBlank() ||
                dto.getRoomType() == null || dto.getRoomType().isBlank() || dto.getArea() == null) {
            throw new IllegalArgumentException("REQUIRED_FIELD_MISSING");
        }
        if (dto.getArea().compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("INVALID_ROOM_AREA");
        }
    }

    private BigDecimal normalizeArea(BigDecimal area) {
        return area.setScale(2, java.math.RoundingMode.HALF_UP);
    }
}
