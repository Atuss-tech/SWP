<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Residents - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Resident Management</div>
<nav class="top-nav"><a class="brand-mark" ><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" >Dashboard</a><a class="nav-link" >Staff</a><a class="nav-link is-active" >Residents</a><a class="nav-link" >Buildings</a></div><div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" >Logout</a></div></nav>
<div class="app-body"><aside class="sidebar">
<div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" ><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item" ><span class="icon">&#128101;</span><span>Staff</span></a><a class="sidebar-item is-active" ><span class="icon">&#128104;</span><span>Residents</span></a><a class="sidebar-item" ><span class="icon">&#9962;</span><span>Buildings</span></a></div>
<div class="sidebar-section"><div class="sidebar-header">Management</div><a class="sidebar-item" ><span class="icon">&#128276;</span><span>Notifications</span></a><a class="sidebar-item" ><span class="icon">&#128203;</span><span>Requests</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Administration</div><h1 class="page-title">Residents</h1><p class="page-subtitle">Quan ly cu dan toan he thong</p></div><div><a class="pill pill-accent" >+ Them cu dan</a></div></div>
<div class="filter-bar"><input class="text-input" type="text" placeholder="Tim ten, phone, email, ma can ho..." style="min-width:260px;">
<select class="text-input"><option>All Buildings</option><option>Building A</option><option>Building B</option></select>
<select class="text-input"><option>Tat ca loai</option><option>Owner</option><option>Family Member</option></select>
<select class="text-input"><option>Tat ca trang thai</option><option>Active</option><option>Moved Out</option></select>
<button class="pill pill-primary pill-sm">Tim</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ma</th><th>Ho ten</th><th>Phone</th><th>Loai</th><th>Toa nha</th><th>Can ho</th><th>Trang thai</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>R-001</td><td><div style="display:flex;align-items:center;gap:8px;"><span style="width:28px;height:28px;border-radius:var(--radius-full);background:var(--surface);display:flex;align-items:center;justify-content:center;font-size:12px;">NT</span>Tran Van A</div></td><td>0901234567</td><td><span class="badge badge-green">Owner</span></td><td>Building A</td><td>A-101</td><td><span class="badge badge-green">Active</span></td><td><div style="display:flex;gap:4px;"><a class="pill pill-ghost pill-sm" href="#">Xem</a><a class="pill pill-ghost pill-sm" href="#">Sua</a></div></td></tr></tbody></table></div>
<div class="pagination"><span class="is-active">1</span><a href="#">2</a><a href="#">3</a></div>
</main></div></div></body></html>
