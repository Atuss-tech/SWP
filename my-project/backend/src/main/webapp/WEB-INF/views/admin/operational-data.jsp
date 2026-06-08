<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Operational Data - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Operational Data</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/admin/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/admin/operational-data">Operations</a></div><div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Management</div><a class="sidebar-item is-active" href="<%=ctx%>/admin/operational-data"><span class="icon">&#128202;</span><span>Operations</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Administration</div><h1 class="page-title">Operational Data</h1><p class="page-subtitle">Nhap du lieu van hanh hang thang</p></div><div><button class="pill pill-accent" onclick="alert('Luu du lieu')">Luu du lieu</button></div></div>
<div class="filter-bar"><select class="text-input"><option>Building A</option><option>Building B</option></select>
<input class="text-input" type="month" value="2026-06" style="min-width:160px;">
<button class="pill pill-primary pill-sm">Tai du lieu</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ma can ho</th><th>Chi so dien (kWh)</th><th>Chi so nuoc (m3)</th><th>Phi dich vu</th><th>Phi sua chua</th><th>Ghi chu</th></tr></thead>
<tbody><tr><td>A-101</td><td><input class="text-input" type="number" value="350" style="width:100px;"></td><td><input class="text-input" type="number" value="25" style="width:80px;"></td><td><input class="text-input" type="number" value="500000" style="width:120px;"></td><td><input class="text-input" type="number" value="0" style="width:100px;"></td><td><input class="text-input" style="width:120px;"></td></tr>
<tr><td>A-102</td><td><input class="text-input" type="number" value="420" style="width:100px;"></td><td><input class="text-input" type="number" value="32" style="width:80px;"></td><td><input class="text-input" type="number" value="500000" style="width:120px;"></td><td><input class="text-input" type="number" value="200000" style="width:100px;"></td><td><input class="text-input" style="width:120px;" value="Sua voi nuoc"></td></tr>
</tbody></table></div>
</main></div></div></body></html>
