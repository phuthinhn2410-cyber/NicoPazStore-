<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String oldUsername = request.getParameter("username") != null ? request.getParameter("username") : "";
    String oldFullname = request.getParameter("fullname") != null ? request.getParameter("fullname") : "";
    String oldAddress = request.getParameter("address") != null ? request.getParameter("address") : "";
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng Ký — KENTO&reg; STUDIO</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <style>
        * { box-sizing: border-box; margin: 0; padding: 0; }
        body {
            font-family: 'Plus Jakarta Sans', 'Segoe UI', sans-serif;
            background: #f4f4f5;
            color: #0a0a0a;
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 24px 16px;
        }
        .auth-card {
            width: 100%;
            max-width: 440px;
            background: #ffffff;
            border: 1px solid #e4e4e7;
            box-shadow: 0 12px 36px rgba(0, 0, 0, 0.06);
        }
        .auth-body { padding: 40px 38px 32px; }
        .brand-logo {
            display: flex; align-items: center; justify-content: center; gap: 8px;
            text-decoration: none; color: #0a0a0a;
            font-size: 26px; font-weight: 800; letter-spacing: 5px; margin-bottom: 8px;
        }
        .brand-mark {
            width: 30px; height: 30px; background: #0a0a0a; color: #ffffff;
            display: inline-flex; align-items: center; justify-content: center;
            font-size: 16px; letter-spacing: 0;
        }
        .auth-sub { text-align: center; font-size: 13px; color: #71717a; margin-bottom: 24px; }
        .alert-err { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; padding: 11px 14px; font-size: 13px; font-weight: 600; text-align: center; margin-bottom: 16px; }
        .auth-input {
            width: 100%; height: 46px; padding: 0 14px; border: 1px solid #d4d4d8;
            font-family: inherit; font-size: 14px; margin-bottom: 12px; outline: none;
        }
        .auth-input:focus { border-color: #0a0a0a; }
        .btn-submit {
            width: 100%; height: 48px; background: #0a0a0a; color: #ffffff; border: none;
            font-family: inherit; font-size: 12px; font-weight: 800; letter-spacing: 2px;
            text-transform: uppercase; cursor: pointer; margin-top: 4px;
        }
        .btn-submit:hover { background: #27272a; }
        .auth-links {
            margin-top: 22px; display: flex; flex-direction: column; align-items: center;
            gap: 10px; font-size: 13px; color: #71717a;
        }
        .auth-links a { color: #0a0a0a; font-weight: 700; text-decoration: none; }
        .auth-foot {
            background: #fafafa; border-top: 1px solid #e4e4e7; padding: 14px;
            text-align: center; font-size: 11.5px; font-weight: 700;
            letter-spacing: 1.4px; text-transform: uppercase; color: #71717a;
        }
    </style>
</head>
<body>
    <div class="auth-card">
        <div class="auth-body">
            <a href="HomeServlet" class="brand-logo" style="gap:10px; letter-spacing:2.4px; color:#000000;">
                <svg width="32" height="32" viewBox="0 0 36 36" fill="none" xmlns="http://www.w3.org/2000/svg" aria-hidden="true">
                    <rect x="2" y="2" width="32" height="32" rx="4" stroke="currentColor" stroke-width="2.6"/>
                    <path d="M10.5 9.5H15V16.6L21.8 9.5H26.8L19.5 17.3L27.2 26.5H21.9L16.3 19.6L15 21V26.5H10.5V9.5Z" fill="currentColor"/>
                    <path d="M27.5 6.5L28.6 9.1L31.2 10.2L28.6 11.3L27.5 13.9L26.4 11.3L23.8 10.2L26.4 9.1L27.5 6.5Z" fill="currentColor"/>
                </svg>
                <span style="font-size:30px; font-weight:800;">KENTO&reg;</span>
            </a>
            <p class="auth-sub">Tạo tài khoản thành viên KENTO&reg; Club</p>

            <% if (request.getAttribute("error") != null) { %>
                <div class="alert-err"><%= request.getAttribute("error") %></div>
            <% } %>

            <form action="AuthServlet" method="POST">
                <input type="hidden" name="action" value="register" />
                <input type="text" name="fullname" class="auth-input" placeholder="Họ và tên" value="<%= oldFullname %>" required />
                <input type="text" name="username" class="auth-input" placeholder="Tên đăng nhập" value="<%= oldUsername %>" required />
                <input type="password" name="password" class="auth-input" placeholder="Mật khẩu" required />
                <input type="text" name="address" class="auth-input" placeholder="Địa chỉ giao hàng" value="<%= oldAddress %>" required />
                <button type="submit" class="btn-submit">Tạo Tài Khoản</button>
            </form>

            <div class="auth-links">
                <span>Đã có tài khoản? <a href="login.jsp">Đăng nhập ngay</a></span>
                <a href="HomeServlet" style="color:#71717a; font-weight:500;">&larr; Quay lại cửa hàng</a>
            </div>
        </div>
        <div class="auth-foot">KENTO&reg; STUDIO &bull; LOCAL STREETWEAR</div>
    </div>
</body>
</html>
