<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>My Schedule - Security</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Lich truc</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/security/dashboard"><span class="brand-symbol">AM</span><span>Security</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/security/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/security/schedules">Lich truc</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/security/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/security/schedules"><span class="icon">&#128197;</span><span>Lich truc</span></a>
<a class="sidebar-item" href="<%=ctx%>/security/shift-exchanges"><span class="icon">&#128257;</span><span>Doi ca</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Schedule</div><h1 class="page-title">Lich truc cua toi</h1></div>
<div style="display:flex;gap:4px;"><a class="pill pill-secondary pill-sm is-active" href="#">Tuan nay</a><a class="pill pill-secondary pill-sm" href="#">Thang nay</a></div></div>
<div class="filter-bar"><select class="text-input"><option>Tat ca trang thai</option><option>UPCOMING</option><option>ONGOING</option><option>COMPLETED</option></select></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ngay</th><th>Ca</th><th>Toa nha</th><th>Gio</th><th>Trang thai</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>08/06/2026</td><td>Sang</td><td>Building A</td><td>06:00-12:00</td><td><span class="badge badge-green">UPCOMING</span></td><td><a class="pill pill-ghost pill-sm" href="<%=ctx%>/security/shift-exchanges/create?scheduleId=1">Doi ca</a></td></tr>
<tr><td>09/06/2026</td><td>Chieu</td><td>Building B</td><td>12:00-18:00</td><td><span class="badge badge-green">UPCOMING</span></td><td><a class="pill pill-ghost pill-sm" href="#">Doi ca</a></td></tr>
</tbody></table></div></main></div></div></body></html>
