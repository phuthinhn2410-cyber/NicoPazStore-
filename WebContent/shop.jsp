<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.Set"%>
<%@page import="java.util.Collections"%>
<%@page import="java.util.LinkedHashMap"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="model.bean.Product"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%!
    private String resolveShopSwatchImg(String colorName, String[] gallery, int fallbackIdx) {
        if (gallery == null || gallery.length == 0) return "";
        String c = (colorName != null) ? colorName.toLowerCase().trim() : "";
        String[] keys;
        if (c.contains("đen") || c.contains("black")) keys = new String[]{"black", "den", "de-n"};
        else if (c.contains("nâu") || c.contains("brown")) keys = new String[]{"na-u", "nau", "brown"};
        else if (c.contains("xám") || c.contains("grey") || c.contains("gray")) keys = new String[]{"xa-m", "xam", "grey", "gray"};
        else if (c.contains("trắng") || c.contains("white")) keys = new String[]{"tra-ng", "trang", "white"};
        else if (c.contains("xanh")) keys = new String[]{"blue", "xanh"};
        else keys = new String[0];
        for (String url : gallery) {
            String urlLow = url.toLowerCase();
            for (String k : keys) {
                if (urlLow.contains(k)) return url;
            }
        }
        return gallery[Math.min(fallbackIdx, gallery.length - 1)];
    }
%>
<%
    ArrayList<Product> products = (ArrayList<Product>) request.getAttribute("products");
    if (products == null) {
        response.sendRedirect("ShopServlet");
        return;
    }
    String pageLabel = (String) request.getAttribute("pageLabel");
    String keyword = (String) request.getAttribute("keyword");
    String category = (String) request.getAttribute("category");
    String collection = (String) request.getAttribute("collection");
    String color = (String) request.getAttribute("color");
    String size = (String) request.getAttribute("size");
    String minPrice = (String) request.getAttribute("minPrice");
    String maxPrice = (String) request.getAttribute("maxPrice");
    String sort = (String) request.getAttribute("sort");
    Set<Integer> wishlistIds = (Set<Integer>) request.getAttribute("wishlistIds");
    if (wishlistIds == null) wishlistIds = Collections.emptySet();
    Set<String> availableColors = (Set<String>) request.getAttribute("availableColors");
    if (availableColors == null) availableColors = Collections.emptySet();
    Set<String> availableSizes = (Set<String>) request.getAttribute("availableSizes");
    if (availableSizes == null) availableSizes = Collections.emptySet();
    Set<String> selectedColors = (Set<String>) request.getAttribute("selectedColors");
    if (selectedColors == null) selectedColors = Collections.emptySet();
    Set<String> selectedSizes = (Set<String>) request.getAttribute("selectedSizes");
    if (selectedSizes == null) selectedSizes = Collections.emptySet();
    Integer totalProductsObj = (Integer) request.getAttribute("totalProducts");
    Integer currentPageObj = (Integer) request.getAttribute("currentPage");
    Integer totalPagesObj = (Integer) request.getAttribute("totalPages");
    int totalProducts = (totalProductsObj != null) ? totalProductsObj : products.size();
    int currentPage = (currentPageObj != null) ? currentPageObj : 1;
    int totalPages = (totalPagesObj != null) ? totalPagesObj : 1;
    NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));

    boolean is0to500 = "0".equals(minPrice) && "500000".equals(maxPrice);
    boolean is500to1000 = "500000".equals(minPrice) && "1000000".equals(maxPrice);
    boolean hasAnyFilter = !collection.isEmpty() || !category.isEmpty() || !selectedColors.isEmpty()
            || !selectedSizes.isEmpty() || !minPrice.isEmpty() || !maxPrice.isEmpty() || !keyword.isEmpty();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= pageLabel %> — LENINN&reg; STUDIO</title>
    <meta name="description" content="<%= pageLabel %> tại LENINN Studio — Hiện có <%= totalProducts %> sản phẩm streetwear chính hãng: Áo Thun, Baby Tee, Hoodie, Jacket, Jeans, Phụ Kiện.">
    <meta name="robots" content="index, follow">
    <meta property="og:site_name" content="LENINN STUDIO">
    <meta property="og:title" content="<%= pageLabel %> — LENINN® STUDIO">
    <meta property="og:type" content="website">
    <style>
        body { background: #ffffff; color: #111111; margin: 0; }

        /* BREADCRUMB BAR */
        .lv-breadcrumb {
            padding: 16px 26px;
            font-size: 14px;
            color: #555555;
            border-bottom: 1px solid #f0f0f0;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        .lv-breadcrumb a {
            color: #555555;
            text-decoration: none;
        }
        .lv-breadcrumb a:hover { color: #000000; }
        .lv-breadcrumb strong {
            color: #111111;
            font-weight: 500;
            letter-spacing: 0.3px;
        }

        /* 2-COLUMN LEVENTS CATALOG LAYOUT */
        .lv-catalog-layout {
            display: grid;
            grid-template-columns: 270px 1fr;
            min-height: calc(100vh - 130px);
        }

        /* LEFT FILTER SIDEBAR */
        .lv-sidebar {
            border-right: 1px solid #f0f0f0;
            padding: 12px 22px 48px;
            background: #ffffff;
        }
        .acc-group {
            border-bottom: 1px solid #f0f0f0;
        }
        .acc-trigger {
            width: 100%;
            background: none;
            border: none;
            padding: 20px 0;
            display: flex;
            align-items: center;
            gap: 12px;
            font-family: inherit;
            font-size: 15px;
            font-weight: 400;
            color: #111111;
            cursor: pointer;
            text-align: left;
        }
        .acc-arrow {
            width: 14px;
            height: 14px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: transform 0.2s ease;
        }
        .acc-group.open .acc-arrow { transform: rotate(180deg); }
        .acc-body {
            display: none;
            padding: 0 0 20px;
        }
        .acc-group.open .acc-body { display: block; }

        /* COLLECTION OPTIONS */
        .filter-list {
            display: flex;
            flex-direction: column;
            gap: 10px;
            padding-left: 4px;
        }
        .filter-radio-row {
            display: flex;
            align-items: center;
            gap: 9px;
            font-size: 13.5px;
            color: #3f3f46;
            cursor: pointer;
        }
        .filter-radio-row input {
            accent-color: #111111;
            width: 15px;
            height: 15px;
            cursor: pointer;
        }
        .filter-radio-row:hover { color: #000000; }

        /* LEVENTS-STYLE VERTICAL CHECKBOX FILTER LIST (COLOR & SIZE) */
        .lv-chk-list {
            display: flex;
            flex-direction: column;
            gap: 13px;
            padding-left: 2px;
        }
        .lv-chk-list.scrollable {
            max-height: 290px;
            overflow-y: auto;
            padding-right: 4px;
        }
        .lv-chk-row {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 13.5px;
            color: #111111;
            cursor: pointer;
            user-select: none;
            line-height: 1.3;
        }
        .lv-chk-row:hover { opacity: 0.75; }
        .lv-chk-row input {
            position: absolute;
            opacity: 0;
            width: 0;
            height: 0;
            pointer-events: none;
        }
        .lv-chk-box {
            width: 18px;
            height: 18px;
            flex-shrink: 0;
            border: 1px solid #111111;
            background: #ffffff;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            box-sizing: border-box;
            transition: background 0.14s ease, border-color 0.14s ease;
        }
        .lv-chk-box svg {
            width: 12px;
            height: 12px;
            stroke: #ffffff;
            stroke-width: 2.5;
            fill: none;
            opacity: 0;
        }
        .lv-chk-row input:checked + .lv-chk-box {
            background: #000000;
            border-color: #000000;
        }
        .lv-chk-row input:checked + .lv-chk-box svg {
            opacity: 1;
        }
        .lv-chk-swatch {
            width: 10px;
            height: 10px;
            border-radius: 50%;
            border: 1px solid rgba(0, 0, 0, 0.18);
            display: inline-block;
            margin-left: auto;
            flex-shrink: 0;
        }

        /* PRICE BOX (CHUẨN ẢNH MẪU LEVENTS) */
        .price-range-box {
            background: #f4f4f4;
            padding: 10px;
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 10px;
        }
        .price-range-box input {
            width: 100%;
            min-width: 0;
            background: #ffffff;
            border: 1px solid #ececec;
            padding: 9px 8px;
            font-family: inherit;
            font-size: 12px;
            color: #111111;
            text-align: center;
            outline: none;
        }
        .price-range-box input::placeholder {
            color: #a1a1aa;
            font-size: 11.5px;
            letter-spacing: 0.4px;
        }
        .price-range-box input:focus { border-color: #111111; }
        .price-dash { color: #a1a1aa; font-size: 13px; }

        .price-presets {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 8px;
            margin-bottom: 12px;
        }
        .price-pill {
            background: #f4f4f4;
            border: 1px solid transparent;
            color: #111111;
            padding: 9px 6px;
            font-family: inherit;
            font-size: 12px;
            font-weight: 500;
            text-align: center;
            cursor: pointer;
            transition: all 0.15s ease;
        }
        .price-pill:hover { border-color: #111111; background: #ffffff; }
        .price-pill.active {
            background: #111111;
            color: #ffffff;
        }

        .sidebar-actions {
            display: flex;
            flex-direction: column;
            gap: 8px;
            margin-top: 16px;
        }
        .btn-apply-filter {
            width: 100%;
            padding: 11px;
            background: #111111;
            color: #ffffff;
            border: none;
            font-family: inherit;
            font-size: 11.5px;
            font-weight: 700;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            cursor: pointer;
        }
        .btn-apply-filter:hover { background: #333333; }
        .btn-clear-filter {
            display: block;
            text-align: center;
            padding: 9px;
            border: 1px solid #d4d4d8;
            color: #52525b;
            text-decoration: none;
            font-size: 11.5px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.8px;
        }
        .btn-clear-filter:hover { border-color: #111111; color: #111111; }

        /* RIGHT CONTENT AREA */
        .lv-main-area {
            display: flex;
            flex-direction: column;
            background: #ffffff;
        }
        .lv-toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 18px 28px;
            border-bottom: 1px solid #f0f0f0;
            flex-wrap: wrap;
            gap: 14px;
        }
        .lv-count {
            font-size: 13.5px;
            color: #3f3f46;
            font-weight: 400;
        }
        .lv-sort-wrap {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 13px;
            color: #3f3f46;
        }
        .lv-sort-select {
            padding: 10px 30px 10px 14px;
            border: 1px solid #111111;
            background: #ffffff;
            color: #111111;
            font-family: inherit;
            font-size: 13px;
            font-weight: 500;
            cursor: pointer;
            outline: none;
        }

        /* 3-COLUMN HAIRLINE PRODUCT GRID (CHUẨN ẢNH MẪU LEVENTS) */
        .lv-shop-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
        }
        .lv-shop-card {
            position: relative;
            border-right: 1px solid #f0f0f0;
            border-bottom: 1px solid #f0f0f0;
            background: #ffffff;
            padding: 24px 22px 26px;
            display: flex;
            flex-direction: column;
            transition: background 0.22s ease, box-shadow 0.28s ease, transform 0.28s ease;
        }
        .lv-shop-card:nth-child(3n) { border-right: none; }
        .lv-shop-card:hover {
            background: #ffffff;
            box-shadow: 0 12px 32px rgba(0, 0, 0, 0.07);
            z-index: 2;
        }
        .lv-card-badge {
            position: absolute;
            top: 0;
            left: 0;
            background: #000000;
            color: #ffffff;
            font-size: 11px;
            font-weight: 500;
            letter-spacing: 0.7px;
            text-transform: uppercase;
            padding: 6px 13px;
            line-height: 1;
            z-index: 4;
            pointer-events: none;
        }
        .lv-card-badge.sale { background: #dc2626; }
        .lv-card-badge.soldout { background: #71717a; color: #ffffff; }
        .lv-shop-card.is-soldout .lv-shop-thumb img.img-primary { opacity: 0.45; filter: grayscale(0.45); }

        .lv-shop-thumb {
            position: relative;
            width: 100%;
            aspect-ratio: 1 / 1.1;
            background: #ffffff;
            overflow: hidden;
            margin-bottom: 20px;
        }
        .lv-shop-thumb > a {
            position: relative;
            display: block;
            width: 100%;
            height: 100%;
        }
        .lv-shop-thumb > a img {
            width: 100%;
            height: 100%;
            object-fit: contain;
            display: block;
            transition: opacity 0.36s ease, transform 0.55s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .lv-shop-thumb > a img.img-hover {
            position: absolute;
            inset: 0;
            opacity: 0;
            transform: scale(1.04);
            background: #ffffff;
        }
        .lv-shop-card:hover .lv-shop-thumb > a.has-hover-img img.img-primary {
            opacity: 0;
            transform: scale(1.03);
        }
        .lv-shop-card:hover .lv-shop-thumb > a.has-hover-img img.img-hover {
            opacity: 1;
            transform: scale(1.0);
        }
        .lv-shop-card:hover .lv-shop-thumb > a:not(.has-hover-img) img.img-primary {
            transform: scale(1.06);
        }

        .lv-shop-wish {
            position: absolute;
            top: 8px;
            right: 8px;
            width: 32px;
            height: 32px;
            border-radius: 50%;
            border: 1px solid #efefef;
            background: rgba(255, 255, 255, 0.92);
            color: #111111;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            z-index: 3;
        }
        .lv-shop-wish.liked { color: #dc2626; }
        .lv-shop-wish.liked svg { fill: #dc2626; stroke: #dc2626; }

        .lv-shop-quick {
            position: absolute;
            left: 0; right: 0; bottom: 0;
            background: rgba(255, 255, 255, 0.95);
            border-top: 1px solid #eeeeee;
            padding: 9px 8px;
            transform: translateY(100%);
            transition: transform 0.22s ease;
            display: flex;
            justify-content: center;
            gap: 6px;
            flex-wrap: wrap;
            z-index: 4;
        }
        .lv-shop-card:hover .lv-shop-quick { transform: translateY(0); }
        .lv-qs {
            min-width: 30px;
            padding: 4px 7px;
            border: 1px solid #111111;
            color: #111111;
            text-decoration: none;
            font-size: 11px;
            font-weight: 700;
            text-align: center;
        }
        .lv-qs:hover { background: #111111; color: #ffffff; }

        .lv-swatches {
            display: flex;
            gap: 7px;
            margin-bottom: 12px;
        }
        .lv-swatch-mini {
            width: 24px;
            height: 24px;
            border: 1px solid #e4e4e7;
            padding: 2px;
            background: #ffffff;
            overflow: hidden;
        }
        .lv-swatch-mini img { width: 100%; height: 100%; object-fit: cover; display: block; }

        .lv-shop-name {
            font-size: 13px;
            font-weight: 400;
            line-height: 1.5;
            color: #111111;
            text-decoration: none;
            margin-bottom: 6px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        .lv-shop-name:hover { text-decoration: underline; }
        .lv-shop-price-row { display: flex; align-items: baseline; gap: 8px; }
        .lv-shop-price { font-size: 13px; font-weight: 500; color: #111111; }
        .lv-shop-orig { font-size: 12px; color: #a1a1aa; text-decoration: line-through; }

        /* PAGINATION BAR (MINIMALIST LEVENTS STYLE) */
        .lv-pagination {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 36px 20px 44px;
            background: #ffffff;
        }
        .lv-page-btn {
            min-width: 40px;
            height: 40px;
            padding: 0 12px;
            border: 1px solid #e4e4e7;
            background: #ffffff;
            color: #111111;
            font-family: inherit;
            font-size: 13px;
            font-weight: 500;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.16s ease;
        }
        .lv-page-btn:hover:not(:disabled):not(.active) {
            border-color: #111111;
        }
        .lv-page-btn.active {
            background: #0a0a0a;
            border-color: #0a0a0a;
            color: #ffffff;
            font-weight: 700;
            cursor: default;
        }
        .lv-page-btn:disabled {
            opacity: 0.35;
            cursor: not-allowed;
        }

        /* FLOATING 3-STAR BUTTON */
        .lv-float-btn {
            position: fixed;
            right: 22px;
            bottom: 22px;
            width: 52px;
            height: 52px;
            border-radius: 50%;
            background: #ffffff;
            border: 1px solid #efefef;
            box-shadow: 0 6px 22px rgba(0, 0, 0, 0.14);
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            z-index: 1200;
        }

        @media (max-width: 1024px) {
            .lv-catalog-layout { grid-template-columns: 1fr; }
            .lv-sidebar { border-right: none; border-bottom: 1px solid #f0f0f0; }
            .lv-shop-grid { grid-template-columns: repeat(2, 1fr); }
            .lv-shop-card:nth-child(3n) { border-right: 1px solid #f0f0f0; }
            .lv-shop-card:nth-child(2n) { border-right: none; }
        }
        @media (max-width: 560px) {
            .lv-shop-grid { grid-template-columns: 1fr; }
            .lv-shop-card { border-right: none !important; }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <!-- BREADCRUMB -->
    <div class="lv-breadcrumb">
        <a href="HomeServlet">Home</a>
        <span>/</span>
        <strong><%= pageLabel %></strong>
    </div>

    <div class="lv-catalog-layout">
        <!-- BỘ LỌC BÊN TRÁI (COLLECTION / COLOR / SIZE / PRICE) -->
        <aside class="lv-sidebar">
            <form id="shopFilterForm" action="ShopServlet" method="GET">
                <% if (!keyword.isEmpty()) { %>
                    <input type="hidden" name="keyword" value="<%= keyword %>" />
                <% } %>
                <input type="hidden" name="sort" id="hidSort" value="<%= sort %>" />
                <input type="hidden" name="page" id="hidPage" value="<%= currentPage %>" />

                <!-- 1. COLLECTION -->
                <div class="acc-group <%= (!collection.isEmpty() || !category.isEmpty()) ? "open" : "" %>">
                    <button type="button" class="acc-trigger" onclick="toggleAcc(this)">
                        <span class="acc-arrow">
                            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="6 9 12 15 18 9"></polyline></svg>
                        </span>
                        <span>Collection</span>
                    </button>
                    <div class="acc-body">
                        <div class="filter-list">
                            <%
                                String activeCol = !collection.isEmpty() ? collection : category;
                                String[][] cols = {
                                    {"", "Tất cả sản phẩm"},
                                    {"Hello Kitty", "LENINN® x HELLO KITTY"},
                                    {"NEW", "NEW ARRIVAL"},
                                    {"BEST SELLER", "BEST SELLERS"},
                                    {"Áo Thun", "LENINN® TEE (Áo Thun)"},
                                    {"Baby Tee", "LENINN® BABY TEE"},
                                    {"JEANS", "LENINN® JEANS"},
                                    {"Hoodie & Jacket", "HOODIE & JACKET"},
                                    {"Quần", "BOTTOMS (Quần)"},
                                    {"Phụ Kiện", "ACCESSORIES (Phụ Kiện)"},
                                    {"SALE", "FLASH SALE"}
                                };
                                for (String[] c : cols) {
                            %>
                                <label class="filter-radio-row">
                                    <input type="radio" name="collection" value="<%= c[0] %>"
                                           <%= c[0].equalsIgnoreCase(activeCol) ? "checked" : "" %>
                                           onchange="submitShopFilter()" />
                                    <span><%= c[1] %></span>
                                </label>
                            <% } %>
                        </div>
                    </div>
                </div>

                <!-- 2. COLOR -->
                <div class="acc-group open">
                    <button type="button" class="acc-trigger" onclick="toggleAcc(this)">
                        <span class="acc-arrow">
                            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="6 9 12 15 18 9"></polyline></svg>
                        </span>
                        <span>Color</span>
                    </button>
                    <div class="acc-body">
                        <div class="lv-chk-list">
                            <%
                                Map<String, String> colorHexMap = new LinkedHashMap<>();
                                colorHexMap.put("Trắng", "#ffffff");
                                colorHexMap.put("Đen", "#111111");
                                colorHexMap.put("Xám", "#8e8e93");
                                colorHexMap.put("Kem", "#f3ede0");
                                colorHexMap.put("Beige", "#dfd0b8");
                                colorHexMap.put("Nâu", "#6b4423");
                                colorHexMap.put("Đỏ", "#dc2626");
                                colorHexMap.put("Vàng", "#eab308");
                                colorHexMap.put("Hồng", "#f4a7b9");
                                colorHexMap.put("Navy", "#1e3a5f");
                                colorHexMap.put("Xanh", "#3b82f6");
                                colorHexMap.put("Xanh Đậm", "#1d4e89");
                                colorHexMap.put("Xanh Rêu", "#4b5320");
                                colorHexMap.put("Xanh Kẻ", "repeating-linear-gradient(90deg, #2563eb 0 4px, #ffffff 4px 8px)");

                                Map<String, String> displayColors = new LinkedHashMap<>();
                                for (Map.Entry<String, String> entry : colorHexMap.entrySet()) {
                                    if (availableColors.isEmpty() || availableColors.contains(entry.getKey())) {
                                        displayColors.put(entry.getKey(), entry.getValue());
                                    }
                                }
                                for (String ac : availableColors) {
                                    if (!displayColors.containsKey(ac)) {
                                        displayColors.put(ac, "#d4d4d8");
                                    }
                                }
                                for (Map.Entry<String, String> co : displayColors.entrySet()) {
                                    String cName = co.getKey();
                                    String cBg = co.getValue();
                                    boolean activeC = selectedColors.contains(cName);
                            %>
                                <label class="lv-chk-row">
                                    <input type="checkbox" name="color" value="<%= cName %>"
                                           <%= activeC ? "checked" : "" %>
                                           onchange="submitShopFilter()" />
                                    <span class="lv-chk-box">
                                        <svg viewBox="0 0 24 24"><polyline points="20 6 9 17 4 12"></polyline></svg>
                                    </span>
                                    <span><%= cName %></span>
                                    <span class="lv-chk-swatch" style="background:<%= cBg %>;"></span>
                                </label>
                            <% } %>
                        </div>
                    </div>
                </div>

                <!-- 3. SIZE -->
                <div class="acc-group open">
                    <button type="button" class="acc-trigger" onclick="toggleAcc(this)">
                        <span class="acc-arrow">
                            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="6 9 12 15 18 9"></polyline></svg>
                        </span>
                        <span>Size</span>
                    </button>
                    <div class="acc-body">
                        <%
                            List<String[]> orderedSizes = new ArrayList<>();
                            if (availableSizes.isEmpty() || availableSizes.contains("ONESIZE")) {
                                orderedSizes.add(new String[]{"ONESIZE", "Onesize"});
                            }
                            String[] stdOrder = {"S", "M", "L", "XL"};
                            for (String so : stdOrder) {
                                if (availableSizes.isEmpty() || availableSizes.contains(so)) {
                                    orderedSizes.add(new String[]{so, "Size " + so});
                                }
                            }
                            for (String as : availableSizes) {
                                boolean isStd = "S".equalsIgnoreCase(as) || "M".equalsIgnoreCase(as)
                                        || "L".equalsIgnoreCase(as) || "XL".equalsIgnoreCase(as)
                                        || "ONESIZE".equalsIgnoreCase(as);
                                if (!isStd) {
                                    orderedSizes.add(new String[]{as, as});
                                }
                            }
                        %>
                        <div class="lv-chk-list <%= orderedSizes.size() > 7 ? "scrollable" : "" %>">
                            <% for (String[] sz : orderedSizes) {
                                boolean activeS = selectedSizes.contains(sz[0]);
                            %>
                                <label class="lv-chk-row">
                                    <input type="checkbox" name="size" value="<%= sz[0] %>"
                                           <%= activeS ? "checked" : "" %>
                                           onchange="submitShopFilter()" />
                                    <span class="lv-chk-box">
                                        <svg viewBox="0 0 24 24"><polyline points="20 6 9 17 4 12"></polyline></svg>
                                    </span>
                                    <span><%= sz[1] %></span>
                                </label>
                            <% } %>
                        </div>
                    </div>
                </div>

                <!-- 4. PRICE (MỞ SẴN GIỐNG ẢNH MẪU) -->
                <div class="acc-group open">
                    <button type="button" class="acc-trigger" onclick="toggleAcc(this)">
                        <span class="acc-arrow">
                            <svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><polyline points="6 9 12 15 18 9"></polyline></svg>
                        </span>
                        <span>Price</span>
                    </button>
                    <div class="acc-body">
                        <div class="price-range-box">
                            <input type="number" id="minPriceInput" name="minPrice" placeholder="TỐI THIỂU" value="<%= minPrice %>" min="0" step="10000" />
                            <span class="price-dash">&mdash;</span>
                            <input type="number" id="maxPriceInput" name="maxPrice" placeholder="TỐI ĐA" value="<%= maxPrice %>" min="0" step="10000" />
                        </div>
                        <div class="price-presets">
                            <button type="button" class="price-pill <%= is0to500 ? "active" : "" %>"
                                    onclick="applyPricePreset(0, 500000)">0 - 500K</button>
                            <button type="button" class="price-pill <%= is500to1000 ? "active" : "" %>"
                                    onclick="applyPricePreset(500000, 1000000)">500K - 1000K</button>
                        </div>
                        <button type="submit" class="btn-apply-filter" onclick="document.getElementById('hidPage').value='1'">Áp Dụng Giá</button>
                    </div>
                </div>

                <% if (hasAnyFilter) { %>
                    <div class="sidebar-actions">
                        <a href="ShopServlet" class="btn-clear-filter">&#10005; Xóa tất cả bộ lọc</a>
                    </div>
                <% } %>
            </form>
        </aside>

        <!-- DANH SÁCH SẢN PHẨM BÊN PHẢI -->
        <main class="lv-main-area">
            <div class="lv-toolbar">
                <div class="lv-count">
                    <%= totalProducts %> product<% if (totalPages > 1) { %> &middot; Trang <%= currentPage %>/<%= totalPages %><% } %>
                </div>
                <div class="lv-sort-wrap">
                    <span>Sắp xếp theo:</span>
                    <select class="lv-sort-select" onchange="changeSort(this.value)">
                        <option value="relevance" <%= "relevance".equals(sort) ? "selected" : "" %>>Sự liên quan</option>
                        <option value="newest" <%= "newest".equals(sort) ? "selected" : "" %>>Mới nhất</option>
                        <option value="price_asc" <%= "price_asc".equals(sort) ? "selected" : "" %>>Giá: Thấp đến Cao</option>
                        <option value="price_desc" <%= "price_desc".equals(sort) ? "selected" : "" %>>Giá: Cao đến Thấp</option>
                        <option value="name_asc" <%= "name_asc".equals(sort) ? "selected" : "" %>>Tên: A &rarr; Z</option>
                    </select>
                </div>
            </div>

            <% if (products.isEmpty()) { %>
                <div style="text-align:center; padding:84px 20px; color:#71717a;">
                    <p style="font-size:15px; margin:0 0 18px;">Không có sản phẩm nào phù hợp với bộ lọc bạn chọn.</p>
                    <a href="ShopServlet" class="btn-apply-filter" style="display:inline-block; width:auto; padding:12px 28px; text-decoration:none;">Xem Tất Cả Sản Phẩm</a>
                </div>
            <% } else { %>
                <div class="lv-shop-grid">
                    <% for (Product p : products) {
                        boolean isLiked = wishlistIds.contains(p.getId());
                        String[] pColors = p.getColorList();
                        String firstColor = pColors[0];
                        boolean isSoldOut = p.getStock() <= 0;
                    %>
                        <div class="lv-shop-card <%= isSoldOut ? "is-soldout" : "" %>">
                            <%
                                String pBadge = (p.getBadge() != null) ? p.getBadge().trim() : "";
                                String badgeLabel = "";
                                if (isSoldOut) badgeLabel = "HẾT HÀNG";
                                else if ("NEW".equalsIgnoreCase(pBadge)) badgeLabel = "NEW ARRIVAL";
                                else if ("BEST SELLER".equalsIgnoreCase(pBadge)) badgeLabel = "BEST SELLER";
                                else if ("LIMITED".equalsIgnoreCase(pBadge)) badgeLabel = "LIMITED";
                                else if ("SALE".equalsIgnoreCase(pBadge) || p.getOriginalPrice() > p.getPrice()) badgeLabel = "SALE";
                                else if (!pBadge.isEmpty()) badgeLabel = pBadge.toUpperCase();
                            %>
                            <% if (!badgeLabel.isEmpty()) { %>
                                <span class="lv-card-badge <%= isSoldOut ? "soldout" : ("SALE".equals(badgeLabel) ? "sale" : "") %>"><%= badgeLabel %></span>
                            <% } %>
                            <div class="lv-shop-thumb">
                                <button type="button" class="lv-shop-wish <%= isLiked ? "liked" : "" %>"
                                        onclick="toggleShopWishlist(this, <%= p.getId() %>)" title="Yêu thích">
                                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9">
                                        <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                                    </svg>
                                </button>

                                <% String[] pGallery = p.getGalleryImages(); boolean hasSecond = pGallery.length > 1; %>
                                <a href="ProductDetailServlet?id=<%= p.getId() %>" class="<%= hasSecond ? "has-hover-img" : "" %>">
                                    <img class="img-primary" src="<%= pGallery[0] %>" alt="<%= p.getName() %>" loading="lazy" decoding="async" />
                                    <% if (hasSecond) { %>
                                        <img class="img-hover" src="<%= pGallery[1] %>" alt="<%= p.getName() %> - góc khác" loading="lazy" decoding="async" />
                                    <% } %>
                                </a>
                            </div>

                            <div class="lv-swatches">
                                <% for (int ci = 0; ci < pColors.length; ci++) {
                                    String swImg = resolveShopSwatchImg(pColors[ci], pGallery, ci);
                                %>
                                    <span class="lv-swatch-mini" title="<%= pColors[ci] %>"><img src="<%= swImg %>" alt="<%= pColors[ci] %>" loading="lazy" decoding="async" /></span>
                                <% } %>
                            </div>

                            <a href="ProductDetailServlet?id=<%= p.getId() %>" class="lv-shop-name"><%= p.getName() %></a>
                            <div class="lv-shop-price-row">
                                <span class="lv-shop-price"><%= nf.format(p.getPrice()) %> VND</span>
                                <% if (p.getOriginalPrice() > p.getPrice()) { %>
                                    <span class="lv-shop-orig"><%= nf.format(p.getOriginalPrice()) %> VND</span>
                                <% } %>
                            </div>
                        </div>
                    <% } %>
                </div>

                <% if (totalPages > 1) { %>
                    <nav class="lv-pagination" aria-label="Phân trang sản phẩm">
                        <button type="button" class="lv-page-btn"
                                <%= currentPage <= 1 ? "disabled" : "" %>
                                onclick="goToPage(<%= currentPage - 1 %>)" aria-label="Trang trước">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
                        </button>

                        <% for (int pg = 1; pg <= totalPages; pg++) { %>
                            <button type="button" class="lv-page-btn <%= pg == currentPage ? "active" : "" %>"
                                    onclick="goToPage(<%= pg %>)"><%= pg %></button>
                        <% } %>

                        <button type="button" class="lv-page-btn"
                                <%= currentPage >= totalPages ? "disabled" : "" %>
                                onclick="goToPage(<%= currentPage + 1 %>)" aria-label="Trang tiếp">
                            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                        </button>
                    </nav>
                <% } %>
            <% } %>
        </main>
    </div>

    <button type="button" class="lv-float-btn" onclick="window.scrollTo({top:0, behavior:'smooth'})" title="Lên đầu trang" aria-label="Lên đầu trang" style="color:#000000;">
        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <polyline points="18 15 12 9 6 15"></polyline>
        </svg>
    </button>

    <jsp:include page="footer.jsp" />

    <script>
        function toggleAcc(btn) {
            btn.closest(".acc-group").classList.toggle("open");
        }
        function submitShopFilter() {
            var p = document.getElementById("hidPage");
            if (p) p.value = "1";
            document.getElementById("shopFilterForm").submit();
        }
        function goToPage(pageNum) {
            var p = document.getElementById("hidPage");
            if (p) p.value = pageNum;
            document.getElementById("shopFilterForm").submit();
        }
        function selectFilter(hiddenId, val) {
            document.getElementById(hiddenId).value = val;
            submitShopFilter();
        }
        function applyPricePreset(minVal, maxVal) {
            document.getElementById("minPriceInput").value = minVal;
            document.getElementById("maxPriceInput").value = maxVal;
            submitShopFilter();
        }
        function changeSort(val) {
            document.getElementById("hidSort").value = val;
            submitShopFilter();
        }
        function toggleShopWishlist(btn, productId) {
            fetch("WishlistServlet?action=toggle&ajax=1&id=" + productId)
                .then(function(r) { return r.json(); })
                .then(function(data) {
                    if (data.loginRequired) {
                        window.location.href = "login.jsp";
                        return;
                    }
                    btn.classList.toggle("liked", data.liked);
                    var badge = document.getElementById("headerWishlistCount");
                    if (badge) badge.innerText = data.count;
                });
        }
    </script>
</body>
</html>
