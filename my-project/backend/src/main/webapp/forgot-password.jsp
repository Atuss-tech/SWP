<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>QuÃªn máº­t kháº©u - Quáº£n lÃ½ cÄƒn há»™</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/design-system.css">
</head>
<body>
    <main class="hero-login">
        <section class="hero-copy">
            <div class="eyebrow">KhÃ´i phá»¥c tÃ i khoáº£n</div>
            <h1 class="hero-title">KhÃ´i phá»¥c quyá»n truy cáº­p an toÃ n.</h1>
            <p class="hero-subtitle">Nháº­p email hoáº·c sá»‘ Ä‘iá»‡n thoáº¡i. Pháº£n há»“i sáº½ Ä‘Æ°á»£c giá»¯ chung Ä‘á»ƒ báº£o vá»‡ tÃ i khoáº£n cÆ° dÃ¢n vÃ  nhÃ¢n sá»±.</p>
        </section>
        <section class="login-panel">
            <div class="panel-header">
                <div class="panel-kicker">QUY TRÃŒNH Äáº¶T Láº I</div>
                <h2 class="panel-title">QuÃªn máº­t kháº©u</h2>
            </div>
            <% if (request.getAttribute("message") != null) { %>
                <div class="error-message show"><%= request.getAttribute("message") %></div>
            <% } %>
            <form method="post" action="<%= request.getContextPath() %>/forgot-password">
                <div class="form-group">
                    <label class="form-label" for="email_or_phone">Email hoáº·c sá»‘ Ä‘iá»‡n thoáº¡i</label>
                    <input class="text-input" id="email_or_phone" name="email_or_phone" required autocomplete="username">
                </div>
                <div class="form-group">
                    <label class="form-label" for="channel">KÃªnh nháº­n thÃ´ng tin</label>
                    <select class="text-input" id="channel" name="channel">
                        <option value="EMAIL">Email</option>
                        <option value="SMS">Tin nháº¯n SMS</option>
                    </select>
                </div>
                <button class="pill pill-accent button-wide" type="submit">Gá»­i hÆ°á»›ng dáº«n Ä‘áº·t láº¡i</button>
                <div style="margin-top:16px;text-align:center;">
                    <a class="card-link" href="<%= request.getContextPath() %>/login.jsp">Quay láº¡i Ä‘Äƒng nháº­p</a>
                </div>
            </form>
        </section>
    </main>
</body>
</html>
