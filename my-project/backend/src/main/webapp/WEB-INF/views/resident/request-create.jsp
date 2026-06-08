<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Create Request - Resident</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Tao yeu cau</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/resident/dashboard"><span class="brand-symbol">AM</span><span>My Apartment</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/resident/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/resident/requests">Yeu cau</a><a class="nav-link is-active" href="<%=ctx%>/resident/requests/create">Tao moi</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Services</div>
<a class="sidebar-item" href="<%=ctx%>/resident/requests"><span class="icon">&#128203;</span><span>Yeu cau</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/resident/requests/create"><span class="icon">&#128221;</span><span>Tao yeu cau</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Services</div><h1 class="page-title">Tao yeu cau moi</h1></div></div>
<div class="card" style="max-width:640px;">
<form method="POST" enctype="multipart/form-data">
<div class="form-group"><label class="form-label">Tieu de</label><input class="text-input" name="title" required></div>
<div class="content-grid-2">
<div class="form-group"><label class="form-label">Danh muc</label><select class="text-input" required><option>REPAIR</option><option>MAINTENANCE</option><option>ELECTRICAL</option><option>WATER</option><option>AIR_CONDITIONER</option><option>ELEVATOR</option><option>OTHER</option></select></div>
<div class="form-group"><label class="form-label">Do uu tien</label><select class="text-input"><option>LOW</option><option selected>MEDIUM</option><option>HIGH</option></select></div></div>
<div class="form-group"><label class="form-label">Can ho</label><select class="text-input"><option>A-101 (Hien tai)</option></select></div>
<div class="form-group"><label class="form-label">Mo ta chi tiet</label><textarea class="text-input" rows="5" required></textarea></div>
<div class="form-group"><label class="form-label">Hinh anh dinh kem</label>
<div style="border:2px dashed var(--hairline);border-radius:var(--radius-md);padding:20px;text-align:center;cursor:pointer;">
<input type="file" multiple accept="image/*" style="display:none;" id="fileInput">
<span style="color:var(--steel);font-size:14px;">Nhan de chon file (JPG/PNG, toi da 10MB)</span></div></div>
<div style="display:flex;gap:8px;margin-top:8px;">
<button class="pill pill-primary" type="submit">Gui yeu cau</button>
<a class="pill pill-secondary" href="<%=ctx%>/resident/requests">Huy</a></div></form></div>
<script>document.querySelector('[type="file"]').parentElement.addEventListener('click',function(){this.querySelector('input').click();});</script>
</main></div></div></body></html>
