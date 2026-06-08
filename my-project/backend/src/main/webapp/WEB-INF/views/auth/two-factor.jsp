<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page isELIgnored="false" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Xac thuc 2 buoc - Apartment Management</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
</head>
<body style="margin:0;">
<div class="hero-login">
    <section class="hero-copy" aria-label="Xac thuc 2 buoc">
        <div class="eyebrow" style="color:var(--on-dark-muted);">Bao mat tang cuong</div>
        <h1 class="hero-title" style="color:var(--on-dark);">Xac thuc hai buoc.</h1>
        <p class="hero-subtitle">Nhap ma xac thuc 6 chu so tu ung dung xac thuc de tiep tuc.</p>
        <div class="signal-grid">
            <div class="signal-card">
                <div class="signal-value">TOTP</div>
                <div class="signal-label">Ma 6 so</div>
            </div>
            <div class="signal-card">
                <div class="signal-value">30s</div>
                <div class="signal-label">Hieu luc ma</div>
            </div>
            <div class="signal-card">
                <div class="signal-value">Backup</div>
                <div class="signal-label">Ma du phong</div>
            </div>
        </div>
    </section>
    <section class="login-panel" aria-label="Ma xac thuc">
        <div class="panel-header">
            <div class="panel-kicker">Xac thuc</div>
            <h2 class="panel-title">Nhap ma OTP</h2>
            <p class="page-subtitle" style="margin-top:8px;">Ma da duoc gui den email va ung dung xac thuc cua ban.</p>
        </div>
        <div class="alert alert-error" id="errorMessage"><c:if test="${not empty error}">${error}</c:if></div>
        <form action="${pageContext.request.contextPath}/auth/2fa" method="POST" novalidate>
            <div class="form-group">
                <label class="form-label" for="otp">Ma xac thuc</label>
                <div style="display:flex;gap:8px;justify-content:center;">
                    <c:forEach begin="1" end="6" var="i">
                        <input class="text-input" type="text" id="otp${i}" name="otp${i}"
                               maxlength="1" style="width:48px;text-align:center;font-size:20px;"
                               autocomplete="one-time-code" inputmode="numeric" pattern="[0-9]"
                               required>
                    </c:forEach>
                </div>
                <div class="form-hint" style="text-align:center;margin-top:8px;">
                    Ma con hieu luc trong: <span id="countdown">30</span> giay
                </div>
            </div>
            <button type="submit" class="pill pill-accent button-wide">Xac nhan</button>
            <div style="margin-top:16px;text-align:center;">
                <a class="card-link" href="${pageContext.request.contextPath}/auth/2fa/backup">Dung ma backup</a>
                <span style="color:var(--hairline);margin:0 8px;">|</span>
                <a class="card-link" href="${pageContext.request.contextPath}/login">Quay lai dang nhap</a>
            </div>
        </form>
    </section>
</div>
<script>
(function(){
    var inputs = document.querySelectorAll('[id^="otp"]');
    inputs.forEach(function(inp, idx){
        inp.addEventListener('input', function(){
            if(this.value && idx < inputs.length-1) inputs[idx+1].focus();
        });
        inp.addEventListener('keydown', function(e){
            if(e.key === 'Backspace' && !this.value && idx > 0) inputs[idx-1].focus();
        });
    });
    var time = 30, cd = document.getElementById('countdown');
    setInterval(function(){
        time--; cd.textContent = time;
        if(time<=0) cd.textContent = '0 (da het han)';
    },1000);
    var err = '${error}';
    if(err) document.getElementById('errorMessage').style.display='block';
})();
</script>
</body>
</html>
