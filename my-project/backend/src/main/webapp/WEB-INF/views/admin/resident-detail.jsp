<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Resident Detail - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Resident Detail</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/admin/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/admin/staff">Staff</a><a class="nav-link is-active" href="<%=ctx%>/admin/residents">Residents</a></div><div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar">
<div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" href="<%=ctx%>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item" href="<%=ctx%>/admin/staff"><span class="icon">&#128101;</span><span>Staff</span></a><a class="sidebar-item is-active" href="<%=ctx%>/admin/residents"><span class="icon">&#128104;</span><span>Residents</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Residents / #R-001</div><h1 class="page-title">Tran Van A</h1></div><div><a class="pill pill-secondary pill-sm" href="<%=ctx%>/admin/residents">&#8592; Quay lai</a></div></div>
<div class="content-grid-2">
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Thong tin cu dan</h3>
<table style="width:100%;font-size:14px;"><tr><td style="padding:8px 0;color:var(--steel);width:140px;">Ma cu dan</td><td style="padding:8px 0;">R-001</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Ho ten</td><td style="padding:8px 0;"><strong>Tran Van A</strong></td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Phone</td><td style="padding:8px 0;">0901234567</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Email</td><td style="padding:8px 0;">tranvana@email.com</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Loai</td><td style="padding:8px 0;"><span class="badge badge-green">Owner</span></td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Can ho</td><td style="padding:8px 0;">Building A - A-101</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Trang thai</td><td style="padding:8px 0;"><span class="badge badge-green">Active</span></td></tr></table></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Thao tac</h3><div style="display:flex;flex-direction:column;gap:8px;"><a class="pill pill-primary" href="<%=ctx%>/admin/residents/1/edit">Chinh sua thong tin</a><a class="pill pill-danger" href="#">Xoa cu dan</a></div></div>
<div class="card" style="grid-column:1/-1;"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Thanh vien gia dinh</h3>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ten</th><th>Quan he</th><th>Trang thai</th></tr></thead><tbody><tr><td>Nguyen Thi B</td><td>Vo</td><td><span class="badge badge-green">Active</span></td></tr><tr><td>Tran Van C</td><td>Con</td><td><span class="badge badge-green">Active</span></td></tr></tbody></table></div></div>
</div></main></div></div></body></html>
