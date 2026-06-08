<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Notification Detail - Resident</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Chi tiet thong bao</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/resident/dashboard"><span class="brand-symbol">AM</span><span>My Apartment</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/resident/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/resident/notifications">Thong bao</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Services</div>
<a class="sidebar-item is-active" href="<%=ctx%>/resident/notifications"><span class="icon">&#128276;</span><span>Thong bao</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Notifications / Detail</div><h1 class="page-title">Thong bao thu phi thang 06</h1></div><div><a class="pill pill-secondary pill-sm" href="<%=ctx%>/resident/notifications">&#8592; Quay lai</a></div></div>
<div class="card" style="max-width:640px;">
<div style="display:flex;justify-content:space-between;margin-bottom:16px;">
<div><span class="badge badge-red">URGENT</span></div>
<div style="font-size:13px;color:var(--stone);">08/06/2026 10:30 - Admin User</div></div>
<p style="font-size:15px;line-height:1.6;color:var(--charcoal);">
Thong bao ve phi dich vu thang 06/2026. 
Quy cu dan vui long thanh toan truoc ngay 30/06/2026 de tranh phat sinh phi tre han.
</p>
<p style="font-size:15px;line-height:1.6;color:var(--charcoal);margin-top:12px;">
So tien: <strong>2,500,000 VND</strong><br>
Tai khoan: 0123456789 - Ngan hang ABC<br>
Noi dung CK: [Ma can ho] - [Ten] - T06/2026
</p>
<a class="pill pill-accent" href="<%=ctx%>/resident/fees" style="margin-top:16px;">Thanh toan ngay</a>
</div></main></div></div></body></html>
