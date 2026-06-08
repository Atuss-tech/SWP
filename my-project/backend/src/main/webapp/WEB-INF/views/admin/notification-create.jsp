<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Create Notification - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Create Notification</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/admin/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/admin/staff">Staff</a><a class="nav-link is-active" href="<%=ctx%>/admin/notifications">Notifications</a></div><div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" href="<%=ctx%>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item is-active" href="<%=ctx%>/admin/notifications"><span class="icon">&#128276;</span><span>Notifications</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Notifications / Create</div><h1 class="page-title">Tao thong bao moi</h1></div></div>
<div class="card" style="max-width:640px;">
<form action="<%=ctx%>/admin/notifications/create" method="POST">
<div class="form-group"><label class="form-label">Tieu de</label><input class="text-input" name="title" maxlength="255" required></div>
<div class="form-group"><label class="form-label">Noi dung</label><textarea class="text-input" name="content" maxlength="2000" rows="5" required></textarea></div>
<div class="content-grid-2">
<div class="form-group"><label class="form-label">Doi tuong</label><select class="text-input" name="targetType" id="targetType" onchange="toggleTarget()" required><option value="ALL">Tat ca cu dan</option><option value="BUILDING">Theo toa nha</option><option value="FLOOR">Theo tang</option><option value="APARTMENT">Theo can ho</option></select></div>
<div class="form-group"><label class="form-label">Do uu tien</label><select class="text-input" name="priority"><option>LOW</option><option selected>NORMAL</option><option>HIGH</option><option>URGENT</option></select></div></div>
<div id="targetFields" style="display:none;" class="content-grid-2">
<div class="form-group"><label class="form-label">Toa nha</label><select class="text-input" name="building"><option>Building A</option><option>Building B</option></select></div>
<div class="form-group"><label class="form-label">Tang / Phong</label><input class="text-input" name="detail" placeholder="Nhap tang hoac ma phong"></div></div>
<div style="display:flex;gap:8px;"><button class="pill pill-primary" type="submit">Gui thong bao</button><a class="pill pill-secondary" href="<%=ctx%>/admin/notifications">Huy</a></div>
</form></div>
<script>function toggleTarget(){var v=document.getElementById('targetType').value;document.getElementById('targetFields').style.display=(v==='ALL'?'none':'grid');}</script>
</main></div></div></body></html>
