<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Technician Dashboard - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Ky thuat</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/technician/dashboard"><span class="brand-symbol">AM</span><span>Technician</span></a>
<div class="nav-links"><a class="nav-link is-active" href="<%=ctx%>/technician/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/technician/requests">Yeu cau</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item is-active" href="<%=ctx%>/technician/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%=ctx%>/technician/requests"><span class="icon">&#128203;</span><span>Yeu cau sua chua</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Technician</div><h1 class="page-title">Dashboard</h1><p class="page-subtitle">Tong quan cong viec</p></div></div>
<div class="stats-grid">
<div class="stat-card"><div class="stat-value">3</div><div class="stat-label">Dang xu ly</div></div>
<div class="stat-card"><div class="stat-value">2</div><div class="stat-label">Cho tiep nhan</div></div>
<div class="stat-card"><div class="stat-value">1</div><div class="stat-label">Hoan thanh hom nay</div></div></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Yeu cau dang xu ly</h3>
<div class="timeline"><div class="timeline-item"><div class="time">REQ-003</div><div class="desc">May bom nuoc hong - A-201 - <a class="pill pill-ghost pill-sm" href="<%=ctx%>/technician/requests/3">Cap nhat</a></div></div>
<div class="timeline-item"><div class="time">REQ-001</div><div class="desc">Roi nuoc phong tam - A-101 - <a class="pill pill-ghost pill-sm" href="<%=ctx%>/technician/requests/1">Cap nhat</a></div></div></div></div>
</main></div></div></body></html>
