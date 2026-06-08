<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>BQL Dashboard - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Ban quan ly</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link is-active" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/management/my-building">Toa nha</a><a class="nav-link" href="<%=ctx%>/management/residents">Cu dan</a><a class="nav-link" href="<%=ctx%>/management/notifications">Thong bao</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar">
<div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item is-active" href="<%=ctx%>/management/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/my-building"><span class="icon">&#9962;</span><span>Toa nha</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/floors-rooms"><span class="icon">&#127963;</span><span>Tang/Phong</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/residents"><span class="icon">&#128104;</span><span>Cu dan</span></a></div>
<div class="sidebar-section"><div class="sidebar-header">Management</div>
<a class="sidebar-item" href="<%=ctx%>/management/notifications"><span class="icon">&#128276;</span><span>Thong bao</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/resident-requests"><span class="icon">&#128203;</span><span>Yeu cau</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/operational-data"><span class="icon">&#128202;</span><span>Du lieu van hanh</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Management Board</div><h1 class="page-title">Dashboard</h1><p class="page-subtitle">Tong quan toa nha duoc phan cong</p></div></div>
<div class="stats-grid">
<div class="stat-card"><div class="stat-value">A</div><div class="stat-label">Toa nha quan ly</div></div>
<div class="stat-card"><div class="stat-value">12</div><div class="stat-label">So tang</div></div>
<div class="stat-card"><div class="stat-value">48</div><div class="stat-label">So can ho</div></div>
<div class="stat-card"><div class="stat-value">5</div><div class="stat-label">Yeu cau dang cho</div></div></div>
<div class="content-grid-2">
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Quick Actions</h3>
<div style="display:flex;flex-direction:column;gap:8px;">
<a class="pill pill-primary" href="<%=ctx%>/management/residents">Quan ly cu dan</a>
<a class="pill pill-secondary" href="<%=ctx%>/management/notifications/create">Gui thong bao</a>
<a class="pill pill-secondary" href="<%=ctx%>/management/operational-data">Nhap du lieu van hanh</a></div></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Hoat dong gan day</h3>
<div class="timeline"><div class="timeline-item"><div class="time">Hom nay</div><div class="desc">Cu dan <strong>Tran Van A</strong> gui yeu cau sua nuoc</div></div>
<div class="timeline-item"><div class="time">Hom qua</div><div class="desc">Da duyet yeu cau cua <strong>Le Thi C</strong></div></div></div></div></div>
</main></div></div></body></html>
