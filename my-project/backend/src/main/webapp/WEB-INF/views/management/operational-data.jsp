<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Operational Data - BQL</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Du lieu van hanh</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/management/operational-data">Operations</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Management</div><a class="sidebar-item is-active" href="<%=ctx%>/management/operational-data"><span class="icon">&#128202;</span><span>Operations</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Operations</div><h1 class="page-title">Du lieu van hanh</h1></div><div><button class="pill pill-accent">Luu</button></div></div>
<div class="filter-bar"><select class="text-input"><option>Thang 06/2026</option></select><select class="text-input"><option>Building A</option></select></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Can ho</th><th>Dien (kWh)</th><th>Nuoc (m3)</th><th>Phi DV</th><th>Phi SC</th></tr></thead>
<tbody><tr><td>A-101</td><td><input class="text-input" value="350" style="width:100px;"></td><td><input class="text-input" value="25" style="width:80px;"></td><td><input class="text-input" value="500000" style="width:120px;"></td><td><input class="text-input" value="0" style="width:100px;"></td></tr>
</tbody></table></div></main></div></div></body></html>
