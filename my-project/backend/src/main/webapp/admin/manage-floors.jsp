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
    <title>Quáº£n lÃ½ táº§ng - Quáº£n lÃ½ cÄƒn há»™</title>
    <link rel="stylesheet" href="<%= base %>/css/design-system.css?v=admin-lux-20260604">
</head>
<body>
    <div class="app-shell">
        <nav class="top-nav">
            <a class="brand-mark" href="<%= base %>/admin/dashboard.jsp"><span class="brand-symbol">AM</span><span>Quáº£n lÃ½ CÄƒn há»™</span></a>
            <div class="nav-links">
                <a class="nav-link" href="<%= base %>/admin/dashboard.jsp">Tá»•ng quan</a>
                <a class="nav-link is-active" href="<%= base %>/admin/floors.jsp">Táº§ng</a>
                <a class="nav-link" href="<%= base %>/admin/buildings.jsp">TÃ²a nhÃ </a>
                <a class="nav-link" href="<%= base %>/admin/rooms.jsp">PhÃ²ng</a>
                <% if ("ADMIN".equals(user.getRole())) { %>
                <a class="nav-link" href="<%= base %>/admin/users.jsp">NgÆ°á»i dÃ¹ng</a>
                <a class="nav-link" href="<%= base %>/admin/reports.jsp">BÃ¡o cÃ¡o</a>
                <% } %>
            </div>
            <div class="nav-actions"><a class="pill pill-secondary" href="<%= base %>/admin/settings.jsp">CÃ i Ä‘áº·t</a><a class="pill pill-primary" href="<%= base %>/admin/floors.jsp">Quay láº¡i</a></div>
        </nav>
        <main class="layout">
            <section class="hero-strip">
                <div>
                    <div class="eyebrow">Quy hoáº¡ch táº§ng</div>
                    <h1 class="page-title">Quáº£n lÃ½ táº§ng</h1>
                    <p class="page-subtitle">ThÃªm, cáº­p nháº­t vÃ  xÃ³a táº§ng cho cÃ¡c tÃ²a nhÃ .</p>
                </div>
            </section>

            <section class="module-stack">
                <div class="module-panel">
                    <h2 class="section-title">ThÃªm/Sá»­a táº§ng</h2>
                    <form id="floorForm" class="control-grid">
                        <input type="hidden" id="floorId">
                        <div class="form-group">
                            <label class="form-label" for="floorBuilding">TÃ²a nhÃ </label>
                            <select class="text-input" id="floorBuilding" required></select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="floorNumber">Sá»‘ táº§ng</label>
                            <input class="text-input" id="floorNumber" type="number" min="0" required placeholder="1">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="floorName">TÃªn</label>
                            <input class="text-input" id="floorName" maxlength="100" placeholder="Táº§ng 1">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="floorStatus">Tráº¡ng thÃ¡i</label>
                            <select class="text-input" id="floorStatus">
                                <option value="ACTIVE">Äang hoáº¡t Ä‘á»™ng</option>
                                <option value="INACTIVE">Táº¡m ngÆ°ng</option>
                            </select>
                        </div>
                        <div class="control-actions">
                            <button class="pill pill-accent" type="submit">LÆ°u táº§ng</button>
                            <button class="pill pill-secondary" type="button" id="resetForm">XÃ³a nháº­p liá»‡u</button>
                        </div>
                    </form>
                    <div id="message" class="status-message"></div>
                </div>

                <div class="module-panel">
                    <div class="toolbar-row">
                        <div>
                            <h2 class="section-title">SÆ¡ Ä‘á»“ táº§ng</h2>
                            <p class="section-note">Lá»c theo tÃ²a nhÃ  vÃ  quáº£n lÃ½ tá»«ng táº§ng.</p>
                        </div>
                        <div class="control-actions">
                            <select class="text-input" id="filterBuilding" style="width:220px"></select>
                            <button class="pill pill-secondary" type="button" id="refreshList">LÃ m má»›i</button>
                        </div>
                    </div>
                    <div class="table-wrap">
                        <table class="module-table">
                            <thead><tr><th>TÃ²a nhÃ </th><th>Sá»‘ táº§ng</th><th>TÃªn</th><th>PhÃ²ng</th><th>Tráº¡ng thÃ¡i</th><th>Thao tÃ¡c</th></tr></thead>
                            <tbody id="floorRows"><tr><td colspan="6">Äang táº£i...</td></tr></tbody>
                        </table>
                    </div>
                </div>
            </section>
        </main>
    </div>
    <script src="<%= base %>/js/navigation.js?v=admin-lux-20260604"></script>
    <script>
        const base = '<%= base %>';
        const buildingApi = base + '/api/v1/admin/buildings';
        const floorApi = base + '/api/v1/admin/floors';
        let buildings = [];
        let floors = [];

        const rows = document.getElementById('floorRows');
        const message = document.getElementById('message');
        const form = document.getElementById('floorForm');
        const floorBuilding = document.getElementById('floorBuilding');
        const filterBuilding = document.getElementById('filterBuilding');

        function showMessage(text, isError) {
            message.textContent = text;
            message.className = 'status-message show' + (isError ? ' error' : '');
        }

        function badge(status) {
            return '<span class="badge' + (status === 'ACTIVE' ? '' : ' badge-muted') + '">' + (status === 'INACTIVE' ? 'Táº¡m ngÆ°ng' : 'Äang hoáº¡t Ä‘á»™ng') + '</span>';
        }

        async function requestJson(url, options) {
            const response = await fetch(url, options);
            const payload = await response.json();
            if (!response.ok || payload.success === false) throw new Error(payload.message || 'YÃªu cáº§u khÃ´ng thÃ nh cÃ´ng');
            return payload.data;
        }

        function fillBuildingOptions() {
            const options = buildings.map(item => `<option value="${item.id}">${item.code} - ${item.name}</option>`).join('');
            floorBuilding.innerHTML = '<option value="">Chá»n tÃ²a nhÃ </option>' + options;
            filterBuilding.innerHTML = '<option value="">Táº¥t cáº£ tÃ²a nhÃ </option>' + options;
        }

        async function loadBuildings() {
            buildings = await requestJson(buildingApi);
            fillBuildingOptions();
        }

        async function loadFloors() {
            rows.innerHTML = '<tr><td colspan="6">Äang táº£i...</td></tr>';
            try {
                const buildingId = filterBuilding.value;
                floors = await requestJson(floorApi + (buildingId ? '?buildingId=' + encodeURIComponent(buildingId) : ''));
                rows.innerHTML = floors.length ? floors.map(item => `
                    <tr>
                        <td>${item.buildingCode || ''}</td>
                        <td>${item.number}</td>
                        <td>${item.name || ''}</td>
                        <td>${item.roomCount || 0}</td>
                        <td>${badge(item.status)}</td>
                        <td>
                            <div class="inline-actions">
                                <button class="action-button" type="button" onclick="editFloor('${item.id}')">Sá»­a</button>
                                <button class="action-button danger" type="button" onclick="deleteFloor('${item.id}')">XÃ³a</button>
                            </div>
                        </td>
                    </tr>
                `).join('') : '<tr><td colspan="6">ChÆ°a cÃ³ táº§ng.</td></tr>';
            } catch (error) {
                rows.innerHTML = '<tr><td colspan="6">KhÃ´ng thá»ƒ táº£i danh sÃ¡ch táº§ng.</td></tr>';
                showMessage(error.message, true);
            }
        }

        function editFloor(id) {
            const item = floors.find(floor => floor.id === id);
            if (!item) return;
            document.getElementById('floorId').value = item.id;
            floorBuilding.value = item.buildingId || '';
            document.getElementById('floorNumber').value = item.number || '';
            document.getElementById('floorName').value = item.name || '';
            document.getElementById('floorStatus').value = item.status || 'ACTIVE';
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }

        async function deleteFloor(id) {
            if (!confirm('XÃ³a táº§ng nÃ y? Cáº§n xÃ³a cÃ¡c phÃ²ng trÆ°á»›c.')) return;
            try {
                await requestJson(floorApi + '/' + id, { method: 'DELETE' });
                showMessage('ÄÃ£ xÃ³a táº§ng thÃ nh cÃ´ng.', false);
                await loadFloors();
            } catch (error) {
                showMessage(error.message, true);
            }
        }

        form.addEventListener('submit', async event => {
            event.preventDefault();
            const id = document.getElementById('floorId').value;
            const payload = {
                buildingId: floorBuilding.value,
                number: Number(document.getElementById('floorNumber').value),
                name: document.getElementById('floorName').value.trim(),
                status: document.getElementById('floorStatus').value
            };
            try {
                await requestJson(floorApi + (id ? '/' + id : ''), {
                    method: id ? 'PUT' : 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(payload)
                });
                form.reset();
                document.getElementById('floorId').value = '';
                showMessage('ÄÃ£ lÆ°u táº§ng thÃ nh cÃ´ng.', false);
                await loadFloors();
            } catch (error) {
                showMessage(error.message, true);
            }
        });

        document.getElementById('resetForm').addEventListener('click', () => {
            form.reset();
            document.getElementById('floorId').value = '';
        });
        document.getElementById('refreshList').addEventListener('click', loadFloors);
        filterBuilding.addEventListener('change', loadFloors);

        (async function init() {
            try {
                await loadBuildings();
                await loadFloors();
            } catch (error) {
                showMessage(error.message, true);
            }
        })();
    </script>
</body>
</html>
