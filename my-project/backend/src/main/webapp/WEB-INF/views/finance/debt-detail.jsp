<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Debt Detail - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Chi tiet no</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/finance/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/finance/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/finance/invoices">Hoa don</a><a class="nav-link is-active" href="<%=ctx%>/finance/debts">Cong no</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Finance</div>
<a class="sidebar-item" href="<%=ctx%>/finance/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/finance/debts"><span class="icon">&#128176;</span><span>Cong no</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Debts / Detail</div><h1 class="page-title">Tran Van A - A-101</h1></div><div><a class="pill pill-secondary pill-sm" href="<%=ctx%>/finance/debts">&#8592; Quay lai</a></div></div>
<div class="card" style="max-width:640px;">
<table style="width:100%;font-size:14px;"><tr><td style="padding:8px 0;color:var(--steel);width:160px;">Cu dan</td><td style="padding:8px 0;"><strong>Tran Van A</strong></td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Can ho</td><td style="padding:8px 0;">A-101</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Tong no</td><td style="padding:8px 0;font-size:24px;font-weight:600;color:var(--brand-error);">2,500,000 VND</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Ky phat sinh</td><td style="padding:8px 0;">05/2026</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Ngay den han</td><td style="padding:8px 0;">30/05/2026</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Trang thai</td><td style="padding:8px 0;"><span class="badge badge-red">OVERDUE (9 ngay)</span></td></tr></table>
<div style="display:flex;gap:8px;margin-top:16px;">
<button class="pill pill-primary" onclick="alert('Da gui nhac no qua email/SMS')">Gui nhac no</button>
<button class="pill pill-secondary" onclick="alert('Da danh dau da lien he')">Da lien he</button>
</div></div></main></div></div></body></html>
