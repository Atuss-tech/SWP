<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LiÃªn káº¿t Ä‘áº·t láº¡i khÃ´ng há»£p lá»‡</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/design-system.css">
</head>
<body>
    <main class="hero-login">
        <section class="hero-copy">
            <div class="eyebrow">LiÃªn káº¿t Ä‘áº·t láº¡i khÃ´ng kháº£ dá»¥ng</div>
            <h1 class="hero-title">KhÃ´ng thá»ƒ sá»­ dá»¥ng liÃªn káº¿t Ä‘áº·t láº¡i nÃ y.</h1>
            <p class="hero-subtitle"><%= request.getAttribute("message") %></p>
        </section>
        <section class="login-panel">
            <a class="pill pill-accent button-wide" href="<%= request.getContextPath() %>/forgot-password">YÃªu cáº§u liÃªn káº¿t má»›i</a>
            <div style="margin-top:16px;text-align:center;">
                <a class="card-link" href="<%= request.getContextPath() %>/login.jsp">Quay láº¡i Ä‘Äƒng nháº­p</a>
            </div>
        </section>
    </main>
</body>
</html>
