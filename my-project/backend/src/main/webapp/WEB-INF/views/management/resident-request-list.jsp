<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Requests - BQL</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Yeu cau</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/management/resident-requests">Yeu cau</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/management/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/management/resident-requests"><span class="icon">&#128203;</span><span>Yeu cau</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/notifications"><span class="icon">&#128276;</span><span>Thong bao</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Management</div><h1 class="page-title">Resident Requests</h1></div></div>
<div class="filter-bar"><select class="text-input"><option>Tat ca trang thai</option><option>PENDING</option><option>APPROVED</option><option>COMPLETED</option></select>
<input class="text-input" type="text" placeholder="Tim kiem..." style="min-width:200px;">
<button class="pill pill-primary pill-sm">Tim</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ma</th><th>Tieu de</th><th>Loai</th><th>Cu dan</th><th>Can ho</th><th>Trang thai</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>REQ-001</td><td><a href="#">Roi nuoc phong tam</a></td><td>WATER</td><td>Tran Van A</td><td>A-101</td><td><span class="badge badge-yellow">PENDING</span></td><td><a class="pill pill-ghost pill-sm" href="#">Xem</a></td></tr>
</tbody></table></div></main></div></div></body></html>
