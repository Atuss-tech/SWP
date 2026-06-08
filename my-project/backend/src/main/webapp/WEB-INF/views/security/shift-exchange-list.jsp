<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Shift Exchange History - Security</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Lich su doi ca</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/security/dashboard"><span class="brand-symbol">AM</span><span>Security</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/security/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/security/shift-exchanges">Doi ca</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/security/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/security/shift-exchanges"><span class="icon">&#128257;</span><span>Doi ca</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Shift Exchange</div><h1 class="page-title">Lich su yeu cau doi ca</h1></div><div><a class="pill pill-accent" href="<%=ctx%>/security/shift-exchanges/create">+ Tao yeu cau moi</a></div></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ca can doi</th><th>Bao ve thay the</th><th>Ngay gui</th><th>Trang thai</th><th>Ly do / Ghi chu</th></tr></thead>
<tbody><tr><td>08/06 - Sang (Building A)</td><td>Le Van C</td><td>06/06/2026</td><td><span class="badge badge-green">DA DUYET</span><td>Co viec gia dinh</td></tr>
<tr><td>10/06 - Chieu (Building B)</td><td>Pham Van D</td><td>07/06/2026</td><td><span class="badge badge-yellow">CHO DUYET</span><td>Ban</td></tr>
</tbody></table></div>
<div class="empty-state" style="display:none;"><div class="empty-text">Chua co yeu cau doi ca nao</div></div>
</main></div></div></body></html>
