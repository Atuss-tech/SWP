<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="com.apartment.dto.SessionUserDTO" %>
<%
    SessionUserDTO u = (SessionUserDTO) session.getAttribute("currentUser");
    if (u == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    String c = request.getContextPath();
    String r = u.getRole();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Buildings - Apartment Management</title>
    <link rel="stylesheet" href="<%= c %>/css/design-system.css">
</head>
<body>
<div class="app-shell">
    <div class="promo-banner">Apartment Management System / Building Management</div>

    <nav class="top-nav" aria-label="Primary navigation">
        <a class="brand-mark" href="<%= c %>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
        <div class="nav-links">
            <a class="nav-link" href="<%= c %>/admin/dashboard">Dashboard</a>
            <a class="nav-link is-active" href="<%= c %>/admin/buildings">Buildings</a>
            <a class="nav-link" href="<%= c %>/admin/rooms">Rooms</a>
            <% if ("ADMIN".equals(r)) { %><a class="nav-link" href="<%= c %>/admin/users">Users</a><% } %>
        </div>
        <div class="nav-actions">
            <span style="font-size:14px;color:var(--steel);display:flex;align-items:center;gap:6px;">
                <span class="status-dot active"></span><%= u.getName() %>
            </span>
            <a class="pill pill-danger pill-sm" href="<%= c %>/logout">Logout</a>
        </div>
    </nav>

    <div class="app-body">
        <aside class="sidebar" aria-label="Sidebar">
            <div class="sidebar-section">
                <div class="sidebar-header">Main</div>
                <a class="sidebar-item" href="<%= c %>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
                <a class="sidebar-item is-active" href="<%= c %>/admin/buildings"><span class="icon">&#9962;</span><span>Buildings</span></a>
                <a class="sidebar-item" href="<%= c %>/admin/rooms"><span class="icon">&#128716;</span><span>Rooms</span></a>
            </div>
            <% if ("ADMIN".equals(r)) { %>
            <div class="sidebar-section">
                <div class="sidebar-header">Admin</div>
                <a class="sidebar-item" href="<%= c %>/admin/users"><span class="icon">&#128101;</span><span>Users</span></a>
                <a class="sidebar-item" href="<%= c %>/admin/floors"><span class="icon">&#127963;</span><span>Floors</span></a>
                <a class="sidebar-item" href="<%= c %>/admin/settings"><span class="icon">&#9881;</span><span>Settings</span></a>
            </div>
            <% } %>
        </aside>

        <main class="main-content">
            <div class="page-header">
                <div>
                    <div class="eyebrow">Facility management</div>
                    <h1 class="page-title">Buildings</h1>
                    <p class="page-subtitle">Manage all buildings in the system</p>
                </div>
                <div style="display:flex;gap:8px;">
                    <button class="pill pill-primary" onclick="alert('Add building form')">+ Add Building</button>
                </div>
            </div>

            <!-- Filter -->
            <div class="filter-bar">
                <input class="text-input" type="text" placeholder="Search buildings..." style="min-width:240px;">
                <select class="text-input" style="min-width:140px;">
                    <option>All Status</option>
                    <option>Active</option>
                    <option>Inactive</option>
                </select>
                <button class="pill pill-secondary pill-sm">Search</button>
            </div>

            <!-- Table -->
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Address</th>
                            <th>Floors</th>
                            <th>Rooms</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty buildings}">
                                <c:forEach var="b" items="${buildings}">
                                <tr>
                                    <td><strong>${b.name}</strong></td>
                                    <td>${b.address}</td>
                                    <td>${b.totalFloors}</td>
                                    <td>${b.totalRooms}</td>
                                    <td><span class="badge badge-green">Active</span></td>
                                    <td>
                                        <div style="display:flex;gap:6px;">
                                            <button class="pill pill-ghost pill-sm">View</button>
                                            <button class="pill pill-ghost pill-sm">Edit</button>
                                        </div>
                                    </td>
                                </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="6">
                                        <div class="empty-state">
                                            <div class="empty-icon">&#9962;</div>
                                            <div class="empty-text">No buildings found</div>
                                            <div class="empty-hint">Add your first building to get started.</div>
                                        </div>
                                    </td>
                                </tr>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </main>
    </div>
</div>
</body>
</html>
