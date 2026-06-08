<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Staff Detail - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management System / Staff Detail</div>
<nav class="top-nav"><a class="brand-mark" ><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" >Dashboard</a><a class="nav-link is-active" >Staff</a><a class="nav-link" >Residents</a><a class="nav-link" >Buildings</a></div><div class="nav-actions"><span style="font-size:14px;color:var(--steel);display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-secondary pill-sm" >&#9881;</a><a class="pill pill-danger pill-sm" >Logout</a></div></nav>
<div class="app-body"><aside class="sidebar">
<div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" ><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item" ><span class="icon">&#128101;</span><span>Staff</span></a><a class="sidebar-item" ><span class="icon">&#128104;</span><span>Residents</span></a><a class="sidebar-item" ><span class="icon">&#9962;</span><span>Buildings</span></a></div>
<div class="sidebar-section"><div class="sidebar-header">Management</div><a class="sidebar-item" ><span class="icon">&#128276;</span><span>Notifications</span></a><a class="sidebar-item" ><span class="icon">&#128203;</span><span>Requests</span></a><a class="sidebar-item" ><span class="icon">&#128197;</span><span>Schedules</span></a><a class="sidebar-item" ><span class="icon">&#128202;</span><span>Operations</span></a></div>
<div class="sidebar-section"><div class="sidebar-header">Account</div><a class="sidebar-item" ><span class="icon">&#128100;</span><span>Profile</span></a><a class="sidebar-item" ><span class="icon">&#128682;</span><span>Logout</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Staff / #001</div><h1 class="page-title">Admin User</h1><p class="page-subtitle">admin@apartment.com</p></div><div style="display:flex;gap:8px;"><a class="pill pill-secondary pill-sm" >&#8592; Quay lai</a></div></div>
<div class="content-grid-2">
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Thong tin co ban</h3>
<table style="width:100%;font-size:14px;"><tr><td style="padding:8px 0;color:var(--steel);width:140px;">Ho ten</td><td style="padding:8px 0;"><strong>Admin User</strong></td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Email</td><td style="padding:8px 0;">admin@apartment.com</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">So dien thoai</td><td style="padding:8px 0;">0123456789</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Vai tro</td><td style="padding:8px 0;"><span class="badge badge-blue">ADMIN</span></td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Trang thai</td><td style="padding:8px 0;"><span class="badge badge-green">ACTIVE</span></td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Ngay tao</td><td style="padding:8px 0;">01/06/2026</td></tr></table></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Thao tac</h3>
<div style="display:flex;flex-direction:column;gap:8px;"><a class="pill pill-primary" >Chinh sua thong tin</a><a class="pill pill-secondary" href="#">Reset mat khau</a><a class="pill pill-danger" href="#">Vo hieu hoa tai khoan</a></div></div>
<div class="card" style="grid-column:1/-1;"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Lich su hoat dong</h3>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Thoi gian</th><th>Hanh dong</th><th>IP</th></tr></thead><tbody><tr><td>08/06/2026 01:00</td><td>Dang nhap</td><td>127.0.0.1</td></tr></tbody></table></div></div>
</div></main></div></div></body></html>
