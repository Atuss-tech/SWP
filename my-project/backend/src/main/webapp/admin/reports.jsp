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
<title>Reports - Apartment Management</title>
<link rel="stylesheet" href="<%= c %>/css/design-system.css">
</head>
<body>
<div class="app-shell">
<div class="promo-banner">Apartment Management System / Financial Reports</div>
<nav class="top-nav">
<a class="brand-mark" href="<%= c %>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links">
<a class="nav-link" href="<%= c %>/admin/dashboard">Dashboard</a>
<a class="nav-link is-active" href="<%= c %>/admin/reports">Reports</a>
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
<a class="sidebar-item is-active" href="<%= c %>/admin/reports"><span class="icon">&#128200;</span><span>Reports</span></a>
</div>
</aside>
<main class="main-content">
<div class="page-header">
<div><div class="eyebrow">Analytics</div><h1 class="page-title">Reports</h1><p class="page-subtitle">Overview of system metrics</p></div>
</div>
<div class="stats-grid">
<div class="stat-card"><div class="stat-value">--</div><div class="stat-label">Total Revenue</div></div>
<div class="stat-card"><div class="stat-value">--</div><div class="stat-label">Outstanding Debt</div></div>
<div class="stat-card"><div class="stat-value">--</div><div class="stat-label">Occupancy Rate</div></div>
<div class="stat-card"><div class="stat-value">--</div><div class="stat-label">Pending Requests</div></div>
</div>
<div class="card"><div class="empty-state"><div class="empty-icon">&#128200;</div><div class="empty-text">Report data coming soon</div><div class="empty-hint">Connect to database to see real metrics.</div></div></div>
</main>
</div>
</div>
</body>
</html>
