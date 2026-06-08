<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Payment History - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Lich su thanh toan</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/resident/dashboard"><span class="brand-symbol">AM</span><span>My Apartment</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/resident/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/resident/payments">Lich su TT</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/resident/fees"><span class="icon">&#128176;</span><span>Phi & Hoa don</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/resident/payments"><span class="icon">&#128179;</span><span>Lich su thanh toan</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Finance</div><h1 class="page-title">Lich su thanh toan</h1></div></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ma GD</th><th>Ky</th><th>So tien</th><th>Phuong thuc</th><th>Trang thai</th><th>Ngay thanh toan</th></tr></thead>
<tbody><tr><td>PAY-2026-05-001</td><td>05/2026</td><td>2,130,000</td><td>Chuyen khoan</td><td><span class="badge badge-green">DA THANH TOAN</span></td><td>28/05/2026</td></tr>
</tbody></table>
<div class="empty-state"><div class="empty-text">Chua co lich su thanh toan</div></div>
</main></div></div></body></html>
