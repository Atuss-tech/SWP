<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Äáº·t láº¡i máº­t kháº©u - Quáº£n lÃ½ cÄƒn há»™</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/design-system.css">
</head>
<body>
    <main class="hero-login">
        <section class="hero-copy">
            <div class="eyebrow">ThÃ´ng tin Ä‘Äƒng nháº­p má»›i</div>
            <h1 class="hero-title">Táº¡o máº­t kháº©u máº¡nh hÆ¡n.</h1>
            <p class="hero-subtitle">DÃ¹ng tá»‘i thiá»ƒu 8 kÃ½ tá»±, cÃ³ chá»¯ hoa, chá»¯ thÆ°á»ng, sá»‘ vÃ  kÃ½ tá»± Ä‘áº·c biá»‡t.</p>
        </section>
        <section class="login-panel">
            <div class="panel-header">
                <div class="panel-kicker">Äáº¶T Láº I Máº¬T KHáº¨U</div>
                <h2 class="panel-title">Thiáº¿t láº­p máº­t kháº©u má»›i</h2>
            </div>
            <% if (request.getAttribute("message") != null) { %>
                <div class="error-message show"><%= request.getAttribute("message") %></div>
            <% } %>
            <form method="post" action="<%= request.getContextPath() %>/reset-password">
                <input type="hidden" name="reset_token" value="<%= request.getAttribute("token") %>">
                <div class="form-group">
                    <label class="form-label" for="new_password">Máº­t kháº©u má»›i</label>
                    <input class="text-input" id="new_password" name="new_password" type="password" required oninput="checkStrength(this.value)">
                    <p id="strength" class="section-note">Äang chá» nháº­p máº­t kháº©u.</p>
                </div>
                <div class="form-group">
                    <label class="form-label" for="confirm_password">XÃ¡c nháº­n máº­t kháº©u</label>
                    <input class="text-input" id="confirm_password" name="confirm_password" type="password" required>
                </div>
                <button class="pill pill-accent button-wide" type="submit">Äáº·t láº¡i máº­t kháº©u</button>
            </form>
        </section>
    </main>
    <script>
        function checkStrength(value) {
            const ok = /^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&]).{8,72}$/.test(value);
            document.getElementById('strength').textContent = ok ? 'Máº­t kháº©u Ä‘Ã£ Ä‘áº¡t yÃªu cáº§u.' : 'Cáº§n chá»¯ hoa, chá»¯ thÆ°á»ng, sá»‘, kÃ½ tá»± Ä‘áº·c biá»‡t vÃ  dÃ i 8-72 kÃ½ tá»±.';
        }
    </script>
</body>
</html>
