<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>
<%@page import="java.util.List"%>
<%@page import="model.bean.Product"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    List<Product> items = (List<Product>) request.getAttribute("wishlistItems");
    NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sản Phẩm Yêu Thích — LENINN&reg; STUDIO</title>
    <style>
        body { background: #fafafa; margin: 0; color: #0a0a0a; }
        .wl-wrap { max-width: 1280px; margin: 36px auto 72px; padding: 0 24px; }
        .wl-head {
            display: flex; justify-content: space-between; align-items: baseline;
            padding-bottom: 16px; border-bottom: 2px solid #0a0a0a; margin-bottom: 28px;
        }
        .wl-head h1 { margin: 0; font-size: 24px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; }
        .wl-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 22px; }
        .wl-card {
            background: #ffffff;
            border: 1px solid #e4e4e7;
            display: flex;
            flex-direction: column;
        }
        .wl-card img {
            width: 100%;
            aspect-ratio: 4 / 5;
            object-fit: cover;
            display: block;
            background: #f4f4f5;
        }
        .wl-body { padding: 16px; display: flex; flex-direction: column; flex: 1; }
        .wl-cat { font-size: 10.5px; font-weight: 700; color: #71717a; text-transform: uppercase; letter-spacing: 1px; margin-bottom: 4px; }
        .wl-name { font-size: 14px; font-weight: 700; color: #0a0a0a; text-decoration: none; margin-bottom: 8px; flex: 1; }
        .wl-price { font-size: 15px; font-weight: 800; margin-bottom: 14px; }
        .wl-actions { display: grid; grid-template-columns: 1fr auto; gap: 8px; }
        .btn-wl-view {
            padding: 10px;
            background: #0a0a0a;
            color: #ffffff;
            text-decoration: none;
            text-align: center;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
        }
        .btn-wl-del {
            padding: 10px 12px;
            border: 1px solid #dc2626;
            color: #dc2626;
            text-decoration: none;
            font-size: 11px;
            font-weight: 800;
            text-transform: uppercase;
        }
        .btn-wl-del:hover { background: #dc2626; color: #ffffff; }
        @media (max-width: 960px) { .wl-grid { grid-template-columns: repeat(2, 1fr); } }
        @media (max-width: 560px) { .wl-grid { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <div class="wl-wrap">
        <div class="wl-head">
            <h1>Yêu Thích (<%= (items != null) ? items.size() : 0 %>)</h1>
            <a href="HomeServlet#shop" style="color:#52525b; font-size:13px; font-weight:700; text-decoration:none;">&larr; Tiếp tục mua sắm</a>
        </div>

        <% if (items == null || items.isEmpty()) { %>
            <div style="background:#ffffff; border:1px solid #e4e4e7; padding:56px 20px; text-align:center; color:#71717a;">
                <p style="margin:0 0 18px;">Bạn chưa lưu sản phẩm yêu thích nào.</p>
                <a href="HomeServlet#shop" class="btn-wl-view" style="display:inline-block; padding:13px 28px;">Khám Phá Bộ Sưu Tập</a>
            </div>
        <% } else { %>
            <div class="wl-grid">
                <% for (Product p : items) { %>
                    <div class="wl-card">
                        <a href="ProductDetailServlet?id=<%= p.getId() %>">
                            <img src="<%= p.getImage() %>" alt="<%= p.getName() %>" />
                        </a>
                        <div class="wl-body">
                            <div class="wl-cat"><%= p.getCategory() %></div>
                            <a href="ProductDetailServlet?id=<%= p.getId() %>" class="wl-name"><%= p.getName() %></a>
                            <div class="wl-price"><%= nf.format(p.getPrice()) %> &#8363;</div>
                            <div class="wl-actions">
                                <a href="ProductDetailServlet?id=<%= p.getId() %>" class="btn-wl-view">Chọn Size</a>
                                <a href="WishlistServlet?action=toggle&id=<%= p.getId() %>" class="btn-wl-del">Bỏ</a>
                            </div>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } %>
    </div>

    <jsp:include page="footer.jsp" />
</body>
</html>
