<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ page import="com.apartment.dto.SessionUserDTO" %>
<%
    SessionUserDTO u = (SessionUserDTO) session.getAttribute("currentUser");
    if(u==null){ response.sendRedirect(request.getContextPath()+"/login"); return; }
    String ctx = request.getContextPath();
%>
<!DOCTYPE html><html lang="vi">
<head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0">
<title>Staff List - Apartment Management</title>
<link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head>
<body>
<div class="app-shell">
<div class="promo-banner">Apartment Management System / Staff Management</div>
<nav class="top-nav">
<a class="brand-mark" href="<%=ctx%>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links">
<a class="nav-link" href="<%=ctx%>/admin/dashboard">Dashboard</a>
<a class="nav-link is-active" href="<%=ctx%>/admin/staff">Staff</a>
<a class="nav-link" href="<%=ctx%>/admin/residents">Residents</a>
<a class="nav-link" href="<%=ctx%>/admin/buildings">Buildings</a>
<a class="nav-link" href="<%=ctx%>/admin/notifications">Notifications</a>
</div>
<div class="nav-actions">
<span style="font-size:14px;color:var(--steel);display:flex;align-items:center;gap:6px;">
<span class="status-dot active"></span><%= u.getName() %></span>
<a class="pill pill-secondary pill-sm" href="<%=ctx%>/admin/profile">&#9881;</a>
<a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a>
</div></nav>
<div class="app-body">
<aside class="sidebar">
<div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/admin/staff"><span class="icon">&#128101;</span><span>Staff</span></a>
<a class="sidebar-item" href="<%=ctx%>/admin/residents"><span class="icon">&#128104;</span><span>Residents</span></a>
<a class="sidebar-item" href="<%=ctx%>/admin/buildings"><span class="icon">&#9962;</span><span>Buildings</span></a>
</div>
<div class="sidebar-section"><div class="sidebar-header">Management</div>
<a class="sidebar-item" href="<%=ctx%>/admin/notifications"><span class="icon">&#128276;</span><span>Notifications</span></a>
<a class="sidebar-item" href="<%=ctx%>/admin/resident-requests"><span class="icon">&#128203;</span><span>Requests</span></a>
<a class="sidebar-item" href="<%=ctx%>/admin/security-schedules"><span class="icon">&#128197;</span><span>Schedules</span></a>
<a class="sidebar-item" href="<%=ctx%>/admin/operational-data"><span class="icon">&#128202;</span><span>Operations</span></a>
</div>
<div class="sidebar-section"><div class="sidebar-header">Account</div>
<a class="sidebar-item" href="<%=ctx%>/admin/profile"><span class="icon">&#128100;</span><span>Profile</span></a>
<a class="sidebar-item" href="<%=ctx%>/logout"><span class="icon">&#128682;</span><span>Logout</span></a>
</div></aside>
<main class="main-content">
<div class="page-header">
<div><div class="eyebrow">Administration</div><h1 class="page-title">Staff Management</h1><p class="page-subtitle">Quan ly tai khoan nhan vien va phan quyen</p></div>
<div><a class="pill pill-accent" href="<%=ctx%>/admin/staff/create">+ Them nhan vien</a></div></div>
<div class="filter-bar">
<input class="text-input" type="text" placeholder="Tim kiem ten, email, phone..." style="min-width:260px;">
<select class="text-input"><option value="">Tat ca vai tro</option><option>Admin</option><option>BQL</option><option>Technician</option><option>Security</option><option>Finance</option></select>
<select class="text-input"><option value="">Tat ca trang thai</option><option>Active</option><option>Inactive</option></select>
<button class="pill pill-primary pill-sm">Tim</button></div>
<div class="table-wrap">
<table class="data-table">
<thead><tr><th>Nhan vien</th><th>Email</th><th>Vai tro</th><th>Trang thai</th><th>Ngay tao</th><th>Thao tac</th></tr></thead>
<tbody>
<tr><td><div style="display:flex;align-items:center;gap:10px;"><span style="width:32px;height:32px;border-radius:var(--radius-full);background:var(--surface);display:flex;align-items:center;justify-content:center;font-weight:600;font-size:13px;">AD</span><span>Admin User</span></div></td><td>admin@apartment.com</td><td><span class="badge badge-blue">ADMIN</span></td><td><span class="badge badge-green">ACTIVE</span></td><td>01/06/2026</td><td><div style="display:flex;gap:4px;"><a class="pill pill-ghost pill-sm" href="#">Xem</a><a class="pill pill-ghost pill-sm" href="#">Sua</a></div></td></tr>
<tr><td><div style="display:flex;align-items:center;gap:10px;"><span style="width:32px;height:32px;border-radius:var(--radius-full);background:var(--surface);display:flex;align-items:center;justify-content:center;font-weight:600;font-size:13px;">MB</span><span>Management Board</span></div></td><td>manager@example.com</td><td><span class="badge badge-blue">MANAGEMENT</span></td><td><span class="badge badge-green">ACTIVE</span></td><td>01/06/2026</td><td><div style="display:flex;gap:4px;"><a class="pill pill-ghost pill-sm" href="#">Xem</a><a class="pill pill-ghost pill-sm" href="#">Sua</a></div></td></tr>
<tr><td><div style="display:flex;align-items:center;gap:10px;"><span style="width:32px;height:32px;border-radius:var(--radius-full);background:var(--surface);display:flex;align-items:center;justify-content:center;font-weight:600;font-size:13px;">TC</span><span>Tech Support</span></div></td><td>tech@apartment.com</td><td><span class="badge badge-blue">TECHNICIAN</span></td><td><span class="badge badge-green">ACTIVE</span></td><td>02/06/2026</td><td><div style="display:flex;gap:4px;"><a class="pill pill-ghost pill-sm" href="#">Xem</a><a class="pill pill-ghost pill-sm" href="#">Sua</a></div></td></tr>
<tr><td><div style="display:flex;align-items:center;gap:10px;"><span style="width:32px;height:32px;border-radius:var(--radius-full);background:var(--surface);display:flex;align-items:center;justify-content:center;font-weight:600;font-size:13px;">SG</span><span>Security Guard 1</span></div></td><td>security@apartment.com</td><td><span class="badge badge-blue">SECURITY</span></td><td><span class="badge badge-red">INACTIVE</span></td><td>03/06/2026</td><td><div style="display:flex;gap:4px;"><a class="pill pill-ghost pill-sm" href="#">Xem</a><a class="pill pill-ghost pill-sm" href="#">Sua</a></div></td></tr>
</tbody></table></div>
<div class="pagination"><span class="is-active">1</span><a href="#">2</a><a href="#">3</a><a href="#">&rarr;</a></div>
</main></div></div>
</body></html>
