<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Debt List - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Cong no</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/finance/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/finance/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/finance/invoices">Hoa don</a><a class="nav-link is-active" href="<%=ctx%>/finance/debts">Cong no</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Finance</div>
<a class="sidebar-item" href="<%=ctx%>/finance/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%=ctx%>/finance/invoices"><span class="icon">&#128196;</span><span>Hoa don</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/finance/debts"><span class="icon">&#128176;</span><span>Cong no</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Finance</div><h1 class="page-title">Debt Management</h1><p class="page-subtitle">Theo doi cac khoan no</p></div><div><button class="pill pill-accent" onclick="alert('Gui nhac no')">Gui nhac no</button></div></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Cu dan</th><th>Can ho</th><th>So tien</th><th>Ngay qua han</th><th>So ngay qua han</th><th>Trang thai</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>Tran Van A</td><td>A-101</td><td>2,500,000</td><td>30/05/2026</td><td>9 ngay</td><td><span class="badge badge-red">OVERDUE</span></td><td><div style="display:flex;gap:4px;"><a class="pill pill-ghost pill-sm" href="#">Xem</a><a class="pill pill-ghost pill-sm" href="#">Gui nhac</a></div></td></tr>
<tr><td>Le Thi C</td><td>B-201</td><td>3,200,000</td><td>30/06/2026</td><td>--</td><td><span class="badge badge-yellow">PENDING</span></td><td><div style="display:flex;gap:4px;"><a class="pill pill-ghost pill-sm" href="#">Xem</a></div></td></tr>
</tbody></table></div></main></div></div></body></html>
