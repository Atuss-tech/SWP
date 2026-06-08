<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>My Requests - Resident</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Yeu cau cua toi</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/resident/dashboard"><span class="brand-symbol">AM</span><span>My Apartment</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/resident/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/resident/requests">Yeu cau</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Services</div>
<a class="sidebar-item is-active" href="<%=ctx%>/resident/requests"><span class="icon">&#128203;</span><span>Yeu cau</span></a>
<a class="sidebar-item" href="<%=ctx%>/resident/requests/create"><span class="icon">&#128221;</span><span>Tao yeu cau</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Services</div><h1 class="page-title">Yeu cau cua toi</h1></div><div><a class="pill pill-accent" href="<%=ctx%>/resident/requests/create">+ Tao yeu cau</a></div></div>
<div class="filter-bar"><select class="text-input"><option>Tat ca trang thai</option><option>CHO TIEP NHAN</option><option>DANG XU LY</option><option>HOAN THANH</option><option>BI TU CHOI</option></select>
<input class="text-input" type="text" placeholder="Tim kiem..." style="min-width:200px;">
<button class="pill pill-primary pill-sm">Tim</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ma</th><th>Tieu de</th><th>Danh muc</th><th>Trang thai</th><th>Ngay tao</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>REQ-001</td><td><a href="#">Sua voi nuoc phong tam</a></td><td>WATER</td><td><span class="badge badge-yellow">CHO TIEP NHAN</span></td><td>05/06/2026</td><td><a class="pill pill-ghost pill-sm" href="#">Chi tiet</a></td></tr>
<tr><td>REQ-002</td><td><a href="#">Den hu nha bep</a></td><td>ELECTRICAL</td><td><span class="badge badge-green">HOAN THANH</span></td><td>01/06/2026</td><td><a class="pill pill-ghost pill-sm" href="#">Chi tiet</a></td></tr>
</tbody></table></div>
</main></div></div></body></html>
