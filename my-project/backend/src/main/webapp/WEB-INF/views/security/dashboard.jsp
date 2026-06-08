<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Security Dashboard - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Security</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/security/dashboard"><span class="brand-symbol">AM</span><span>Security</span></a>
<div class="nav-links"><a class="nav-link is-active" href="<%=ctx%>/security/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/security/schedules">Lich truc</a><a class="nav-link" href="<%=ctx%>/security/shift-exchanges">Doi ca</a><a class="nav-link" href="<%=ctx%>/security/move-schedules">Di chuyen</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar">
<div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item is-active" href="<%=ctx%>/security/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%=ctx%>/security/schedules"><span class="icon">&#128197;</span><span>Lich truc</span></a>
<a class="sidebar-item" href="<%=ctx%>/security/shift-exchanges"><span class="icon">&#128257;</span><span>Doi ca</span></a>
<a class="sidebar-item" href="<%=ctx%>/security/move-schedules"><span class="icon">&#128666;</span><span>Di chuyen cu dan</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Security Guard</div><h1 class="page-title">Dashboard</h1><p class="page-subtitle">Tong quan ca truc hom nay</p></div></div>
<div class="stats-grid">
<div class="stat-card"><div class="stat-value">Sang</div><div class="stat-label">Ca hom nay (06:00-12:00)</div></div>
<div class="stat-card"><div class="stat-value">Building A</div><div class="stat-label">Dia diem</div></div>
<div class="stat-card"><div class="stat-value">2</div><div class="stat-label">Lich di chuyen hom nay</div></div>
<div class="stat-card"><div class="stat-value">1</div><div class="stat-label">Thong bao chua xem</div></div></div>
<div class="content-grid-2">
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Truy cap nhanh</h3>
<a class="pill pill-primary" href="<%=ctx%>/security/schedules">Xem lich truc</a>
<a class="pill pill-secondary" href="<%=ctx%>/security/move-schedules">Quan ly di chuyen</a>
<a class="pill pill-secondary" href="<%=ctx%>/security/shift-exchanges/create">Xin doi ca</a></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Lich trinh hom nay</h3>
<div class="timeline"><div class="timeline-item"><div class="time">06:00 - 12:00</div><div class="desc">Ca sang - Building A</div></div>
<div class="timeline-item"><div class="time">07:00</div><div class="desc">Di chuyen: Tran Van A (move-in)</div></div></div></div></div>
</main></div></div></body></html>
