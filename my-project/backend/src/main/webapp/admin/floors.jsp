<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<%@ page import="com.apartment.dto.SessionUserDTO" %>
<%
    SessionUserDTO u = (SessionUserDTO) session.getAttribute("currentUser");
    if (u == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }
    String c = request.getContextPath();
    String r = u.getRole();
%>
<!DOCTYPE html>
<html lang="vi">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Floors - Apartment Management</title>
<link rel="stylesheet" href="<%= c %>/css/design-system.css">
</head>
<body>
<div class="app-shell">
<div class="promo-banner">Apartment Management System / Floor Management</div>
<nav class="top-nav">
<a class="brand-mark" href="<%= c %>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links">
<a class="nav-link" href="<%= c %>/admin/dashboard">Dashboard</a>
<a class="nav-link is-active" href="<%= c %>/admin/floors">Floors</a>
<a class="nav-link" href="<%= c %>/admin/rooms">Rooms</a>
<% if ("ADMIN".equals(r)) { %><a class="nav-link" href="<%= c %>/admin/users">Users</a><% } %>
</div>
<div class="nav-actions">
<span style="font-size:14px;color:var(--steel);display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%= u.getName() %></span>
<a class="pill pill-danger pill-sm" href="<%= c %>/logout">Logout</a>
</div>
</nav>
<div class="app-body">
<aside class="sidebar">
<div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%= c %>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%= c %>/admin/buildings"><span class="icon">&#9962;</span><span>Buildings</span></a>
<a class="sidebar-item is-active" href="<%= c %>/admin/floors"><span class="icon">&#127963;</span><span>Floors</span></a>
<a class="sidebar-item" href="<%= c %>/admin/rooms"><span class="icon">&#128716;</span><span>Rooms</span></a>
</div>
</aside>
<main class="main-content">
<div class="page-header">
<div><div class="eyebrow">Facility management</div><h1 class="page-title">Floors</h1><p class="page-subtitle">Manage building floors</p></div>
<div style="display:flex;gap:8px;"><button class="pill pill-primary" onclick="alert('Add floor form')">+ Add Floor</button></div>
</div>
<div class="filter-bar">
<select class="text-input" style="min-width:200px;"><option>Select Building...</option></select>
<button class="pill pill-secondary pill-sm">Filter</button>
</div>
<div class="table-wrap">
<table class="data-table">
<thead><tr><th>Floor Number</th><th>Building</th><th>Rooms</th><th>Status</th><th>Actions</th></tr></thead>
<tbody>
<c:choose>
<c:when test="${not empty floors}">
<c:forEach var="f" items="${floors}">
<tr><td><strong>${f.floorNumber}</strong></td><td>${f.buildingName}</td><td>${f.totalRooms}</td><td><span class="badge badge-green">Active</span></td>
<td><div style="display:flex;gap:6px;"><button class="pill pill-ghost pill-sm">Edit</button><button class="pill pill-ghost pill-sm">View Rooms</button></div></td></tr>
</c:forEach>
</c:when>
<c:otherwise>
<tr><td colspan="5"><div class="empty-state"><div class="empty-icon">&#127963;</div><div class="empty-text">No floors found</div><div class="empty-hint">Add your first floor.</div></div></td></tr>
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
