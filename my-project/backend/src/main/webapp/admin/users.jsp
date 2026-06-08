<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="com.apartment.dto.SessionUserDTO" %>
<%
    SessionUserDTO u = (SessionUserDTO) session.getAttribute("currentUser");
    if (u == null || !"ADMIN".equals(u.getRole())) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String c = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Users - Apartment Management</title>
    <link rel="stylesheet" href="<%= c %>/css/design-system.css">
</head>
<body>
<div class="app-shell">
    <div class="promo-banner">Apartment Management System / User Administration</div>
    <nav class="top-nav">
        <a class="brand-mark" href="<%= c %>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
        <div class="nav-links">
            <a class="nav-link" href="<%= c %>/admin/dashboard">Dashboard</a>
            <a class="nav-link" href="<%= c %>/admin/buildings">Buildings</a>
            <a class="nav-link is-active" href="<%= c %>/admin/users">Users</a>
        </div>
        <div class="nav-actions">
            <span style="font-size:14px;color:var(--steel);display:flex;align-items:center;gap:6px;">
                <span class="status-dot active"></span><%= u.getName() %>
            </span>
            <a class="pill pill-danger pill-sm" href="<%= c %>/logout">Logout</a>
        </div>
    </nav>
    <div class="app-body">
        <aside class="sidebar">
            <div class="sidebar-section">
                <div class="sidebar-header">Main</div>
                <a class="sidebar-item" href="<%= c %>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
                <a class="sidebar-item" href="<%= c %>/admin/buildings"><span class="icon">&#9962;</span><span>Buildings</span></a>
                <a class="sidebar-item is-active" href="<%= c %>/admin/users"><span class="icon">&#128101;</span><span>Users</span></a>
            </div>
            <div class="sidebar-section">
                <div class="sidebar-header">Admin</div>
                <a class="sidebar-item" href="<%= c %>/admin/floors"><span class="icon">&#127963;</span><span>Floors</span></a>
                <a class="sidebar-item" href="<%= c %>/admin/settings"><span class="icon">&#9881;</span><span>Settings</span></a>
            </div>
        </aside>
        <main class="main-content">
            <div class="page-header">
                <div>
                    <div class="eyebrow">Administration</div>
                    <h1 class="page-title">Users</h1>
                    <p class="page-subtitle">Manage system users and roles</p>
                </div>
                <div style="display:flex;gap:8px;">
                    <button class="pill pill-primary" onclick="alert('Add user form')">+ Add User</button>
                </div>
            </div>
            <div class="filter-bar">
                <input class="text-input" type="text" placeholder="Search by name, email, phone..." style="min-width:240px;">
                <select class="text-input" style="min-width:140px;">
                    <option>All Roles</option>
                    <option>ADMIN</option>
                    <option>MANAGEMENT</option>
                    <option>FINANCE</option>
                    <option>TECHNICIAN</option>
                    <option>GUARD</option>
                    <option>RESIDENT</option>
                </select>
                <select class="text-input" style="min-width:120px;">
                    <option>All Status</option>
                    <option>Active</option>
                    <option>Inactive</option>
                </select>
                <button class="pill pill-secondary pill-sm">Search</button>
            </div>
            <div class="table-wrap">
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Email</th>
                            <th>Phone</th>
                            <th>Role</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${not empty userList}">
                                <c:forEach var="usr" items="${userList}">
                                <tr>
                                    <td><strong>${usr.fullName}</strong></td>
                                    <td>${usr.email}</td>
                                    <td>${usr.phone}</td>
                                    <td><span class="badge badge-blue">${usr.role}</span></td>
                                    <td>
                                        <c:choose>
                                            <c:when test="${usr.status == 'ACTIVE'}">
                                                <span class="badge badge-green">Active</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge badge-red">Inactive</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </td>
                                    <td>
                                        <div style="display:flex;gap:6px;">
                                            <button class="pill pill-ghost pill-sm">Edit</button>
                                            <button class="pill pill-ghost pill-sm">Reset Pwd</button>
                                        </div>
                                    </td>
                                </tr>
                                </c:forEach>
                            </c:when>
                            <c:otherwise>
                                <tr>
                                    <td colspan="6">
                                        <div class="empty-state">
                                            <div class="empty-icon">&#128101;</div>
                                            <div class="empty-text">No users found</div>
                                            <div class="empty-hint">Add your first user to get started.</div>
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
