<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Notifications - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Notifications</div>
<nav class="top-nav"><a class="brand-mark" ><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" >Dashboard</a><a class="nav-link" >Staff</a><a class="nav-link" >Residents</a><a class="nav-link is-active" >Notifications</a></div><div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" >Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" ><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item" ><span class="icon">&#128101;</span><span>Staff</span></a><a class="sidebar-item is-active" ><span class="icon">&#128276;</span><span>Notifications</span></a><a class="sidebar-item" ><span class="icon">&#128203;</span><span>Requests</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Communication</div><h1 class="page-title">Notifications</h1><p class="page-subtitle">Quan ly thong bao gui den cu dan</p></div><div><a class="pill pill-accent" >+ Tao thong bao</a></div></div>
<div class="filter-bar"><select class="text-input"><option>Tat ca muc uu tien</option><option>URGENT</option><option>HIGH</option><option>NORMAL</option><option>LOW</option></select>
<select class="text-input"><option>Tat ca doi tuong</option><option>ALL</option><option>BUILDING</option><option>FLOOR</option><option>APARTMENT</option></select>
<button class="pill pill-primary pill-sm">Loc</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Tieu de</th><th>Doi tuong</th><th>Do uu tien</th><th>Ngay gui</th><th>Nguoi gui</th><th>Thao tac</th></tr></thead>
<tbody><tr><td><a href="#" style="font-weight:500;">Thong bao thu phi thang 06</a></td><td><span class="badge badge-blue">ALL</span></td><td><span class="badge badge-red">HIGH</span></td><td>01/06/2026</td><td>Admin User</td><td><a class="pill pill-ghost pill-sm" href="#">Xem</a></td></tr>
<tr><td><a href="#" style="font-weight:500;">Bao tri thang may Building A</a></td><td><span class="badge badge-blue">BUILDING</span></td><td><span class="badge badge-yellow">NORMAL</span></td><td>02/06/2026</td><td>Admin User</td><td><a class="pill pill-ghost pill-sm" href="#">Xem</a></td></tr>
</tbody></table></div>
</main></div></div></body></html>
