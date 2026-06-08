<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true"%>
<%@ page import="com.apartment.dto.SessionUserDTO"%>
<%
    SessionUserDTO user = (SessionUserDTO) session.getAttribute("currentUser");
    if (user == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String base = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quáº£n lÃ½ tÃ²a nhÃ  - Quáº£n lÃ½ cÄƒn há»™</title>
    <link rel="stylesheet" href="<%= base %>/css/design-system.css?v=admin-lux-20260604">
</head>
<body>
    <div class="app-shell">
        <nav class="top-nav">
            <a class="brand-mark" href="<%= base %>/admin/dashboard.jsp"><span class="brand-symbol">AM</span><span>Quáº£n lÃ½ CÄƒn há»™</span></a>
            <div class="nav-links">
                <a class="nav-link" href="<%= base %>/admin/dashboard.jsp">Tá»•ng quan</a>
                <a class="nav-link is-active" href="<%= base %>/admin/buildings.jsp">TÃ²a nhÃ </a>
                <a class="nav-link" href="<%= base %>/admin/floors.jsp">Táº§ng</a>
                <a class="nav-link" href="<%= base %>/admin/rooms.jsp">PhÃ²ng</a>
                <% if ("ADMIN".equals(user.getRole())) { %>
                <a class="nav-link" href="<%= base %>/admin/users.jsp">NgÆ°á»i dÃ¹ng</a>
                <a class="nav-link" href="<%= base %>/admin/reports.jsp">BÃ¡o cÃ¡o</a>
                <% } %>
            </div>
            <div class="nav-actions"><a class="pill pill-secondary" href="<%= base %>/admin/settings.jsp">CÃ i Ä‘áº·t</a><a class="pill pill-primary" href="<%= base %>/admin/buildings.jsp">Quay láº¡i</a></div>
        </nav>
        <main class="layout">
            <section class="hero-strip">
                <div>
                    <div class="eyebrow">PhÃ¢n há»‡ cáº¥u trÃºc</div>
                    <h1 class="page-title">Quáº£n lÃ½ tÃ²a nhÃ </h1>
                    <p class="page-subtitle">ThÃªm, cáº­p nháº­t vÃ  xÃ³a há»“ sÆ¡ tÃ²a nhÃ .</p>
                </div>
            </section>

            <section class="module-stack">
                <div class="module-panel">
                    <h2 class="section-title">ThÃªm/Sá»­a tÃ²a nhÃ </h2>
                    <form id="buildingForm" class="control-grid">
                        <input type="hidden" id="buildingId">
                        <div class="form-group">
                            <label class="form-label" for="buildingCode">MÃ£</label>
                            <input class="text-input" id="buildingCode" required maxlength="20" placeholder="A">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="buildingName">TÃªn</label>
                            <input class="text-input" id="buildingName" required maxlength="100" placeholder="TÃ²a nhÃ  A">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="buildingAddress">Äá»‹a chá»‰</label>
                            <input class="text-input" id="buildingAddress" maxlength="255" placeholder="123 Nguyen Trai">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="buildingStatus">Tráº¡ng thÃ¡i</label>
                            <select class="text-input" id="buildingStatus">
                                <option value="ACTIVE">Äang hoáº¡t Ä‘á»™ng</option>
                                <option value="INACTIVE">Táº¡m ngÆ°ng</option>
                            </select>
                        </div>
                        <div class="control-actions">
                            <button class="pill pill-accent" type="submit">LÆ°u tÃ²a nhÃ </button>
                            <button class="pill pill-secondary" type="button" id="resetForm">XÃ³a nháº­p liá»‡u</button>
                        </div>
                    </form>
                    <div id="message" class="status-message"></div>
                </div>

                <div class="module-panel">
                    <div class="toolbar-row">
                        <div>
                            <h2 class="section-title">Danh sÃ¡ch tÃ²a nhÃ </h2>
                            <p class="section-note">Dá»¯ liá»‡u trá»±c tiáº¿p tá»« /api/v1/admin/buildings.</p>
                        </div>
                        <button class="pill pill-secondary" type="button" id="refreshList">LÃ m má»›i</button>
                    </div>
                    <div class="table-wrap">
                        <table class="module-table">
                            <thead><tr><th>MÃ£</th><th>TÃªn</th><th>Äá»‹a chá»‰</th><th>Tráº¡ng thÃ¡i</th><th>Thao tÃ¡c</th></tr></thead>
                            <tbody id="buildingRows"><tr><td colspan="5">Äang táº£i...</td></tr></tbody>
                        </table>
                    </div>
                </div>
            </section>
        </main>
    </div>
    <script src="<%= base %>/js/navigation.js?v=admin-lux-20260604"></script>
    <script>
        const apiBase = '<%= base %>/api/v1/admin/buildings';
        let buildings = [];

        const rows = document.getElementById('buildingRows');
        const message = document.getElementById('message');
        const form = document.getElementById('buildingForm');

        function showMessage(text, isError) {
            message.textContent = text;
            message.className = 'status-message show' + (isError ? ' error' : '');
        }

        function badge(status) {
            const muted = status === 'ACTIVE' ? '' : ' badge-muted';
            return '<span class="badge' + muted + '">' + (status === 'INACTIVE' ? 'Táº¡m ngÆ°ng' : 'Äang hoáº¡t Ä‘á»™ng') + '</span>';
        }

        async function requestJson(url, options) {
            const response = await fetch(url, options);
            const payload = await response.json();
            if (!response.ok || payload.success === false) {
                throw new Error(payload.message || 'YÃªu cáº§u khÃ´ng thÃ nh cÃ´ng');
            }
            return payload.data;
        }

        async function loadBuildings() {
            rows.innerHTML = '<tr><td colspan="5">Äang táº£i...</td></tr>';
            try {
                buildings = await requestJson(apiBase);
                rows.innerHTML = buildings.length ? buildings.map(item => `
                    <tr>
                        <td>${item.code || ''}</td>
                        <td>${item.name || ''}</td>
                        <td>${item.address || ''}</td>
                        <td>${badge(item.status)}</td>
                        <td>
                            <div class="inline-actions">
                                <button class="action-button" type="button" onclick="editBuilding('${item.id}')">Sá»­a</button>
                                <button class="action-button danger" type="button" onclick="deleteBuilding('${item.id}')">XÃ³a</button>
                            </div>
                        </td>
                    </tr>
                `).join('') : '<tr><td colspan="5">ChÆ°a cÃ³ tÃ²a nhÃ .</td></tr>';
            } catch (error) {
                rows.innerHTML = '<tr><td colspan="5">KhÃ´ng thá»ƒ táº£i danh sÃ¡ch tÃ²a nhÃ .</td></tr>';
                showMessage(error.message, true);
            }
        }

        function editBuilding(id) {
            const item = buildings.find(building => building.id === id);
            if (!item) return;
            document.getElementById('buildingId').value = item.id;
            document.getElementById('buildingCode').value = item.code || '';
            document.getElementById('buildingName').value = item.name || '';
            document.getElementById('buildingAddress').value = item.address || '';
            document.getElementById('buildingStatus').value = item.status || 'ACTIVE';
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }

        async function deleteBuilding(id) {
            if (!confirm('XÃ³a tÃ²a nhÃ  nÃ y? Cáº§n xÃ³a cÃ¡c táº§ng trÆ°á»›c.')) return;
            try {
                await requestJson(apiBase + '/' + id, { method: 'DELETE' });
                showMessage('ÄÃ£ xÃ³a tÃ²a nhÃ  thÃ nh cÃ´ng.', false);
                await loadBuildings();
            } catch (error) {
                showMessage(error.message, true);
            }
        }

        form.addEventListener('submit', async event => {
            event.preventDefault();
            const id = document.getElementById('buildingId').value;
            const payload = {
                code: document.getElementById('buildingCode').value.trim(),
                name: document.getElementById('buildingName').value.trim(),
                address: document.getElementById('buildingAddress').value.trim(),
                status: document.getElementById('buildingStatus').value
            };
            try {
                await requestJson(apiBase + (id ? '/' + id : ''), {
                    method: id ? 'PUT' : 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(payload)
                });
                form.reset();
                document.getElementById('buildingId').value = '';
                showMessage('ÄÃ£ lÆ°u tÃ²a nhÃ  thÃ nh cÃ´ng.', false);
                await loadBuildings();
            } catch (error) {
                showMessage(error.message, true);
            }
        });

        document.getElementById('resetForm').addEventListener('click', () => {
            form.reset();
            document.getElementById('buildingId').value = '';
        });
        document.getElementById('refreshList').addEventListener('click', loadBuildings);
        loadBuildings();
    </script>
</body>
</html>
