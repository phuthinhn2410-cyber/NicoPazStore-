<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng Nhập — LENINN&reg; STUDIO</title>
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
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            text-decoration: none;
            color: #0a0a0a;
            font-size: 26px;
            font-weight: 800;
            letter-spacing: 5px;
            margin-bottom: 8px;
        }
        .brand-mark {
            width: 30px; height: 30px;
            background: #0a0a0a; color: #ffffff;
            display: inline-flex; align-items: center; justify-content: center;
            font-size: 16px; letter-spacing: 0;
        }
        .auth-sub { text-align: center; font-size: 13px; color: #71717a; margin-bottom: 26px; }
        .alert { padding: 11px 14px; font-size: 13px; font-weight: 600; text-align: center; margin-bottom: 16px; }
        .alert-err { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; }
        .alert-ok { background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; }
        .auth-input {
            width: 100%;
            height: 46px;
            padding: 0 14px;
            border: 1px solid #d4d4d8;
            font-family: inherit;
            font-size: 14px;
            margin-bottom: 12px;
            outline: none;
        }
        .auth-input:focus { border-color: #0a0a0a; }
        .btn-submit {
            width: 100%;
            height: 48px;
            background: #0a0a0a;
            color: #ffffff;
            border: none;
            font-family: inherit;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 2px;
            text-transform: uppercase;
            cursor: pointer;
            margin-top: 4px;
        }
        .btn-submit:hover { background: #27272a; }
        .auth-links {
            margin-top: 22px;
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 10px;
            font-size: 13px;
            color: #71717a;
        }
        .auth-links a { color: #0a0a0a; font-weight: 700; text-decoration: none; }
        .auth-links a:hover { text-decoration: underline; }
        .auth-foot {
            background: #fafafa;
            border-top: 1px solid #e4e4e7;
            padding: 14px;
            text-align: center;
            font-size: 11.5px;
            font-weight: 700;
            letter-spacing: 1.4px;
            text-transform: uppercase;
            color: #71717a;
        }
        .hint { margin-top: 16px; font-size: 12.5px; color: #52525b; text-align: center; }
        .hint code { background: #e4e4e7; padding: 2px 6px; font-weight: 700; }
    </style>
</head>
<body>
    <div class="auth-card">
        <div class="auth-body">
            <a href="HomeServlet" class="brand-logo" aria-label="Trang chủ">
                <img src="https://bizweb.dktcdn.net/100/493/598/themes/946486/assets/logo.png?1791799700011" alt="Logo" style="height:50px; width:auto; display:block; margin:0 auto; object-fit:contain;" />
            </a>
            <p class="auth-sub">Đăng nhập tài khoản thành viên LENINN&reg; Studio</p>

            <% if ("1".equals(request.getParameter("locked"))) { %>
                <div class="alert alert-err">Tài khoản của bạn đã bị khóa bởi quản trị viên.</div>
            <% } else if ("1".equals(request.getParameter("authRequired"))) { %>
                <div class="alert alert-err">Vui lòng đăng nhập tài khoản Khách hàng hoặc Admin để tiếp tục.</div>
            <% } %>
            <% if (request.getAttribute("error") != null) { %>
                <div class="alert alert-err"><%= request.getAttribute("error") %></div>
            <% } %>
            <% if (request.getAttribute("success") != null) { %>
                <div class="alert alert-ok"><%= request.getAttribute("success") %></div>
            <% } %>

            <form action="AuthServlet" method="POST">
                <input type="hidden" name="action" value="login" />
                <input type="text" name="username" class="auth-input" placeholder="Tên đăng nhập (VD: admin hoặc khach01)" required />
                <input type="password" name="password" class="auth-input" placeholder="Mật khẩu" required />
                <button type="submit" class="btn-submit">Đăng Nhập</button>
            </form>

            <div class="auth-links">
                <span>Chưa có tài khoản? <a href="register.jsp">Đăng ký ngay</a></span>
                <a href="HomeServlet" style="color:#71717a; font-weight:500;">&larr; Quay lại cửa hàng</a>
            </div>
        </div>
        <div class="auth-foot">LENINN&reg; STUDIO &bull; LOCAL STREETWEAR</div>
    </div>
    <div class="hint">Tài khoản test: Admin <code>admin</code> / <code>123456</code> &bull; Khách <code>khach01</code> / <code>123456</code></div>
</body>
</html>
