<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Resident Form - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Resident Form</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/admin/dashboard">Dashboard</a><a class="nav-link" href="<%=ctx%>/admin/staff">Staff</a><a class="nav-link is-active" href="<%=ctx%>/admin/residents">Residents</a></div><div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" href="<%=ctx%>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item" href="<%=ctx%>/admin/staff"><span class="icon">&#128101;</span><span>Staff</span></a><a class="sidebar-item is-active" href="<%=ctx%>/admin/residents"><span class="icon">&#128104;</span><span>Residents</span></a></div></aside>
<main class="main-content"><div class="page-header"><div><div class="eyebrow">Residents / Form</div><h1 class="page-title">Them / Sua cu dan</h1></div></div>
<div class="card" style="max-width:640px;">
<form action="<%=ctx%>/admin/residents/create" method="POST" novalidate>
<div class="form-group"><label class="form-label">Ho ten</label><input class="text-input" name="name" required></div>
<div class="content-grid-2"><div class="form-group"><label class="form-label">Phone</label><input class="text-input" name="phone" type="tel" required></div>
<div class="form-group"><label class="form-label">Email</label><input class="text-input" name="email" type="email"></div></div>
<div class="content-grid-2"><div class="form-group"><label class="form-label">Ngay sinh</label><input class="text-input" name="dob" type="date"></div>
<div class="form-group"><label class="form-label">Gioi tinh</label><select class="text-input" name="gender"><option>Nam</option><option>Nu</option></select></div></div>
<div class="form-group"><label class="form-label">Loai cu dan</label><select class="text-input" name="type" required><option>Owner</option><option>Family Member</option></select></div>
<div class="form-group"><label class="form-label">Can ho</label><select class="text-input" name="apartment" required><option>-- Chon toa nha --</option><option>Building A - A-101</option><option>Building A - A-102</option></select></div>
<div class="form-group"><label class="form-label">Trang thai cu tru</label><select class="text-input" name="status"><option>ACTIVE</option><option>MOVED_OUT</option></select></div>
<div class="form-group"><label class="form-label">Quan he (neu la Family Member)</label><input class="text-input" name="relation" placeholder="VD: Vo, Chong, Con..."></div>
<div style="display:flex;gap:8px;"><button class="pill pill-primary" type="submit">Luu</button><a class="pill pill-secondary" href="<%=ctx%>/admin/residents">Huy</a></div>
</form></div></main></div></div></body></html>
