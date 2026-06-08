<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %><%@ page import="com.apartment.dto.SessionUserDTO" %>
<% SessionUserDTO u=(SessionUserDTO)session.getAttribute("currentUser"); if(u==null){response.sendRedirect(request.getContextPath()+"/login");return;} String ctx=request.getContextPath(); %>
<!DOCTYPE html><html lang="vi"><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"><title>Repair Requests - Technician</title><link rel="stylesheet" href="<%=ctx%>/css/design-system.css"></head><body>
<div class="app-shell"><div class="promo-banner">Apartment Management / Yeu cau sua chua</div>
<nav class="top-nav"><a class="brand-mark" href="<%=ctx%>/technician/dashboard"><span class="brand-symbol">AM</span><span>Technician</span></a>
<div class="nav-links"><a class="nav-link" href="<%=ctx%>/technician/dashboard">Dashboard</a><a class="nav-link is-active" href="<%=ctx%>/technician/requests">Yeu cau</a></div>
<div class="nav-actions"><span style="display:flex;align-items:center;gap:6px;"><span class="status-dot active"></span><%=u.getName()%></span><a class="pill pill-danger pill-sm" href="<%=ctx%>/logout">Logout</a></div></nav>
<div class="app-body"><aside class="sidebar"><div class="sidebar-section"><div class="sidebar-header">Main</div>
<a class="sidebar-item" href="<%=ctx%>/technician/dashboard"><span class="icon">&#9632;</span><span>Dashboard</span></a>
<a class="sidebar-item is-active" href="<%=ctx%>/technician/requests"><span class="icon">&#128203;</span><span>Yeu cau sua chua</span></a></div></aside>
<main class="main-content">
<div class="page-header"><div><div class="eyebrow">Requests</div><h1 class="page-title">Yeu cau sua chua duoc phan cong</h1></div></div>
<div class="filter-bar"><select class="text-input"><option>Tat ca trang thai</option><option>PENDING</option><option>IN_PROGRESS</option><option>COMPLETED</option></select>
<button class="pill pill-primary pill-sm">Loc</button></div>
<div class="table-wrap"><table class="data-table"><thead><tr><th>Ma YC</th><th>Can ho</th><th>Mo ta</th><th>Trang thai</th><th>Ngay phan cong</th><th>Nguoi giao</th><th>Thao tac</th></tr></thead>
<tbody><tr><td>REQ-001</td><td>A-101</td><td>Roi nuoc phong tam</td><td><span class="badge badge-yellow">IN_PROGRESS</span></td><td>05/06/2026</td><td>Admin User</td><td><a class="pill pill-ghost pill-sm" href="#" onclick="alert('Mo form cap nhat')">Cap nhat</a></td></tr>
<tr><td>REQ-003</td><td>A-201</td><td>May bom nuoc hong</td><td><span class="badge badge-green">COMPLETED</span></td><td>04/06/2026</td><td>Admin User</td><td><a class="pill pill-ghost pill-sm" href="#">Xem</a></td></tr>
</tbody></table></div>
<!-- DETAIL MODAL -->
<div class="card" style="margin-top:16px;"><h3 style="font-size:18px;font-weight:600;margin-bottom:12px;">Cap nhat trang thai</h3>
<div class="form-group"><label class="form-label">Trang thai</label><select class="text-input" style="max-width:200px;"><option>IN_PROGRESS</option><option>COMPLETED</option></select></div>
<div class="form-group"><label class="form-label">Mo ta hanh dong ky thuat</label><textarea class="text-input" rows="3" placeholder="VD: Da thay ong nuoc moi, kiem tra khong con roi..."></textarea></div>
<button class="pill pill-primary" onclick="alert('Da cap nhat')">Cap nhat</button></div>
</main></div></div></body></html>
