<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Residents - BQL</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Cu dan</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/management/residents">Cu dan</a><a class="nav-link" href="<%=ctx%>/management/notifications">Thong bao</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/management/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/management/residents"><span class="icon">&#128104;</span><span>Cu dan</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/notifications"><span class="icon">&#128276;</span><span>Thong bao</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/resident-requests"><span class="icon">&#128203;</span><span>Yeu cau</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Management</div><h1 class="page-title">Residents</h1><p class="page-subtitle">Danh sach cu dan Building A</p></div><div><a class="pill pill-accent" href="<%=ctx%>/management/residents/create">+ Them cu dan</a></div></div>
<div class="filter-bar"><input class="text-input" type="text" placeholder="Tim kiem..." style="min-width:200px;">
<select class="text-input"><option>Tat ca loai</option><option>Owner</option><option>Family Member</option></select>
<select class="text-input"><option>Tat ca trang thai</option><option>Active</option><option>Moved Out</option></select>
<button class="pill pill-primary pill-sm">Tim</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ma</th><th>Ho ten</th><th>Phone</th><th>Loai</th><th>Can ho</th><th>Trang thai</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>R-001</td><td>Tran Van A</td><td>0901234567</td><td><span class="badge badge-green">Owner</span></td><td>A-101</td><td><span class="badge badge-green">Active</span></td><td><a class="pill pill-ghost pill-sm" href="#">Xem</a><a class="pill pill-ghost pill-sm" href="#">Sua</a></td></tr>
<tr><td>R-002</td><td>Nguyen Thi B</td><td>0901234568</td><td><span class="badge badge-blue">Family</span></td><td>A-101</td><td><span class="badge badge-green">Active</span></td><td><a class="pill pill-ghost pill-sm" href="#">Xem</a><a class="pill pill-ghost pill-sm" href="#">Sua</a></td></tr>
</tbody></table></div></main></div></div></body></html>
