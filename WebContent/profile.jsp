<%@page import="model.bean.User"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    User u = (User) request.getAttribute("profileUser");
    if (u == null) {
        u = (session != null) ? (User) session.getAttribute("currentUser") : null;
    }
    if (u == null) {
        response.sendRedirect("login.jsp?authRequired=1");
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Hồ Sơ Cá Nhân — LENINN&reg; STUDIO</title>
    <style>
        body { background: #fafafa; margin: 0; color: #0a0a0a; }
        .pf-wrap { max-width: 980px; margin: 36px auto 72px; padding: 0 24px; }
        .pf-head {
            display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px;
            padding-bottom: 16px; border-bottom: 2px solid #0a0a0a; margin-bottom: 26px;
        }
        .pf-head h1 { margin: 0; font-size: 24px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; }
        .role-badge {
            display: inline-block;
            padding: 5px 12px;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 1px;
            text-transform: uppercase;
            background: <%= u.isAdmin() ? "#0a0a0a" : "#e4e4e7" %>;
            color: <%= u.isAdmin() ? "#ffffff" : "#0a0a0a" %>;
        }
        .pf-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 24px; }
        .pf-card { background: #ffffff; border: 1px solid #e4e4e7; padding: 26px; }
        .pf-card h3 {
            margin: 0 0 18px; font-size: 14px; font-weight: 800; letter-spacing: 1.4px;
            text-transform: uppercase; padding-bottom: 10px; border-bottom: 1px solid #e4e4e7;
        }
        .pf-label { display: block; font-size: 11.5px; font-weight: 700; text-transform: uppercase; color: #52525b; margin-bottom: 5px; }
        .pf-input {
            width: 100%; padding: 10px 12px; margin-bottom: 14px; border: 1px solid #d4d4d8;
            font-family: inherit; font-size: 14px; box-sizing: border-box;
        }
        .pf-input[readonly] { background: #f4f4f5; color: #71717a; }
        .pf-btn {
            width: 100%; padding: 12px; background: #0a0a0a; color: #ffffff; border: none;
            font-size: 12px; font-weight: 800; letter-spacing: 1.6px; text-transform: uppercase;
            cursor: pointer; font-family: inherit;
        }
        .pf-btn:hover { background: #27272a; }
        .pf-alert { padding: 10px 13px; font-size: 13px; font-weight: 600; margin-bottom: 14px; }
        .pf-ok { background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; }
        .pf-err { background: #fef2f2; color: #dc2626; border: 1px solid #fecaca; }
        .pf-perm-box {
            margin-top: 24px; background: #ffffff; border: 1px solid #e4e4e7; padding: 22px 26px;
        }
        .pf-perm-box h3 { margin: 0 0 12px; font-size: 13px; font-weight: 800; letter-spacing: 1.2px; text-transform: uppercase; }
        .pf-perm-list { margin: 0; padding-left: 18px; font-size: 13.5px; color: #3f3f46; line-height: 1.85; }
        @media (max-width: 760px) { .pf-grid { grid-template-columns: 1fr; } }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <div class="pf-wrap">
        <div class="pf-head">
            <div>
                <h1>Hồ Sơ Cá Nhân</h1>
                <div style="margin-top:8px;"><span class="role-badge"><%= u.getRoleLabel() %></span></div>
            </div>
            <div style="display:flex; gap:16px; font-size:13px; font-weight:700;">
                <a href="OrderServlet" style="color:#0a0a0a; text-decoration:none;">Đơn hàng của tôi</a>
                <a href="WishlistServlet" style="color:#0a0a0a; text-decoration:none;">Yêu thích</a>
                <% if (u.isAdmin()) { %>
                    <a href="AdminProductServlet" style="color:#dc2626; text-decoration:none;">Admin Dashboard &rarr;</a>
                <% } %>
            </div>
        </div>

        <div class="pf-grid">
            <div class="pf-card">
                <h3>Thông Tin Tài Khoản</h3>
                <% if (request.getAttribute("profileSuccess") != null) { %>
                    <div class="pf-alert pf-ok"><%= request.getAttribute("profileSuccess") %></div>
                <% } %>
                <% if (request.getAttribute("profileError") != null) { %>
                    <div class="pf-alert pf-err"><%= request.getAttribute("profileError") %></div>
                <% } %>
                <form action="ProfileServlet" method="POST">
                    <input type="hidden" name="action" value="updateProfile" />
                    <label class="pf-label">Tên đăng nhập</label>
                    <input type="text" class="pf-input" value="<%= u.getUsername() %>" readonly />

                    <label class="pf-label">Họ và tên</label>
                    <input type="text" name="fullname" class="pf-input" value="<%= u.getFullname() %>" required />

                    <label class="pf-label">Địa chỉ giao hàng mặc định</label>
                    <input type="text" name="address" class="pf-input" value="<%= u.getAddress() %>" required />

                    <button type="submit" class="pf-btn">Lưu Thông Tin</button>
                </form>
            </div>

            <div class="pf-card">
                <h3>Đổi Mật Khẩu</h3>
                <% if (request.getAttribute("passSuccess") != null) { %>
                    <div class="pf-alert pf-ok"><%= request.getAttribute("passSuccess") %></div>
                <% } %>
                <% if (request.getAttribute("passError") != null) { %>
                    <div class="pf-alert pf-err"><%= request.getAttribute("passError") %></div>
                <% } %>
                <form action="ProfileServlet" method="POST">
                    <input type="hidden" name="action" value="changePassword" />
                    <label class="pf-label">Mật khẩu hiện tại</label>
                    <input type="password" name="oldPassword" class="pf-input" required />

                    <label class="pf-label">Mật khẩu mới</label>
                    <input type="password" name="newPassword" class="pf-input" minlength="4" required />

                    <label class="pf-label">Nhập lại mật khẩu mới</label>
                    <input type="password" name="confirmPassword" class="pf-input" minlength="4" required />

                    <button type="submit" class="pf-btn">Cập Nhật Mật Khẩu</button>
                </form>
            </div>
        </div>

        <div class="pf-perm-box">
            <h3>Quyền Hạn Hiện Tại Của Bạn</h3>
            <ul class="pf-perm-list">
                <li>Xem sản phẩm, tìm kiếm, lọc theo bộ sưu tập/màu/size và thêm vào giỏ hàng.</li>
                <li>Đặt hàng, áp dụng mã giảm giá, theo dõi &amp; hủy đơn hàng chờ xác nhận của chính bạn.</li>
                <li>Lưu danh sách sản phẩm yêu thích (Wishlist) và viết đánh giá sản phẩm.</li>
                <li>Cập nhật thông tin cá nhân &amp; đổi mật khẩu.</li>
                <% if (u.isAdmin()) { %>
                    <li><strong>Quyền Admin:</strong> Quản lý sản phẩm (Thêm/Sửa/Xóa), quản lý &amp; cập nhật trạng thái mọi đơn hàng, quản lý tài khoản &amp; phân quyền người dùng.</li>
                <% } %>
            </ul>
        </div>
    </div>

    <jsp:include page="footer.jsp" />
</body>
</html>
