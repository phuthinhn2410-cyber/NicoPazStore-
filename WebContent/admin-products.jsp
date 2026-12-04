<%@page import="java.text.NumberFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Locale"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.List"%>
<%@page import="model.bean.Product"%>
<%@page import="model.bean.Order"%>
<%@page import="model.bean.OrderDetail"%>
<%@page import="model.bean.User"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
    if (currentUser == null) {
        response.sendRedirect("login.jsp?authRequired=1");
        return;
    }
    if (!currentUser.isAdmin()) {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        request.getRequestDispatcher("/403.jsp").forward(request, response);
        return;
    }
    ArrayList<Product> list = (ArrayList<Product>) request.getAttribute("productList");
    List<Order> allOrders = (List<Order>) request.getAttribute("allOrders");
    List<User> allUsers = (List<User>) request.getAttribute("allUsers");
    Product editP = (Product) request.getAttribute("editProduct");
    Double totalRevenueObj = (Double) request.getAttribute("totalRevenue");
    Integer pendingObj = (Integer) request.getAttribute("pendingOrders");
    Integer stockObj = (Integer) request.getAttribute("totalStock");
    String activeTab = (String) request.getAttribute("activeTab");
    if (activeTab == null) activeTab = "products";

    double totalRevenue = (totalRevenueObj != null) ? totalRevenueObj : 0;
    int pendingOrders = (pendingObj != null) ? pendingObj : 0;
    int totalStock = (stockObj != null) ? stockObj : 0;
    NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard — LENINN&reg; STUDIO</title>
    <style>
        body { background: #fafafa; margin: 0; color: #0a0a0a; }
        .adm-wrap { max-width: 1360px; margin: 32px auto 72px; padding: 0 24px; }
        .adm-top {
            display: flex; justify-content: space-between; align-items: center;
            flex-wrap: wrap; gap: 16px; margin-bottom: 24px;
        }
        .adm-top h1 { margin: 0; font-size: 24px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; }

        /* KPI CARDS */
        .kpi-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 16px;
            margin-bottom: 28px;
        }
        .kpi-card {
            background: #ffffff;
            border: 1px solid #e4e4e7;
            padding: 20px 22px;
        }
        .kpi-card.dark { background: #0a0a0a; color: #ffffff; border-color: #0a0a0a; }
        .kpi-label { font-size: 11px; font-weight: 700; letter-spacing: 1.4px; text-transform: uppercase; color: #71717a; margin-bottom: 8px; }
        .kpi-card.dark .kpi-label { color: #a1a1aa; }
        .kpi-value { font-size: 26px; font-weight: 800; }

        /* TABS */
        .adm-tabs {
            display: flex;
            gap: 10px;
            border-bottom: 2px solid #0a0a0a;
            margin-bottom: 24px;
        }
        .adm-tab {
            padding: 12px 24px;
            text-decoration: none;
            font-size: 12.5px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            color: #52525b;
            background: #f4f4f5;
        }
        .adm-tab.active { background: #0a0a0a; color: #ffffff; }

        .adm-prod-grid {
            display: grid;
            grid-template-columns: 380px 1fr;
            gap: 24px;
            align-items: start;
        }
        .adm-panel {
            background: #ffffff;
            border: 1px solid #e4e4e7;
            padding: 24px;
        }
        .adm-panel h3 {
            margin: 0 0 18px;
            font-size: 15px;
            font-weight: 800;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            padding-bottom: 12px;
            border-bottom: 1px solid #e4e4e7;
        }
        .adm-form label { display: block; font-size: 11.5px; font-weight: 700; text-transform: uppercase; color: #3f3f46; margin-bottom: 4px; }
        .adm-form input, .adm-form select, .adm-form textarea {
            width: 100%;
            padding: 9px 11px;
            margin-bottom: 12px;
            border: 1px solid #d4d4d8;
            font-family: inherit;
            font-size: 13.5px;
            box-sizing: border-box;
        }
        .adm-form-2col { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }
        .adm-btn {
            width: 100%;
            padding: 12px;
            background: #0a0a0a;
            color: #ffffff;
            border: none;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1.5px;
            text-transform: uppercase;
            cursor: pointer;
            font-family: inherit;
        }
        .adm-btn:hover { background: #27272a; }

        .adm-table { width: 100%; border-collapse: collapse; font-size: 13px; }
        .adm-table th, .adm-table td { padding: 12px 10px; border-bottom: 1px solid #f4f4f5; text-align: left; vertical-align: middle; }
        .adm-table th { background: #fafafa; font-size: 11px; font-weight: 800; text-transform: uppercase; letter-spacing: 0.8px; color: #71717a; }
        .status-select {
            padding: 6px 8px;
            border: 1px solid #0a0a0a;
            font-family: inherit;
            font-size: 12px;
            font-weight: 700;
        }
        .btn-save-st {
            padding: 6px 12px;
            background: #0a0a0a;
            color: #ffffff;
            border: none;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            cursor: pointer;
            font-family: inherit;
        }

        @media (max-width: 1024px) {
            .kpi-grid { grid-template-columns: repeat(2, 1fr); }
            .adm-prod-grid { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <div class="adm-wrap">
        <div class="adm-top">
            <h1>LENINN&reg; Admin Dashboard</h1>
            <a href="HomeServlet" style="color:#52525b; font-size:13px; font-weight:700; text-decoration:none;">&larr; Xem cửa hàng</a>
        </div>

        <!-- 4 KPI STATS CARDS -->
        <div class="kpi-grid">
            <div class="kpi-card dark">
                <div class="kpi-label">Tổng Doanh Thu</div>
                <div class="kpi-value"><%= nf.format(totalRevenue) %> &#8363;</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Tổng Đơn Hàng</div>
                <div class="kpi-value"><%= (allOrders != null) ? allOrders.size() : 0 %></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Đơn Chờ Xác Nhận</div>
                <div class="kpi-value" style="color:<%= pendingOrders > 0 ? "#dc2626" : "#0a0a0a" %>;"><%= pendingOrders %></div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Sản Phẩm / Tồn Kho</div>
                <div class="kpi-value"><%= (list != null) ? list.size() : 0 %> <span style="font-size:14px; color:#71717a; font-weight:600;">(<%= totalStock %> sp)</span></div>
            </div>
        </div>

        <!-- NAVIGATION TABS -->
        <div class="adm-tabs">
            <a href="AdminProductServlet?tab=products" class="adm-tab <%= "products".equals(activeTab) ? "active" : "" %>">Quản Lý Sản Phẩm (<%= (list != null) ? list.size() : 0 %>)</a>
            <a href="AdminProductServlet?tab=orders" class="adm-tab <%= "orders".equals(activeTab) ? "active" : "" %>">Quản Lý Đơn Hàng (<%= (allOrders != null) ? allOrders.size() : 0 %>)</a>
            <a href="AdminProductServlet?tab=users" class="adm-tab <%= "users".equals(activeTab) ? "active" : "" %>">Quản Lý Tài Khoản (<%= (allUsers != null) ? allUsers.size() : 0 %>)</a>
        </div>

        <% if ("users".equals(activeTab)) { %>
            <% if (request.getAttribute("adminUserSuccess") != null) { %>
                <div style="padding:12px 16px; margin-bottom:18px; background:#ecfdf5; color:#065f46; border:1px solid #a7f3d0; font-size:13px; font-weight:700;">
                    <%= request.getAttribute("adminUserSuccess") %>
                </div>
            <% } %>
            <% if (request.getAttribute("adminUserError") != null) { %>
                <div style="padding:12px 16px; margin-bottom:18px; background:#fef2f2; color:#dc2626; border:1px solid #fecaca; font-size:13px; font-weight:700;">
                    <%= request.getAttribute("adminUserError") %>
                </div>
            <% } %>
            <div class="adm-prod-grid">
                <div class="adm-panel">
                    <h3>Tạo Tài Khoản Mới</h3>
                    <form action="AdminProductServlet" method="POST" class="adm-form">
                        <input type="hidden" name="action" value="createUser" />
                        <label>Tên đăng nhập</label>
                        <input type="text" name="username" placeholder="VD: khach02" required />
                        <label>Mật khẩu</label>
                        <input type="password" name="password" placeholder="Ít nhất 4 ký tự" minlength="4" required />
                        <label>Họ và tên</label>
                        <input type="text" name="fullname" placeholder="VD: Nguyễn Văn A" required />
                        <label>Địa chỉ</label>
                        <input type="text" name="address" placeholder="VD: Đà Nẵng" required />
                        <label>Vai trò (Role)</label>
                        <select name="role">
                            <option value="CUSTOMER">Khách hàng (CUSTOMER)</option>
                            <option value="ADMIN">Quản trị viên (ADMIN)</option>
                        </select>
                        <button type="submit" class="adm-btn">Tạo Tài Khoản</button>
                    </form>
                </div>

                <div class="adm-panel">
                    <h3>Danh Sách Tài Khoản &amp; Phân Quyền</h3>
                    <div style="overflow-x:auto;">
                        <table class="adm-table">
                            <thead>
                                <tr>
                                    <th>Username</th>
                                    <th>Họ Tên &amp; Địa Chỉ</th>
                                    <th>Vai Trò</th>
                                    <th>Trạng Thái</th>
                                    <th>Phân Quyền</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (allUsers != null) {
                                    for (User u : allUsers) {
                                        boolean isSelf = currentUser.getUsername().equalsIgnoreCase(u.getUsername());
                                %>
                                    <tr>
                                        <td>
                                            <strong><%= u.getUsername() %></strong>
                                            <% if (isSelf) { %><span style="font-size:11px; color:#16a34a; font-weight:700;"> (Bạn)</span><% } %>
                                        </td>
                                        <td>
                                            <strong><%= u.getFullname() %></strong><br/>
                                            <span style="font-size:12px; color:#52525b;"><%= u.getAddress() %></span>
                                        </td>
                                        <td>
                                            <span style="padding:4px 8px; font-size:11px; font-weight:800; background:<%= u.isAdmin() ? "#0a0a0a" : "#f4f4f5" %>; color:<%= u.isAdmin() ? "#ffffff" : "#0a0a0a" %>;">
                                                <%= u.getRole() %>
                                            </span>
                                        </td>
                                        <td>
                                            <span style="font-size:12px; font-weight:700; color:<%= u.isActive() ? "#16a34a" : "#dc2626" %>;">
                                                <%= u.isActive() ? "Hoạt động" : "Đã khóa" %>
                                            </span>
                                        </td>
                                        <td>
                                            <form action="AdminProductServlet" method="POST" style="display:flex; gap:6px; align-items:center; flex-wrap:wrap;">
                                                <input type="hidden" name="action" value="updateUserRole" />
                                                <input type="hidden" name="username" value="<%= u.getUsername() %>" />
                                                <select name="role" class="status-select" <%= isSelf ? "disabled" : "" %>>
                                                    <option value="CUSTOMER" <%= !u.isAdmin() ? "selected" : "" %>>CUSTOMER</option>
                                                    <option value="ADMIN" <%= u.isAdmin() ? "selected" : "" %>>ADMIN</option>
                                                </select>
                                                <select name="active" class="status-select" <%= isSelf ? "disabled" : "" %>>
                                                    <option value="1" <%= u.isActive() ? "selected" : "" %>>Mở khóa</option>
                                                    <option value="0" <%= !u.isActive() ? "selected" : "" %>>Khóa</option>
                                                </select>
                                                <% if (!isSelf) { %>
                                                    <button type="submit" class="btn-save-st">Lưu</button>
                                                <% } else { %>
                                                    <span style="font-size:11px; color:#71717a;">Đang dùng</span>
                                                <% } %>
                                            </form>
                                        </td>
                                    </tr>
                                <% } } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        <% } else if ("orders".equals(activeTab)) { %>
            <div class="adm-panel">
                <h3>Danh Sách Toàn Bộ Đơn Hàng</h3>
                <div style="overflow-x:auto;">
                    <table class="adm-table">
                        <thead>
                            <tr>
                                <th>Mã</th>
                                <th>Khách Hàng</th>
                                <th>Chi Tiết Sản Phẩm</th>
                                <th>Voucher / Tổng Tiền</th>
                                <th>Ngày Đặt</th>
                                <th>Trạng Thái Đơn Hàng</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (allOrders != null) {
                                for (Order o : allOrders) { %>
                                <tr>
                                    <td><strong>#<%= o.getId() %></strong></td>
                                    <td>
                                        <strong><%= o.getCustomerName() %></strong> (<%= o.getUsername() %>)<br/>
                                        <span style="font-size:12px; color:#52525b;"><%= o.getPhone() %> &mdash; <%= o.getShippingAddress() %></span>
                                    </td>
                                    <td>
                                        <% for (OrderDetail d : o.getDetails()) { %>
                                            <div style="margin-bottom:4px;">&bull; <%= d.getProductName() %> [<strong><%= d.getSize() %></strong> / <%= d.getColor() %>] &times;<%= d.getQuantity() %></div>
                                        <% } %>
                                    </td>
                                    <td>
                                        <% if (o.getVoucherCode() != null && !o.getVoucherCode().isEmpty()) { %>
                                            <div style="font-size:11.5px; color:#16a34a; font-weight:700;">Mã <%= o.getVoucherCode() %> (&minus;<%= nf.format(o.getDiscountAmount()) %>₫)</div>
                                        <% } %>
                                        <strong style="font-size:14px;"><%= nf.format(o.getTotalAmount()) %> &#8363;</strong>
                                    </td>
                                    <td style="white-space:nowrap; font-size:12px; color:#71717a;"><%= (o.getCreatedAt() != null) ? sdf.format(o.getCreatedAt()) : "" %></td>
                                    <td>
                                        <form action="AdminProductServlet" method="POST" style="display:flex; gap:6px; align-items:center;">
                                            <input type="hidden" name="action" value="updateOrderStatus" />
                                            <input type="hidden" name="orderId" value="<%= o.getId() %>" />
                                            <select name="status" class="status-select">
                                                <option value="CHỜ XÁC NHẬN" <%= "CHỜ XÁC NHẬN".equals(o.getStatus()) ? "selected" : "" %>>CHỜ XÁC NHẬN</option>
                                                <option value="ĐANG GIAO" <%= "ĐANG GIAO".equals(o.getStatus()) ? "selected" : "" %>>ĐANG GIAO</option>
                                                <option value="HOÀN THÀNH" <%= "HOÀN THÀNH".equals(o.getStatus()) ? "selected" : "" %>>HOÀN THÀNH</option>
                                                <option value="ĐÃ HỦY" <%= "ĐÃ HỦY".equals(o.getStatus()) ? "selected" : "" %>>ĐÃ HỦY</option>
                                            </select>
                                            <button type="submit" class="btn-save-st">Lưu</button>
                                        </form>
                                    </td>
                                </tr>
                            <% } } %>
                        </tbody>
                    </table>
                </div>
            </div>
        <% } else { %>
            <div class="adm-prod-grid">
                <div class="adm-panel">
                    <h3><%= (editP != null) ? "Sửa Sản Phẩm #" + editP.getId() : "Thêm Sản Phẩm Mới" %></h3>
                    <form action="AdminProductServlet" method="POST" class="adm-form">
                        <input type="hidden" name="id" value="<%= (editP != null) ? editP.getId() : "" %>" />
                        <label>Tên sản phẩm</label>
                        <input type="text" name="name" value="<%= (editP != null) ? editP.getName() : "" %>" placeholder="VD: LENINN® Boxy Tee 280GSM" required />

                        <div class="adm-form-2col">
                            <div>
                                <label>Danh mục</label>
                                <select name="category">
                                    <option value="Áo Thun" <%= (editP != null && "Áo Thun".equals(editP.getCategory())) ? "selected" : "" %>>Áo Thun</option>
                                    <option value="Baby Tee" <%= (editP != null && "Baby Tee".equals(editP.getCategory())) ? "selected" : "" %>>Baby Tee</option>
                                    <option value="Hoodie &amp; Jacket" <%= (editP != null && "Hoodie & Jacket".equals(editP.getCategory())) ? "selected" : "" %>>Hoodie &amp; Jacket</option>
                                    <option value="Quần" <%= (editP != null && "Quần".equals(editP.getCategory())) ? "selected" : "" %>>Quần</option>
                                    <option value="Phụ Kiện" <%= (editP != null && "Phụ Kiện".equals(editP.getCategory())) ? "selected" : "" %>>Phụ Kiện</option>
                                </select>
                            </div>
                            <div>
                                <label>Nhãn (Badge)</label>
                                <select name="badge">
                                    <option value="" <%= (editP == null || "".equals(editP.getBadge())) ? "selected" : "" %>>Không có</option>
                                    <option value="NEW" <%= (editP != null && "NEW".equals(editP.getBadge())) ? "selected" : "" %>>NEW</option>
                                    <option value="BEST SELLER" <%= (editP != null && "BEST SELLER".equals(editP.getBadge())) ? "selected" : "" %>>BEST SELLER</option>
                                    <option value="SALE" <%= (editP != null && "SALE".equals(editP.getBadge())) ? "selected" : "" %>>SALE</option>
                                    <option value="LIMITED" <%= (editP != null && "LIMITED".equals(editP.getBadge())) ? "selected" : "" %>>LIMITED</option>
                                </select>
                            </div>
                        </div>

                        <div class="adm-form-2col">
                            <div>
                                <label>Giá bán (VNĐ)</label>
                                <input type="number" name="price" value="<%= (editP != null) ? (long)editP.getPrice() : "" %>" required />
                            </div>
                            <div>
                                <label>Giá gốc (nếu sale)</label>
                                <input type="number" name="originalPrice" value="<%= (editP != null && editP.getOriginalPrice() > 0) ? (long)editP.getOriginalPrice() : 0 %>" />
                            </div>
                        </div>

                        <div class="adm-form-2col">
                            <div>
                                <label>Size (cách dấu phẩy)</label>
                                <input type="text" name="sizes" value="<%= (editP != null) ? editP.getSizes() : "S,M,L,XL" %>" required />
                            </div>
                            <div>
                                <label>Tồn kho</label>
                                <input type="number" name="stock" value="<%= (editP != null) ? editP.getStock() : 25 %>" required />
                            </div>
                        </div>

                        <label>Màu sắc (cách dấu phẩy)</label>
                        <input type="text" name="colors" value="<%= (editP != null) ? editP.getColors() : "Đen,Trắng" %>" required />

                        <label>Link ảnh sản phẩm (URL, nhiều ảnh ngăn cách bằng dấu |)</label>
                        <input type="text" name="image" value="<%= (editP != null) ? editP.getRawImage() : "https://images.unsplash.com/photo-1583743814966-8936f5b7be1a?auto=format&fit=crop&w=800&q=80" %>" required />

                        <label>Mô tả chất liệu &amp; phom dáng</label>
                        <textarea name="description" rows="3" required><%= (editP != null) ? editP.getDescription() : "" %></textarea>

                        <button type="submit" class="adm-btn"><%= (editP != null) ? "Lưu Thay Đổi" : "Thêm Sản Phẩm" %></button>
                        <% if (editP != null) { %>
                            <a href="AdminProductServlet" style="display:block; text-align:center; margin-top:10px; color:#71717a; font-size:13px; text-decoration:none;">Hủy sửa</a>
                        <% } %>
                    </form>
                </div>

                <div class="adm-panel">
                    <h3>Danh Sách Sản Phẩm Trong Kho</h3>
                    <div style="overflow-x:auto;">
                        <table class="adm-table">
                            <thead>
                                <tr>
                                    <th>ID</th>
                                    <th>Ảnh</th>
                                    <th>Sản Phẩm</th>
                                    <th>Size / Màu</th>
                                    <th>Giá Bán</th>
                                    <th>Kho</th>
                                    <th>Thao Tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% if (list != null) {
                                    for (Product p : list) { %>
                                    <tr>
                                        <td>#<%= p.getId() %></td>
                                        <td><img src="<%= p.getImage() %>" style="width:46px; height:58px; object-fit:cover; background:#f4f4f5;" /></td>
                                        <td>
                                            <strong><%= p.getName() %></strong>
                                            <div style="font-size:11.5px; color:#71717a;"><%= p.getCategory() %> <%= (p.getBadge() != null && !p.getBadge().isEmpty()) ? "• " + p.getBadge() : "" %></div>
                                        </td>
                                        <td style="font-size:12px; color:#52525b;"><%= p.getSizes() %><br/><%= p.getColors() %></td>
                                        <td style="white-space:nowrap;">
                                            <strong><%= nf.format(p.getPrice()) %> &#8363;</strong>
                                            <% if (p.getOriginalPrice() > p.getPrice()) { %>
                                                <div style="font-size:11px; color:#a1a1aa; text-decoration:line-through;"><%= nf.format(p.getOriginalPrice()) %> &#8363;</div>
                                            <% } %>
                                        </td>
                                        <td>
                                            <% if (p.getStock() <= 0) { %>
                                                <span style="display:inline-block; padding:3px 7px; font-size:11px; font-weight:800; background:#fee2e2; color:#991b1b;">Hết hàng (0)</span>
                                            <% } else if (p.getStock() <= 5) { %>
                                                <span style="display:inline-block; padding:3px 7px; font-size:11px; font-weight:800; background:#fef3c7; color:#92400e;">Sắp hết (<%= p.getStock() %>)</span>
                                            <% } else { %>
                                                <span style="display:inline-block; padding:3px 7px; font-size:11px; font-weight:800; background:#ecfdf5; color:#065f46;">Còn <%= p.getStock() %></span>
                                            <% } %>
                                            <div style="display:flex; gap:4px; margin-top:5px;">
                                                <form action="AdminProductServlet" method="POST" style="margin:0;">
                                                    <input type="hidden" name="action" value="quickStock" />
                                                    <input type="hidden" name="id" value="<%= p.getId() %>" />
                                                    <input type="hidden" name="delta" value="10" />
                                                    <button type="submit" style="padding:2px 6px; font-size:10px; font-weight:700; border:1px solid #d4d4d8; background:#fff; cursor:pointer;" title="Nhập thêm +10">+10</button>
                                                </form>
                                                <% if (p.getStock() > 0) { %>
                                                    <form action="AdminProductServlet" method="POST" style="margin:0;">
                                                        <input type="hidden" name="action" value="quickStock" />
                                                        <input type="hidden" name="id" value="<%= p.getId() %>" />
                                                        <input type="hidden" name="stockValue" value="0" />
                                                        <button type="submit" style="padding:2px 6px; font-size:10px; font-weight:700; border:1px solid #fecaca; color:#dc2626; background:#fff; cursor:pointer;" title="Đặt hết hàng">Hết</button>
                                                    </form>
                                                <% } %>
                                            </div>
                                        </td>
                                        <td style="white-space:nowrap;">
                                            <a href="AdminProductServlet?action=edit&id=<%= p.getId() %>" style="color:#0a0a0a; font-weight:800; text-decoration:none;">Sửa</a> |
                                            <a href="AdminProductServlet?action=delete&id=<%= p.getId() %>" onclick="return confirm('Xóa sản phẩm này?');" style="color:#dc2626; font-weight:700; text-decoration:none;">Xóa</a>
                                        </td>
                                    </tr>
                                <% } } %>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        <% } %>
    </div>

    <jsp:include page="footer.jsp" />
</body>
</html>
