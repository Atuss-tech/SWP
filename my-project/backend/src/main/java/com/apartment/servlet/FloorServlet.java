package com.apartment.servlet;

import com.apartment.dto.ApiResponse;
import com.apartment.dto.FloorDTO;
import com.apartment.dto.SessionUserDTO;
import com.apartment.service.FloorService;
import com.apartment.util.JsonUtil;
import com.apartment.util.RequestUtil;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.UUID;
import java.util.logging.Logger;

@WebServlet(name = "FloorServlet", urlPatterns = {"/api/v1/admin/floors", "/api/v1/admin/floors/*"})
public class FloorServlet extends HttpServlet {
    private static final Logger logger = Logger.getLogger(FloorServlet.class.getName());
    private FloorService floorService;

    @Override
    public void init() {
        floorService = new FloorService();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            UUID buildingId = parseUuid(request.getParameter("buildingId"));
            send(response, HttpServletResponse.SC_OK, ApiResponse.success(floorService.list(buildingId)));
        } catch (Exception e) {
            logger.warning("Unable to list floors: " + e.getMessage());
            send(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, ApiResponse.error("FLOOR_QUERY_ERROR", "Unable to load floors"));
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            SessionUserDTO currentUser = currentUser(request);
            FloorDTO dto = JsonUtil.fromJson(RequestUtil.getRequestBody(request), FloorDTO.class);
            send(response, HttpServletResponse.SC_CREATED, ApiResponse.success(floorService.create(dto, currentUser.getId())));
        } catch (IllegalArgumentException e) {
            send(response, HttpServletResponse.SC_BAD_REQUEST, ApiResponse.error(e.getMessage(), e.getMessage()));
        } catch (Exception e) {
            logger.warning("Unable to create floor: " + e.getMessage());
            send(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, ApiResponse.error("FLOOR_CREATE_ERROR", "Unable to create floor"));
        }
    }

    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            SessionUserDTO currentUser = currentUser(request);
            UUID id = pathId(request);
            FloorDTO dto = JsonUtil.fromJson(RequestUtil.getRequestBody(request), FloorDTO.class);
            send(response, HttpServletResponse.SC_OK, ApiResponse.success(floorService.update(id, dto, currentUser.getId())));
        } catch (IllegalArgumentException e) {
            send(response, HttpServletResponse.SC_BAD_REQUEST, ApiResponse.error(e.getMessage(), e.getMessage()));
        } catch (Exception e) {
            logger.warning("Unable to update floor: " + e.getMessage());
            send(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, ApiResponse.error("FLOOR_UPDATE_ERROR", "Unable to update floor"));
        }
    }

    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            floorService.delete(pathId(request));
            send(response, HttpServletResponse.SC_OK, ApiResponse.message("Floor deleted successfully"));
        } catch (IllegalArgumentException e) {
            send(response, HttpServletResponse.SC_BAD_REQUEST, ApiResponse.error(e.getMessage(), e.getMessage()));
        } catch (Exception e) {
            logger.warning("Unable to delete floor: " + e.getMessage());
            send(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, ApiResponse.error("FLOOR_DELETE_ERROR", "Unable to delete floor"));
        }
    }

    private SessionUserDTO currentUser(HttpServletRequest request) {
        return (SessionUserDTO) request.getSession(false).getAttribute("currentUser");
    }

    private UUID pathId(HttpServletRequest request) {
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            throw new IllegalArgumentException("REQUIRED_FIELD_MISSING");
        }
        return UUID.fromString(pathInfo.substring(1));
    }

    private UUID parseUuid(String value) {
        return value == null || value.isBlank() ? null : UUID.fromString(value);
    }

    private void send(HttpServletResponse response, int status, ApiResponse body) throws IOException {
        response.setStatus(status);
        response.setContentType("application/json;charset=UTF-8");
        try (PrintWriter out = response.getWriter()) {
            out.print(JsonUtil.toJson(body));
        }
    }
}
