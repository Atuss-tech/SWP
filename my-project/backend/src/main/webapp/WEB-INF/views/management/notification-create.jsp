<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Create Notification - BQL</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Tao thong bao</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/management/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/management/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/management/notifications">Thong bao</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/management/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/management/notifications"><span class="icon">&#128276;</span><span>Thong bao</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Notifications / Create</div><h1 class="page-title">Tao thong bao</h1></div></div>
<div class="card" style="max-width:640px;">
<form><div class="form-group"><label class="form-label">Tieu de</label><input class="text-input" required></div>
<div class="form-group"><label class="form-label">Noi dung</label><textarea class="text-input" rows="5" required></textarea></div>
<div class="form-group"><label class="form-label">Doi tuong</label><select class="text-input"><option>Tat ca cu dan</option><option>Theo toa nha</option><option>Theo tang</option></select></div>
<div class="form-group"><label class="form-label">Do uu tien</label><select class="text-input"><option>LOW</option><option selected>NORMAL</option><option>HIGH</option><option>URGENT</option></select></div>
<button class="pill pill-primary" type="submit">Gui thong bao</button>
<a class="pill pill-secondary" href="<%=ctx%>/management/notifications" style="margin-left:8px;">Huy</a>
</form></div></main></div></div></body></html>
