<%@page import="java.util.List"%>
<%@page import="model.bean.CartItem"%>
<%@page import="model.bean.User"%>
<%@page import="model.dao.WishlistDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    User headerUser = (User) session.getAttribute("currentUser");
    List<CartItem> headerCart = (List<CartItem>) session.getAttribute("cart");
    int totalItems = 0;
    if (headerCart != null) {
        for (CartItem item : headerCart) {
            totalItems += item.getQuantity();
        }
    }
    int wishlistCount = 0;
    if (headerUser != null) {
        Integer wc = (Integer) session.getAttribute("wishlistCount");
        if (wc == null) {
            wc = new WishlistDAO().getWishlistProductIds(headerUser.getUsername()).size();
            session.setAttribute("wishlistCount", wc);
        }
        wishlistCount = wc;
    }
%>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">

<style>
    :root {
        --nr-black: #0a0a0a;
        --nr-white: #ffffff;
        --nr-gray-50: #fafafa;
        --nr-gray-100: #f4f4f5;
        --nr-gray-200: #e4e4e7;
        --nr-gray-500: #71717a;
        --nr-gray-700: #3f3f46;
        --nr-red: #dc2626;
        --nr-green: #16a34a;
    }

    * { box-sizing: border-box; }
    html { scroll-behavior: smooth; }
    body {
        font-family: 'Plus Jakarta Sans', 'Segoe UI', sans-serif;
        margin: 0;
        background: #ffffff;
        color: var(--nr-black);
        -webkit-font-smoothing: antialiased;
    }

    /* LEVENTS-STYLE ULTRA-MINIMAL WHITE HEADER */
    .nr-header-wrap {
        position: sticky;
        top: 0;
        z-index: 1000;
        background: #ffffff;
        border-bottom: 1px solid #eeeeee;
    }
    .nr-header {
        width: 100%;
        padding: 0 28px;
        height: 66px;
        display: grid;
        grid-template-columns: 1fr auto 1fr;
        align-items: center;
    }
    .nr-left, .nr-right {
        display: flex;
        align-items: center;
    }
    .nr-left { gap: 16px; }
    .nr-right {
        justify-content: flex-end;
        gap: 24px;
    }

    /* 3-STAR LEVENTS-INSPIRED CENTER LOGO */
    .nr-logo {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        gap: 4px;
        text-decoration: none;
        color: #000000;
        transition: opacity 0.18s ease;
    }
    .nr-logo:hover { opacity: 0.78; }
    .nr-logo-stars {
        display: inline-flex;
        align-items: flex-end;
        margin-right: 1px;
    }
    .nr-logo-word {
        font-size: 27px;
        font-weight: 800;
        letter-spacing: -0.8px;
        line-height: 1;
        text-transform: uppercase;
        color: #000000;
    }

    .nr-menu-btn, .nr-icon-btn {
        position: relative;
        background: none;
        border: none;
        padding: 4px;
        margin: 0;
        color: #111111;
        text-decoration: none;
        display: inline-flex;
        align-items: center;
        justify-content: center;
        cursor: pointer;
        transition: opacity 0.18s ease;
    }
    .nr-menu-btn:hover, .nr-icon-btn:hover { opacity: 0.55; }

    .nr-badge {
        position: absolute;
        right: -5px;
        bottom: -2px;
        min-width: 18px;
        height: 18px;
        padding: 0 5px;
        border-radius: 999px;
        background: #000000;
        color: #ffffff;
        font-size: 10.5px;
        font-weight: 700;
        line-height: 18px;
        text-align: center;
    }

    .nr-admin-pill {
        background: #000000;
        color: #ffffff !important;
        text-decoration: none;
        padding: 5px 10px;
        font-size: 10.5px;
        font-weight: 700;
        letter-spacing: 1.2px;
        text-transform: uppercase;
        white-space: nowrap;
        transition: opacity 0.2s;
    }
    .nr-admin-pill:hover { opacity: 0.78; }

    /* ACCOUNT DROPDOWN */
    .account-wrap { position: relative; display: inline-flex; align-items: center; }
    .account-dropdown {
        display: none;
        position: absolute;
        top: calc(100% + 14px);
        right: 0;
        min-width: 225px;
        background: #ffffff;
        border: 1px solid #e5e5e5;
        box-shadow: 0 12px 32px rgba(0, 0, 0, 0.1);
        z-index: 1500;
    }
    .account-dropdown.open { display: block; }
    .account-dropdown-head {
        padding: 13px 16px;
        background: #fafafa;
        border-bottom: 1px solid #eeeeee;
    }
    .account-dropdown-name { font-size: 13px; font-weight: 800; color: #0a0a0a; }
    .account-dropdown-role { font-size: 10.5px; color: #71717a; text-transform: uppercase; letter-spacing: 0.8px; margin-top: 2px; }
    .account-dropdown a {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 11px 16px;
        color: #333333;
        text-decoration: none;
        font-size: 13px;
        font-weight: 500;
        transition: background 0.15s, color 0.15s;
    }
    .account-dropdown a:hover { background: #f5f5f5; color: #000000; }

    /* SEARCH DRAWER */
    .nr-search-drawer {
        display: none;
        background: #fafafa;
        border-top: 1px solid #eeeeee;
        padding: 16px 32px;
    }
    .nr-search-drawer.active { display: block; }
    .nr-search-drawer form {
        max-width: 680px;
        margin: 0 auto;
        display: flex;
        gap: 12px;
    }
    .nr-search-drawer input {
        flex: 1;
        border: none;
        border-bottom: 1px solid #111111;
        background: transparent;
        padding: 8px 4px;
        font-size: 14px;
        font-family: inherit;
        outline: none;
    }
    .nr-search-drawer button {
        background: #111111;
        color: #ffffff;
        border: none;
        padding: 9px 22px;
        font-size: 11px;
        font-weight: 700;
        letter-spacing: 1.5px;
        text-transform: uppercase;
        cursor: pointer;
        font-family: inherit;
    }

    /* LEVENTS-STYLE SIDEBAR DRAWER */
    .nr-overlay {
        position: fixed;
        inset: 0;
        background: rgba(0, 0, 0, 0.45);
        z-index: 1999;
        opacity: 0;
        visibility: hidden;
        transition: opacity 0.25s ease, visibility 0.25s ease;
    }
    .nr-overlay.open { opacity: 1; visibility: visible; }
    .nr-drawer {
        position: fixed;
        top: 0; left: 0; bottom: 0;
        width: 380px; max-width: 90vw;
        background: #ffffff;
        z-index: 2000;
        transform: translateX(-100%);
        transition: transform 0.28s cubic-bezier(0.22, 1, 0.36, 1);
        display: flex;
        flex-direction: column;
        box-shadow: 4px 0 28px rgba(0, 0, 0, 0.14);
    }
    .nr-drawer.open { transform: translateX(0); }
    .nr-drawer-head {
        position: relative;
        height: 62px;
        min-height: 62px;
        border-bottom: 1px solid #eaeaea;
        display: flex;
        align-items: center;
        justify-content: center;
        padding: 0 20px;
    }
    .nr-drawer-head span {
        font-size: 15px;
        font-weight: 600;
        color: #111111;
    }
    .nr-drawer-close, .nr-drawer-back {
        position: absolute;
        left: 18px;
        background: none;
        border: none;
        font-size: 20px;
        cursor: pointer;
        color: #111111;
        padding: 4px;
        display: flex;
        align-items: center;
        gap: 6px;
        font-family: inherit;
    }
    .nr-drawer-back {
        font-size: 13px;
        font-weight: 600;
    }
    .nr-drawer-body {
        flex: 1;
        overflow-y: auto;
        overflow-x: hidden;
    }
    .nr-drawer-body::-webkit-scrollbar { width: 6px; }
    .nr-drawer-body::-webkit-scrollbar-thumb { background: #8e8e8e; border-radius: 99px; }

    .nr-drawer-panel {
        display: none;
        flex-direction: column;
        min-height: 100%;
    }
    .nr-drawer-panel.active { display: flex; }

    .nr-drawer-item {
        display: flex;
        align-items: center;
        justify-content: space-between;
        padding: 22px 24px;
        border-bottom: 1px solid #ededed;
        text-decoration: none;
        color: #111111;
        font-size: 15px;
        font-weight: 500;
        letter-spacing: 0.4px;
        text-transform: uppercase;
        background: #ffffff;
        border-left: none;
        border-right: none;
        border-top: none;
        width: 100%;
        text-align: left;
        cursor: pointer;
        font-family: inherit;
        transition: background 0.15s;
    }
    .nr-drawer-item:hover { background: #f5f5f5; }
    .nr-drawer-item.featured { font-weight: 800; }
    .nr-chevron { font-size: 18px; color: #333333; font-weight: 400; line-height: 1; }

    .nr-drawer-sub {
        background: #f4f4f4;
        padding: 20px 24px 36px;
        flex: 1;
        display: flex;
        flex-direction: column;
        gap: 20px;
    }
    .nr-drawer-sub a {
        text-decoration: none;
        font-size: 15px;
        font-weight: 400;
        color: #6b6b6b;
        transition: color 0.15s;
    }
    .nr-drawer-sub a:hover { color: #111111; }

    @media (max-width: 768px) {
        .nr-header { padding: 0 16px; height: 60px; }
        .nr-right { gap: 18px; }
        .nr-logo-word { font-size: 22px; }
    }
</style>

<div class="nr-header-wrap">
    <header class="nr-header">
        <!-- TRÁI: CHỈ ICON 3 GẠCH NGANG CHUẨN LEVENTS -->
        <div class="nr-left">
            <button type="button" class="nr-menu-btn" onclick="openNrDrawer()" aria-label="Mở danh mục" title="Danh mục">
                <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="#111111" stroke-width="1.7" stroke-linecap="square">
                    <line x1="3" y1="6.5" x2="21" y2="6.5"></line>
                    <line x1="3" y1="12" x2="21" y2="12"></line>
                    <line x1="3" y1="17.5" x2="21" y2="17.5"></line>
                </svg>
            </button>
            <% if (headerUser != null && "ADMIN".equals(headerUser.getRole())) { %>
                <a href="AdminProductServlet" class="nr-admin-pill">Admin</a>
            <% } %>
        </div>

        <!-- GIỮA: LOGO KENTO MONOGRAM + WORDMARK -->
        <a href="HomeServlet" class="nr-logo" aria-label="KENTO STUDIO" style="gap:9px; color:#000000;">
            <svg width="28" height="28" viewBox="0 0 36 36" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                <rect x="2" y="2" width="32" height="32" rx="4" stroke="currentColor" stroke-width="2.6"/>
                <path d="M10.5 9.5H15V16.6L21.8 9.5H26.8L19.5 17.3L27.2 26.5H21.9L16.3 19.6L15 21V26.5H10.5V9.5Z" fill="currentColor"/>
                <path d="M27.5 6.5L28.6 9.1L31.2 10.2L28.6 11.3L27.5 13.9L26.4 11.3L23.8 10.2L26.4 9.1L27.5 6.5Z" fill="currentColor"/>
            </svg>
            <span class="nr-logo-word" style="letter-spacing:2.4px; font-weight:800;">KENTO<sup style="font-size:10px; font-weight:700; margin-left:1px; top:-0.55em; position:relative;">&reg;</sup></span>
        </a>

        <!-- PHẢI: ĐÚNG 3 ICON TÌM KIẾM - GIỎ HÀNG - TÀI KHOẢN CHUẨN LEVENTS -->
        <div class="nr-right">
            <button type="button" class="nr-icon-btn" onclick="toggleNrSearch()" aria-label="Tìm kiếm" title="Tìm kiếm">
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#111111" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                    <circle cx="10.5" cy="10.5" r="7"></circle>
                    <line x1="15.8" y1="15.8" x2="21" y2="21"></line>
                </svg>
            </button>

            <a href="cart.jsp" class="nr-icon-btn" aria-label="Giỏ hàng" title="Giỏ hàng">
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="#111111" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M6 8h12l1 13H5L6 8z"></path>
                    <path d="M9 8V6a3 3 0 0 1 6 0v2"></path>
                </svg>
                <span class="nr-badge"><%= totalItems %></span>
            </a>

            <% if (headerUser != null) { %>
                <div class="account-wrap">
                    <button type="button" class="nr-icon-btn" onclick="toggleNrAccount(event)" aria-label="Tài khoản" title="<%= headerUser.getFullname() %>">
                        <svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="#111111" stroke-width="1.65" stroke-linecap="round" stroke-linejoin="round">
                            <circle cx="12" cy="12" r="9.5"></circle>
                            <circle cx="12" cy="9.2" r="2.8"></circle>
                            <path d="M6.8 18.8a6.2 6.2 0 0 1 10.4 0"></path>
                        </svg>
                    </button>
                    <div id="nrAccountDropdown" class="account-dropdown">
                        <div class="account-dropdown-head">
                            <div class="account-dropdown-name"><%= headerUser.getFullname() %></div>
                            <div class="account-dropdown-role"><%= headerUser.getRole() %></div>
                        </div>
                        <% if ("ADMIN".equals(headerUser.getRole())) { %>
                            <a href="AdminProductServlet"><span>Admin Dashboard</span></a>
                            <a href="AdminProductServlet?tab=orders"><span>Quản lý đơn hàng</span></a>
                        <% } %>
                        <a href="OrderServlet"><span>Đơn hàng của tôi</span></a>
                        <a href="WishlistServlet"><span>Sản phẩm yêu thích</span><strong id="headerWishlistCount"><%= wishlistCount %></strong></a>
                        <a href="cart.jsp"><span>Giỏ hàng</span><strong><%= totalItems %></strong></a>
                        <a href="AuthServlet?action=logout" style="color:#dc2626;"><span>Đăng xuất</span></a>
                    </div>
                </div>
            <% } else { %>
                <a href="login.jsp" class="nr-icon-btn" aria-label="Đăng nhập" title="Đăng nhập / Đăng ký">
                    <svg width="23" height="23" viewBox="0 0 24 24" fill="none" stroke="#111111" stroke-width="1.65" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="12" cy="12" r="9.5"></circle>
                        <circle cx="12" cy="9.2" r="2.8"></circle>
                        <path d="M6.8 18.8a6.2 6.2 0 0 1 10.4 0"></path>
                    </svg>
                </a>
            <% } %>
        </div>
    </header>

    <div id="nrSearchDrawer" class="nr-search-drawer">
        <form action="ShopServlet" method="GET">
            <input type="text" id="nrSearchInput" name="keyword" placeholder="NHẬP TÊN SẢN PHẨM CẦN TÌM (TEE, HOODIE, CARGO, DENIM)..." />
            <button type="submit">Tìm Kiếm</button>
        </form>
    </div>
</div>

<!-- SIDEBAR DRAWER CHUẨN LEVENTS -->
<div id="nrOverlay" class="nr-overlay" onclick="closeNrDrawer()"></div>
<aside id="nrDrawer" class="nr-drawer">
    <div class="nr-drawer-head">
        <button id="nrDrawerCloseBtn" type="button" class="nr-drawer-close" onclick="closeNrDrawer()" aria-label="Đóng">&#10005;</button>
        <button id="nrDrawerBackBtn" type="button" class="nr-drawer-back" onclick="showNrPanel('main', 'Danh mục')" style="display:none;">&#8249; Quay lại</button>
        <span id="nrDrawerTitle">Danh mục</span>
    </div>

    <div class="nr-drawer-body">
        <!-- PANEL CHÍNH -->
        <div id="nr-panel-main" class="nr-drawer-panel active">
            <a href="ShopServlet?collection=Hello+Kitty" class="nr-drawer-item featured">KENTO&reg; x HELLO KITTY</a>
            <a href="ShopServlet?collection=NEW" class="nr-drawer-item">NEW ARRIVAL</a>
            <a href="ShopServlet" class="nr-drawer-item">ALL PRODUCTS</a>
            <a href="ShopServlet?collection=Áo+Thun" class="nr-drawer-item">KENTO&reg; TEE</a>
            <a href="ShopServlet?collection=Baby+Tee" class="nr-drawer-item">KENTO&reg; BABY TEE</a>
            <a href="ShopServlet?collection=JEANS" class="nr-drawer-item">KENTO&reg; JEANS</a>
            <a href="ShopServlet?collection=Hoodie+%26+Jacket" class="nr-drawer-item">KENTO&reg; HOODIE &amp; SWEATSHIRT</a>
            <a href="ShopServlet?collection=BEST+SELLER" class="nr-drawer-item">BEST SELLERS</a>

            <button type="button" class="nr-drawer-item" onclick="showNrPanel('tops', 'TOPS')">
                <span>TOPS</span>
                <span class="nr-chevron">&#8250;</span>
            </button>
            <button type="button" class="nr-drawer-item" onclick="showNrPanel('bottoms', 'BOTTOMS')">
                <span>BOTTOMS</span>
                <span class="nr-chevron">&#8250;</span>
            </button>
            <button type="button" class="nr-drawer-item" onclick="showNrPanel('accessories', 'ACCESSORIES')">
                <span>ACCESSORIES</span>
                <span class="nr-chevron">&#8250;</span>
            </button>
            <button type="button" class="nr-drawer-item" onclick="showNrPanel('stores', 'KENTO® STORES')">
                <span>KENTO&reg; STORES</span>
                <span class="nr-chevron">&#8250;</span>
            </button>

            <div class="nr-drawer-sub">
                <a href="HomeServlet#story" onclick="closeNrDrawer()">About us</a>
                <a href="register.jsp">KENTO&reg; Membership</a>
                <a href="javascript:void(0)" onclick="alert('KENTO® Studio đang tuyển dụng Nhân viên bán hàng & Stylist tại Đà Nẵng, TP.HCM và Hà Nội. Liên hệ: hr@noirstudio.vn');">Recruitment</a>
                <a href="OrderServlet">Customer Care</a>
            </div>
        </div>

        <!-- PANEL TOPS -->
        <div id="nr-panel-tops" class="nr-drawer-panel">
            <a href="ShopServlet?collection=Áo+Thun&title=TOPS" class="nr-drawer-item featured">ALL TOPS — ÁO THUN</a>
            <a href="ShopServlet?collection=Baby+Tee" class="nr-drawer-item">BABY TEE</a>
            <a href="ShopServlet?keyword=Boxy&title=BOXY+TEES" class="nr-drawer-item">BOXY HEAVYWEIGHT TEES</a>
            <a href="ShopServlet?keyword=Wash&title=WASHED+TEES" class="nr-drawer-item">WASHED &amp; GRAPHIC TEES</a>
            <a href="ShopServlet?keyword=Hoodie&title=HOODIE+%26+ZIP-UP" class="nr-drawer-item">HOODIE &amp; ZIP-UP</a>
            <a href="ShopServlet?keyword=Jacket&title=JACKETS" class="nr-drawer-item">VARSITY &amp; WORKWEAR JACKET</a>
        </div>

        <!-- PANEL BOTTOMS -->
        <div id="nr-panel-bottoms" class="nr-drawer-panel">
            <a href="ShopServlet?collection=Quần&title=BOTTOMS" class="nr-drawer-item featured">ALL BOTTOMS</a>
            <a href="ShopServlet?keyword=Cargo&title=CARGO+PANTS" class="nr-drawer-item">PARACHUTE CARGO PANTS</a>
            <a href="ShopServlet?collection=JEANS" class="nr-drawer-item">WIDE-LEG JEANS / DENIM</a>
            <a href="ShopServlet?keyword=Sweatpants&title=SWEATPANTS" class="nr-drawer-item">HEAVY SWEATPANTS</a>
        </div>

        <!-- PANEL ACCESSORIES -->
        <div id="nr-panel-accessories" class="nr-drawer-panel">
            <a href="ShopServlet?collection=Phụ+Kiện&title=ACCESSORIES" class="nr-drawer-item featured">ALL ACCESSORIES</a>
            <a href="ShopServlet?keyword=Tote&title=TOTE+BAGS" class="nr-drawer-item">CANVAS TOTE BAGS</a>
            <a href="ShopServlet?keyword=Cap&title=STREET+CAPS" class="nr-drawer-item">WASHED STREET CAPS</a>
        </div>

        <!-- PANEL STORES -->
        <div id="nr-panel-stores" class="nr-drawer-panel">
            <div style="padding:26px 24px; line-height:1.85; color:#3f3f46; font-size:14px;">
                <p style="margin-top:0; font-weight:800; color:#0a0a0a; letter-spacing:1px; text-transform:uppercase;">KENTO&reg; FLAGSHIP STORES</p>
                <p><strong>Đà Nẵng Flagship:</strong><br/>54 Nguyễn Lương Bằng, Liên Chiểu, Đà Nẵng</p>
                <p><strong>TP. Hồ Chí Minh:</strong><br/>139E Nguyễn Trãi, Quận 1, TP. HCM</p>
                <p><strong>Hà Nội Store:</strong><br/>82 Phạm Ngọc Thạch, Đống Đa, Hà Nội</p>
                <p style="color:#71717a; font-size:13px;">Giờ mở cửa: 09:00 – 22:00 tất cả các ngày trong tuần.</p>
            </div>
        </div>
    </div>
</aside>

<script>
    function toggleNrSearch() {
        var el = document.getElementById("nrSearchDrawer");
        el.classList.toggle("active");
        if (el.classList.contains("active")) document.getElementById("nrSearchInput").focus();
    }
    function openNrDrawer() {
        showNrPanel('main', 'Danh mục');
        document.getElementById("nrDrawer").classList.add("open");
        document.getElementById("nrOverlay").classList.add("open");
        document.body.style.overflow = "hidden";
    }
    function closeNrDrawer() {
        document.getElementById("nrDrawer").classList.remove("open");
        document.getElementById("nrOverlay").classList.remove("open");
        document.body.style.overflow = "";
    }
    function showNrPanel(panelId, titleText) {
        var panels = document.querySelectorAll(".nr-drawer-panel");
        for (var i = 0; i < panels.length; i++) panels[i].classList.remove("active");
        var target = document.getElementById("nr-panel-" + panelId);
        if (target) target.classList.add("active");
        document.getElementById("nrDrawerTitle").innerText = titleText;
        document.getElementById("nrDrawerCloseBtn").style.display = (panelId === "main") ? "flex" : "none";
        document.getElementById("nrDrawerBackBtn").style.display = (panelId === "main") ? "none" : "flex";
    }
    function toggleNrAccount(e) {
        e.stopPropagation();
        var menu = document.getElementById("nrAccountDropdown");
        if (menu) menu.classList.toggle("open");
    }
    document.addEventListener("click", function() {
        var menu = document.getElementById("nrAccountDropdown");
        if (menu) menu.classList.remove("open");
    });
    document.addEventListener("keydown", function(e) {
        if (e.key === "Escape") closeNrDrawer();
    });
</script>
