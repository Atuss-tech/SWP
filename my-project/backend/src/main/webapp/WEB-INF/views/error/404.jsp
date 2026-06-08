<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>404 Not Found - Apartment Management</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
</head>
<body style="display:flex;align-items:center;justify-content:center;min-height:100vh;background:var(--surface);">
<div class="card" style="text-align:center;max-width:420px;">
    <div style="font-size:64px;margin-bottom:16px;">&#128269;</div>
    <h1 style="font-size:28px;font-weight:600;margin-bottom:8px;color:var(--ink);">404 - Page Not Found</h1>
    <p style="color:var(--steel);margin-bottom:24px;">The page you are looking for does not exist.</p>
    <a class="pill pill-primary" href="${pageContext.request.contextPath}/login">Back to Login</a>
</div>
</body>
</html>
