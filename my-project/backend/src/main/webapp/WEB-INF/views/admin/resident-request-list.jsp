<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Resident Requests - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Resident Requests</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/admin/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/admin/staff">Staff</a><a class="nav-link" href="<%=ctx%>/admin/residents">Residents</a><a class="nav-link is-active" href="<%=ctx%>/admin/resident-requests">Requests</a></div><div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" href="<%=ctx%>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item is-active" href="<%=ctx%>/admin/resident-requests"><span class="icon">&#128203;</span><span>Requests</span></a><a class="sidebar-item" href="<%=ctx%>/admin/notifications"><span class="icon">&#128276;</span><span>Notifications</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Management</div><h1 class="page-title">Resident Requests</h1><p class="page-subtitle">Quan ly yeu cau tu cu dan</p></div></div>
<div class="filter-bar"><input class="text-input" type="text" placeholder="Ma YC, tieu de, ten cu dan..." style="min-width:220px;">
<select class="text-input"><option>Tat ca trang thai</option><option>PENDING</option><option>APPROVED</option><option>ASSIGNED</option><option>IN_PROGRESS</option><option>COMPLETED</option></select>
<select class="text-input"><option>Tat ca loai</option><option>REPAIR</option><option>MAINTENANCE</option><option>ELECTRICAL</option><option>WATER</option></select>
<button class="pill pill-primary pill-sm">Tim</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ma YC</th><th>Tieu de</th><th>Loai</th><th>Cu dan</th><th>Can ho</th><th>Trang thai</th><th>Nhan vien</th><th>Ngay tao</th></tr></thead>
<tbody><tr><td>REQ-001</td><td><a href="#" style="font-weight:500;">Roi nuoc phong tam</a></td><td><span class="badge badge-blue">WATER</span></td><td>Tran Van A</td><td>A-101</td><td><span class="badge badge-yellow">PENDING</span></td><td>--</td><td>05/06/2026</td></tr>
<tr><td>REQ-002</td><td><a href="#" style="font-weight:500;">Den hu nha bep</a></td><td><span class="badge badge-blue">ELECTRICAL</span></td><td>Le Thi C</td><td>B-201</td><td><span class="badge badge-green">COMPLETED</span></td><td>Ky thuat A</td><td>03/06/2026</td></tr>
</tbody></table></div>
<div class="pagination"><span class="is-active">1</span><a href="#">2</a><a href="#">3</a></div>
</main></div></div></body></html>
