<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<%@ page import="com.apartment.dto.SessionUserDTO" %>
<%
    SessionUserDTO currentUser = (SessionUserDTO) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect(request.getContextPath() + "/login");
        return;
    }
    String ctx = request.getContextPath();
    String role = currentUser.getRole();
    String name = currentUser.getName();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Apartment Management</title>
    <link rel="stylesheet" href="<%= ctx %>/css/design-system.css">
</head>
<body>
<div class="app-shell">

    <!-- Promo Banner -->
    <div class="promo-banner">Apartment Management System / Executive operations layer</div>

    <!-- Top Navigation -->
    <nav class="top-nav" aria-label="Primary navigation">
        <a class="brand-mark" href="<%= ctx %>/admin/dashboard">
            <span class="brand-symbol">AM</span>
            <span>Apartment Manager</span>
        </a>

        <div class="nav-links">
            <a class="nav-link is-active" href="<%= ctx %>/admin/dashboard">Dashboard</a>
            <a class="nav-link" href="<%= ctx %>/admin/buildings">Buildings</a>
            <a class="nav-link" href="<%= ctx %>/admin/rooms">Rooms</a>
            <% if ("ADMIN".equals(role)) { %>
            <a class="nav-link" href="<%= ctx %>/admin/users">Users</a>
            <% } %>
            <a class="nav-link" href="<%= ctx %>/admin/reports">Reports</a>
        </div>

        <div class="nav-actions">
            <span style="font-size:14px;color:var(--steel);display:flex;align-items:center;gap:6px;">
                <span class="status-dot active"></span><%= name %>
            </span>
            <a class="pill pill-secondary pill-sm" href="<%= ctx %>/admin/settings">
                <span>&#9881;</span> Settings
            </a>
            <a class="pill pill-danger pill-sm" href="<%= ctx %>/logout">Logout</a>
        </div>
    </nav>

    <!-- Body -->
    <div class="app-body">

        <!-- Sidebar -->
        <aside class="sidebar" aria-label="Sidebar navigation">
            <div class="sidebar-section">
                <div class="sidebar-header">Main</div>
                <a class="sidebar-item is-active" href="<%= ctx %>/admin/dashboard">
                    <span class="icon">&#9632;</span> <span>Dashboard</span>
                </a>
                <a class="sidebar-item" href="<%= ctx %>/admin/buildings">
                    <span class="icon">&#9962;</span> <span>Buildings</span>
                </a>
                <a class="sidebar-item" href="<%= ctx %>/admin/rooms">
                    <span class="icon">&#128716;</span> <span>Rooms</span>
                </a>
                <a class="sidebar-item" href="<%= ctx %>/admin/reports">
                    <span class="icon">&#128200;</span> <span>Reports</span>
                </a>
            </div>

            <% if ("ADMIN".equals(role)) { %>
            <div class="sidebar-section">
                <div class="sidebar-header">Administration</div>
                <a class="sidebar-item" href="<%= ctx %>/admin/users">
                    <span class="icon">&#128101;</span> <span>Users</span>
                </a>
                <a class="sidebar-item" href="<%= ctx %>/admin/floors">
                    <span class="icon">&#127963;</span> <span>Floors</span>
                </a>
                <a class="sidebar-item" href="<%= ctx %>/admin/settings">
                    <span class="icon">&#9881;</span> <span>Settings</span>
                </a>
            </div>
            <% } %>

            <div class="sidebar-section">
                <div class="sidebar-header">Account</div>
                <a class="sidebar-item" href="<%= ctx %>/admin/profile">
                    <span class="icon">&#128100;</span> <span>Profile</span>
                </a>
                <a class="sidebar-item" href="<%= ctx %>/logout">
                    <span class="icon">&#128682;</span> <span>Logout</span>
                </a>
            </div>
        </aside>

        <!-- Main Content -->
        <main class="main-content">
            <div class="page-header">
                <div>
                    <div class="eyebrow">Live command center</div>
                    <h1 class="page-title">Welcome, <%= name %>.</h1>
                    <p class="page-subtitle">Role: <%= role %> &middot; <%= new java.text.SimpleDateFormat("EEEE, MMMM d, yyyy").format(new java.util.Date()) %></p>
                </div>
                <div style="display:flex;gap:8px;">
                    <a class="pill pill-secondary pill-sm" href="<%= ctx %>/admin/buildings">Manage Buildings</a>
                    <a class="pill pill-accent pill-sm" href="<%= ctx %>/admin/reports">View Reports</a>
                </div>
            </div>

            <!-- Stats -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-value">--</div>
                    <div class="stat-label">Total Buildings</div>
                </div>
                <div class="stat-card">
                    <div class="stat-value">--</div>
                    <div class="stat-label">Total Rooms</div>
                </div>
                <div class="stat-card">
                    <div class="stat-value">--</div>
                    <div class="stat-label">Active Residents</div>
                </div>
                <div class="stat-card">
                    <div class="stat-value">--</div>
                    <div class="stat-label">Pending Requests</div>
                </div>
            </div>

            <!-- Quick Actions & Recent -->
            <div class="content-grid-2">
                <div class="card">
                    <h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Quick Actions</h3>
                    <div style="display:flex;flex-direction:column;gap:8px;">
                        <a class="pill pill-primary" href="<%= ctx %>/admin/buildings">&#43; Add New Building</a>
                        <a class="pill pill-secondary" href="<%= ctx %>/admin/users">&#43; Add New User</a>
                        <a class="pill pill-secondary" href="<%= ctx %>/admin/reports">Generate Report</a>
                    </div>
                </div>

                <div class="card">
                    <h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Recent Activity</h3>
                    <div class="timeline">
                        <div class="timeline-item">
                            <div class="time">Just now</div>
                            <div class="desc">System ready. Waiting for data.</div>
                        </div>
                        <div class="timeline-item">
                            <div class="time"><%= new java.text.SimpleDateFormat("HH:mm").format(new java.util.Date()) %></div>
                            <div class="desc">User <strong><%= name %></strong> logged in</div>
                        </div>
                    </div>
                </div>
            </div>
        </main>
    </div>
</div>
</body>
</html>
