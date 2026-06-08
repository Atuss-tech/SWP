<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>HoÃ n táº¥t Ä‘áº·t láº¡i máº­t kháº©u</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/design-system.css">
</head>
<body>
    <main class="hero-login">
        <section class="hero-copy">
            <div class="eyebrow">ThÃ´ng tin Ä‘Äƒng nháº­p Ä‘Ã£ cáº­p nháº­t</div>
            <h1 class="hero-title">Äáº·t láº¡i máº­t kháº©u thÃ nh cÃ´ng.</h1>
            <p class="hero-subtitle"><%= request.getAttribute("message") %></p>
        </section>
        <section class="login-panel">
            <a class="pill pill-accent button-wide" href="<%= request.getContextPath() %>/login.jsp">Quay láº¡i Ä‘Äƒng nháº­p</a>
        </section>
    </main>
</body>
</html>
