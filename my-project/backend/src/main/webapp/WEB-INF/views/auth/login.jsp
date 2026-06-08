<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dang nhap - Apartment Management</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
</head>
<body style="margin:0;">

<div class="hero-login">
    <!-- Hero left -->
    <section class="hero-copy" aria-label="He thong quan ly can ho">
        <div class="eyebrow" style="color:var(--on-dark-muted);">He dieu hanh can ho / Truy cap an toan</div>
        <h1 class="hero-title" style="color:var(--on-dark);">Van hanh cao cap cho khong gian song hien dai.</h1>
        <p class="hero-subtitle">Bang dieu khien danh cho toa nha, tang, phong, cu dan va doi ngu van hanh.</p>

        <div class="signal-grid">
            <div class="signal-card">
                <div class="signal-value">24/7</div>
                <div class="signal-label">Giam sat van hanh</div>
            </div>
            <div class="signal-card">
                <div class="signal-value">SQL</div>
                <div class="signal-label">Du lieu truc tiep</div>
            </div>
            <div class="signal-card">
                <div class="signal-value">RBAC</div>
                <div class="signal-label">Phan quyen theo vai tro</div>
            </div>
        </div>
    </section>

    <!-- Login panel right -->
    <section class="login-panel" aria-label="Dang nhap">
        <div class="panel-header">
            <div class="panel-kicker">Bang dieu khien</div>
            <h2 class="panel-title">Dang nhap</h2>
        </div>

        <div class="alert alert-error" id="errorMessage">
            <c:if test="${not empty errorMessage}">${errorMessage}</c:if>
        </div>

        <form id="loginForm" action="${pageContext.request.contextPath}/login" method="POST" novalidate>
            <div class="form-group">
                <label class="form-label" for="identifier">Email hoac so dien thoai</label>
                <input class="text-input" type="text" id="identifier" name="identifier"
                       placeholder="admin@apartment.com"
                       autocomplete="username" required
                       value="${param.identifier}">
            </div>

            <div class="form-group">
                <label class="form-label" for="password">Mat khau</label>
                <div class="input-group">
                    <input class="text-input" type="password" id="password" name="password"
                           placeholder="Nhap mat khau"
                           autocomplete="current-password" required
                           style="padding-right:36px;">
                    <button type="button" id="togglePwd"
                            style="position:absolute;right:8px;top:50%;transform:translateY(-50%);
                                   background:none;border:none;cursor:pointer;font-size:16px;
                                   color:var(--stone);padding:4px;line-height:1;"
                            aria-label="Hien/An mat khau">&#128065;</button>
                </div>
            </div>

            <button type="submit" class="pill pill-accent button-wide" id="loginBtn">
                Dang nhap ngay
            </button>

            <div style="margin-top:16px;text-align:center;">
                <a class="card-link" href="${pageContext.request.contextPath}/forgot-password">
                    Quen mat khau
                </a>
            </div>
        </form>
    </section>
</div>

<script>
(function() {
    var errorMsg = '${errorMessage}';
    var errDiv = document.getElementById('errorMessage');
    if (errorMsg && errorMsg.trim() !== '') {
        errDiv.style.display = 'block';
        errDiv.textContent = errorMsg;
    } else {
        errDiv.style.display = 'none';
    }

    document.getElementById('togglePwd').addEventListener('click', function() {
        var p = document.getElementById('password');
        p.type = p.type === 'password' ? 'text' : 'password';
    });

    var form = document.getElementById('loginForm');
    var btn = document.getElementById('loginBtn');
    form.addEventListener('submit', function() {
        btn.disabled = true;
        btn.innerHTML = '<span class="spinner"></span> Dang xu ly...';
    });
})();
</script>
</body>
</html>
