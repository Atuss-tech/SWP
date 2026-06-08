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
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Rooms - Apartment Management</title>
<link rel="stylesheet" href="<%= c %>/css/design-system.css">
</head>
<body>
<div class="app-shell">
<div class="promo-banner">Apartment Management System / Room Management</div>
<nav class="top-nav">
<a class="brand-mark" href="<%= c %>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links">
<a class="nav-link" href="<%= c %>/admin/dashboard">Dashboard</a>
<a class="nav-link" href="<%= c %>/admin/buildings">Buildings</a>
<a class="nav-link is-active" href="<%= c %>/admin/rooms">Rooms</a>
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
<a class="sidebar-item is-active" href="<%= c %>/admin/rooms"><span class="icon">&#128716;</span><span>Rooms</span></a>
</div>
</aside>
<main class="main-content">
<div class="page-header">
<div><div class="eyebrow">Facility management</div><h1 class="page-title">Rooms</h1><p class="page-subtitle">Manage all rooms and apartments</p></div>
<div style="display:flex;gap:8px;"><button class="pill pill-primary" onclick="alert('Add room form')">+ Add Room</button></div>
</div>
<div class="filter-bar">
<input class="text-input" type="text" placeholder="Search rooms..." style="min-width:200px;">
<select class="text-input" style="min-width:140px;"><option>All Buildings</option></select>
<select class="text-input" style="min-width:120px;"><option>All Status</option><option>Vacant</option><option>Occupied</option><option>Maintenance</option></select>
<button class="pill pill-secondary pill-sm">Search</button>
</div>
<div class="table-wrap">
<table class="data-table">
<thead><tr><th>Room ID</th><th>Building</th><th>Floor</th><th>Type</th><th>Area</th><th>Status</th><th>Actions</th></tr></thead>
<tbody>
<c:choose>
<c:when test="${not empty rooms}">
<c:forEach var="rm" items="${rooms}">
<tr><td><strong>${rm.roomNumber}</strong></td><td>${rm.buildingName}</td><td>${rm.floorNumber}</td><td>${rm.type}</td><td>${rm.area} m²</td>
<td><span class="badge badge-green">${rm.status}</span></td>
<td><div style="display:flex;gap:6px;"><button class="pill pill-ghost pill-sm">View</button><button class="pill pill-ghost pill-sm">Edit</button></div></td></tr>
</c:forEach>
</c:when>
<c:otherwise>
<tr><td colspan="7"><div class="empty-state"><div class="empty-icon">&#128716;</div><div class="empty-text">No rooms found</div><div class="empty-hint">Add your first room.</div></div></td></tr>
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
