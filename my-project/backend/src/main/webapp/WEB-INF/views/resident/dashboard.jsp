<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Resident Dashboard - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Resident Portal</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/resident/dashboard"><span class="brand-symbol">AM</span><span>My Apartment</span></a>
<div class="nav-links"><a class="nav-link is-active" href="<%=ctx%>/resident/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/resident/fees">Phi</a><a class="nav-link" href="<%=ctx%>/resident/requests">Yeu cau</a><a class="nav-link" href="<%=ctx%>/resident/notifications">Thong bao</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-secondary pill-sm" href="<%=ctx%>/resident/profile">&#128100;</a><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar">
<div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item is-active" href="<%=ctx%>/resident/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%=ctx%>/resident/fees"><span class="icon">&#128176;</span><span>Phi & Hoa don</span></a>
<a class="sidebar-item" href="<%=ctx%>/resident/payments"><span class="icon">&#128179;</span><span>Lich su thanh toan</span></a></div>
<div class="sidebar-section"><div class="sidebar-header">Services</div>
<a class="sidebar-item" href="<%=ctx%>/resident/requests"><span class="icon">&#128203;</span><span>Yeu cau cua toi</span></a>
<a class="sidebar-item" href="<%=ctx%>/resident/requests/create"><span class="icon">&#128221;</span><span>Tao yeu cau</span></a>
<a class="sidebar-item" href="<%=ctx%>/resident/notifications"><span class="icon">&#128276;</span><span>Thong bao</span></a></div>
<div class="sidebar-section"><div class="sidebar-header">Account</div>
<a class="sidebar-item" href="<%=ctx%>/resident/profile"><span class="icon">&#128100;</span><span>Ho so</span></a>
<a class="sidebar-item" href="<%=ctx%>/logout"><span class="icon">&#128682;</span><span>Logout</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Resident Portal</div><h1 class="page-title">Xin chao, <%=u.getName()%></h1><p class="page-subtitle">Can ho A-101 - Building A</p></div></div>
<div class="stats-grid">
<div class="stat-card"><div class="stat-value">2,500,000</div><div class="stat-label">Phi thang 06</div></div>
<div class="stat-card"><div class="stat-value"><span style="color:var(--brand-error);font-size:32px;font-weight:600;">2,500,000</span></div><div class="stat-label">Con no</div></div>
<div class="stat-card"><div class="stat-value">3</div><div class="stat-label">Thong bao chua doc</div></div>
<div class="stat-card"><div class="stat-value">1</div><div class="stat-label">Yeu cau dang xu ly</div></div></div>
<div class="content-grid-2">
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Truy cap nhanh</h3>
<a class="pill pill-primary" href="<%=ctx%>/resident/fees">Xem phi & hoa don</a>
<a class="pill pill-secondary" href="<%=ctx%>/resident/requests/create">Gui yeu cau moi</a>
<a class="pill pill-secondary" href="<%=ctx%>/resident/notifications">Xem thong bao</a></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Hoat dong gan day</h3>
<div class="timeline"><div class="timeline-item"><div class="time">08/06</div><div class="desc">Da xem thong bao <strong>Thu phi thang 06</strong></div></div>
<div class="timeline-item"><div class="time">05/06</div><div class="desc">Gui yeu cau <strong>Sua voi nuoc</strong></div></div></div></div></div>
</main></div></div></body></html>
