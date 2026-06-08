<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Shift Exchange - Security</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Doi ca</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/security/dashboard"><span class="brand-symbol">AM</span><span>Security</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/security/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/security/schedules">Lich truc</a><a class="nav-link is-active" href="<%=ctx%>/security/shift-exchanges">Doi ca</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/security/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item" href="<%=ctx%>/security/schedules"><span class="icon">&#128197;</span><span>Lich truc</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/security/shift-exchanges"><span class="icon">&#128257;</span><span>Doi ca</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Shift Exchange</div><h1 class="page-title">Yeuc au doi ca</h1></div></div>
<div class="content-grid-2">
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Thong tin ca hien tai</h3>
<table style="width:100%;font-size:14px;"><tr><td style="padding:8px 0;color:var(--steel);">Ngay</td><td>08/06/2026</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Ca</td><td>Sang (06:00-12:00)</td></tr>
<tr><td style="padding:8px 0;color:var(--steel);">Toa nha</td><td>Building A</td></tr></table></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Chon bao ve thay the</h3>
<form><div class="form-group"><label class="form-label">Bao ve thay the</label>
<select class="text-input" required><option>-- Chon --</option><option>Le Van C</option><option>Pham Van D</option></select><div class="form-hint">Chi hien thi bao ve khong xung dot lich</div></div>
<div class="form-group"><label class="form-label">Ly do</label><textarea class="text-input" rows="4" required></textarea></div>
<button class="pill pill-primary" type="submit">Gui yeu cau</button>
<a class="pill pill-secondary" href="<%=ctx%>/security/schedules">Huy</a></form></div></div>
</main></div></div></body></html>
