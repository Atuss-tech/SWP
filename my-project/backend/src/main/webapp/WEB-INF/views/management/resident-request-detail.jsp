<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Request Detail - BQL</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Yeu cau</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/management/resident-requests">Yeu cau</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" href="<%=ctx%>/management/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item is-active" href="<%=ctx%>/management/resident-requests"><span class="icon">&#128203;</span><span>Yeu cau</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Requests / #REQ-001</div><h1 class="page-title">Roi nuoc phong tam</h1></div><div><a class="pill pill-secondary pill-sm" href="<%=ctx%>/management/resident-requests">&#8592; Quay lai</a></div></div>
<div class="content-grid-2">
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Chi tiet</h3>
<p style="font-size:14px;margin-bottom:8px;"><strong>Cu dan:</strong> Tran Van A - A-101</p>
<p style="font-size:14px;margin-bottom:8px;"><strong>Loai:</strong> WATER</p>
<p style="font-size:14px;margin-bottom:8px;"><strong>Trang thai:</strong> <span class="badge badge-yellow">PENDING</span></p>
<p style="font-size:14px;color:var(--charcoal);">Phong tam bi roi nuoc tu bon rua tay.</p></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Thao tac</h3>
<button class="pill pill-accent" onclick="alert('Da duyet')">Duyet</button>
<button class="pill pill-danger" onclick="alert('Da tu choi')">Tu choi</button>
<div style="margin-top:12px;"><div class="form-group"><label class="form-label">Phan cong</label><select class="text-input"><option>Ky thuat A</option><option>Ky thuat B</option></select></div>
<button class="pill pill-primary" onclick="alert('Da phan cong')">Phan cong</button></div></div>
<div class="card" style="grid-column:1/-1;"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Lich su</h3>
<div class="timeline"><div class="timeline-item"><div class="time">05/06/2026</div><div class="desc">Gui yeu cau</div></div></div></div></div></main></div></div></body></html>
