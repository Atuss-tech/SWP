<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Security Schedule - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Security Schedule</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/admin/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/admin/security-schedules">Schedules</a><a class="nav-link" href="<%=ctx%>/admin/shift-change-requests">Shift Changes</a></div><div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Management</div><a class="sidebar-item is-active" href="<%=ctx%>/admin/security-schedules"><span class="icon">&#128197;</span><span>Schedules</span></a><a class="sidebar-item" href="<%=ctx%>/admin/shift-change-requests"><span class="icon">&#128257;</span><span>Shift Changes</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Administration</div><h1 class="page-title">Security Schedule</h1><p class="page-subtitle">Quan ly lich truc bao ve</p></div><div><button class="pill pill-accent" onclick="alert('Them ca moi')">+ Tao ca moi</button></div></div>
<div class="tabs"><a class="tab-item is-active" href="#">Danh sach ca truc</a><a class="tab-item" href="#">Lich bao ve</a><a class="tab-item" href="#">Phan cong</a></div>
<div class="filter-bar"><select class="text-input"><option>Tat ca toa nha</option><option>Building A</option><option>Building B</option></select>
<select class="text-input"><option>Tat ca trang thai</option><option>UPCOMING</option><option>ONGOING</option><option>COMPLETED</option></select>
<button class="pill pill-primary pill-sm">Loc</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ngay</th><th>Ca</th><th>Bao ve</th><th>Toa nha</th><th>Gio bat dau</th><th>Gio ket thuc</th><th>Trang thai</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>08/06/2026</td><td>Sang</td><td>Nguyen Van B</td><td>Building A</td><td>06:00</td><td>12:00</td><td><span class="badge badge-green">UPCOMING</span></td><td><a class="pill pill-ghost pill-sm" href="#">Sua</a></td></tr>
<tr><td>08/06/2026</td><td>Chieu</td><td>Le Van C</td><td>Building A</td><td>12:00</td><td>18:00</td><td><span class="badge badge-green">UPCOMING</span></td><td><a class="pill pill-ghost pill-sm" href="#">Sua</a></td></tr>
<tr><td>08/06/2026</td><td>Toi</td><td>Pham Van D</td><td>Building B</td><td>18:00</td><td>00:00</td><td><span class="badge badge-yellow">ONGOING</span></td><td><a class="pill pill-ghost pill-sm" href="#">Sua</a></td></tr>
</tbody></table></div>
</main></div></div></body></html>
