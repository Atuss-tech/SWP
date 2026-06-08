package com.apartment.service;

import com.apartment.dao.BuildingDAO;
import com.apartment.dto.BuildingDTO;
import com.apartment.entity.Building;
import com.apartment.exception.ResourceNotFoundException;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.logging.Logger;

/**
 * BuildingService - Building management business logic
 */
public class BuildingService {
    private static final Logger logger = Logger.getLogger(BuildingService.class.getName());
    private BuildingDAO buildingDAO;

    public BuildingService() {
        this.buildingDAO = new BuildingDAO();
    }

    /**
     * Create new building
     */
    public BuildingDTO createBuilding(BuildingDTO dto, UUID userId) throws Exception {
        // Validate input
        if (dto == null || !dto.isValid()) {
            throw new IllegalArgumentException("Building code and name are required");
        }

        // Check if building code already exists
        if (buildingDAO.findByCode(dto.getCode()) != null) {
            throw new IllegalArgumentException("Building code '" + dto.getCode() + "' already exists");
        }

        // Create building entity
        Building building = new Building(dto.getCode(), dto.getName(), dto.getAddress());
        building.setCreatedBy(userId);
        building.setUpdatedBy(userId);

        // Save to database
        buildingDAO.insert(building);
        logger.info("Building created: " + dto.getCode());

        // Return created building
        return convertToDTO(building);
    }

    /**
     * Get all buildings
     */
    public List<BuildingDTO> getAllBuildings() throws Exception {
        List<Building> buildings = buildingDAO.findAll();
        List<BuildingDTO> dtos = new ArrayList<>();
        for (Building building : buildings) {
            dtos.add(convertToDTO(building));
        }
        return dtos;
    }

    /**
     * Get building by ID
     */
    public BuildingDTO getBuildingById(UUID id) throws Exception {
        Building building = buildingDAO.findById(id);
        if (building == null) {
            throw new ResourceNotFoundException("Building", id);
        }
        return convertToDTO(building);
    }

    /**
     * Update building
     */
    public BuildingDTO updateBuilding(UUID id, BuildingDTO dto, UUID userId) throws Exception {
        Building building = buildingDAO.findById(id);
        if (building == null) {
            throw new ResourceNotFoundException("Building", id);
        }

        if (dto.getCode() != null && !building.getCode().equals(dto.getCode()) &&
                buildingDAO.existsByCodeExceptId(dto.getCode(), id)) {
            throw new IllegalArgumentException("DUPLICATE_BUILDING_CODE");
        }

        // Update fields
        if (dto.getName() != null && !dto.getName().isBlank()) {
            building.setName(dto.getName());
        }
        if (dto.getAddress() != null) {
            building.setAddress(dto.getAddress());
        }
        if (dto.getStatus() != null && !dto.getStatus().isBlank()) {
            building.setStatus(dto.getStatus());
        }
        building.setUpdatedBy(userId);

        // Save to database
        buildingDAO.update(building);
        logger.info("Building updated: " + id);

        return convertToDTO(building);
    }

    /**
     * Delete building
     */
    public void deleteBuilding(UUID id) throws Exception {
        Building building = buildingDAO.findById(id);
        if (building == null) {
            throw new ResourceNotFoundException("Building", id);
        }

        if (buildingDAO.countFloors(id) > 0) {
            throw new IllegalArgumentException("BUILDING_IN_USE");
        }

        buildingDAO.delete(id);
        logger.info("Building deleted: " + id);
    }

    /**
     * Convert Building entity to DTO
     */
    private BuildingDTO convertToDTO(Building building) {
        BuildingDTO dto = new BuildingDTO();
        dto.setId(building.getId());
        dto.setCode(building.getCode());
        dto.setName(building.getName());
        dto.setAddress(building.getAddress());
        dto.setStatus(building.getStatus());
        dto.setCreatedAt(building.getCreatedAt());
        dto.setUpdatedAt(building.getUpdatedAt());
        return dto;
    }
}
