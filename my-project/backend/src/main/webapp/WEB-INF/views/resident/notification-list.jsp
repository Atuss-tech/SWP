<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Notifications - Resident</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Thong bao</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/resident/dashboard"><span class="brand-symbol">AM</span><span>My Apartment</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/resident/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/resident/notifications">Thong bao</a><a class="nav-link" href="<%=ctx%>/resident/requests">Yeu cau</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Services</div>
<a class="sidebar-item is-active" href="<%=ctx%>/resident/notifications"><span class="icon">&#128276;</span><span>Thong bao</span></a>
<a class="sidebar-item" href="<%=ctx%>/resident/requests"><span class="icon">&#128203;</span><span>Yeu cau</span></a>
<a class="sidebar-item" href="<%=ctx%>/resident/requests/create"><span class="icon">&#128221;</span><span>Tao yeu cau</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Notifications</div><h1 class="page-title">Thong bao</h1></div></div>
<div class="filter-bar"><select class="text-input"><option>Tat ca</option><option>Chua doc</option><option>Da doc</option></select></div>
<div style="display:flex;flex-direction:column;gap:8px;">
<div class="card" onclick="location.href='<%=ctx%>/resident/notifications/1'" style="cursor:pointer;display:flex;justify-content:space-between;align-items:center;">
<div><div style="display:flex;align-items:center;gap:8px;"><span style="width:8px;height:8px;border-radius:var(--radius-full);background:var(--brand-green);display:inline-block;"></span><strong>Thong bao thu phi thang 06</strong></div>
<p style="font-size:13px;color:var(--steel);margin-top:4px;">Thong bao ve phi dich vu thang 06/2026...</p></div>
<div style="text-align:right;"><span class="badge badge-red">URGENT</span><div style="font-size:12px;color:var(--stone);margin-top:4px;">08/06/2026</div></div></div>
<div class="card" onclick="location.href='<%=ctx%>/resident/notifications/2'" style="cursor:pointer;display:flex;justify-content:space-between;align-items:center;">
<div><div style="display:flex;align-items:center;gap:8px;"><span style="width:8px;height:8px;border-radius:var(--radius-full);background:var(--hairline);display:inline-block;"></span>Lich bao tri thang may</div>
<p style="font-size:13px;color:var(--steel);margin-top:4px;">Thang may Building A se bao tri ngay 10/06...</p></div>
<div style="text-align:right;"><span class="badge badge-yellow">NORMAL</span><div style="font-size:12px;color:var(--stone);margin-top:4px;">07/06/2026</div></div></div></div>
</main></div></div></body></html>
