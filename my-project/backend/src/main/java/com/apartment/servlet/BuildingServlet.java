package com.apartment.servlet;

import com.apartment.dto.BuildingDTO;
import com.apartment.dto.ApiResponse;
import com.apartment.dto.SessionUserDTO;
import com.apartment.service.BuildingService;
import com.apartment.util.JsonUtil;
import com.apartment.util.RequestUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.UUID;
import java.util.logging.Logger;

/**
 * BuildingServlet - Handle building CRUD operations
 * URL: /api/v1/admin/buildings
 */
@WebServlet(name = "BuildingServlet", urlPatterns = {"/api/v1/admin/buildings", "/api/v1/admin/buildings/*"})
public class BuildingServlet extends HttpServlet {
    private static final Logger logger = Logger.getLogger(BuildingServlet.class.getName());
    private BuildingService buildingService;

    @Override
    public void init() throws ServletException {
        super.init();
        buildingService = new BuildingService();
    }

    /**
     * GET /api/v1/admin/buildings - List all buildings
     * GET /api/v1/admin/buildings/{id} - Get building by ID
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        try {
            // Get authenticated user
            HttpSession session = request.getSession(false);
            SessionUserDTO currentUser = (SessionUserDTO) session.getAttribute("currentUser");

            // Extract building ID from URL if present
            String pathInfo = request.getPathInfo();
            if (pathInfo != null && !pathInfo.equals("/")) {
                // Get single building
                String buildingId = pathInfo.substring(1); // Remove leading /
                BuildingDTO building = buildingService.getBuildingById(UUID.fromString(buildingId));
                sendResponse(response, HttpServletResponse.SC_OK, ApiResponse.success(building));
            } else {
                // List all buildings
                List<BuildingDTO> buildings = buildingService.getAllBuildings();
                sendResponse(response, HttpServletResponse.SC_OK, ApiResponse.success(buildings));
            }
        } catch (Exception e) {
            logger.severe("Error getting buildings: " + e.getMessage());
            sendError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "BUILDING_QUERY_ERROR", "Unable to load buildings");
        }
    }

    /**
     * POST /api/v1/admin/buildings - Create new building
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        try {
            HttpSession session = request.getSession(false);
            SessionUserDTO currentUser = (SessionUserDTO) session.getAttribute("currentUser");

            // Parse request body
            String requestBody = RequestUtil.getRequestBody(request);
            BuildingDTO dto = JsonUtil.fromJson(requestBody, BuildingDTO.class);

            if (dto == null || !dto.isValid()) {
                sendError(response, HttpServletResponse.SC_BAD_REQUEST, "REQUIRED_FIELD_MISSING", "Building code and name are required");
                return;
            }

            // Create building
            BuildingDTO created = buildingService.createBuilding(dto, currentUser.getId());
            sendResponse(response, HttpServletResponse.SC_CREATED, ApiResponse.success(created));

            logger.info("Building created by: " + currentUser.getEmail());
        } catch (IllegalArgumentException e) {
            sendError(response, HttpServletResponse.SC_BAD_REQUEST, e.getMessage(), e.getMessage());
        } catch (Exception e) {
            logger.severe("Error creating building: " + e.getMessage());
            sendError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "BUILDING_CREATE_ERROR", "Unable to create building");
        }
    }

    /**
     * PUT /api/v1/admin/buildings/{id} - Update building
     */
    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        try {
            HttpSession session = request.getSession(false);
            SessionUserDTO currentUser = (SessionUserDTO) session.getAttribute("currentUser");

            // Extract building ID
            String pathInfo = request.getPathInfo();
            if (pathInfo == null || pathInfo.equals("/")) {
                sendError(response, HttpServletResponse.SC_BAD_REQUEST, "REQUIRED_FIELD_MISSING", "Building ID required");
                return;
            }

            UUID buildingId = UUID.fromString(pathInfo.substring(1));

            // Parse request body
            String requestBody = RequestUtil.getRequestBody(request);
            BuildingDTO dto = JsonUtil.fromJson(requestBody, BuildingDTO.class);

            if (dto == null) {
                sendError(response, HttpServletResponse.SC_BAD_REQUEST, "INVALID_INPUT", "Invalid building data");
                return;
            }

            // Update building
            BuildingDTO updated = buildingService.updateBuilding(buildingId, dto, currentUser.getId());
            sendResponse(response, HttpServletResponse.SC_OK, ApiResponse.success(updated));

            logger.info("Building updated by: " + currentUser.getEmail());
        } catch (IllegalArgumentException e) {
            sendError(response, HttpServletResponse.SC_BAD_REQUEST, e.getMessage(), e.getMessage());
        } catch (Exception e) {
            logger.severe("Error updating building: " + e.getMessage());
            sendError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "BUILDING_UPDATE_ERROR", "Unable to update building");
        }
    }

    /**
     * DELETE /api/v1/admin/buildings/{id} - Delete building
     */
    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");

        try {
            HttpSession session = request.getSession(false);
            SessionUserDTO currentUser = (SessionUserDTO) session.getAttribute("currentUser");

            // Extract building ID
            String pathInfo = request.getPathInfo();
            if (pathInfo == null || pathInfo.equals("/")) {
                sendError(response, HttpServletResponse.SC_BAD_REQUEST, "REQUIRED_FIELD_MISSING", "Building ID required");
                return;
            }

            UUID buildingId = UUID.fromString(pathInfo.substring(1));

            // Delete building
            buildingService.deleteBuilding(buildingId);

            sendResponse(response, HttpServletResponse.SC_OK, ApiResponse.message("Building deleted successfully"));
            logger.info("Building deleted by: " + currentUser.getEmail());
        } catch (IllegalArgumentException e) {
            sendError(response, HttpServletResponse.SC_BAD_REQUEST, e.getMessage(), e.getMessage());
        } catch (Exception e) {
            logger.severe("Error deleting building: " + e.getMessage());
            sendError(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "BUILDING_DELETE_ERROR", "Unable to delete building");
        }
    }

    private void sendResponse(HttpServletResponse response, int statusCode, Object data)
            throws IOException {
        response.setStatus(statusCode);
        try (PrintWriter out = response.getWriter()) {
            String json = JsonUtil.toJson(data);
            out.print(json);
            out.flush();
        }
    }

    private void sendError(HttpServletResponse response, int statusCode, String code, String message)
            throws IOException {
        response.setStatus(statusCode);
        try (PrintWriter out = response.getWriter()) {
            out.print(JsonUtil.toJson(ApiResponse.error(code, message)));
            out.flush();
        }
    }
}
