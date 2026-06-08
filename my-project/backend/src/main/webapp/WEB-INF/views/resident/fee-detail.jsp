<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Fee Detail - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Chi tiet phi</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/resident/dashboard"><span class="brand-symbol">AM</span><span>My Apartment</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/resident/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/resident/fees">Phi</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item is-active" href="<%=ctx%>/resident/fees"><span class="icon">&#128176;</span><span>Phi & Hoa don</span></a>
<a class="sidebar-item" href="<%=ctx%>/resident/payments"><span class="icon">&#128179;</span><span>Lich su thanh toan</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Fees / #06/2026</div><h1 class="page-title">Chi tiet phi thang 06/2026</h1></div><div><a class="pill pill-secondary pill-sm" href="<%=ctx%>/resident/fees">&#8592; Quay lai</a></div></div>
<div class="card" style="max-width:640px;">
<table style="width:100%;font-size:14px;">
<tr><td style="padding:10px 0;color:var(--steel);">Tien dien</td><td style="padding:10px 0;text-align:right;">500,000 VND</td></tr>
<tr><td style="padding:10px 0;color:var(--steel);">Tien nuoc</td><td style="padding:10px 0;text-align:right;">200,000 VND</td></tr>
<tr><td style="padding:10px 0;color:var(--steel);">Phi dich vu</td><td style="padding:10px 0;text-align:right;">1,500,000 VND</td></tr>
<tr><td style="padding:10px 0;color:var(--steel);">Phi khac</td><td style="padding:10px 0;text-align:right;">300,000 VND</td></tr>
<tr><td style="padding:10px 0;border-top:2px solid var(--hairline);font-weight:600;">Tong cong</td><td style="padding:10px 0;text-align:right;border-top:2px solid var(--hairline);font-size:20px;font-weight:600;">2,500,000 VND</td></tr>
<tr><td style="padding:10px 0;color:var(--steel);">Trang thai</td><td style="padding:10px 0;text-align:right;"><span class="badge badge-yellow">CHUA THANH TOAN</span></td></tr>
<tr><td style="padding:10px 0;color:var(--steel);">Han dong</td><td style="padding:10px 0;text-align:right;">30/06/2026</td></tr></table>
<div style="margin-top:20px;display:flex;gap:8px;">
<a class="pill pill-accent" href="#">Thanh toan ngay</a>
<button class="pill pill-secondary">Tai hoa don (PDF)</button></div></div></main></div></div></body></html>
