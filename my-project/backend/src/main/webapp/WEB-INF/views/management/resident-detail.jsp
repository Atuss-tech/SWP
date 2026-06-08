<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Resident Detail - BQL</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Resident Detail</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/management/residents">Cu dan</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" href="<%=ctx%>/management/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item is-active" href="<%=ctx%>/management/residents"><span class="icon">&#128104;</span><span>Cu dan</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Residents / #R-001</div><h1 class="page-title">Tran Van A</h1></div><div><a class="pill pill-secondary pill-sm" href="<%=ctx%>/management/residents">&#8592; Quay lai</a></div></div>
<div class="card" style="max-width:640px;">
<table style="width:100%;font-size:14px;"><tr><td style="padding:8px 0;color:var(--steel);width:140px;">Ho ten</td><td style="padding:8px 0;"><strong>Tran Van A</strong></td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Phone</td><td style="padding:8px 0;">0901234567</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Email</td><td style="padding:8px 0;">tranvana@email.com</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Loai</td><td style="padding:8px 0;"><span class="badge badge-green">Owner</span></td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Can ho</td><td style="padding:8px 0;">A-101</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Trang thai</td><td style="padding:8px 0;"><span class="badge badge-green">Active</span></td></tr></table>
<div style="margin-top:16px;display:flex;gap:8px;"><a class="pill pill-primary" href="#">Chinh sua</a><a class="pill pill-danger" href="#">Xoa</a></div></div></main></div></div></body></html>
