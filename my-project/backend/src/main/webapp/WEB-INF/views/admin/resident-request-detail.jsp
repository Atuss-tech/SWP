<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Request Detail - Apartment Management</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Request Detail</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/admin/dashboard"><span class="brand-symbol">AM</span><span>Apartment Manager</span></a><div class="nav-links"><a class="nav-link" href="<%=ctx%>/admin/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/admin/resident-requests">Requests</a></div><div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div><a class="sidebar-item" href="<%=ctx%>/admin/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a><a class="sidebar-item is-active" href="<%=ctx%>/admin/resident-requests"><span class="icon">&#128203;</span><span>Requests</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Requests / #REQ-001</div><h1 class="page-title">Roi nuoc phong tam</h1></div><div><a class="pill pill-secondary pill-sm" href="<%=ctx%>/admin/resident-requests">&#8592; Quay lai</a></div></div>
<div class="content-grid-2">
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Thong tin yeu cau</h3>
<table style="width:100%;font-size:14px;"><tr><td style="padding:6px 0;color:var(--steel);width:120px;">Ma YC</td><td style="padding:6px 0;">REQ-001</td></tr>
<tr><td style="padding:6px 0;color:var(--steel);">Loai</td><td style="padding:6px 0;"><span class="badge badge-blue">WATER</span></td></tr>
<tr><td style="padding:6px 0;color:var(--steel);">Cu dan</td><td style="padding:6px 0;">Tran Van A</td></tr>
<tr><td style="padding:6px 0;color:var(--steel);">Can ho</td><td style="padding:6px 0;">Building A - A-101</td></tr>
<tr><td style="padding:6px 0;color:var(--steel);">Do uu tien</td><td style="padding:6px 0;"><span class="badge badge-red">HIGH</span></td></tr>
<tr><td style="padding:6px 0;color:var(--steel);">Trang thai</td><td style="padding:6px 0;"><span class="badge badge-yellow">PENDING</span></td></tr>
<tr><td style="padding:6px 0;color:var(--steel);">Ngay tao</td><td style="padding:6px 0;">05/06/2026</td></tr></table>
<p style="margin-top:16px;font-size:14px;color:var(--charcoal);"><strong>Mo ta:</strong> Phong tam bi roi nuoc tu bon rua tay, can kiem tra va sua chua gap.</p>
<div style="margin-top:12px;"><strong style="font-size:14px;">Hinh anh dinh kem:</strong><div style="display:flex;gap:8px;margin-top:8px;"><span style="width:80px;height:80px;background:var(--surface);border-radius:var(--radius-md);display:flex;align-items:center;justify-content:center;font-size:24px;border:1px solid var(--hairline);">&#128247;</span></div></div></div>
<div class="card"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Thao tac</h3>
<div style="display:flex;flex-direction:column;gap:8px;">
<button class="pill pill-accent" onclick="alert('Da duyet yeu cau')">Duyet yeu cau</button>
<button class="pill pill-danger" onclick="alert('Nhap ly do tu choi...')">Tu choi</button>
<hr style="border:none;border-top:1px solid var(--hairline);margin:8px 0;">
<div class="form-group"><label class="form-label">Phan cong nhan vien</label>
<select class="text-input"><option>-- Chon nhan vien --</option><option>Ky thuat A</option><option>Ky thuat B</option></select></div>
<button class="pill pill-primary" onclick="alert('Da phan cong')">Phan cong</button>
</div></div>
<div class="card" style="grid-column:1/-1;"><h3 style="font-size:18px;font-weight:600;margin-bottom:16px;">Lich su xu ly</h3>
<div class="timeline"><div class="timeline-item"><div class="time">05/06/2026 14:30</div><div class="desc">Cu dan <strong>Tran Van A</strong> gui yeu cau</div></div></div></div>
</div></main></div></div></body></html>
