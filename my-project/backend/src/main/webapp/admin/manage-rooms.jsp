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
    <title>Quáº£n lÃ½ phÃ²ng - Quáº£n lÃ½ cÄƒn há»™</title>
    <link rel="stylesheet" href="<%= base %>/css/design-system.css?v=admin-lux-20260604">
</head>
<body>
    <div class="app-shell">
        <nav class="top-nav">
            <a class="brand-mark" href="<%= base %>/admin/dashboard.jsp"><span class="brand-symbol">AM</span><span>Quáº£n lÃ½ CÄƒn há»™</span></a>
            <div class="nav-links">
                <a class="nav-link" href="<%= base %>/admin/dashboard.jsp">Tá»•ng quan</a>
                <a class="nav-link" href="<%= base %>/admin/buildings.jsp">TÃ²a nhÃ </a>
                <a class="nav-link" href="<%= base %>/admin/floors.jsp">Táº§ng</a>
                <a class="nav-link is-active" href="<%= base %>/admin/rooms.jsp">PhÃ²ng</a>
                <% if ("ADMIN".equals(user.getRole())) { %>
                <a class="nav-link" href="<%= base %>/admin/users.jsp">NgÆ°á»i dÃ¹ng</a>
                <a class="nav-link" href="<%= base %>/admin/reports.jsp">BÃ¡o cÃ¡o</a>
                <% } %>
            </div>
            <div class="nav-actions"><a class="pill pill-secondary" href="<%= base %>/admin/settings.jsp">CÃ i Ä‘áº·t</a><a class="pill pill-primary" href="<%= base %>/admin/rooms.jsp">Quay láº¡i</a></div>
        </nav>
        <main class="layout">
            <section class="hero-strip">
                <div>
                    <div class="eyebrow">Dá»¯ liá»‡u cÄƒn há»™</div>
                    <h1 class="page-title">Quáº£n lÃ½ phÃ²ng</h1>
                    <p class="page-subtitle">ThÃªm, cáº­p nháº­t vÃ  xÃ³a cÃ¡c phÃ²ng trong tÃ²a nhÃ .</p>
                </div>
            </section>

            <section class="module-stack">
                <div class="module-panel">
                    <h2 class="section-title">ThÃªm/Sá»­a phÃ²ng</h2>
                    <form id="roomForm" class="control-grid">
                        <input type="hidden" id="roomId">
                        <div class="form-group">
                            <label class="form-label" for="roomBuilding">TÃ²a nhÃ </label>
                            <select class="text-input" id="roomBuilding" required></select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="roomFloor">Táº§ng</label>
                            <select class="text-input" id="roomFloor" required></select>
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="roomCode">MÃ£</label>
                            <input class="text-input" id="roomCode" required maxlength="30" placeholder="A-101">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="roomName">TÃªn</label>
                            <input class="text-input" id="roomName" maxlength="100" placeholder="CÄƒn há»™ A-101">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="roomArea">Diá»‡n tÃ­ch</label>
                            <input class="text-input" id="roomArea" type="number" min="1" step="0.01" required placeholder="65.5">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="roomType">Loáº¡i</label>
                            <input class="text-input" id="roomType" maxlength="50" placeholder="CÄƒn há»™">
                        </div>
                        <div class="form-group">
                            <label class="form-label" for="roomStatus">Tráº¡ng thÃ¡i</label>
                            <select class="text-input" id="roomStatus">
                                <option value="VACANT">CÃ²n trá»‘ng</option>
                                <option value="OCCUPIED">ÄÃ£ cÃ³ ngÆ°á»i á»Ÿ</option>
                                <option value="MAINTENANCE">Báº£o trÃ¬</option>
                                <option value="INACTIVE">Táº¡m ngÆ°ng</option>
                            </select>
                        </div>
                        <div class="control-actions">
                            <button class="pill pill-accent" type="submit">LÆ°u phÃ²ng</button>
                            <button class="pill pill-secondary" type="button" id="resetForm">XÃ³a nháº­p liá»‡u</button>
                        </div>
                    </form>
                    <div id="message" class="status-message"></div>
                </div>

                <div class="module-panel">
                    <div class="toolbar-row">
                        <div>
                            <h2 class="section-title">Danh má»¥c phÃ²ng</h2>
                            <p class="section-note">Lá»c theo tÃ²a nhÃ , táº§ng, tráº¡ng thÃ¡i hoáº·c tá»« khÃ³a.</p>
                        </div>
                        <div class="control-actions">
                            <select class="text-input" id="filterBuilding" style="width:180px"></select>
                            <select class="text-input" id="filterFloor" style="width:180px"></select>
                            <select class="text-input" id="filterStatus" style="width:170px">
                                <option value="">Táº¥t cáº£ tráº¡ng thÃ¡i</option>
                                <option value="VACANT">CÃ²n trá»‘ng</option>
                                <option value="OCCUPIED">ÄÃ£ cÃ³ ngÆ°á»i á»Ÿ</option>
                                <option value="MAINTENANCE">Báº£o trÃ¬</option>
                                <option value="INACTIVE">Táº¡m ngÆ°ng</option>
                            </select>
                            <input class="text-input" id="filterKeyword" style="width:190px" placeholder="TÃ¬m mÃ£/tÃªn">
                            <button class="pill pill-secondary" type="button" id="refreshList">LÃ m má»›i</button>
                        </div>
                    </div>
                    <div class="table-wrap">
                        <table class="module-table">
                            <thead><tr><th>MÃ£</th><th>TÃªn</th><th>TÃ²a nhÃ </th><th>Táº§ng</th><th>Diá»‡n tÃ­ch</th><th>Loáº¡i</th><th>Tráº¡ng thÃ¡i</th><th>Thao tÃ¡c</th></tr></thead>
                            <tbody id="roomRows"><tr><td colspan="8">Äang táº£i...</td></tr></tbody>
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
        const roomApi = base + '/api/v1/admin/rooms';
        let buildings = [];
        let floors = [];
        let rooms = [];

        const rows = document.getElementById('roomRows');
        const message = document.getElementById('message');
        const form = document.getElementById('roomForm');
        const roomBuilding = document.getElementById('roomBuilding');
        const roomFloor = document.getElementById('roomFloor');
        const filterBuilding = document.getElementById('filterBuilding');
        const filterFloor = document.getElementById('filterFloor');

        function showMessage(text, isError) {
            message.textContent = text;
            message.className = 'status-message show' + (isError ? ' error' : '');
        }

        function badge(status) {
            const active = status === 'VACANT' || status === 'OCCUPIED';
            const labels = {
                VACANT: 'CÃ²n trá»‘ng',
                OCCUPIED: 'ÄÃ£ cÃ³ ngÆ°á»i á»Ÿ',
                MAINTENANCE: 'Báº£o trÃ¬',
                INACTIVE: 'Táº¡m ngÆ°ng'
            };
            return '<span class="badge' + (active ? '' : ' badge-muted') + '">' + (labels[status] || 'CÃ²n trá»‘ng') + '</span>';
        }

        async function requestJson(url, options) {
            const response = await fetch(url, options);
            const payload = await response.json();
            if (!response.ok || payload.success === false) throw new Error(payload.message || 'YÃªu cáº§u khÃ´ng thÃ nh cÃ´ng');
            return payload.data;
        }

        function buildingOptions(prefix) {
            return prefix + buildings.map(item => `<option value="${item.id}">${item.code} - ${item.name}</option>`).join('');
        }

        function floorOptions(buildingId, prefix) {
            const list = buildingId ? floors.filter(item => item.buildingId === buildingId) : floors;
            return prefix + list.map(item => `<option value="${item.id}">${item.buildingCode || ''} / Táº§ng ${item.number}</option>`).join('');
        }

        async function loadLookups() {
            buildings = await requestJson(buildingApi);
            floors = await requestJson(floorApi);
            roomBuilding.innerHTML = buildingOptions('<option value="">Chá»n tÃ²a nhÃ </option>');
            filterBuilding.innerHTML = buildingOptions('<option value="">Táº¥t cáº£ tÃ²a nhÃ </option>');
            roomFloor.innerHTML = floorOptions('', '<option value="">Chá»n táº§ng</option>');
            filterFloor.innerHTML = floorOptions('', '<option value="">Táº¥t cáº£ táº§ng</option>');
        }

        async function loadRooms() {
            rows.innerHTML = '<tr><td colspan="8">Äang táº£i...</td></tr>';
            try {
                const params = new URLSearchParams();
                if (filterBuilding.value) params.set('buildingId', filterBuilding.value);
                if (filterFloor.value) params.set('floorId', filterFloor.value);
                if (document.getElementById('filterStatus').value) params.set('status', document.getElementById('filterStatus').value);
                if (document.getElementById('filterKeyword').value.trim()) params.set('keyword', document.getElementById('filterKeyword').value.trim());
                rooms = await requestJson(roomApi + (params.toString() ? '?' + params.toString() : ''));
                rows.innerHTML = rooms.length ? rooms.map(item => `
                    <tr>
                        <td>${item.code || ''}</td>
                        <td>${item.name || ''}</td>
                        <td>${item.buildingCode || ''}</td>
                        <td>${item.floorNumber || ''}</td>
                        <td>${item.area || ''}</td>
                        <td>${item.roomType || ''}</td>
                        <td>${badge(item.status)}</td>
                        <td>
                            <div class="inline-actions">
                                <button class="action-button" type="button" onclick="editRoom('${item.id}')">Sá»­a</button>
                                <button class="action-button danger" type="button" onclick="deleteRoom('${item.id}')">XÃ³a</button>
                            </div>
                        </td>
                    </tr>
                `).join('') : '<tr><td colspan="8">ChÆ°a cÃ³ phÃ²ng.</td></tr>';
            } catch (error) {
                rows.innerHTML = '<tr><td colspan="8">KhÃ´ng thá»ƒ táº£i danh sÃ¡ch phÃ²ng.</td></tr>';
                showMessage(error.message, true);
            }
        }

        function syncRoomFloors() {
            roomFloor.innerHTML = floorOptions(roomBuilding.value, '<option value="">Chá»n táº§ng</option>');
        }

        function syncFilterFloors() {
            filterFloor.innerHTML = floorOptions(filterBuilding.value, '<option value="">Táº¥t cáº£ táº§ng</option>');
        }

        function editRoom(id) {
            const item = rooms.find(room => room.id === id);
            if (!item) return;
            document.getElementById('roomId').value = item.id;
            roomBuilding.value = item.buildingId || '';
            syncRoomFloors();
            roomFloor.value = item.floorId || '';
            document.getElementById('roomCode').value = item.code || '';
            document.getElementById('roomName').value = item.name || '';
            document.getElementById('roomArea').value = item.area || '';
            document.getElementById('roomType').value = item.roomType || '';
            document.getElementById('roomStatus').value = item.status || 'VACANT';
            window.scrollTo({ top: 0, behavior: 'smooth' });
        }

        async function deleteRoom(id) {
            if (!confirm('XÃ³a phÃ²ng nÃ y?')) return;
            try {
                await requestJson(roomApi + '/' + id, { method: 'DELETE' });
                showMessage('ÄÃ£ xÃ³a phÃ²ng thÃ nh cÃ´ng.', false);
                await loadRooms();
            } catch (error) {
                showMessage(error.message, true);
            }
        }

        form.addEventListener('submit', async event => {
            event.preventDefault();
            const id = document.getElementById('roomId').value;
            const payload = {
                floorId: roomFloor.value,
                code: document.getElementById('roomCode').value.trim(),
                name: document.getElementById('roomName').value.trim(),
                area: Number(document.getElementById('roomArea').value),
                roomType: document.getElementById('roomType').value.trim(),
                status: document.getElementById('roomStatus').value
            };
            try {
                await requestJson(roomApi + (id ? '/' + id : ''), {
                    method: id ? 'PUT' : 'POST',
                    headers: { 'Content-Type': 'application/json' },
                    body: JSON.stringify(payload)
                });
                form.reset();
                document.getElementById('roomId').value = '';
                syncRoomFloors();
                showMessage('ÄÃ£ lÆ°u phÃ²ng thÃ nh cÃ´ng.', false);
                await loadRooms();
            } catch (error) {
                showMessage(error.message, true);
            }
        });

        roomBuilding.addEventListener('change', syncRoomFloors);
        filterBuilding.addEventListener('change', () => {
            syncFilterFloors();
            loadRooms();
        });
        filterFloor.addEventListener('change', loadRooms);
        document.getElementById('filterStatus').addEventListener('change', loadRooms);
        document.getElementById('filterKeyword').addEventListener('input', () => window.clearTimeout(window.roomSearchTimer));
        document.getElementById('filterKeyword').addEventListener('keyup', () => {
            window.clearTimeout(window.roomSearchTimer);
            window.roomSearchTimer = window.setTimeout(loadRooms, 250);
        });
        document.getElementById('resetForm').addEventListener('click', () => {
            form.reset();
            document.getElementById('roomId').value = '';
            syncRoomFloors();
        });
        document.getElementById('refreshList').addEventListener('click', loadRooms);

        (async function init() {
            try {
                await loadLookups();
                await loadRooms();
            } catch (error) {
                showMessage(error.message, true);
            }
        })();
    </script>
</body>
</html>
