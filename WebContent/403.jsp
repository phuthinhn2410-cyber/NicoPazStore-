<%@page import="model.bean.User"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>403 — Không Có Quyền Truy Cập — LENINN&reg; STUDIO</title>
    <style>
        body { background: #fafafa; margin: 0; color: #0a0a0a; }
        .deny-wrap {
            max-width: 580px;
            margin: 64px auto 88px;
            padding: 44px 32px;
            background: #ffffff;
            border: 1px solid #e4e4e7;
            text-align: center;
        }
        .deny-code {
            font-size: 56px;
            font-weight: 800;
            letter-spacing: 4px;
            margin: 0 0 8px;
            color: #dc2626;
        }
        .deny-title {
            font-size: 18px;
            font-weight: 800;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            margin: 0 0 14px;
        }
        .deny-desc {
            font-size: 14px;
            color: #52525b;
            line-height: 1.7;
            margin: 0 0 26px;
        }
        .deny-actions {
            display: flex;
            gap: 12px;
            justify-content: center;
            flex-wrap: wrap;
        }
        .btn-black {
            padding: 12px 24px;
            background: #0a0a0a;
            color: #ffffff;
            text-decoration: none;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1.5px;
            text-transform: uppercase;
        }
        .btn-outline {
            padding: 12px 24px;
            border: 1px solid #0a0a0a;
            color: #0a0a0a;
            text-decoration: none;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1.5px;
            text-transform: uppercase;
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <div style="padding: 0 18px;">
        <div class="deny-wrap">
            <div class="deny-code">403</div>
            <h1 class="deny-title">Không Có Quyền Truy Cập</h1>
            <p class="deny-desc">
                <% if (currentUser != null) { %>
                    Tài khoản <strong><%= currentUser.getUsername() %></strong> đang ở vai trò
                    <strong><%= currentUser.getRoleLabel() %></strong>, không có quyền vào khu vực Quản trị (chỉ dành cho <strong>ADMIN</strong>).
                <% } else { %>
                    Bạn không có quyền truy cập vào trang này.
                <% } %>
            </p>
            <div class="deny-actions">
                <a href="HomeServlet" class="btn-black">Về Trang Chủ</a>
                <a href="ShopServlet" class="btn-outline">Xem Sản Phẩm</a>
                <a href="AuthServlet?action=logout" class="btn-outline">Đăng Nhập Tài Khoản Khác</a>
            </div>
        </div>
    </div>

    <jsp:include page="footer.jsp" />
</body>
</html>
