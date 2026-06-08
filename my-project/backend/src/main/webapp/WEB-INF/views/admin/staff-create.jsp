<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Create Staff - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management System / Create Staff</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/admin/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/admin/staff">Staff</a><a class="nav-link" href="<%=ctx%>/admin/residents">Residents</a><a class="nav-link" href="<%=ctx%>/admin/buildings">Buildings</a></div><div class="nav-actions"><span style="font-size:14px;color:var(--steel);display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar">
<div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" href="<%=ctx%>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item is-active" href="<%=ctx%>/admin/staff"><span class="icon">&#128101;</span><span>Staff</span></a><a class="sidebar-item" href="<%=ctx%>/admin/residents"><span class="icon">&#128104;</span><span>Residents</span></a><a class="sidebar-item" href="<%=ctx%>/admin/buildings"><span class="icon">&#9962;</span><span>Buildings</span></a></div>
<div class="sidebar-section"><div class="sidebar-header">Account</div><a class="sidebar-item" href="<%=ctx%>/logout"><span class="icon">&#128682;</span><span>Logout</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Staff / Create</div><h1 class="page-title">Them nhan vien moi</h1></div></div>
<div class="card" style="max-width:640px;">
<form action="<%=ctx%>/admin/staff/create" method="POST" novalidate>
<div class="form-group"><label class="form-label" for="name">Ho ten</label><input class="text-input" id="name" name="name" required></div>
<div class="form-group"><label class="form-label" for="email">Email</label><input class="text-input" id="email" name="email" type="email" required></div>
<div class="form-group"><label class="form-label" for="phone">So dien thoai</label><input class="text-input" id="phone" name="phone" type="tel" required></div>
<div class="form-group"><label class="form-label" for="role">Vai tro</label><select class="text-input" id="role" name="role" required><option value="">-- Chon vai tro --</option><option>ADMIN</option><option>MANAGEMENT</option><option>TECHNICIAN</option><option>SECURITY</option><option>FINANCE</option></select></div>
<div class="form-group"><label class="form-label" for="password">Mat khau tam thoi</label><input class="text-input" id="password" name="password" type="text" required><div class="form-hint">Nhan vien se duoc yeu cau doi mat khau khi dang nhap lan dau</div></div>
<label style="display:flex;align-items:center;gap:8px;font-size:14px;margin-bottom:20px;"><input type="checkbox" name="requireChange" checked> Yeu cau doi mat khau lan dau</label>
<div style="display:flex;gap:8px;"><button type="submit" class="pill pill-primary">Tao tai khoan</button><a class="pill pill-secondary" href="<%=ctx%>/admin/staff">Huy</a></div>
</form></div></main></div></div></body></html>
