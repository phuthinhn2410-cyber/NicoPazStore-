<%@page import="java.text.NumberFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Locale"%>
<%@page import="java.util.List"%>
<%@page import="model.bean.Product"%>
<%@page import="model.bean.Review"%>
<%@page import="model.bean.User"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%!
    private int resolveColorGalleryIndex(String colorName, String[] gallery, int fallbackIdx) {
        if (gallery == null || gallery.length == 0) return 0;
        String c = (colorName != null) ? colorName.toLowerCase().trim() : "";
        String[] keys;
        if (c.contains("đen") || c.contains("black")) keys = new String[]{"black", "den", "de-n"};
        else if (c.contains("nâu") || c.contains("brown")) keys = new String[]{"na-u", "nau", "brown"};
        else if (c.contains("xám") || c.contains("grey") || c.contains("gray")) keys = new String[]{"xa-m", "xam", "grey", "gray"};
        else if (c.contains("trắng") || c.contains("white")) keys = new String[]{"tra-ng", "trang", "white"};
        else if (c.contains("xanh")) keys = new String[]{"blue", "xanh"};
        else keys = new String[0];
        for (int g = 0; g < gallery.length; g++) {
            String urlLow = gallery[g].toLowerCase();
            for (String k : keys) {
                if (urlLow.contains(k)) return g;
            }
        }
        return Math.min(fallbackIdx, gallery.length - 1);
    }
%>
<%
    Product product = (Product) request.getAttribute("product");
    if (product == null) {
        response.sendRedirect("HomeServlet");
        return;
    }
    List<Review> reviews = (List<Review>) request.getAttribute("reviews");
    Double avgRatingObj = (Double) request.getAttribute("avgRating");
    double avgRating = (avgRatingObj != null) ? avgRatingObj : 0.0;
    List<Product> related = (List<Product>) request.getAttribute("relatedProducts");
    List<Product> kittyProducts = (List<Product>) request.getAttribute("kittyProducts");
    List<Product> newArrivalProducts = (List<Product>) request.getAttribute("newArrivalProducts");
    Boolean wishObj = (Boolean) request.getAttribute("wishlisted");
    boolean wishlisted = (wishObj != null && wishObj);
    User currentUser = (User) session.getAttribute("currentUser");
    NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");
    String[] sizeList = product.getSizeList();
    String[] colorList = product.getColorList();
    int discPct = product.getDiscountPercent();
    String descText = (product.getDescription() != null) ? product.getDescription() : "";
    String nameLower = (product.getName() != null) ? product.getName().toLowerCase() : "";
    String catName = (product.getCategory() != null) ? product.getCategory() : "";
    boolean isBottoms = "Quần".equalsIgnoreCase(catName) || "Jeans".equalsIgnoreCase(catName);
    boolean isShorts = isBottoms && (nameLower.contains("short") || nameLower.contains("jort"));
    boolean isLongPants = isBottoms && !isShorts;
    boolean isAccessory = "Phụ Kiện".equalsIgnoreCase(catName) || nameLower.contains("case") || nameLower.contains("cap") || nameLower.contains("bucket");
    String sizeGuideImgUrl = isShorts
            ? "https://cdn.hstatic.net/files/200001202565/file/classic_cropped_fit_shorts__1_.jpg"
            : (isLongPants
                ? "https://cdn.hstatic.net/files/200001202565/file/loose_fit_jeans_01__1_.jpg"
                : "https://cdn.hstatic.net/files/200001202565/file/semi-oversized_hoodie_zip__3_.jpg");
    String seoDescSafe = descText.replace("\"", "'").replace("\r", " ").replace("\n", " ").trim();
    String seoNameSafe = product.getName().replace("\"", "'").trim();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= product.getName() %> — LENINN&reg; STUDIO</title>
    <meta name="description" content="<%= seoNameSafe %> - <%= nf.format(product.getPrice()) %> VND. <%= seoDescSafe %>">
    <meta name="robots" content="index, follow">
    <meta property="og:site_name" content="LENINN STUDIO">
    <meta property="og:title" content="<%= seoNameSafe %> — LENINN® STUDIO">
    <meta property="og:description" content="<%= seoDescSafe %>">
    <meta property="og:type" content="product">
    <meta property="og:image" content="<%= product.getImage() %>">
    <script type="application/ld+json">
    {
      "@context": "https://schema.org/",
      "@type": "Product",
      "name": "<%= seoNameSafe %>",
      "image": "<%= product.getImage() %>",
      "description": "<%= seoDescSafe %>",
      "brand": { "@type": "Brand", "name": "LENINN" },
      "offers": {
        "@type": "Offer",
        "priceCurrency": "VND",
        "price": "<%= (long) product.getPrice() %>",
        "availability": "https://schema.org/<%= product.getStock() > 0 ? "InStock" : "OutOfStock" %>"
      }
    }
    </script>
    <style>
        .pd-wrap {
            max-width: 1320px;
            margin: 0 auto;
            padding: 28px 36px 72px;
        }
        .breadcrumb {
            font-size: 14px;
            color: #71717a;
            margin-bottom: 24px;
            display: flex;
            align-items: center;
            gap: 9px;
            flex-wrap: wrap;
        }
        .breadcrumb a { color: #52525b; text-decoration: none; font-weight: 500; }
        .breadcrumb a:hover { color: #0a0a0a; }

        .pd-grid {
            display: grid;
            grid-template-columns: 1.08fr 0.92fr;
            gap: 56px;
            align-items: start;
        }
        .pd-gallery-wrap {
            display: flex;
            flex-direction: column;
            gap: 12px;
        }
        .pd-gallery {
            position: relative;
            background: #ffffff;
            border: 1px solid #f0f0f0;
            aspect-ratio: 4 / 5;
            overflow: hidden;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .pd-gallery img {
            width: 100%;
            height: 100%;
            object-fit: contain;
            display: block;
            transition: opacity 0.22s ease, transform 0.28s ease;
        }
        .pd-gallery img.is-switching {
            opacity: 0.25;
            transform: scale(0.985);
        }
        .pd-gal-arrow {
            position: absolute;
            top: 50%;
            transform: translateY(-50%);
            width: 40px;
            height: 40px;
            border-radius: 50%;
            background: rgba(255, 255, 255, 0.92);
            border: 1px solid #e4e4e7;
            color: #111111;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            z-index: 4;
            box-shadow: 0 4px 14px rgba(0, 0, 0, 0.08);
            transition: all 0.18s ease;
        }
        .pd-gal-arrow:hover {
            background: #111111;
            border-color: #111111;
            color: #ffffff;
        }
        .pd-gal-arrow.prev { left: 14px; }
        .pd-gal-arrow.next { right: 14px; }
        .pd-gal-counter {
            position: absolute;
            right: 14px;
            bottom: 14px;
            background: rgba(17, 17, 17, 0.72);
            color: #ffffff;
            font-size: 11px;
            font-weight: 600;
            letter-spacing: 0.8px;
            padding: 4px 10px;
            border-radius: 999px;
            z-index: 4;
            pointer-events: none;
        }
        .pd-thumbs {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }
        .pd-thumb-btn {
            width: 78px;
            height: 92px;
            padding: 3px;
            background: #ffffff;
            border: 1.5px solid #e4e4e7;
            cursor: pointer;
            overflow: hidden;
            transition: border-color 0.16s ease;
        }
        .pd-thumb-btn:hover, .pd-thumb-btn.active {
            border-color: #0a0a0a;
        }
        .pd-thumb-btn img {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
        }

        /* RIGHT INFO COLUMN (LEVENTS MINIMALIST STYLE) */
        .pd-head-row {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 14px;
            margin-bottom: 10px;
        }
        .pd-badge-row {
            display: flex;
            gap: 8px;
            margin-bottom: 10px;
        }
        .pd-badge {
            padding: 3px 9px;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.3px;
            text-transform: uppercase;
            background: #0a0a0a;
            color: #ffffff;
        }
        .pd-badge.sale { background: #dc2626; }
        .pd-title {
            font-size: 23px;
            font-weight: 700;
            line-height: 1.35;
            margin: 0;
            color: #111111;
        }
        .btn-wish-icon {
            width: 38px;
            height: 38px;
            flex-shrink: 0;
            border: 1px solid #e4e4e7;
            background: #ffffff;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            color: #111111;
            transition: all 0.18s ease;
        }
        .btn-wish-icon:hover { border-color: #111111; }
        .btn-wish-icon.liked { border-color: #dc2626; color: #dc2626; }
        .btn-wish-icon.liked svg { fill: #dc2626; stroke: #dc2626; }

        .pd-price-row {
            display: flex;
            align-items: baseline;
            gap: 12px;
            margin-bottom: 22px;
            padding-bottom: 18px;
            border-bottom: 1px solid #f0f0f0;
        }
        .pd-price { font-size: 20px; font-weight: 700; color: #111111; }
        .pd-orig { font-size: 14px; color: #a1a1aa; text-decoration: line-through; }
        .pd-stock-pill {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 4px 10px;
            font-size: 11.5px;
            font-weight: 700;
            letter-spacing: 0.4px;
        }
        .pd-stock-pill.in-stock { background: #ecfdf5; color: #065f46; }
        .pd-stock-pill.low-stock { background: #fef3c7; color: #92400e; }
        .pd-stock-pill.out-stock { background: #fee2e2; color: #991b1b; }
        .btn-disabled-out {
            width: 100%;
            height: 48px;
            background: #e4e4e7;
            color: #71717a;
            border: 1px solid #d4d4d8;
            font-size: 13px;
            font-weight: 800;
            letter-spacing: 1px;
            text-transform: uppercase;
            cursor: not-allowed;
        }
        .pd-rating-inline {
            margin-left: auto;
            display: flex;
            align-items: center;
            gap: 6px;
            font-size: 12.5px;
            color: #71717a;
            text-decoration: none;
        }
        .stars { color: #f59e0b; letter-spacing: 1px; font-size: 13px; }

        /* OPTION BLOCKS */
        .opt-block { margin-bottom: 22px; }
        .opt-head {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 12px;
        }
        .opt-label {
            font-size: 14px;
            font-weight: 500;
            color: #111111;
        }
        .size-guide-btn {
            background: none;
            border: none;
            color: #111111;
            font-size: 14px;
            font-weight: 700;
            cursor: pointer;
            font-family: inherit;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 0;
        }
        .size-guide-btn:hover { opacity: 0.7; }

        .opt-pills {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }
        .opt-radio { display: none; }
        .opt-pill {
            min-width: 82px;
            height: 44px;
            padding: 0 16px;
            border: 1px solid #e4e4e7;
            background: #ffffff;
            color: #111111;
            font-size: 13.5px;
            font-weight: 400;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: border-color 0.16s ease, color 0.16s ease;
            user-select: none;
            box-sizing: border-box;
        }
        .opt-pill:hover { border-color: #71717a; }
        .opt-radio:checked + .opt-pill {
            border: 1.5px solid #0a0a0a;
            background: #ffffff;
            color: #0a0a0a;
            font-weight: 600;
        }
        .opt-pill.color-pill {
            gap: 8px;
            padding: 0 14px 0 8px;
        }
        .opt-pill-thumb {
            width: 26px;
            height: 26px;
            object-fit: cover;
            border: 1px solid #ececec;
            background: #ffffff;
            display: block;
            flex-shrink: 0;
        }

        /* QUANTITY ROW (MINIMALIST) */
        .qty-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 12px 0 22px;
        }
        .qty-stepper {
            display: inline-flex;
            align-items: center;
            gap: 18px;
        }
        .qty-stepper button {
            width: 30px;
            height: 30px;
            background: transparent;
            border: none;
            font-size: 18px;
            font-weight: 400;
            color: #111111;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
        }
        .qty-stepper button:hover { opacity: 0.6; }
        .qty-stepper input {
            width: 36px;
            height: 30px;
            border: none;
            background: transparent;
            text-align: center;
            font-family: inherit;
            font-size: 15px;
            font-weight: 500;
            color: #111111;
            outline: none;
            -moz-appearance: textfield;
        }
        .qty-stepper input::-webkit-outer-spin-button,
        .qty-stepper input::-webkit-inner-spin-button {
            -webkit-appearance: none;
            margin: 0;
        }

        /* FULL-WIDTH STACKED CTA BUTTONS */
        .pd-cta-stack {
            display: flex;
            flex-direction: column;
            gap: 10px;
            margin-bottom: 28px;
        }
        .btn-add-cart {
            width: 100%;
            height: 50px;
            background: #f4f4f5;
            color: #111111;
            border: none;
            font-family: inherit;
            font-size: 14.5px;
            font-weight: 500;
            cursor: pointer;
            transition: background 0.18s ease;
        }
        .btn-add-cart:hover { background: #e4e4e7; }
        .btn-buy-now {
            width: 100%;
            height: 50px;
            background: #000000;
            color: #ffffff;
            border: none;
            font-family: inherit;
            font-size: 14.5px;
            font-weight: 500;
            cursor: pointer;
            transition: background 0.18s ease;
        }
        .btn-buy-now:hover { background: #27272a; }

        /* 3 INFO & POLICY ROWS */
        .pd-info-list {
            display: flex;
            flex-direction: column;
            border-top: 1px solid #f0f0f0;
        }
        .pd-info-row {
            width: 100%;
            background: #ffffff;
            border: none;
            border-bottom: 1px solid #f0f0f0;
            padding: 16px 2px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            text-align: left;
            cursor: pointer;
            font-family: inherit;
            transition: opacity 0.15s ease;
        }
        .pd-info-row:hover { opacity: 0.72; }
        .pd-info-row-text {
            min-width: 0;
            flex: 1;
        }
        .pd-info-row-title {
            font-size: 14.5px;
            font-weight: 700;
            color: #111111;
            margin-bottom: 5px;
        }
        .pd-info-row-preview {
            font-size: 13px;
            line-height: 1.55;
            color: #9ca3af;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
        }
        .pd-info-chevron {
            flex-shrink: 0;
            color: #111111;
        }

        /* SLIDE-OVER RIGHT DRAWER (THÔNG TIN SẢN PHẨM / BẢNG SIZE / CHÍNH SÁCH) */
        .pd-drawer-overlay {
            position: fixed;
            inset: 0;
            background: rgba(0, 0, 0, 0.42);
            z-index: 3000;
            opacity: 0;
            visibility: hidden;
            transition: opacity 0.25s ease, visibility 0.25s ease;
        }
        .pd-drawer-overlay.open {
            opacity: 1;
            visibility: visible;
        }
        .pd-drawer {
            position: fixed;
            top: 0;
            right: 0;
            width: 520px;
            max-width: 96vw;
            height: 100vh;
            background: #ffffff;
            z-index: 3001;
            display: flex;
            flex-direction: column;
            transform: translateX(100%);
            transition: transform 0.28s cubic-bezier(0.22, 1, 0.36, 1);
            box-shadow: -12px 0 36px rgba(0, 0, 0, 0.14);
        }
        .pd-drawer.open { transform: translateX(0); }
        .pd-drawer-head {
            display: flex;
            align-items: center;
            justify-content: center;
            position: relative;
            padding: 18px 20px;
            border-bottom: 1px solid #f0f0f0;
            flex-shrink: 0;
        }
        .pd-drawer-back {
            position: absolute;
            left: 16px;
            top: 50%;
            transform: translateY(-50%);
            width: 34px;
            height: 34px;
            border: none;
            background: transparent;
            cursor: pointer;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #111111;
        }
        .pd-drawer-title {
            font-size: 16px;
            font-weight: 500;
            color: #111111;
            margin: 0;
        }
        .pd-drawer-body {
            flex: 1;
            overflow-y: auto;
            padding: 22px 26px 40px;
        }
        .pd-drawer-panel { display: none; }
        .pd-drawer-panel.active { display: block; }
        .sg-guide-img {
            width: 100%;
            height: auto;
            display: block;
            margin-bottom: 18px;
        }
        .sg-link-center {
            text-align: center;
            margin: 8px 0 22px;
        }
        .sg-link-center a {
            color: #111111;
            font-size: 14px;
            text-decoration: underline;
            text-underline-offset: 4px;
        }
        .sg-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 14px;
            font-size: 13px;
        }
        .sg-table th, .sg-table td {
            padding: 10px 8px;
            border-bottom: 1px solid #e4e4e7;
            text-align: center;
        }
        .sg-table th {
            background: #fafafa;
            color: #111111;
            font-weight: 700;
        }
        .policy-block {
            font-size: 14px;
            line-height: 1.75;
            color: #3f3f46;
        }
        .policy-block h4 {
            font-size: 14px;
            font-weight: 700;
            color: #111111;
            margin: 18px 0 6px;
        }
        .policy-block h4:first-child { margin-top: 0; }
        .policy-block ul {
            margin: 6px 0 14px;
            padding-left: 18px;
        }
        .policy-block li { margin-bottom: 6px; }

        /* REVIEWS SECTION */
        .reviews-section {
            margin-top: 64px;
            padding-top: 48px;
            border-top: 1px solid #e4e4e7;
            display: grid;
            grid-template-columns: 1fr 1.3fr;
            gap: 48px;
        }
        .rev-heading {
            font-size: 18px;
            font-weight: 700;
            letter-spacing: 0.8px;
            text-transform: uppercase;
            margin: 0 0 14px;
        }
        .rev-form {
            background: #fafafa;
            border: 1px solid #e4e4e7;
            padding: 24px;
        }
        .star-picker {
            display: flex;
            flex-direction: row-reverse;
            justify-content: flex-end;
            gap: 6px;
            margin-bottom: 14px;
        }
        .star-picker input { display: none; }
        .star-picker label {
            font-size: 26px;
            color: #d4d4d8;
            cursor: pointer;
            transition: color 0.15s;
        }
        .star-picker input:checked ~ label,
        .star-picker label:hover,
        .star-picker label:hover ~ label { color: #f59e0b; }
        .rev-form textarea {
            width: 100%;
            padding: 12px;
            border: 1px solid #d4d4d8;
            font-family: inherit;
            font-size: 14px;
            resize: vertical;
            margin-bottom: 14px;
            outline: none;
            box-sizing: border-box;
        }
        .rev-form textarea:focus { border-color: #0a0a0a; }
        .rev-card {
            padding: 18px 0;
            border-bottom: 1px solid #f4f4f5;
        }
        .rev-meta {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 6px;
        }
        .rev-author { font-size: 14px; font-weight: 700; }
        .rev-date { font-size: 12px; color: #a1a1aa; }
        .rev-comment { font-size: 14px; color: #3f3f46; line-height: 1.65; margin: 6px 0 0; }

        /* RECOMMENDATION CAROUSELS (LEVENTS STYLE: LENINN x HELLO KITTY + NEW ARRIVAL) */
        .pd-rec-section {
            margin-top: 64px;
            padding-top: 12px;
        }
        .pd-rec-heading {
            text-align: center;
            font-size: 20px;
            font-weight: 500;
            letter-spacing: 1.6px;
            text-transform: uppercase;
            color: #111111;
            margin: 0 0 26px;
        }
        .pd-rec-wrap {
            position: relative;
            border-top: 1px solid #f0f0f0;
            border-bottom: 1px solid #f0f0f0;
        }
        .pd-rec-track {
            display: flex;
            overflow-x: auto;
            scroll-behavior: smooth;
            scrollbar-width: none;
        }
        .pd-rec-track::-webkit-scrollbar { display: none; }
        .pd-rec-card {
            position: relative;
            flex: 0 0 25%;
            min-width: 25%;
            border-right: 1px solid #f0f0f0;
            background: #ffffff;
            display: flex;
            flex-direction: column;
            padding: 24px 20px 26px;
            text-decoration: none;
            color: #111111;
            box-sizing: border-box;
            transition: box-shadow 0.24s ease;
        }
        .pd-rec-card:last-child { border-right: none; }
        .pd-rec-card:hover {
            box-shadow: 0 10px 28px rgba(0, 0, 0, 0.065);
            z-index: 2;
        }
        .pd-rec-card:hover .pd-rec-name { text-decoration: underline; }
        .pd-rec-badge {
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
        .pd-rec-imgbox {
            position: relative;
            width: 100%;
            aspect-ratio: 1 / 1.08;
            background: #ffffff;
            overflow: hidden;
            margin-bottom: 20px;
        }
        .pd-rec-imgbox img {
            width: 100%;
            height: 100%;
            object-fit: contain;
            display: block;
            transition: opacity 0.36s ease, transform 0.55s cubic-bezier(0.16, 1, 0.3, 1);
        }
        .pd-rec-imgbox img.img-hover {
            position: absolute;
            inset: 0;
            opacity: 0;
            transform: scale(1.04);
            background: #ffffff;
        }
        .pd-rec-card:hover .pd-rec-imgbox.has-hover-img img.img-primary { opacity: 0; transform: scale(1.03); }
        .pd-rec-card:hover .pd-rec-imgbox.has-hover-img img.img-hover { opacity: 1; transform: scale(1.0); }
        .pd-rec-card:hover .pd-rec-imgbox:not(.has-hover-img) img.img-primary { transform: scale(1.06); }
        .pd-rec-swatch {
            width: 26px;
            height: 26px;
            border: 1px solid #e4e4e7;
            padding: 2px;
            background: #ffffff;
            margin-bottom: 12px;
            overflow: hidden;
        }
        .pd-rec-swatch img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .pd-rec-name {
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
        .pd-rec-price {
            font-size: 13px;
            font-weight: 500;
            color: #111111;
        }
        .pd-rec-arrow {
            position: absolute;
            top: 44%;
            transform: translateY(-50%);
            width: 38px;
            height: 38px;
            background: rgba(255, 255, 255, 0.92);
            border: 1px solid #f0f0f0;
            color: #111111;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            z-index: 5;
        }
        .pd-rec-arrow:hover { background: #ffffff; opacity: 0.72; }
        .pd-rec-arrow.prev { left: 6px; }
        .pd-rec-arrow.next { right: 6px; }

        @media (max-width: 960px) {
            .pd-wrap { padding: 20px 18px 56px; }
            .pd-grid, .reviews-section { grid-template-columns: 1fr; gap: 30px; }
            .pd-rec-card { flex: 0 0 50%; min-width: 50%; }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <div class="pd-wrap">
        <nav class="breadcrumb">
            <a href="HomeServlet">Trang chủ</a><span>/</span>
            <a href="ShopServlet?collection=<%= java.net.URLEncoder.encode(product.getCategory(), "UTF-8") %>"><%= product.getCategory() %></a><span>/</span>
            <span><%= product.getName() %></span>
        </nav>

        <div class="pd-grid">
            <!-- LEFT: GALLERY -->
            <% String[] gallery = product.getGalleryImages(); %>
            <div class="pd-gallery-wrap">
                <div class="pd-gallery">
                    <img id="mainProdImg" src="<%= gallery.length > 0 ? gallery[0] : product.getImage() %>" alt="<%= product.getName() %>" />
                    <% if (gallery.length > 1) { %>
                        <button type="button" class="pd-gal-arrow prev" onclick="stepGallery(-1)" aria-label="Ảnh trước">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
                        </button>
                        <button type="button" class="pd-gal-arrow next" onclick="stepGallery(1)" aria-label="Ảnh tiếp">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                        </button>
                        <span id="pdGalCounter" class="pd-gal-counter">1 / <%= gallery.length %></span>
                    <% } %>
                </div>
                <% if (gallery.length > 1) { %>
                    <div class="pd-thumbs">
                        <% for (int g = 0; g < gallery.length; g++) { %>
                            <button type="button" class="pd-thumb-btn <%= g == 0 ? "active" : "" %>"
                                    data-img="<%= gallery[g] %>"
                                    onclick="changeMainImgByIndex(<%= g %>)">
                                <img src="<%= gallery[g] %>" alt="Ảnh <%= g + 1 %>" />
                            </button>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <!-- RIGHT: LEVENTS-STYLE PRODUCT PANEL -->
            <div>
                <div class="pd-badge-row">
                    <span class="pd-badge"><%= product.getCategory() %></span>
                    <% if (product.getBadge() != null && !product.getBadge().isEmpty()) { %>
                        <span class="pd-badge <%= "SALE".equalsIgnoreCase(product.getBadge()) ? "sale" : "" %>"><%= product.getBadge() %></span>
                    <% } %>
                    <% if (discPct > 0) { %>
                        <span class="pd-badge sale">-<%= discPct %>%</span>
                    <% } %>
                </div>

                <div class="pd-head-row">
                    <h1 class="pd-title"><%= product.getName() %></h1>
                    <button type="button" class="btn-wish-icon <%= wishlisted ? "liked" : "" %>"
                            onclick="togglePdWishlist(this, <%= product.getId() %>)" title="Lưu vào yêu thích" aria-label="Lưu vào yêu thích">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8">
                            <path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"></path>
                        </svg>
                    </button>
                </div>

                <% int pStock = product.getStock(); boolean isOutOfStock = pStock <= 0; %>
                <div class="pd-price-row">
                    <span class="pd-price"><%= nf.format(product.getPrice()) %> VND</span>
                    <% if (product.getOriginalPrice() > product.getPrice()) { %>
                        <span class="pd-orig"><%= nf.format(product.getOriginalPrice()) %> VND</span>
                    <% } %>
                    <% if (isOutOfStock) { %>
                        <span class="pd-stock-pill out-stock">Tạm hết hàng</span>
                    <% } else if (pStock <= 5) { %>
                        <span class="pd-stock-pill low-stock">Sắp hết (còn <%= pStock %>)</span>
                    <% } else { %>
                        <span class="pd-stock-pill in-stock">Còn hàng (<%= pStock %>)</span>
                    <% } %>
                    <a href="#reviews" class="pd-rating-inline">
                        <span class="stars">&#9733;&#9733;&#9733;&#9733;&#9733;</span>
                        <span>(<%= (reviews != null) ? reviews.size() : 0 %>)</span>
                    </a>
                </div>

                <form action="CartServlet" method="POST" id="addToCartForm">
                    <input type="hidden" name="action" value="add" />
                    <input type="hidden" name="id" value="<%= product.getId() %>" />
                    <input type="hidden" name="buyNow" id="buyNowFlag" value="false" />

                    <!-- MÀU SẮC -->
                    <div class="opt-block">
                        <div class="opt-head">
                            <span class="opt-label">Màu sắc: <strong id="selectedColorText" style="font-weight:600; color:#52525b;"><%= colorList.length > 0 ? colorList[0] : "" %></strong></span>
                        </div>
                        <div class="opt-pills">
                            <% for (int i = 0; i < colorList.length; i++) {
                                int matchIdx = resolveColorGalleryIndex(colorList[i], gallery, i);
                                String colThumb = (gallery.length > 0) ? gallery[matchIdx] : product.getImage();
                            %>
                                <input type="radio" class="opt-radio" name="color" id="col_<%= i %>" value="<%= colorList[i] %>"
                                       <%= i == 0 ? "checked" : "" %>
                                       onchange="selectColorOption(this.value, '<%= colThumb %>', <%= matchIdx %>)" />
                                <label class="opt-pill <%= colorList.length > 1 ? "color-pill" : "" %>" for="col_<%= i %>">
                                    <% if (colorList.length > 1) { %>
                                        <img class="opt-pill-thumb" src="<%= colThumb %>" alt="<%= colorList[i] %>" />
                                    <% } %>
                                    <span><%= colorList[i] %></span>
                                </label>
                            <% } %>
                        </div>
                    </div>

                    <!-- KÍCH THƯỚC + BẢNG SIZE -->
                    <div class="opt-block">
                        <div class="opt-head">
                            <span class="opt-label">Kích thước: <strong id="selectedSizeText" style="font-weight:600; color:#52525b;"><%= sizeList.length > 0 ? sizeList[0] : "" %></strong></span>
                            <% if (!isAccessory) { %>
                                <button type="button" class="size-guide-btn" onclick="openPdDrawer('info', 'Thông tin sản phẩm')">
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">
                                        <path d="M21.3 15.3a2.4 2.4 0 0 1 0 3.4l-2.6 2.6a2.4 2.4 0 0 1-3.4 0L2.7 8.7a2.41 2.41 0 0 1 0-3.4l2.6-2.6a2.41 2.41 0 0 1 3.4 0Z"></path>
                                        <path d="m14.5 12.5 2-2"></path>
                                        <path d="m11.5 9.5 2-2"></path>
                                        <path d="m8.5 6.5 2-2"></path>
                                        <path d="m17.5 15.5 2-2"></path>
                                    </svg>
                                    Bảng size
                                </button>
                            <% } %>
                        </div>
                        <div class="opt-pills">
                            <% for (int i = 0; i < sizeList.length; i++) { %>
                                <input type="radio" class="opt-radio" name="size" id="sz_<%= i %>" value="<%= sizeList[i] %>" <%= i == 0 ? "checked" : "" %> onchange="document.getElementById('selectedSizeText').innerText=this.value" />
                                <label class="opt-pill" for="sz_<%= i %>"><%= sizeList[i] %></label>
                            <% } %>
                        </div>
                    </div>

                    <!-- SỐ LƯỢNG -->
                    <div class="qty-row">
                        <span class="opt-label">Số lượng</span>
                        <div class="qty-stepper">
                            <button type="button" onclick="stepQty(-1)" aria-label="Giảm" <%= isOutOfStock ? "disabled" : "" %>>&minus;</button>
                            <input type="number" name="quantity" id="qtyInput" value="<%= isOutOfStock ? 0 : 1 %>" min="<%= isOutOfStock ? 0 : 1 %>" max="<%= Math.max(1, pStock) %>" <%= isOutOfStock ? "disabled" : "" %> />
                            <button type="button" onclick="stepQty(1)" aria-label="Tăng" <%= isOutOfStock ? "disabled" : "" %>>+</button>
                        </div>
                    </div>

                    <!-- THÊM VÀO GIỎ / MUA NGAY -->
                    <div class="pd-cta-stack">
                        <% if (isOutOfStock) { %>
                            <button type="button" class="btn-disabled-out" disabled>Sản Phẩm Tạm Hết Hàng</button>
                        <% } else { %>
                            <button type="submit" class="btn-add-cart" onclick="document.getElementById('buyNowFlag').value='false'">Thêm vào giỏ</button>
                            <button type="submit" class="btn-buy-now" onclick="document.getElementById('buyNowFlag').value='true'">Mua ngay</button>
                        <% } %>
                    </div>
                </form>

                <!-- 3 MỤC THÔNG TIN & CHÍNH SÁCH (MỞ DRAWER BÊN PHẢI) -->
                <div class="pd-info-list">
                    <button type="button" class="pd-info-row" onclick="openPdDrawer('info', 'Thông tin sản phẩm')">
                        <div class="pd-info-row-text">
                            <div class="pd-info-row-title">Thông tin sản phẩm</div>
                            <div class="pd-info-row-preview"><%= descText %></div>
                        </div>
                        <svg class="pd-info-chevron" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                    </button>

                    <button type="button" class="pd-info-row" onclick="openPdDrawer('shipping', 'Chính sách vận chuyển')">
                        <div class="pd-info-row-text">
                            <div class="pd-info-row-title">Chính sách vận chuyển</div>
                            <div class="pd-info-row-preview">Giao hàng tiêu chuẩn từ 2-3 ngày làm việc toàn quốc, kiểm tra hàng trước khi thanh toán.</div>
                        </div>
                        <svg class="pd-info-chevron" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                    </button>

                    <button type="button" class="pd-info-row" onclick="openPdDrawer('returns', 'Chính sách đổi trả')">
                        <div class="pd-info-row-text">
                            <div class="pd-info-row-title">Chính sách đổi trả</div>
                            <div class="pd-info-row-preview">Đổi hàng trong vòng 14 ngày kể từ ngày nhận hàng, hỗ trợ đổi size tận nhà nhanh chóng.</div>
                        </div>
                        <svg class="pd-info-chevron" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                    </button>
                </div>
            </div>
        </div>

        <!-- ĐÁNH GIÁ SẢN PHẨM -->
        <section id="reviews" class="reviews-section">
            <div>
                <h2 class="rev-heading">Viết Đánh Giá Của Bạn</h2>
                <div class="rev-form">
                    <% if (currentUser == null) { %>
                        <p style="margin:0; font-size:14px; color:#52525b;">
                            Vui lòng <a href="login.jsp" style="color:#0a0a0a; font-weight:800;">đăng nhập</a> để gửi đánh giá sao và nhận xét về sản phẩm.
                        </p>
                    <% } else { %>
                        <form action="ProductDetailServlet" method="POST">
                            <input type="hidden" name="productId" value="<%= product.getId() %>" />
                            <div style="font-size:12px; font-weight:700; text-transform:uppercase; margin-bottom:8px;">Chọn số sao:</div>
                            <div class="star-picker">
                                <input type="radio" id="st5" name="rating" value="5" checked /><label for="st5">&#9733;</label>
                                <input type="radio" id="st4" name="rating" value="4" /><label for="st4">&#9733;</label>
                                <input type="radio" id="st3" name="rating" value="3" /><label for="st3">&#9733;</label>
                                <input type="radio" id="st2" name="rating" value="2" /><label for="st2">&#9733;</label>
                                <input type="radio" id="st1" name="rating" value="1" /><label for="st1">&#9733;</label>
                            </div>
                            <textarea name="comment" rows="4" placeholder="Chia sẻ cảm nhận về chất vải, phom dáng, màu sắc..." required></textarea>
                            <button type="submit" class="btn-buy-now">Gửi Đánh Giá</button>
                        </form>
                    <% } %>
                </div>
            </div>

            <div>
                <h2 class="rev-heading">Đánh Giá Từ Khách Hàng (<%= (reviews != null) ? reviews.size() : 0 %>)</h2>
                <% if (reviews == null || reviews.isEmpty()) { %>
                    <p style="color:#71717a; font-size:14px;">Chưa có đánh giá nào. Hãy là người đầu tiên nhận xét sản phẩm này!</p>
                <% } else { %>
                    <% for (Review r : reviews) { %>
                        <div class="rev-card">
                            <div class="rev-meta">
                                <span class="rev-author"><%= r.getFullname() %></span>
                                <span class="rev-date"><%= (r.getCreatedAt() != null) ? sdf.format(r.getCreatedAt()) : "" %></span>
                            </div>
                            <div class="stars">
                                <% for (int s = 1; s <= 5; s++) { %><%= (s <= r.getRating()) ? "&#9733;" : "&#9734;" %><% } %>
                            </div>
                            <p class="rev-comment"><%= r.getComment() %></p>
                        </div>
                    <% } %>
                <% } %>
            </div>
        </section>

        <!-- ĐỀ XUẤT 1: LENINN x HELLO KITTY -->
        <% if (kittyProducts != null && !kittyProducts.isEmpty()) { %>
            <section class="pd-rec-section">
                <h2 class="pd-rec-heading">LENINN&reg; x HELLO KITTY</h2>
                <div class="pd-rec-wrap">
                    <button type="button" class="pd-rec-arrow prev" onclick="scrollPdCarousel('pdTrackKitty', -1)" aria-label="Trước">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
                    </button>
                    <div id="pdTrackKitty" class="pd-rec-track">
                        <% for (Product kp : kittyProducts) { String[] kGal = kp.getGalleryImages(); boolean kHas2 = kGal.length > 1; %>
                            <a href="ProductDetailServlet?id=<%= kp.getId() %>" class="pd-rec-card">
                                <span class="pd-rec-badge">LIMITED</span>
                                <div class="pd-rec-imgbox <%= kHas2 ? "has-hover-img" : "" %>">
                                    <img class="img-primary" src="<%= kGal[0] %>" alt="<%= kp.getName() %>" loading="lazy" decoding="async" />
                                    <% if (kHas2) { %>
                                        <img class="img-hover" src="<%= kGal[1] %>" alt="<%= kp.getName() %> - góc khác" loading="lazy" decoding="async" />
                                    <% } %>
                                </div>
                                <div class="pd-rec-swatch"><img src="<%= kGal[0] %>" alt="<%= kp.getName() %>" loading="lazy" decoding="async" /></div>
                                <div class="pd-rec-name"><%= kp.getName() %></div>
                                <div class="pd-rec-price"><%= nf.format(kp.getPrice()) %> VND</div>
                            </a>
                        <% } %>
                    </div>
                    <button type="button" class="pd-rec-arrow next" onclick="scrollPdCarousel('pdTrackKitty', 1)" aria-label="Tiếp">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                    </button>
                </div>
            </section>
        <% } %>

        <!-- ĐỀ XUẤT 2: NEW ARRIVAL -->
        <% if (newArrivalProducts != null && !newArrivalProducts.isEmpty()) { %>
            <section class="pd-rec-section">
                <h2 class="pd-rec-heading">NEW ARRIVAL</h2>
                <div class="pd-rec-wrap">
                    <button type="button" class="pd-rec-arrow prev" onclick="scrollPdCarousel('pdTrackNew', -1)" aria-label="Trước">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
                    </button>
                    <div id="pdTrackNew" class="pd-rec-track">
                        <% for (Product np : newArrivalProducts) { String[] nGal = np.getGalleryImages(); boolean nHas2 = nGal.length > 1; %>
                            <a href="ProductDetailServlet?id=<%= np.getId() %>" class="pd-rec-card">
                                <span class="pd-rec-badge">NEW ARRIVAL</span>
                                <div class="pd-rec-imgbox <%= nHas2 ? "has-hover-img" : "" %>">
                                    <img class="img-primary" src="<%= nGal[0] %>" alt="<%= np.getName() %>" loading="lazy" decoding="async" />
                                    <% if (nHas2) { %>
                                        <img class="img-hover" src="<%= nGal[1] %>" alt="<%= np.getName() %> - góc khác" loading="lazy" decoding="async" />
                                    <% } %>
                                </div>
                                <div class="pd-rec-swatch"><img src="<%= nGal[0] %>" alt="<%= np.getName() %>" loading="lazy" decoding="async" /></div>
                                <div class="pd-rec-name"><%= np.getName() %></div>
                                <div class="pd-rec-price"><%= nf.format(np.getPrice()) %> VND</div>
                            </a>
                        <% } %>
                    </div>
                    <button type="button" class="pd-rec-arrow next" onclick="scrollPdCarousel('pdTrackNew', 1)" aria-label="Tiếp">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"></polyline></svg>
                    </button>
                </div>
            </section>
        <% } %>
    </div>

    <!-- SLIDE-OVER DRAWER: THÔNG TIN SẢN PHẨM & SIZE GUIDE / CHÍNH SÁCH -->
    <div id="pdDrawerOverlay" class="pd-drawer-overlay" onclick="closePdDrawer()"></div>
    <aside id="pdDrawer" class="pd-drawer" aria-hidden="true">
        <div class="pd-drawer-head">
            <button type="button" class="pd-drawer-back" onclick="closePdDrawer()" aria-label="Quay lại">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"></polyline></svg>
            </button>
            <h3 id="pdDrawerTitle" class="pd-drawer-title">Thông tin sản phẩm</h3>
        </div>
        <div class="pd-drawer-body">
            <!-- PANEL 1: THÔNG TIN SẢN PHẨM + SIZE GUIDE -->
            <div id="pdPanel-info" class="pd-drawer-panel active">
                <% if (!isAccessory) { %>
                    <img src="<%= sizeGuideImgUrl %>"
                         alt="SIZE GUIDE" class="sg-guide-img" loading="lazy" decoding="async" />
                    <div class="sg-link-center">
                        <a href="#sizeSuggestTable">Hướng dẫn chọn size</a>
                    </div>
                <% } %>
                <div class="policy-block">
                    <h4>Mô tả chi tiết</h4>
                    <p style="margin:0 0 14px;"><%= descText %></p>
                    <% if (!isAccessory) { %>
                        <h4 id="sizeSuggestTable">Gợi ý chọn size theo chiều cao &amp; cân nặng</h4>
                        <% if (isLongPants) { %>
                            <table class="sg-table">
                                <thead>
                                    <tr><th>Size</th><th>Chiều cao</th><th>Cân nặng</th><th>Vòng eo</th></tr>
                                </thead>
                                <tbody>
                                    <tr><td><strong>S / Size 27–28</strong></td><td>1m55 – 1m65</td><td>45 – 56 kg</td><td>68 – 74 cm</td></tr>
                                    <tr><td><strong>M / Size 29</strong></td><td>1m65 – 1m73</td><td>56 – 66 kg</td><td>74 – 78 cm</td></tr>
                                    <tr><td><strong>L / Size 30</strong></td><td>1m73 – 1m80</td><td>66 – 76 kg</td><td>78 – 82 cm</td></tr>
                                    <tr><td><strong>XL / Size 31</strong></td><td>1m78 – 1m88</td><td>76 – 88 kg</td><td>82 – 88 cm</td></tr>
                                </tbody>
                            </table>
                        <% } else { %>
                            <table class="sg-table">
                                <thead>
                                    <tr><th>Size</th><th>Chiều cao</th><th>Cân nặng</th><th>Form mặc</th></tr>
                                </thead>
                                <tbody>
                                    <tr><td><strong>S / Size 1</strong></td><td>1m55 – 1m65</td><td>45 – 56 kg</td><td>Vừa vặn thoải mái</td></tr>
                                    <tr><td><strong>M / Size 2</strong></td><td>1m65 – 1m73</td><td>56 – 66 kg</td><td>Semi-Oversized chuẩn</td></tr>
                                    <tr><td><strong>L / Size 3</strong></td><td>1m73 – 1m80</td><td>66 – 78 kg</td><td>Oversized rộng rãi</td></tr>
                                    <tr><td><strong>XL / Size 4–5</strong></td><td>1m78 – 1m88</td><td>78 – 92 kg</td><td>Big Oversized cá tính</td></tr>
                                </tbody>
                            </table>
                        <% } %>
                    <% } %>
                </div>
            </div>

            <!-- PANEL 2: CHÍNH SÁCH VẬN CHUYỂN -->
            <div id="pdPanel-shipping" class="pd-drawer-panel">
                <div class="policy-block">
                    <h4>Thời gian giao hàng</h4>
                    <ul>
                        <li><strong>Nội thành TP.HCM, Hà Nội, Đà Nẵng:</strong> 1–2 ngày làm việc.</li>
                        <li><strong>Các tỉnh thành khác trên toàn quốc:</strong> 2–4 ngày làm việc.</li>
                    </ul>
                    <h4>Phí vận chuyển &amp; Ưu đãi</h4>
                    <ul>
                        <li>Phí giao hàng tiêu chuẩn đồng giá toàn quốc.</li>
                        <li>Nhập mã <strong>FREESHIP</strong> tại giỏ hàng để giảm ngay 50.000₫ cho đơn từ 200.000₫.</li>
                        <li>Hỗ trợ kiểm tra sản phẩm (mẫu mã, kích thước) trước khi thanh toán COD.</li>
                    </ul>
                </div>
            </div>

            <!-- PANEL 3: CHÍNH SÁCH ĐỔI TRẢ -->
            <div id="pdPanel-returns" class="pd-drawer-panel">
                <div class="policy-block">
                    <h4>Điều kiện đổi trả trong 14 ngày</h4>
                    <ul>
                        <li>Áp dụng đổi size / đổi mẫu trong vòng <strong>14 ngày</strong> kể từ ngày khách hàng nhận được sản phẩm.</li>
                        <li>Sản phẩm còn nguyên tem mác, chưa qua sử dụng, chưa giặt ủi và không có mùi lạ.</li>
                        <li>Miễn phí 100% chi phí vận chuyển 2 chiều nếu sản phẩm có lỗi từ nhà sản xuất hoặc giao sai mẫu/size.</li>
                    </ul>
                    <h4>Hướng dẫn yêu cầu đổi hàng</h4>
                    <p style="margin:0;">Khách hàng vui lòng vào mục <strong>Đơn hàng của tôi</strong> hoặc liên hệ trực tiếp bộ phận LENINN&reg; Customer Care để được hỗ trợ đổi hàng tận nhà trong 24 giờ.</p>
                </div>
            </div>
        </div>
    </aside>

    <jsp:include page="footer.jsp" />

    <script>
        var currentGalleryIdx = 0;
        function changeMainImg(src, btn, idx) {
            var mainImg = document.getElementById("mainProdImg");
            if (!mainImg || !src) return;
            mainImg.classList.add("is-switching");
            setTimeout(function() {
                mainImg.src = src;
                mainImg.classList.remove("is-switching");
            }, 90);
            var btns = document.querySelectorAll(".pd-thumb-btn");
            for (var i = 0; i < btns.length; i++) btns[i].classList.remove("active");
            if (btn) btn.classList.add("active");
            if (typeof idx === "number") {
                currentGalleryIdx = idx;
                var counter = document.getElementById("pdGalCounter");
                if (counter && btns.length > 1) {
                    counter.innerText = (idx + 1) + " / " + btns.length;
                }
            }
        }
        function changeMainImgByIndex(idx) {
            var btns = document.querySelectorAll(".pd-thumb-btn");
            if (!btns || btns.length === 0) return;
            var safeIdx = ((idx % btns.length) + btns.length) % btns.length;
            var targetBtn = btns[safeIdx];
            var src = targetBtn.getAttribute("data-img");
            changeMainImg(src, targetBtn, safeIdx);
        }
        function stepGallery(delta) {
            changeMainImgByIndex(currentGalleryIdx + delta);
        }
        function selectColorOption(colorName, imgSrc, thumbIdx) {
            var lbl = document.getElementById("selectedColorText");
            if (lbl) lbl.innerText = colorName;
            var btns = document.querySelectorAll(".pd-thumb-btn");
            if (btns && btns.length > 0 && typeof thumbIdx === "number" && btns[thumbIdx]) {
                changeMainImgByIndex(thumbIdx);
            } else if (imgSrc) {
                changeMainImg(imgSrc, null);
            }
        }
        function stepQty(delta) {
            var inp = document.getElementById("qtyInput");
            var v = parseInt(inp.value || "1") + delta;
            var max = parseInt(inp.getAttribute("max") || "50");
            if (v < 1) v = 1;
            if (v > max) v = max;
            inp.value = v;
        }
        function openPdDrawer(panelKey, titleText) {
            document.getElementById("pdDrawerTitle").innerText = titleText || "Thông tin sản phẩm";
            var panels = document.querySelectorAll(".pd-drawer-panel");
            for (var i = 0; i < panels.length; i++) panels[i].classList.remove("active");
            var target = document.getElementById("pdPanel-" + panelKey);
            if (target) target.classList.add("active");
            document.getElementById("pdDrawerOverlay").classList.add("open");
            var drawer = document.getElementById("pdDrawer");
            drawer.classList.add("open");
            drawer.setAttribute("aria-hidden", "false");
            document.body.style.overflow = "hidden";
        }
        function closePdDrawer() {
            document.getElementById("pdDrawerOverlay").classList.remove("open");
            var drawer = document.getElementById("pdDrawer");
            drawer.classList.remove("open");
            drawer.setAttribute("aria-hidden", "true");
            document.body.style.overflow = "";
        }
        document.addEventListener("keydown", function(e) {
            if (e.key === "Escape") closePdDrawer();
        });
        function scrollPdCarousel(trackId, dir) {
            var track = document.getElementById(trackId);
            if (!track) return;
            var step = Math.max(track.clientWidth * 0.5, 300);
            track.scrollBy({ left: dir * step, behavior: "smooth" });
        }
        function togglePdWishlist(btn, productId) {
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
