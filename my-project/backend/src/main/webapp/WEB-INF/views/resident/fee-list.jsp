<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Fees - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Phi can ho</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/resident/dashboard"><span class="brand-symbol">AM</span><span>My Apartment</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/resident/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/resident/fees">Phi</a><a class="nav-link" href="<%=ctx%>/resident/requests">Yeu cau</a><a class="nav-link" href="<%=ctx%>/resident/notifications">Thong bao</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/resident/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/resident/fees"><span class="icon">&#128176;</span><span>Phi & Hoa don</span></a>
<a class="sidebar-item" href="<%=ctx%>/resident/payments"><span class="icon">&#128179;</span><span>Lich su thanh toan</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Finance</div><h1 class="page-title">Phi can ho</h1><p class="page-subtitle">A-101 - Building A</p></div></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ky</th><th>Dien</th><th>Nuoc</th><th>Dich vu</th><th>Khac</th><th>Tong</th><th>Trang thai</th><th>Han dong</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>06/2026</td><td>500,000</td><td>200,000</td><td>1,500,000</td><td>300,000</td><td><strong>2,500,000</strong></td><td><span class="badge badge-yellow">CHUA THANH TOAN</span></td><td>30/06/2026</td><td><a class="pill pill-accent pill-sm" href="<%=ctx%>/resident/fees/1">Thanh toan</a></td></tr>
<tr><td>05/2026</td><td>450,000</td><td>180,000</td><td>1,500,000</td><td>0</td><td><strong>2,130,000</strong></td><td><span class="badge badge-green">DA THANH TOAN</span></td><td>30/05/2026</td><td><a class="pill pill-ghost pill-sm" href="#">Xem</a></td></tr>
</tbody></table></div></main></div></div></body></html>
