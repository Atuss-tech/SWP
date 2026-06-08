<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>My Building - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Toa nha</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/management/my-building">Toa nha</a><a class="nav-link" href="<%=ctx%>/management/residents">Cu dan</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/management/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/management/my-building"><span class="icon">&#9962;</span><span>Toa nha</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/floors-rooms"><span class="icon">&#127963;</span><span>Tang/Phong</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/residents"><span class="icon">&#128104;</span><span>Cu dan</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Management</div><h1 class="page-title">Building A</h1><p class="page-subtitle">123 Duong Le Loi, Quan 1</p></div></div>
<div class="card"><div class="stats-grid" style="margin-bottom:0;">
<div class="stat-card"><div class="stat-value">12</div><div class="stat-label">Tang</div></div>
<div class="stat-card"><div class="stat-value">48</div><div class="stat-label">Can ho</div></div>
<div class="stat-card"><div class="stat-value">42</div><div class="stat-label">Cu dan</div></div>
<div class="stat-card"><div class="stat-value"><span class="badge badge-green">ACTIVE</span></div><div class="stat-label">Trang thai</div></div></div></div>
</main></div></div></body></html>
