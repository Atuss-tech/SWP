<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Floors & Rooms - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Tang & Phong</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/management/floors-rooms">Tang/Phong</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/management/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/my-building"><span class="icon">&#9962;</span><span>Toa nha</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/management/floors-rooms"><span class="icon">&#127963;</span><span>Tang/Phong</span></a>
<a class="sidebar-item" href="<%=ctx%>/management/residents"><span class="icon">&#128104;</span><span>Cu dan</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Building A</div><h1 class="page-title">Floors & Rooms</h1></div></div>
<div class="filter-bar"><select class="text-input"><option>Tat ca tang</option><option>Tang 1</option><option>Tang 2</option><option>Tang 3</option></select>
<select class="text-input"><option>Tat ca trang thai</option><option>VACANT</option><option>OCCUPIED</option><option>MAINTENANCE</option></select></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ma phong</th><th>Tang</th><th>Loai</th><th>Dien tich</th><th>Trang thai</th><th>Cu dan</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>A-101</td><td>Tang 1</td><td>Apartment</td><td>65.5 m2</td><td><span class="badge badge-green">OCCUPIED</span></td><td>Tran Van A</td><td><a class="pill pill-ghost pill-sm" href="#">Xem</a></td></tr>
<tr><td>A-102</td><td>Tang 1</td><td>Apartment</td><td>72 m2</td><td><span class="badge badge-gray">VACANT</span></td><td>--</td><td><a class="pill pill-ghost pill-sm" href="#">Xem</a></td></tr>
</tbody></table></div>
</main></div></div></body></html>
