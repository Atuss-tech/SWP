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
<title>Settings - Apartment Management</title>
<link rel="stylesheet" href="<%= c %>/css/design-system.css">
</head>
<body>
<div class="app-shell">
<div class="promo-banner">Apartment Management System / Settings</div>
<nav class="top-nav">
<a class="brand-mark" href="<%= c %>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links">
<a class="nav-link" href="<%= c %>/admin/dashboard">Dashboard</a>
<% if ("ADMIN".equals(r)) { %><a class="nav-link" href="<%= c %>/admin/users">Users</a><% } %>
<a class="nav-link is-active" href="<%= c %>/admin/settings">Settings</a>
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
<a class="sidebar-item is-active" href="<%= c %>/admin/settings"><span class="icon">&#9881;</span><span>Settings</span></a>
</div>
</aside>
<main class="main-content">
<div class="page-header">
<div><div class="eyebrow">Configuration</div><h1 class="page-title">Settings</h1></div>
</div>
<div class="content-grid-2">
<div class="card"><h3 class="heading-5" style="margin-bottom:12px;">Notification Settings</h3>
<p class="body-sm text-steel" style="margin-bottom:16px;">Configure email and in-app notifications.</p>
<button class="pill pill-secondary pill-sm">Configure</button>
</div>
<div class="card"><h3 class="heading-5" style="margin-bottom:12px;">System Preferences</h3>
<p class="body-sm text-steel" style="margin-bottom:16px;">General system settings and defaults.</p>
<button class="pill pill-secondary pill-sm">Configure</button>
</div>
</div>
</main>
</div>
</div>
</body>
</html>
