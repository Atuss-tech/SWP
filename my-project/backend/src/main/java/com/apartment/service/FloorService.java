package com.apartment.service;

import com.apartment.dao.BuildingDAO;
import com.apartment.dao.FloorDAO;
import com.apartment.dto.FloorDTO;
import com.apartment.entity.Building;
import com.apartment.entity.Floor;
import java.util.List;
import java.util.UUID;
import java.util.logging.Logger;

public class FloorService {
    private static final Logger logger = Logger.getLogger(FloorService.class.getName());
    private final BuildingDAO buildingDAO = new BuildingDAO();
    private final FloorDAO floorDAO = new FloorDAO();

    public List<FloorDTO> list(UUID buildingId) throws Exception {
        return floorDAO.findAllWithDetails(buildingId);
    }

    public Floor create(FloorDTO dto, UUID actorId) throws Exception {
        if (dto == null || dto.getBuildingId() == null || dto.getNumber() <= 0) {
            throw new IllegalArgumentException("REQUIRED_FIELD_MISSING");
        }
        Building building = buildingDAO.findById(dto.getBuildingId());
        if (building == null) {
            throw new IllegalArgumentException("BUILDING_NOT_FOUND");
        }
        if (floorDAO.findByBuildingAndNumber(dto.getBuildingId(), dto.getNumber()) != null) {
            throw new IllegalArgumentException("DUPLICATE_FLOOR_NUMBER");
        }
        Floor floor = new Floor(dto.getBuildingId(), dto.getNumber(),
                dto.getName() == null || dto.getName().isBlank() ? "Floor " + dto.getNumber() : dto.getName());
        floor.setStatus(dto.getStatus() == null || dto.getStatus().isBlank() ? "ACTIVE" : dto.getStatus());
        floor.setCreatedBy(actorId);
        floorDAO.insert(floor);
        logger.info("Floor created: " + floor.getId());
        return floor;
    }

    public Floor update(UUID id, FloorDTO dto, UUID actorId) throws Exception {
        Floor floor = floorDAO.findById(id);
        if (floor == null) {
            throw new IllegalArgumentException("FLOOR_NOT_FOUND");
        }
        if (dto.getNumber() > 0 && dto.getNumber() != floor.getNumber() &&
                floorDAO.existsByBuildingAndNumberExceptId(floor.getBuildingId(), dto.getNumber(), id)) {
            throw new IllegalArgumentException("DUPLICATE_FLOOR_NUMBER");
        }
        if (dto.getNumber() > 0) {
            floor.setNumber(dto.getNumber());
        }
        if (dto.getName() != null && !dto.getName().isBlank()) {
            floor.setName(dto.getName());
        }
        if (dto.getStatus() != null && !dto.getStatus().isBlank()) {
            floor.setStatus(dto.getStatus());
        }
        floor.setUpdatedBy(actorId);
        floorDAO.update(floor);
        return floor;
    }

    public void delete(UUID id) throws Exception {
        Floor floor = floorDAO.findById(id);
        if (floor == null) {
            throw new IllegalArgumentException("FLOOR_NOT_FOUND");
        }
        if (floorDAO.countRooms(id) > 0) {
            throw new IllegalArgumentException("FLOOR_IN_USE");
        }
        floorDAO.delete(id);
    }
}
