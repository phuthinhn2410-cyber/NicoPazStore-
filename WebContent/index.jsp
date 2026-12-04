<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Set"%>
<%@page import="java.util.Collections"%>
<%@page import="model.bean.Product"%>
<%@page import="model.bean.Voucher"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    ArrayList<Product> productList = (ArrayList<Product>) request.getAttribute("productList");
    if (productList == null) {
        response.sendRedirect("HomeServlet");
        return;
    }
    String selectedCategory = (String) request.getAttribute("selectedCategory");
    String keyword = (String) request.getAttribute("keyword");
    String priceRange = (String) request.getAttribute("priceRange");
    String sort = (String) request.getAttribute("sort");
    Set<Integer> wishlistIds = (Set<Integer>) request.getAttribute("wishlistIds");
    if (wishlistIds == null) wishlistIds = Collections.emptySet();
    List<Voucher> vouchers = (List<Voucher>) request.getAttribute("vouchers");
    ArrayList<Product> collabProducts = (ArrayList<Product>) request.getAttribute("collabProducts");
    ArrayList<Product> newArrivalProducts = (ArrayList<Product>) request.getAttribute("newArrivalProducts");
    ArrayList<Product> bestSellerProducts = (ArrayList<Product>) request.getAttribute("bestSellerProducts");
    if (collabProducts == null) collabProducts = new ArrayList<>();
    if (newArrivalProducts == null) newArrivalProducts = new ArrayList<>();
    if (bestSellerProducts == null) bestSellerProducts = new ArrayList<>();
    NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>LENINN&reg; STUDIO — Local Brand Streetwear Vietnam</title>
    <meta name="description" content="LENINN Studio — Thương hiệu thời trang Local Brand Streetwear Việt Nam: Áo thun Boxy, Baby Tee, Hoodie, Jacket, Jeans và bộ sưu tập LENINN x Hello Kitty chính hãng.">
    <meta name="keywords" content="LENINN, LENINN Studio, local brand vietnam, streetwear, boxy tee, baby tee, hoodie, jeans, hello kitty">
    <meta name="robots" content="index, follow">
    <meta property="og:site_name" content="LENINN STUDIO">
    <meta property="og:title" content="LENINN® STUDIO — Local Brand Streetwear Vietnam">
    <meta property="og:description" content="Khám phá bộ sưu tập LENINN Studio mới nhất: Áo thun Boxy Heavyweight, Baby Tee, Hoodie &amp; Jacket, Raw Denim Jeans.">
    <meta property="og:type" content="website">
    <meta property="og:image" content="https://cdn.hstatic.net/themes/200001023102/1001485639/14/idx_hp1_slide_img.png?v=833">
    <script type="application/ld+json">
    {
      "@context": "https://schema.org",
      "@type": "ClothingStore",
      "name": "LENINN STUDIO",
      "description": "Local Brand Streetwear Việt Nam với các dòng sản phẩm Boxy Tee, Baby Tee, Hoodie, Jacket và Denim.",
      "address": {
        "@type": "PostalAddress",
        "streetAddress": "54 Nguyễn Lương Bằng, Liên Chiểu",
        "addressLocality": "Đà Nẵng",
        "addressCountry": "VN"
      }
    }
    </script>
    <link href="https://fonts.googleapis.com/css2?family=Jost:wght@300;400;500&display=swap" rel="stylesheet">
    <style>
        /* SECTION 1: FULL-BLEED VIDEO HERO BANNER */
        .hero-street {
            position: relative;
            width: 100%;
            height: 85vh;
            min-height: 520px;
            max-height: 860px;
            background: #0a0a0a;
            overflow: hidden;
        }
        .hero-video {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }
        .hero-kicker {
            display: inline-block;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 2.8px;
            text-transform: uppercase;
            padding: 6px 12px;
            border: 1px solid rgba(255, 255, 255, 0.45);
            margin-bottom: 18px;
        }
        .hero-title {
            font-size: clamp(34px, 5vw, 62px);
            font-weight: 800;
            line-height: 1.05;
            letter-spacing: -0.5px;
            text-transform: uppercase;
            margin: 0 0 18px;
        }
        .hero-sub {
            font-size: 15px;
            color: #e4e4e7;
            line-height: 1.65;
            margin: 0 0 28px;
            max-width: 540px;
        }
        .hero-actions { display: flex; gap: 14px; flex-wrap: wrap; }
        .btn-white-solid {
            display: inline-block;
            padding: 14px 32px;
            background: #ffffff;
            color: #0a0a0a;
            text-decoration: none;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 2px;
            text-transform: uppercase;
            transition: all 0.2s ease;
        }
        .btn-white-solid:hover { background: #e4e4e7; }
        .btn-white-outline {
            display: inline-block;
            padding: 14px 32px;
            border: 1px solid #ffffff;
            color: #ffffff;
            text-decoration: none;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 2px;
            text-transform: uppercase;
            transition: all 0.2s ease;
        }
        .btn-white-outline:hover { background: #ffffff; color: #0a0a0a; }

        /* SECTION 1.5: LEVENTS-STYLE COLLECTION CAROUSEL */
        .lv-col-section {
            width: 100%;
            background: #ffffff;
            border-bottom: 1px solid #eeeeee;
            padding: 26px 0 0;
        }
        .lv-col-tabs {
            display: flex;
            align-items: center;
            gap: 28px;
            padding: 0 28px;
            border-bottom: 1px solid #f0f0f0;
            overflow-x: auto;
        }
        .lv-col-tab {
            background: none;
            border: none;
            border-bottom: 1.5px solid transparent;
            padding: 12px 4px 16px;
            font-family: inherit;
            font-size: 16px;
            font-weight: 500;
            letter-spacing: 0.4px;
            color: #71717a;
            cursor: pointer;
            white-space: nowrap;
            transition: color 0.18s ease, border-color 0.18s ease;
        }
        .lv-col-tab:hover { color: #111111; }
        .lv-col-tab.active {
            color: #111111;
            font-weight: 600;
            border-bottom-color: #111111;
        }

        .lv-carousel-wrap {
            position: relative;
            width: 100%;
            overflow: hidden;
            background: #ffffff;
        }
        .lv-carousel-panel {
            display: none;
            position: relative;
        }
        .lv-carousel-panel.active { display: block; }
        .lv-carousel-track {
            display: flex;
            overflow-x: auto;
            scroll-behavior: smooth;
            scrollbar-width: none;
        }
        .lv-carousel-track::-webkit-scrollbar { display: none; }

        .lv-col-card {
            position: relative;
            flex: 0 0 25%;
            min-width: 25%;
            border-right: 1px solid #f0f0f0;
            background: #ffffff;
            display: flex;
            flex-direction: column;
            padding: 24px 22px 26px;
            text-decoration: none;
            color: #111111;
            transition: background 0.18s ease;
        }
        .lv-col-card:last-child { border-right: none; }
        .lv-col-card:hover {
            background: #ffffff;
            box-shadow: 0 12px 30px rgba(0, 0, 0, 0.065);
            position: relative;
            z-index: 2;
        }
        .lv-col-card:hover .lv-col-name { text-decoration: underline; }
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
        .lv-card-badge.soldout { background: #71717a; color: #ffffff; }
        .lv-col-card.is-soldout .lv-col-imgbox img { opacity: 0.45; filter: grayscale(0.45); }

        .lv-col-imgbox {
            position: relative;
            width: 100%;
            aspect-ratio: 1 / 1.08;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            margin-bottom: 24px;
            background: #ffffff;
        }
        .lv-col-imgbox img {
            width: 100%;
            height: 100%;
            object-fit: contain;
            display: block;
            transition: opacity 0.36s ease, transform 0.55s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .lv-col-imgbox img.img-hover {
            position: absolute;
            inset: 0;
            opacity: 0;
            transform: scale(1.04);
            background: #ffffff;
        }
        .lv-col-card:hover .lv-col-imgbox.has-hover-img img.img-primary {
            opacity: 0;
            transform: scale(1.03);
        }
        .lv-col-card:hover .lv-col-imgbox.has-hover-img img.img-hover {
            opacity: 1;
            transform: scale(1.0);
        }
        .lv-col-card:hover .lv-col-imgbox:not(.has-hover-img) img.img-primary {
            transform: scale(1.06);
        }
        .lv-col-quickbar {
            position: absolute;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(10, 10, 10, 0.88);
            color: #ffffff;
            text-align: center;
            font-size: 11px;
            font-weight: 600;
            letter-spacing: 1.4px;
            text-transform: uppercase;
            padding: 9px 10px;
            transform: translateY(100%);
            transition: transform 0.24s cubic-bezier(0.22, 1, 0.36, 1);
            z-index: 3;
        }
        .lv-col-card:hover .lv-col-quickbar { transform: translateY(0); }

        .lv-swatches {
            display: flex;
            align-items: center;
            gap: 8px;
            margin-bottom: 12px;
        }
        .lv-swatch-thumb {
            width: 26px;
            height: 26px;
            border: 1px solid #e4e4e7;
            padding: 2px;
            background: #ffffff;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
        }
        .lv-swatch-thumb img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }
        .lv-swatch-dot {
            width: 18px;
            height: 18px;
            border-radius: 2px;
            border: 1px solid #d4d4d8;
            display: inline-block;
        }

        .lv-col-name {
            font-size: 13px;
            font-weight: 400;
            line-height: 1.5;
            color: #111111;
            margin: 0 0 6px;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            min-height: 39px;
        }
        .lv-col-price {
            font-size: 13px;
            font-weight: 500;
            color: #111111;
            letter-spacing: 0.2px;
        }

        .lv-car-arrow {
            position: absolute;
            top: 44%;
            transform: translateY(-50%);
            width: 40px;
            height: 40px;
            background: rgba(255, 255, 255, 0.9);
            border: none;
            color: #111111;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            z-index: 5;
            transition: opacity 0.2s ease, background 0.2s ease;
        }
        .lv-car-arrow:hover { background: #ffffff; opacity: 0.7; }
        .lv-car-arrow.prev { left: 6px; }
        .lv-car-arrow.next { right: 6px; }

        /* FLOATING 3-STAR BRAND SUPPORT BUTTON */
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
            transition: transform 0.2s ease, box-shadow 0.2s ease;
        }
        .lv-float-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 28px rgba(0, 0, 0, 0.2);
        }
        .lv-float-popup {
            position: fixed;
            right: 22px;
            bottom: 84px;
            width: 280px;
            background: #ffffff;
            border: 1px solid #e4e4e7;
            box-shadow: 0 14px 36px rgba(0, 0, 0, 0.14);
            padding: 18px;
            z-index: 1200;
            display: none;
        }
        .lv-float-popup.open { display: block; }

        /* SECTION 1.8: SLOW TIMES CAMPAIGN SPLIT */
        .campaign-split {
            width: 100%;
            background: #ffffff;
            display: grid;
            grid-template-columns: 1fr 1fr;
            align-items: center;
            padding: 16px 20px 24px;
            gap: 0;
        }
        .campaign-media {
            width: 100%;
            overflow: hidden;
            background: #f5f5f5;
        }
        .campaign-media img {
            width: 100%;
            height: auto;
            display: block;
            transition: transform 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .campaign-media:hover img { transform: scale(1.02); }
        .campaign-content {
            padding: 40px 56px 40px 44px;
            max-width: 680px;
            font-family: 'Jost', 'Plus Jakarta Sans', sans-serif;
        }
        .campaign-title {
            font-size: 22px;
            font-weight: 400;
            letter-spacing: 0.6px;
            text-transform: uppercase;
            color: #111111;
            margin: 0 0 28px;
        }
        .campaign-desc {
            font-size: 18.5px;
            font-weight: 400;
            line-height: 1.55;
            color: #111111;
            margin: 0 0 28px;
        }
        .campaign-btn {
            display: inline-block;
            background: #1a1a1a;
            color: #ffffff;
            text-decoration: none;
            padding: 15px 62px;
            font-size: 13.5px;
            font-weight: 400;
            letter-spacing: 0.8px;
            text-transform: uppercase;
            transition: opacity 0.2s ease;
        }
        .campaign-btn:hover { opacity: 0.82; }

        /* SECTION 1.9: STYLING (SHOP THE LOOK HOTSPOTS) */
        .styling-section {
            width: 100%;
            max-width: 1440px;
            margin: 0 auto;
            padding: 42px 24px 56px;
            background: #ffffff;
        }
        .styling-heading {
            font-size: 26px;
            font-weight: 700;
            color: #0a0a0a;
            margin: 0 0 22px;
            letter-spacing: -0.2px;
        }
        .styling-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
        }
        .styling-card {
            position: relative;
            background: #f4f4f5;
            aspect-ratio: 3 / 4;
            overflow: visible;
        }
        .styling-img-wrap {
            width: 100%;
            height: 100%;
            overflow: hidden;
        }
        .styling-img-wrap img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
            transition: transform 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .styling-card:hover .styling-img-wrap img {
            transform: scale(1.03);
        }

        /* HOTSPOT RING (CHUẨN VÒNG TRÒN ĐỒNG TÂM ẢNH MẪU) */
        .hotspot {
            position: absolute;
            transform: translate(-50%, -50%);
            z-index: 6;
        }
        .hotspot-dot {
            width: 28px;
            height: 28px;
            box-sizing: border-box;
            text-decoration: none;
            border-radius: 50%;
            border: 2px solid rgba(255, 255, 255, 0.92);
            background: rgba(255, 255, 255, 0.25);
            backdrop-filter: blur(2px);
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            padding: 0;
            position: relative;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.22);
            transition: transform 0.2s ease, background 0.2s ease;
        }
        .hotspot-dot::after {
            content: "";
            width: 12px;
            height: 12px;
            border-radius: 50%;
            border: 1.8px solid #ffffff;
            background: rgba(255, 255, 255, 0.15);
            display: block;
        }
        .hotspot-dot:hover,
        .hotspot.active .hotspot-dot {
            transform: scale(1.16);
            background: rgba(255, 255, 255, 0.5);
        }

        /* SHOP THE LOOK POPOVER */
        .hotspot-popover {
            position: absolute;
            bottom: calc(100% + 12px);
            left: 50%;
            transform: translateX(-50%) translateY(6px);
            width: 225px;
            background: #ffffff;
            border: 1px solid #e4e4e7;
            box-shadow: 0 12px 32px rgba(0, 0, 0, 0.16);
            padding: 12px 14px;
            opacity: 0;
            visibility: hidden;
            pointer-events: none;
            transition: opacity 0.2s ease, transform 0.2s ease, visibility 0.2s ease;
            z-index: 20;
            text-decoration: none;
            color: #111111;
            display: block;
        }
        .hotspot:hover .hotspot-popover,
        .hotspot.active .hotspot-popover {
            opacity: 1;
            visibility: visible;
            pointer-events: auto;
            transform: translateX(-50%) translateY(0);
        }
        .hotspot-pop-tag {
            font-size: 9.5px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            color: #71717a;
            margin-bottom: 4px;
        }
        .hotspot-pop-name {
            font-size: 12.5px;
            font-weight: 700;
            line-height: 1.4;
            color: #111111;
            margin-bottom: 6px;
        }
        .hotspot-pop-foot {
            display: flex;
            justify-content: space-between;
            align-items: center;
            font-size: 12px;
        }
        .hotspot-pop-price { font-weight: 700; color: #111111; }
        .hotspot-pop-cta { font-weight: 700; color: #111111; text-decoration: underline; }

        /* SECTION 2: 4-CARD CATEGORY LOOKBOOK */
        .cat-section {
            max-width: 1400px;
            margin: 0 auto;
            padding: 64px 36px 20px;
        }
        .cat-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 14px;
        }
        .cat-card {
            position: relative;
            height: 330px;
            overflow: hidden;
            display: flex;
            align-items: flex-end;
            padding: 24px;
            text-decoration: none;
            color: #ffffff;
            background: #18181b;
        }
        .cat-card img {
            position: absolute;
            inset: 0;
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .cat-card::after {
            content: "";
            position: absolute;
            inset: 0;
            background: linear-gradient(to top, rgba(0, 0, 0, 0.72) 0%, rgba(0, 0, 0, 0.1) 60%);
        }
        .cat-card:hover img { transform: scale(1.06); }
        .cat-caption { position: relative; z-index: 2; }
        .cat-caption span {
            display: block;
            font-size: 10.5px;
            font-weight: 700;
            letter-spacing: 2px;
            text-transform: uppercase;
            color: #d4d4d8;
            margin-bottom: 4px;
        }
        .cat-caption h3 {
            margin: 0;
            font-size: 20px;
            font-weight: 800;
            letter-spacing: 1.4px;
            text-transform: uppercase;
        }

        /* SECTION 3: SHOP + ADVANCED FILTER & SORT TOOLBAR */
        .shop-section {
            max-width: 1400px;
            margin: 0 auto;
            padding: 56px 36px 72px;
        }
        .shop-head {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            flex-wrap: wrap;
            gap: 20px;
            padding-bottom: 18px;
            border-bottom: 1px solid #e4e4e7;
            margin-bottom: 22px;
        }
        .shop-title {
            margin: 0;
            font-size: 24px;
            font-weight: 800;
            letter-spacing: 1.8px;
            text-transform: uppercase;
        }
        .shop-tabs { display: flex; gap: 8px; flex-wrap: wrap; }
        .shop-tab {
            text-decoration: none;
            font-size: 12px;
            font-weight: 700;
            letter-spacing: 1px;
            text-transform: uppercase;
            padding: 8px 16px;
            border: 1px solid #e4e4e7;
            color: #52525b;
            background: #ffffff;
            transition: all 0.18s ease;
        }
        .shop-tab:hover, .shop-tab.active {
            background: #0a0a0a;
            border-color: #0a0a0a;
            color: #ffffff;
        }
        .shop-tab.sale.active, .shop-tab.sale:hover {
            background: #dc2626;
            border-color: #dc2626;
            color: #ffffff;
        }

        .filter-toolbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 14px;
            padding: 14px 18px;
            background: #fafafa;
            border: 1px solid #e4e4e7;
            margin-bottom: 30px;
        }
        .filter-group {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }
        .filter-label {
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            color: #71717a;
        }
        .filter-select {
            padding: 8px 12px;
            border: 1px solid #d4d4d8;
            background: #ffffff;
            font-family: inherit;
            font-size: 12.5px;
            font-weight: 600;
            color: #0a0a0a;
            outline: none;
            cursor: pointer;
        }
        .filter-reset {
            font-size: 12px;
            font-weight: 700;
            color: #dc2626;
            text-decoration: none;
        }

        /* PRODUCT GRID */
        .prod-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 32px 20px;
        }
        .prod-card {
            display: flex;
            flex-direction: column;
        }
        .prod-thumb {
            position: relative;
            width: 100%;
            aspect-ratio: 4 / 5;
            background: #f4f4f5;
            overflow: hidden;
            margin-bottom: 14px;
        }
        .prod-thumb > a img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
            transition: transform 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .prod-card:hover .prod-thumb > a img { transform: scale(1.05); }

        .prod-badges {
            position: absolute;
            top: 12px;
            left: 12px;
            display: flex;
            flex-direction: column;
            gap: 6px;
            z-index: 3;
        }
        .p-badge {
            display: inline-block;
            padding: 4px 9px;
            font-size: 10px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            background: #0a0a0a;
            color: #ffffff;
        }
        .p-badge.sale { background: #dc2626; }

        .wish-btn {
            position: absolute;
            top: 12px;
            right: 12px;
            width: 34px;
            height: 34px;
            border-radius: 50%;
            border: 1px solid rgba(0, 0, 0, 0.08);
            background: rgba(255, 255, 255, 0.92);
            color: #0a0a0a;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            z-index: 4;
            transition: transform 0.18s ease, color 0.18s ease, background 0.18s ease;
        }
        .wish-btn:hover { transform: scale(1.08); }
        .wish-btn.liked { color: #dc2626; background: #ffffff; }
        .wish-btn.liked svg { fill: #dc2626; stroke: #dc2626; }

        /* HOVER QUICK-SIZE ADD BAR */
        .quick-size-bar {
            position: absolute;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(6px);
            padding: 10px 12px;
            transform: translateY(100%);
            transition: transform 0.24s ease;
            z-index: 4;
            border-top: 1px solid #e4e4e7;
        }
        .prod-card:hover .quick-size-bar { transform: translateY(0); }
        .quick-size-label {
            font-size: 10px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            color: #71717a;
            text-align: center;
            margin-bottom: 6px;
        }
        .quick-size-list {
            display: flex;
            justify-content: center;
            gap: 6px;
            flex-wrap: wrap;
        }
        .qs-btn {
            min-width: 32px;
            padding: 5px 8px;
            border: 1px solid #0a0a0a;
            background: #ffffff;
            color: #0a0a0a;
            text-decoration: none;
            font-size: 11px;
            font-weight: 800;
            text-align: center;
            transition: all 0.15s;
        }
        .qs-btn:hover { background: #0a0a0a; color: #ffffff; }

        .prod-cat {
            font-size: 10.5px;
            font-weight: 700;
            letter-spacing: 1.4px;
            text-transform: uppercase;
            color: #71717a;
            margin-bottom: 4px;
        }
        .prod-name {
            font-size: 14px;
            font-weight: 700;
            color: #0a0a0a;
            text-decoration: none;
            line-height: 1.45;
            margin-bottom: 6px;
            display: block;
        }
        .prod-name:hover { text-decoration: underline; }
        .prod-colors {
            font-size: 11.5px;
            color: #71717a;
            margin-bottom: 6px;
        }
        .prod-price-row {
            display: flex;
            align-items: baseline;
            gap: 8px;
        }
        .prod-price { font-size: 14.5px; font-weight: 800; color: #0a0a0a; }
        .prod-orig { font-size: 12.5px; color: #a1a1aa; text-decoration: line-through; }

        /* SECTION 4: VOUCHER STRIP */
        .voucher-section {
            background: #0a0a0a;
            color: #ffffff;
            padding: 56px 36px;
        }
        .voucher-inner { max-width: 1360px; margin: 0 auto; }
        .voucher-head {
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            margin-bottom: 28px;
            flex-wrap: wrap;
            gap: 12px;
        }
        .voucher-head h2 {
            margin: 0;
            font-size: 24px;
            font-weight: 800;
            letter-spacing: 2px;
            text-transform: uppercase;
        }
        .voucher-grid {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 18px;
        }
        .voucher-card {
            border: 1px dashed #52525b;
            padding: 22px 24px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            background: #141416;
        }
        .v-code {
            font-size: 20px;
            font-weight: 800;
            letter-spacing: 2px;
            color: #ffffff;
            margin-bottom: 6px;
        }
        .v-desc { font-size: 12.5px; color: #a1a1aa; line-height: 1.5; }
        .btn-copy-v {
            background: #ffffff;
            color: #0a0a0a;
            border: none;
            padding: 9px 14px;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            cursor: pointer;
            white-space: nowrap;
            font-family: inherit;
        }
        .btn-copy-v:hover { background: #d4d4d8; }

        /* SECTION 4.5: LENINN FEEDBACK COLLAGE */
        .feedback-section {
            max-width: 1360px;
            margin: 0 auto;
            padding: 64px 28px 72px;
            background: #ffffff;
        }
        .feedback-head {
            text-align: center;
            margin-bottom: 38px;
        }
        .feedback-title {
            font-family: 'Jost', sans-serif;
            font-size: 26px;
            font-weight: 500;
            letter-spacing: 2px;
            text-transform: uppercase;
            color: #111111;
            margin: 0 0 14px;
        }
        .feedback-line {
            width: 56px;
            height: 1.5px;
            background: #111111;
            margin: 0 auto;
        }
        .feedback-grid {
            display: grid;
            grid-template-columns: 1fr 2.05fr;
            gap: 20px;
            align-items: stretch;
        }
        .feedback-left {
            display: grid;
            grid-template-rows: 1fr 1fr;
            gap: 20px;
        }
        .feedback-right {
            display: grid;
            grid-template-rows: 1.46fr 1fr;
            gap: 20px;
        }
        .feedback-right-bottom {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }
        .feedback-tile {
            display: block;
            width: 100%;
            height: 100%;
            overflow: hidden;
            background: #f4f4f5;
            position: relative;
        }
        .feedback-left .feedback-tile { aspect-ratio: 990 / 982; }
        .feedback-right > .feedback-tile { aspect-ratio: 1969 / 1129; }
        .feedback-right-bottom .feedback-tile { aspect-ratio: 900 / 708; }
        .feedback-tile img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            object-position: center;
            display: block;
            transition: transform 0.6s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .feedback-tile:hover img {
            transform: scale(1.045);
        }
        @media (max-width: 860px) {
            .feedback-section { padding: 48px 18px 56px; }
            .feedback-grid { grid-template-columns: 1fr; }
            .feedback-left { grid-template-columns: 1fr 1fr; grid-template-rows: auto; }
            .feedback-right { grid-template-rows: auto auto; }
        }

        /* SECTION 5: BRAND STORY SPLIT */
        .story-split {
            display: grid;
            grid-template-columns: 1fr 1fr;
            align-items: center;
            background: #fafafa;
            border-top: 1px solid #e4e4e7;
        }
        .story-split img {
            width: 100%;
            height: auto;
            display: block;
        }
        .story-body {
            display: flex;
            flex-direction: column;
            justify-content: center;
            padding: 60px 80px;
        }
        .story-kicker {
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 2.4px;
            text-transform: uppercase;
            color: #71717a;
            margin-bottom: 10px;
        }
        .story-body h2 {
            font-size: 32px;
            font-weight: 800;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            margin: 0 0 18px;
        }
        .story-body p {
            font-size: 15px;
            line-height: 1.8;
            color: #52525b;
            margin: 0 0 28px;
        }
        .btn-black-solid {
            display: inline-block;
            width: fit-content;
            padding: 14px 30px;
            background: #0a0a0a;
            color: #ffffff;
            text-decoration: none;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 2px;
            text-transform: uppercase;
        }
        .btn-black-solid:hover { background: #27272a; }

        @media (max-width: 1024px) {
            .lv-col-card { flex: 0 0 50%; min-width: 50%; }
            .styling-grid { grid-template-columns: repeat(2, 1fr); gap: 14px; }
            .campaign-split { grid-template-columns: 1fr; padding: 12px 14px 24px; }
            .campaign-content { padding: 28px 12px 12px; }
            .cat-grid, .prod-grid { grid-template-columns: repeat(2, 1fr); }
            .voucher-grid, .story-split { grid-template-columns: 1fr; }
            .hero-street { height: 62vh; min-height: 360px; }
            .cat-section, .shop-section, .voucher-section { padding-left: 20px; padding-right: 20px; }
            .story-body { padding: 40px 24px; }
        }
        @media (max-width: 560px) {
            .cat-grid, .prod-grid { grid-template-columns: 1fr; }
        }
        /* SCROLL PROGRESS BAR & BANNER TRANSITION EFFECTS */
        .scroll-progress {
            position: fixed;
            top: 0;
            left: 0;
            width: 0%;
            height: 2.5px;
            background: #0a0a0a;
            z-index: 2500;
            pointer-events: none;
            transition: width 0.08s linear;
        }

        /* EDITORIAL MARQUEE DIVIDER BETWEEN BANNERS */
        .editorial-marquee {
            width: 100%;
            overflow: hidden;
            background: #0a0a0a;
            color: #ffffff;
            padding: 13px 0;
            border-top: 1px solid #18181b;
            border-bottom: 1px solid #18181b;
            user-select: none;
        }
        .editorial-marquee.light {
            background: #fafafa;
            color: #111111;
            border-top: 1px solid #ececec;
            border-bottom: 1px solid #ececec;
        }
        .editorial-marquee-track {
            display: flex;
            width: max-content;
            animation: leninnMarquee 28s linear infinite;
        }
        .editorial-marquee:hover .editorial-marquee-track {
            animation-play-state: paused;
        }
        .editorial-marquee-group {
            display: flex;
            align-items: center;
            gap: 36px;
            padding-right: 36px;
            font-family: 'Jost', sans-serif;
            font-size: 12px;
            font-weight: 500;
            letter-spacing: 3px;
            text-transform: uppercase;
            white-space: nowrap;
        }
        .editorial-marquee-dot {
            font-size: 9px;
            opacity: 0.55;
        }
        @keyframes leninnMarquee {
            0% { transform: translateX(0); }
            100% { transform: translateX(-50%); }
        }

        /* SCROLL-REVEAL MOTION BETWEEN SECTIONS */
        .reveal-up,
        .reveal-left,
        .reveal-right,
        .reveal-zoom {
            opacity: 0;
            will-change: opacity, transform;
            transition: opacity 0.85s cubic-bezier(0.22, 1, 0.36, 1),
                        transform 0.9s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .reveal-up { transform: translateY(38px); }
        .reveal-left { transform: translateX(-38px); }
        .reveal-right { transform: translateX(38px); }
        .reveal-zoom { transform: scale(1.045); }

        .reveal-up.in-view,
        .reveal-left.in-view,
        .reveal-right.in-view,
        .reveal-zoom.in-view {
            opacity: 1;
            transform: none;
        }

        /* BANNER HOVER SHEEN & SLOW ZOOM */
        .campaign-media { overflow: hidden; }
        .campaign-media img {
            transition: transform 0.9s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .campaign-split:hover .campaign-media img {
            transform: scale(1.03);
        }
        .mid-banner-section {
            position: relative;
            overflow: hidden;
        }
        .mid-banner-section a {
            position: relative;
            overflow: hidden;
        }
        .mid-banner-section img {
            transition: transform 1s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .mid-banner-section:hover img {
            transform: scale(1.028);
        }
        .mid-banner-section a::after {
            content: "";
            position: absolute;
            top: 0;
            left: -75%;
            width: 50%;
            height: 100%;
            background: linear-gradient(120deg, rgba(255,255,255,0) 0%, rgba(255,255,255,0.22) 50%, rgba(255,255,255,0) 100%);
            transform: skewX(-20deg);
            pointer-events: none;
            transition: left 0.95s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .mid-banner-section:hover a::after {
            left: 135%;
        }
        .story-split { overflow: hidden; }
        .story-split > img {
            transition: transform 0.9s cubic-bezier(0.22, 1, 0.36, 1);
        }
        .story-split:hover > img {
            transform: scale(1.03);
        }

        @media (prefers-reduced-motion: reduce) {
            .reveal-up, .reveal-left, .reveal-right, .reveal-zoom {
                opacity: 1 !important;
                transform: none !important;
                transition: none !important;
            }
            .editorial-marquee-track { animation: none; }
        }
    </style>
</head>
<body>
    <div id="scrollProgress" class="scroll-progress" aria-hidden="true"></div>
    <jsp:include page="header.jsp" />

    <!-- SECTION 1: HERO VIDEO BANNER -->
    <section class="hero-street">
        <video id="heroVideo" class="hero-video" autoplay muted loop playsinline preload="metadata"
               poster="https://images.unsplash.com/photo-1523398002811-999ca8dec234?auto=format&fit=crop&w=1600&q=85">
            <source src="https://content.pancake.vn/web-media-263/1f/c3/61/bf/d645db5c5c2c9cd230a6d793b96df5d11db0e3df450f4dc0ff5f8f42-w:0-h:0-l:152953759-t:video/mp4.mp4" type="video/mp4" />
        </video>
    </section>

    <!-- SECTION 1.5: LEVENTS-STYLE COLLECTION CAROUSEL (NEW ARRIVAL & BEST SELLERS) -->
    <section class="lv-col-section" id="featured-collections">
        <div class="lv-col-tabs">
            <button type="button" class="lv-col-tab active" onclick="switchColTab('newarr', this)">NEW ARRIVAL</button>
            <button type="button" class="lv-col-tab" onclick="switchColTab('bestsell', this)">BEST SELLERS</button>
        </div>

        <div class="lv-carousel-wrap">
            <!-- PANEL 1: NEW ARRIVAL -->
            <div id="col-panel-newarr" class="lv-carousel-panel active">
                <button type="button" class="lv-car-arrow prev" onclick="scrollCarousel('track-newarr', -1)" aria-label="Trước">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
                </button>
                <div id="track-newarr" class="lv-carousel-track">
                    <% for (Product np : newArrivalProducts) { String[] npColors = np.getColorList(); String[] npGal = np.getGalleryImages(); boolean npHas2 = npGal.length > 1; boolean npSoldOut = np.getStock() <= 0; %>
                        <a href="ProductDetailServlet?id=<%= np.getId() %>" class="lv-col-card <%= npSoldOut ? "is-soldout" : "" %>">
                            <span class="lv-card-badge <%= npSoldOut ? "soldout" : "" %>"><%= npSoldOut ? "HẾT HÀNG" : "NEW ARRIVAL" %></span>
                            <div class="lv-col-imgbox <%= npHas2 ? "has-hover-img" : "" %>">
                                <img class="img-primary" src="<%= npGal[0] %>" alt="<%= np.getName() %>" loading="lazy" decoding="async" />
                                <% if (npHas2) { %>
                                    <img class="img-hover" src="<%= npGal[1] %>" alt="<%= np.getName() %> - góc khác" loading="lazy" decoding="async" />
                                <% } %>
                                <span class="lv-col-quickbar"><%= npSoldOut ? "Tạm hết hàng" : "Xem chi tiết" %></span>
                            </div>
                            <div class="lv-swatches">
                                <span class="lv-swatch-thumb" title="<%= npColors[0] %>">
                                    <img src="<%= npGal[0] %>" alt="<%= npColors[0] %>" loading="lazy" decoding="async" />
                                </span>
                                <% if (npColors.length > 1) { String npCol2 = npHas2 ? npGal[1] : npGal[0]; %>
                                    <span class="lv-swatch-thumb" title="<%= npColors[1] %>">
                                        <img src="<%= npCol2 %>" alt="<%= npColors[1] %>" loading="lazy" decoding="async" />
                                    </span>
                                <% } %>
                            </div>
                            <h3 class="lv-col-name"><%= np.getName() %></h3>
                            <div class="lv-col-price"><%= nf.format(np.getPrice()) %> VND</div>
                        </a>
                    <% } %>
                </div>
                <button type="button" class="lv-car-arrow next" onclick="scrollCarousel('track-newarr', 1)" aria-label="Tiếp">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                </button>
            </div>

            <!-- PANEL 2: BEST SELLERS -->
            <div id="col-panel-bestsell" class="lv-carousel-panel">
                <button type="button" class="lv-car-arrow prev" onclick="scrollCarousel('track-bestsell', -1)" aria-label="Trước">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
                </button>
                <div id="track-bestsell" class="lv-carousel-track">
                    <% for (Product bp : bestSellerProducts) { String[] bpColors = bp.getColorList(); String[] bpGal = bp.getGalleryImages(); boolean bpHas2 = bpGal.length > 1; boolean bpSoldOut = bp.getStock() <= 0; %>
                        <a href="ProductDetailServlet?id=<%= bp.getId() %>" class="lv-col-card <%= bpSoldOut ? "is-soldout" : "" %>">
                            <span class="lv-card-badge <%= bpSoldOut ? "soldout" : "" %>"><%= bpSoldOut ? "HẾT HÀNG" : "BEST SELLER" %></span>
                            <div class="lv-col-imgbox <%= bpHas2 ? "has-hover-img" : "" %>">
                                <img class="img-primary" src="<%= bpGal[0] %>" alt="<%= bp.getName() %>" loading="lazy" decoding="async" />
                                <% if (bpHas2) { %>
                                    <img class="img-hover" src="<%= bpGal[1] %>" alt="<%= bp.getName() %> - góc khác" loading="lazy" decoding="async" />
                                <% } %>
                                <span class="lv-col-quickbar"><%= bpSoldOut ? "Tạm hết hàng" : "Xem chi tiết" %></span>
                            </div>
                            <div class="lv-swatches">
                                <span class="lv-swatch-thumb" title="<%= bpColors[0] %>">
                                    <img src="<%= bpGal[0] %>" alt="<%= bpColors[0] %>" loading="lazy" decoding="async" />
                                </span>
                                <% if (bpColors.length > 1) { String bpCol2 = bpHas2 ? bpGal[1] : bpGal[0]; %>
                                    <span class="lv-swatch-thumb" title="<%= bpColors[1] %>">
                                        <img src="<%= bpCol2 %>" alt="<%= bpColors[1] %>" loading="lazy" decoding="async" />
                                    </span>
                                <% } %>
                            </div>
                            <h3 class="lv-col-name"><%= bp.getName() %></h3>
                            <div class="lv-col-price"><%= nf.format(bp.getPrice()) %> VND</div>
                        </a>
                    <% } %>
                </div>
                <button type="button" class="lv-car-arrow next" onclick="scrollCarousel('track-bestsell', 1)" aria-label="Tiếp">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                </button>
            </div>
        </div>
    </section>

    <!-- EDITORIAL MARQUEE DIVIDER 1 -->
    <div class="editorial-marquee" aria-hidden="true">
        <div class="editorial-marquee-track">
            <div class="editorial-marquee-group">
                <span>LENINN&reg; STUDIO</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>NEW 2026 COLLECTION</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>SLOW TIMES CAMPAIGN</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>LENINN&reg; x HELLO KITTY</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>BORN FOR THE STREETS</span><span class="editorial-marquee-dot">&#10022;</span>
            </div>
            <div class="editorial-marquee-group">
                <span>LENINN&reg; STUDIO</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>NEW 2026 COLLECTION</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>SLOW TIMES CAMPAIGN</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>LENINN&reg; x HELLO KITTY</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>BORN FOR THE STREETS</span><span class="editorial-marquee-dot">&#10022;</span>
            </div>
        </div>
    </div>

    <!-- SECTION 1.8: SLOW TIMES CAMPAIGN -->
    <section class="campaign-split" aria-label="Slow Times Campaign">
        <div class="campaign-media reveal-left">
            <img src="https://cdn.hstatic.net/themes/200001023102/1001485639/14/idx_hp1_slide_img.png?v=833" alt="SLOW TIMES CAMPAIGN" loading="lazy" decoding="async" />
        </div>
        <div class="campaign-content reveal-right">
            <h2 class="campaign-title">SLOW TIMES CAMPAIGN</h2>
            <p class="campaign-desc">
                LENINN presents The New 2026 Campaign: Slow Times<br/>
                Understated designs invite a sense of calm. Soft to the touch, made for every day.
            </p>
            <a href="ShopServlet?collection=NEW" class="campaign-btn">XEM THÊM</a>
        </div>
    </section>

    <!-- SECTION 1.9: STYLING (SHOP THE LOOK) -->
    <section class="styling-section reveal-up" id="styling" aria-label="Styling Lookbook">
        <h2 class="styling-heading">Styling</h2>
        <div class="styling-grid">
            <!-- LOOK 1 -->
            <div class="styling-card">
                <div class="styling-img-wrap">
                    <img src="https://bizweb.dktcdn.net/100/603/507/themes/1053325/assets/image_set_1.png?1795712749623" alt="LENINN Styling Look 1" loading="lazy" decoding="async" />
                </div>
                <div class="hotspot" style="top: 38%; left: 42%;">
                    <a href="ProductDetailServlet?id=48" class="hotspot-dot" aria-label="Xem Minimal Khaki Jacket"></a>
                    <a href="ProductDetailServlet?id=48" class="hotspot-popover">
                        <div class="hotspot-pop-tag">SHOP THE LOOK &bull; OUTERWEAR</div>
                        <div class="hotspot-pop-name">Minimal Khaki Jacket</div>
                        <div class="hotspot-pop-foot">
                            <span class="hotspot-pop-price">336.000 VND</span>
                            <span class="hotspot-pop-cta">Xem ngay &rarr;</span>
                        </div>
                    </a>
                </div>
                <div class="hotspot" style="top: 57%; left: 57%;">
                    <a href="ProductDetailServlet?id=47" class="hotspot-dot" aria-label="Xem Loose Khaki Short"></a>
                    <a href="ProductDetailServlet?id=47" class="hotspot-popover">
                        <div class="hotspot-pop-tag">SHOP THE LOOK &bull; BOTTOMS</div>
                        <div class="hotspot-pop-name">Loose Khaki Short</div>
                        <div class="hotspot-pop-foot">
                            <span class="hotspot-pop-price">224.000 VND</span>
                            <span class="hotspot-pop-cta">Xem ngay &rarr;</span>
                        </div>
                    </a>
                </div>
            </div>

            <!-- LOOK 2 -->
            <div class="styling-card">
                <div class="styling-img-wrap">
                    <img src="https://bizweb.dktcdn.net/100/603/507/themes/1053325/assets/image_set_2.png?1795712749623" alt="LENINN Styling Look 2" loading="lazy" decoding="async" />
                </div>
                <div class="hotspot" style="top: 34%; left: 43%;">
                    <a href="ProductDetailServlet?id=50" class="hotspot-dot" aria-label="Xem Checkered Track Jacket"></a>
                    <a href="ProductDetailServlet?id=50" class="hotspot-popover">
                        <div class="hotspot-pop-tag">SHOP THE LOOK &bull; JACKET</div>
                        <div class="hotspot-pop-name">Checkered Track Jacket</div>
                        <div class="hotspot-pop-foot">
                            <span class="hotspot-pop-price">408.000 VND</span>
                            <span class="hotspot-pop-cta">Xem ngay &rarr;</span>
                        </div>
                    </a>
                </div>
                <div class="hotspot" style="top: 57%; left: 63%;">
                    <a href="ProductDetailServlet?id=49" class="hotspot-dot" aria-label="Xem Checkered Track Pants"></a>
                    <a href="ProductDetailServlet?id=49" class="hotspot-popover">
                        <div class="hotspot-pop-tag">SHOP THE LOOK &bull; BOTTOMS</div>
                        <div class="hotspot-pop-name">Checkered Track Pants</div>
                        <div class="hotspot-pop-foot">
                            <span class="hotspot-pop-price">280.000 VND</span>
                            <span class="hotspot-pop-cta">Xem ngay &rarr;</span>
                        </div>
                    </a>
                </div>
            </div>

            <!-- LOOK 3 -->
            <div class="styling-card">
                <div class="styling-img-wrap">
                    <img src="https://bizweb.dktcdn.net/100/603/507/themes/1053325/assets/image_set_3.png?1795712749623" alt="LENINN Styling Look 3" loading="lazy" decoding="async" />
                </div>
                <div class="hotspot" style="top: 47%; left: 48%;">
                    <a href="ProductDetailServlet?id=51" class="hotspot-dot" aria-label="Xem Button Tee (Special Birthday Drop)"></a>
                    <a href="ProductDetailServlet?id=51" class="hotspot-popover">
                        <div class="hotspot-pop-tag">SHOP THE LOOK &bull; TEE</div>
                        <div class="hotspot-pop-name">Button Tee (Special Birthday Drop)</div>
                        <div class="hotspot-pop-foot">
                            <span class="hotspot-pop-price">201.750 VND</span>
                            <span class="hotspot-pop-cta">Xem ngay &rarr;</span>
                        </div>
                    </a>
                </div>
            </div>

            <!-- LOOK 4 -->
            <div class="styling-card">
                <div class="styling-img-wrap">
                    <img src="https://bizweb.dktcdn.net/100/603/507/themes/1053325/assets/image_set_4.png?1795712749623" alt="LENINN Styling Look 4" loading="lazy" decoding="async" />
                </div>
                <div class="hotspot" style="top: 34%; left: 53%;">
                    <a href="ProductDetailServlet?id=53" class="hotspot-dot" aria-label="Xem Stand Collar Shirt"></a>
                    <a href="ProductDetailServlet?id=53" class="hotspot-popover">
                        <div class="hotspot-pop-tag">SHOP THE LOOK &bull; SHIRT</div>
                        <div class="hotspot-pop-name">Stand Collar Shirt</div>
                        <div class="hotspot-pop-foot">
                            <span class="hotspot-pop-price">280.000 VND</span>
                            <span class="hotspot-pop-cta">Xem ngay &rarr;</span>
                        </div>
                    </a>
                </div>
                <div class="hotspot" style="top: 57%; left: 41%;">
                    <a href="ProductDetailServlet?id=52" class="hotspot-dot" aria-label="Xem Curvy Pants"></a>
                    <a href="ProductDetailServlet?id=52" class="hotspot-popover">
                        <div class="hotspot-pop-tag">SHOP THE LOOK &bull; BOTTOMS</div>
                        <div class="hotspot-pop-name">Curvy Pants</div>
                        <div class="hotspot-pop-foot">
                            <span class="hotspot-pop-price">280.000 VND</span>
                            <span class="hotspot-pop-cta">Xem ngay &rarr;</span>
                        </div>
                    </a>
                </div>
            </div>
        </div>
    </section>

    <!-- EDITORIAL MARQUEE DIVIDER 2 -->
    <div class="editorial-marquee light" aria-hidden="true">
        <div class="editorial-marquee-track">
            <div class="editorial-marquee-group">
                <span>LIMITED COLLABORATION</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>LENINN&reg; x HELLO KITTY</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>FANTASY COLLECTION</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>SHOP THE DROP NOW</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>LENINN&reg; STUDIO VIETNAM</span><span class="editorial-marquee-dot">&#10022;</span>
            </div>
            <div class="editorial-marquee-group">
                <span>LIMITED COLLABORATION</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>LENINN&reg; x HELLO KITTY</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>FANTASY COLLECTION</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>SHOP THE DROP NOW</span><span class="editorial-marquee-dot">&#10022;</span>
                <span>LENINN&reg; STUDIO VIETNAM</span><span class="editorial-marquee-dot">&#10022;</span>
            </div>
        </div>
    </div>

    <!-- SECTION 2: FULL-WIDTH EDITORIAL BANNER -->
    <section class="mid-banner-section reveal-zoom" style="width:100%; background:#ffffff;">
        <a href="ShopServlet?collection=Hello+Kitty" style="display:block; width:100%;">
            <img src="https://cdn.hstatic.net/themes/200001202565/1001507718/14/lv_img_1.png?v=6161"
                 alt="LENINN Campaign Banner" loading="lazy" decoding="async"
                 style="width:100%; height:auto; display:block;" />
        </a>
    </section>

    <!-- SECTION 3: LENINN x HELLO KITTY COLLECTION CAROUSEL -->
    <section class="lv-col-section reveal-up" id="kitty-collection">
        <div class="lv-col-tabs">
            <span class="lv-col-tab active" style="cursor:default;">LENINN&reg; x HELLO KITTY</span>
        </div>

        <div class="lv-carousel-wrap">
            <!-- PANEL: LENINN x HELLO KITTY -->
            <div id="col-panel-collab" class="lv-carousel-panel active">
                <button type="button" class="lv-car-arrow prev" onclick="scrollCarousel('track-collab', -1)" aria-label="Trước">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
                </button>
                <div id="track-collab" class="lv-carousel-track">
                    <% for (Product cp : collabProducts) { String[] cpColors = cp.getColorList(); String[] cpGal = cp.getGalleryImages(); boolean cpHas2 = cpGal.length > 1; boolean cpSoldOut = cp.getStock() <= 0; %>
                        <a href="ProductDetailServlet?id=<%= cp.getId() %>" class="lv-col-card <%= cpSoldOut ? "is-soldout" : "" %>">
                            <span class="lv-card-badge <%= cpSoldOut ? "soldout" : "" %>"><%= cpSoldOut ? "HẾT HÀNG" : "LIMITED" %></span>
                            <div class="lv-col-imgbox <%= cpHas2 ? "has-hover-img" : "" %>">
                                <img class="img-primary" src="<%= cpGal[0] %>" alt="<%= cp.getName() %>" loading="lazy" decoding="async" />
                                <% if (cpHas2) { %>
                                    <img class="img-hover" src="<%= cpGal[1] %>" alt="<%= cp.getName() %> - góc khác" loading="lazy" decoding="async" />
                                <% } %>
                                <span class="lv-col-quickbar"><%= cpSoldOut ? "Tạm hết hàng" : "Xem chi tiết" %></span>
                            </div>
                            <div class="lv-swatches">
                                <span class="lv-swatch-thumb" title="<%= cpColors[0] %>">
                                    <img src="<%= cp.getImage() %>" alt="<%= cpColors[0] %>" loading="lazy" decoding="async" />
                                </span>
                                <% if (cpColors.length > 1) { %>
                                    <span class="lv-swatch-thumb" style="filter:grayscale(1) brightness(1.25);" title="<%= cpColors[1] %>">
                                        <img src="<%= cp.getImage() %>" alt="<%= cpColors[1] %>" loading="lazy" decoding="async" />
                                    </span>
                                <% } %>
                            </div>
                            <h3 class="lv-col-name"><%= cp.getName() %></h3>
                            <div class="lv-col-price"><%= nf.format(cp.getPrice()) %> VND</div>
                        </a>
                    <% } %>
                </div>
                <button type="button" class="lv-car-arrow next" onclick="scrollCarousel('track-collab', 1)" aria-label="Tiếp">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                </button>
            </div>
        </div>
    </section>

    <!-- SECTION 4.5: LENINN FEEDBACK -->
    <section class="feedback-section reveal-up" id="feedback" aria-label="LENINN Feedback">
        <div class="feedback-head">
            <h2 class="feedback-title">LENINN&reg; FEEDBACK</h2>
            <div class="feedback-line"></div>
        </div>
        <div class="feedback-grid">
            <div class="feedback-left">
                <a href="ShopServlet" class="feedback-tile">
                    <img src="https://cdn.hstatic.net/themes/200001108416/1001438792/14/imgaView1.jpg?v=94" alt="LENINN Feedback 1" loading="lazy" />
                </a>
                <a href="ShopServlet" class="feedback-tile">
                    <img src="https://cdn.hstatic.net/themes/200001108416/1001438792/14/imgaView2.jpg?v=94" alt="LENINN Feedback 2" loading="lazy" />
                </a>
            </div>
            <div class="feedback-right">
                <a href="ShopServlet" class="feedback-tile">
                    <img src="https://cdn.hstatic.net/themes/200001108416/1001438792/14/imgaView3.jpg?v=94" alt="LENINN Feedback 3" loading="lazy" />
                </a>
                <div class="feedback-right-bottom">
                    <a href="ShopServlet" class="feedback-tile">
                        <img src="https://cdn.hstatic.net/themes/200001108416/1001438792/14/imgaView4.jpg?v=94" alt="LENINN Feedback 4" loading="lazy" />
                    </a>
                    <a href="ShopServlet" class="feedback-tile">
                        <img src="https://cdn.hstatic.net/themes/200001108416/1001438792/14/imgaView5.jpg?v=94" alt="LENINN Feedback 5" loading="lazy" />
                    </a>
                </div>
            </div>
        </div>
    </section>

    <!-- SECTION 5: BRAND STORY -->
    <section id="story" class="story-split">
        <img class="reveal-left" src="https://cdn.hstatic.net/themes/200001023102/1001485639/14/idx_iwc_img.png?v=833" alt="LENINN Studio Editorial" loading="lazy" decoding="async" />
        <div class="story-body reveal-right">
            <div class="story-kicker">ABOUT LENINN&reg; STUDIO</div>
            <h2>BORN FOR THE STREETS.</h2>
            <p>
                LENINN&reg; Studio ra đời với triết lý đơn giản: thời trang đường phố không cần phô trương để nổi bật. Chúng tôi tập trung tuyệt đối vào phom dáng Boxy Oversized chuẩn xác, vải Cotton 280GSM–420GSM định lượng cao và từng đường chỉ hoàn thiện tỉ mỉ để bạn luôn tự tin trong mọi khoảnh khắc.
            </p>
            <a href="ShopServlet" class="btn-black-solid">Khám Phá Tất Cả Sản Phẩm</a>
        </div>
    </section>

    <jsp:include page="footer.jsp" />

    <!-- FLOATING 3-STAR BRAND SUPPORT BUTTON -->
    <div id="lvFloatPopup" class="lv-float-popup">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
            <strong style="font-size:13px; letter-spacing:1px; text-transform:uppercase;">LENINN&reg; Customer Care</strong>
            <button type="button" onclick="document.getElementById('lvFloatPopup').classList.remove('open')" style="background:none; border:none; cursor:pointer; font-size:15px;">&#10005;</button>
        </div>
        <p style="font-size:12.5px; color:#52525b; line-height:1.6; margin:0 0 12px;">Cần tư vấn chọn size hoặc kiểm tra đơn hàng? Dùng mã <strong>NOIR10</strong> để giảm ngay 10%!</p>
        <div style="display:flex; flex-direction:column; gap:8px;">
            <a href="OrderServlet" style="display:block; text-align:center; padding:9px; background:#0a0a0a; color:#ffffff; text-decoration:none; font-size:11.5px; font-weight:700; letter-spacing:1px; text-transform:uppercase;">Tra Cứu Đơn Hàng</a>
            <a href="cart.jsp" style="display:block; text-align:center; padding:9px; border:1px solid #0a0a0a; color:#0a0a0a; text-decoration:none; font-size:11.5px; font-weight:700; letter-spacing:1px; text-transform:uppercase;">Xem Giỏ Hàng &amp; Voucher</a>
        </div>
    </div>

    <button type="button" class="lv-float-btn" onclick="document.getElementById('lvFloatPopup').classList.toggle('open')" title="Hỗ trợ khách hàng LENINN®" aria-label="Hỗ trợ LENINN" style="color:#000000;">
        <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"></path>
        </svg>
    </button>

    <script>
        function switchColTab(panelKey, btn) {
            var scope = (btn && btn.closest(".lv-col-section")) || document;
            var tabs = scope.querySelectorAll(".lv-col-tab");
            for (var i = 0; i < tabs.length; i++) tabs[i].classList.remove("active");
            btn.classList.add("active");

            var panels = scope.querySelectorAll(".lv-carousel-panel");
            for (var j = 0; j < panels.length; j++) panels[j].classList.remove("active");
            var target = document.getElementById("col-panel-" + panelKey);
            if (target) target.classList.add("active");
        }

        function scrollCarousel(trackId, dir) {
            var track = document.getElementById(trackId);
            if (!track) return;
            var step = Math.max(track.clientWidth * 0.5, 320);
            track.scrollBy({ left: dir * step, behavior: "smooth" });
        }

        function toggleHotspot(btn) {
            var hs = btn.closest(".hotspot");
            var wasActive = hs.classList.contains("active");
            var all = document.querySelectorAll(".hotspot.active");
            for (var i = 0; i < all.length; i++) all[i].classList.remove("active");
            if (!wasActive) hs.classList.add("active");
        }
        document.addEventListener("click", function(e) {
            if (!e.target.closest(".hotspot")) {
                var all = document.querySelectorAll(".hotspot.active");
                for (var i = 0; i < all.length; i++) all[i].classList.remove("active");
            }
        });
        function toggleWishlist(btn, productId) {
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

        function copyVoucher(code, btn) {
            if (navigator.clipboard) {
                navigator.clipboard.writeText(code);
            }
            var old = btn.innerText;
            btn.innerText = "ĐÃ CHÉP ✓";
            setTimeout(function() { btn.innerText = old; }, 1800);
        }

        function toggleHeroMute() {
            var v = document.getElementById("heroVideo");
            var icon = document.getElementById("muteIcon");
            v.muted = !v.muted;
            if (v.muted) {
                icon.innerHTML = '<polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"></polygon><line x1="23" y1="9" x2="17" y2="15"></line><line x1="17" y1="9" x2="23" y2="15"></line>';
            } else {
                icon.innerHTML = '<polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"></polygon><path d="M15.54 8.46a5 5 0 0 1 0 7.07"></path><path d="M19.07 4.93a10 10 0 0 1 0 14.14"></path>';
            }
        }

        function toggleHeroPlay() {
            var v = document.getElementById("heroVideo");
            var icon = document.getElementById("playIcon");
            if (v.paused) {
                v.play();
                icon.innerHTML = '<rect x="6" y="4" width="4" height="16"></rect><rect x="14" y="4" width="4" height="16"></rect>';
            } else {
                v.pause();
                icon.innerHTML = '<polygon points="5 3 19 12 5 21 5 3"></polygon>';
            }
        }

        /* SCROLL REVEAL & PROGRESS BAR */
        (function() {
            var bar = document.getElementById("scrollProgress");
            var ticking = false;
            window.addEventListener("scroll", function() {
                if (!ticking && bar) {
                    window.requestAnimationFrame(function() {
                        var h = document.documentElement.scrollHeight - window.innerHeight;
                        var pct = h > 0 ? Math.min(100, Math.max(0, (window.scrollY / h) * 100)) : 0;
                        bar.style.width = pct + "%";
                        ticking = false;
                    });
                    ticking = true;
                }
            }, { passive: true });

            var staggerCards = document.querySelectorAll(".styling-card, .feedback-tile");
            for (var s = 0; s < staggerCards.length; s++) {
                staggerCards[s].classList.add("reveal-up");
                staggerCards[s].style.transitionDelay = ((s % 5) * 85) + "ms";
            }

            var targets = document.querySelectorAll(".reveal-up, .reveal-left, .reveal-right, .reveal-zoom");
            if ("IntersectionObserver" in window) {
                var io = new IntersectionObserver(function(entries) {
                    for (var i = 0; i < entries.length; i++) {
                        if (entries[i].isIntersecting) {
                            entries[i].target.classList.add("in-view");
                            io.unobserve(entries[i].target);
                        }
                    }
                }, { threshold: 0.08, rootMargin: "0px 0px -40px 0px" });
                for (var k = 0; k < targets.length; k++) io.observe(targets[k]);
            } else {
                for (var m = 0; m < targets.length; m++) targets[m].classList.add("in-view");
            }
        })();
    </script>
</body>
</html>
