package com.apartment.servlet;

import com.apartment.dto.ApiResponse;
import com.apartment.dto.RoomDTO;
import com.apartment.dto.SessionUserDTO;
import com.apartment.service.RoomService;
import com.apartment.util.JsonUtil;
import com.apartment.util.RequestUtil;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.UUID;
import java.util.logging.Logger;

@WebServlet(name = "RoomServlet", urlPatterns = {"/api/v1/admin/rooms", "/api/v1/admin/rooms/*"})
public class RoomServlet extends HttpServlet {
    private static final Logger logger = Logger.getLogger(RoomServlet.class.getName());
    private RoomService roomService;

    @Override
    public void init() {
        roomService = new RoomService();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            UUID id = optionalPathId(request);
            if (id != null) {
                send(response, HttpServletResponse.SC_OK, ApiResponse.success(roomService.get(id)));
                return;
            }
            UUID buildingId = parseUuid(request.getParameter("buildingId"));
            UUID floorId = parseUuid(request.getParameter("floorId"));
            String status = request.getParameter("status");
            String keyword = request.getParameter("keyword");
            send(response, HttpServletResponse.SC_OK, ApiResponse.success(roomService.list(buildingId, floorId, status, keyword)));
        } catch (IllegalArgumentException e) {
            send(response, HttpServletResponse.SC_BAD_REQUEST, ApiResponse.error(e.getMessage(), e.getMessage()));
        } catch (Exception e) {
            logger.warning("Unable to load rooms: " + e.getMessage());
            send(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, ApiResponse.error("ROOM_QUERY_ERROR", "Unable to load rooms"));
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            SessionUserDTO currentUser = currentUser(request);
            RoomDTO dto = JsonUtil.fromJson(RequestUtil.getRequestBody(request), RoomDTO.class);
            send(response, HttpServletResponse.SC_CREATED, ApiResponse.success(roomService.create(dto, currentUser.getId())));
        } catch (IllegalArgumentException e) {
            send(response, HttpServletResponse.SC_BAD_REQUEST, ApiResponse.error(e.getMessage(), e.getMessage()));
        } catch (Exception e) {
            logger.warning("Unable to create room: " + e.getMessage());
            send(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, ApiResponse.error("ROOM_CREATE_ERROR", "Unable to create room"));
        }
    }

    @Override
    protected void doPut(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            SessionUserDTO currentUser = currentUser(request);
            RoomDTO dto = JsonUtil.fromJson(RequestUtil.getRequestBody(request), RoomDTO.class);
            send(response, HttpServletResponse.SC_OK, ApiResponse.success(roomService.update(pathId(request), dto, currentUser.getId())));
        } catch (IllegalArgumentException e) {
            send(response, HttpServletResponse.SC_BAD_REQUEST, ApiResponse.error(e.getMessage(), e.getMessage()));
        } catch (Exception e) {
            logger.warning("Unable to update room: " + e.getMessage());
            send(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, ApiResponse.error("ROOM_UPDATE_ERROR", "Unable to update room"));
        }
    }

    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response) throws IOException {
        try {
            roomService.delete(pathId(request));
            send(response, HttpServletResponse.SC_OK, ApiResponse.message("Room deleted successfully"));
        } catch (IllegalArgumentException e) {
            send(response, HttpServletResponse.SC_BAD_REQUEST, ApiResponse.error(e.getMessage(), e.getMessage()));
        } catch (Exception e) {
            logger.warning("Unable to delete room: " + e.getMessage());
            send(response, HttpServletResponse.SC_INTERNAL_SERVER_ERROR, ApiResponse.error("ROOM_DELETE_ERROR", "Unable to delete room"));
        }
    }

    private SessionUserDTO currentUser(HttpServletRequest request) {
        return (SessionUserDTO) request.getSession(false).getAttribute("currentUser");
    }

    private UUID optionalPathId(HttpServletRequest request) {
        String pathInfo = request.getPathInfo();
        return pathInfo == null || pathInfo.equals("/") ? null : UUID.fromString(pathInfo.substring(1));
    }

    private UUID pathId(HttpServletRequest request) {
        UUID id = optionalPathId(request);
        if (id == null) {
            throw new IllegalArgumentException("REQUIRED_FIELD_MISSING");
        }
        return id;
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
