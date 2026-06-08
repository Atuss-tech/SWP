<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Finance Dashboard - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Tai chinh</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/finance/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link is-active" href="<%=ctx%>/finance/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/finance/invoices">Hoa don</a><a class="nav-link" href="<%=ctx%>/finance/debts">Cong no</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Finance</div>
<a class="sidebar-item is-active" href="<%=ctx%>/finance/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%=ctx%>/finance/invoices"><span class="icon">&#128196;</span><span>Hoa don</span></a>
<a class="sidebar-item" href="<%=ctx%>/finance/debts"><span class="icon">&#128176;</span><span>Cong no</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Finance</div><h1 class="page-title">Dashboard</h1><p class="page-subtitle">Tong quan tai chinh</p></div></div>
<div class="stats-grid">
<div class="stat-card"><div class="stat-value">128</div><div class="stat-label">Tong hoa don thang nay</div></div>
<div class="stat-card"><div class="stat-value">86,500,000</div><div class="stat-label">Da thu (VND)</div></div>
<div class="stat-card"><div class="stat-value">23,400,000</div><div class="stat-label">Con phai thu (VND)</div></div>
<div class="stat-card"><div class="stat-value">12</div><div class="stat-label">Khoan no qua han</div></div></div>
<div class="content-grid-2">
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Quick Actions</h3>
<a class="pill pill-primary" href="<%=ctx%>/finance/invoices">Quan ly hoa don</a>
<a class="pill pill-secondary" href="<%=ctx%>/finance/debts">Theo doi cong no</a></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Giao dich gan day</h3>
<div class="timeline"><div class="timeline-item"><div class="time">08/06</div><div class="desc">Tran Van A thanh toan <strong>2,500,000 VND</strong></div></div>
<div class="timeline-item"><div class="time">07/06</div><div class="desc">Le Thi C thanh toan <strong>3,200,000 VND</strong></div></div></div></div></div>
</main></div></div></body></html>
