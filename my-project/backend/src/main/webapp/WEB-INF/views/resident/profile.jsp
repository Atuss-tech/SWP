<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Profile - Resident</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Ho so ca nhan</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/resident/dashboard"><span class="brand-symbol">AM</span><span>My Apartment</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/resident/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/resident/profile">Ho so</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Account</div>
<a class="sidebar-item is-active" href="<%=ctx%>/resident/profile"><span class="icon">&#128100;</span><span>Ho so</span></a>
<a class="sidebar-item" href="<%=ctx%>/logout"><span class="icon">&#128682;</span><span>Logout</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Account</div><h1 class="page-title">Ho so ca nhan</h1></div></div>
<div class="card" style="max-width:640px;">
<form><div class="content-grid-2">
<div class="form-group"><label class="form-label">Ho ten</label><input class="text-input" value="<%=u.getName()%>"></div>
<div class="form-group"><label class="form-label">Email</label><input class="text-input" type="email" value="resident@apartment.com"></div>
<div class="form-group"><label class="form-label">So dien thoai</label><input class="text-input" type="tel" value="0901234567"></div>
<div class="form-group"><label class="form-label">Ngay sinh</label><input class="text-input" type="date" value="1990-01-15"></div>
<div class="form-group"><label class="form-label">Gioi tinh</label><select class="text-input"><option>Nam</option><option>Nu</option></select></div>
<div class="form-group"><label class="form-label">Dia chi lien he</label><input class="text-input" value="123 Duong Le Loi, Q1"></div></div>
<div style="margin-top:8px;"><button class="pill pill-primary" type="submit">Cap nhat</button></div></form>
<hr style="border:none;border-top:1px solid var(--hairline);margin:20px 0;">
<h3 style="font-size:16px;font-weight:600;margin-bottom:12px;">Doi mat khau</h3>
<div class="content-grid-2">
<div class="form-group"><label class="form-label">Mat khau cu</label><input class="text-input" type="password"></div>
<div class="form-group"><label class="form-label">Mat khau moi</label><input class="text-input" type="password"></div></div>
<button class="pill pill-primary" style="margin-top:8px;">Doi mat khau</button>
</div></main></div></div></body></html>
