<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Move Schedule - Security</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Di chuyen cu dan</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/security/dashboard"><span class="brand-symbol">AM</span><span>Security</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/security/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/security/move-schedules">Di chuyen</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/security/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/security/move-schedules"><span class="icon">&#128666;</span><span>Di chuyen</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Move Management</div><h1 class="page-title">Lich di chuyen cu dan</h1></div></div>
<div class="filter-bar"><select class="text-input"><option>Tat ca ngay</option><option>Hom nay</option><option>Tuan nay</option></select>
<select class="text-input"><option>Tat ca loai</option><option>MOVE_IN</option><option>MOVE_OUT</option></select>
<select class="text-input"><option>Tat ca trang thai</option><option>PENDING</option><option>COMPLETED</option></select>
<button class="pill pill-primary pill-sm">Loc</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Cu dan</th><th>Phone</th><th>Can ho</th><th>Loai</th><th>Ngay</th><th>Gio</th><th>Trang thai</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>Tran Van A</td><td>0901234567</td><td>A-101</td><td><span class="badge badge-green">MOVE_IN</span></td><td>08/06/2026</td><td>07:00-09:00</td><td><span class="badge badge-yellow">PENDING</span></td><td>
<select class="text-input" style="width:auto;min-width:120px;" onchange="if(this.value)alert('Cap nhat: '+this.value)"><option value="">Cap nhat...</option><option>IN_PROGRESS</option><option>COMPLETED</option></select>
</td></tr></tbody></table></div></main></div></div></body></html>
