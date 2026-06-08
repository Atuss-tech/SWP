<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ÄÃ£ gá»­i hÆ°á»›ng dáº«n Ä‘áº·t láº¡i</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/design-system.css">
</head>
<body>
    <main class="hero-login">
        <section class="hero-copy">
            <div class="eyebrow">YÃªu cáº§u Ä‘Ã£ Ä‘Æ°á»£c tiáº¿p nháº­n</div>
            <h1 class="hero-title">Vui lÃ²ng kiá»ƒm tra hÆ°á»›ng dáº«n Ä‘áº·t láº¡i.</h1>
            <p class="hero-subtitle"><%= request.getAttribute("message") %></p>
        </section>
        <section class="login-panel">
            <div class="panel-header">
                <div class="panel-kicker">KIá»‚M THá»¬ Cá»¤C Bá»˜</div>
                <h2 class="panel-title">BÆ°á»›c tiáº¿p theo</h2>
            </div>
            <% if (request.getAttribute("resetLink") != null) { %>
                <a class="pill pill-accent button-wide" href="<%= request.getAttribute("resetLink") %>">Má»Ÿ biá»ƒu máº«u Ä‘áº·t láº¡i</a>
            <% } else { %>
                <p class="section-note">Náº¿u tÃ i khoáº£n tá»“n táº¡i, liÃªn káº¿t Ä‘áº·t láº¡i sáº½ Ä‘Æ°á»£c cung cáº¥p qua nhÃ  cung cáº¥p Ä‘Ã£ cáº¥u hÃ¬nh.</p>
            <% } %>
            <div style="margin-top:16px;text-align:center;">
                <a class="card-link" href="<%= request.getContextPath() %>/login.jsp">Quay láº¡i Ä‘Äƒng nháº­p</a>
            </div>
        </section>
    </main>
</body>
</html>
