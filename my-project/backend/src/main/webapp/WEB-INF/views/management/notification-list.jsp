<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Notifications - BQL</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Thong bao</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/management/residents">Cu dan</a><a class="nav-link is-active" href="<%=ctx%>/management/notifications">Thong bao</a><a class="nav-link" href="<%=ctx%>/management/resident-requests">Yeu cau</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/management/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/residents"><span class="icon">&#128104;</span><span>Cu dan</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/management/notifications"><span class="icon">&#128276;</span><span>Thong bao</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/resident-requests"><span class="icon">&#128203;</span><span>Yeu cau</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/operational-data"><span class="icon">&#128202;</span><span>Du lieu van hanh</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Communication</div><h1 class="page-title">Notifications</h1></div><div><a class="pill pill-accent" href="<%=ctx%>/management/notifications/create">+ Tao thong bao</a></div></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Tieu de</th><th>Doi tuong</th><th>Do uu tien</th><th>Ngay gui</th></tr></thead>
<tbody><tr><td><a href="#">Thong bao bao tri thang may</a></td><td><span class="badge badge-blue">ALL</span></td><td><span class="badge badge-red">HIGH</span></td><td>01/06/2026</td></tr>
<tr><td><a href="#">Lich cung cap dien ngay 10/06</a></td><td><span class="badge badge-blue">BUILDING</span></td><td><span class="badge badge-yellow">NORMAL</span></td><td>05/06/2026</td></tr>
</tbody></table></div></main></div></div></body></html>
