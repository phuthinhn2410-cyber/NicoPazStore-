<%@page import="java.text.NumberFormat"%>
<%@page import="java.util.Locale"%>
<%@page import="java.util.List"%>
<%@page import="model.bean.CartItem"%>
<%@page import="model.bean.User"%>
<%@page import="model.bean.Voucher"%>
<%@page import="model.dao.VoucherDAO"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    User currentUser = (User) session.getAttribute("currentUser");
    Voucher appliedVoucher = (Voucher) session.getAttribute("appliedVoucher");
    String voucherMsgSuccess = (String) session.getAttribute("voucherMsgSuccess");
    String voucherMsgError = (String) session.getAttribute("voucherMsgError");
    String cartError = (String) session.getAttribute("cartError");
    session.removeAttribute("voucherMsgSuccess");
    session.removeAttribute("voucherMsgError");
    session.removeAttribute("cartError");

    List<Voucher> activeVouchers = new VoucherDAO().getActiveVouchers();
    NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));

    double subtotal = 0;
    if (cart != null) {
        for (CartItem item : cart) subtotal += item.getSubtotal();
    }
    double discount = 0;
    if (appliedVoucher != null && subtotal >= appliedVoucher.getMinOrder()) {
        discount = appliedVoucher.calculateDiscount(subtotal);
    } else if (appliedVoucher != null && subtotal < appliedVoucher.getMinOrder()) {
        session.removeAttribute("appliedVoucher");
        appliedVoucher = null;
    }
    double finalTotal = Math.max(0, subtotal - discount);
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Giỏ Hàng &amp; Thanh Toán — LENINN&reg; STUDIO</title>
    <style>
        body { background: #fafafa; margin: 0; color: #0a0a0a; }
        .cart-wrap {
            max-width: 1240px;
            margin: 36px auto 72px;
            padding: 0 24px;
        }
        .cart-head {
            display: flex;
            justify-content: space-between;
            align-items: baseline;
            padding-bottom: 16px;
            border-bottom: 2px solid #0a0a0a;
            margin-bottom: 28px;
        }
        .cart-head h1 {
            margin: 0;
            font-size: 24px;
            font-weight: 800;
            letter-spacing: 2px;
            text-transform: uppercase;
        }
        .cart-head a { color: #52525b; font-size: 13px; font-weight: 700; text-decoration: none; }
        .cart-head a:hover { color: #0a0a0a; }

        .cart-layout {
            display: grid;
            grid-template-columns: 1.55fr 1fr;
            gap: 28px;
            align-items: start;
        }
        .panel {
            background: #ffffff;
            border: 1px solid #e4e4e7;
            padding: 26px;
        }
        .cart-row {
            display: grid;
            grid-template-columns: 84px 1fr auto;
            gap: 18px;
            padding: 18px 0;
            border-bottom: 1px solid #f4f4f5;
            align-items: center;
        }
        .cart-row:last-child { border-bottom: none; }
        .cart-row img {
            width: 84px;
            height: 104px;
            object-fit: cover;
            background: #f4f4f5;
        }
        .item-title {
            font-size: 14.5px;
            font-weight: 700;
            color: #0a0a0a;
            text-decoration: none;
            display: block;
            margin-bottom: 6px;
        }
        .item-meta {
            display: flex;
            gap: 8px;
            margin-bottom: 10px;
            flex-wrap: wrap;
        }
        .meta-tag {
            font-size: 11px;
            font-weight: 700;
            padding: 3px 8px;
            background: #f4f4f5;
            border: 1px solid #e4e4e7;
            text-transform: uppercase;
        }
        .qty-form { display: inline-flex; gap: 6px; align-items: center; }
        .qty-form input {
            width: 56px;
            padding: 6px;
            border: 1px solid #d4d4d8;
            text-align: center;
            font-family: inherit;
            font-weight: 700;
        }
        .btn-mini {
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
        .item-right { text-align: right; }
        .item-sub { font-size: 15px; font-weight: 800; margin-bottom: 10px; }
        .item-del { color: #dc2626; font-size: 12px; font-weight: 700; text-decoration: none; }

        /* SUMMARY & VOUCHER */
        .summary-title {
            margin: 0 0 18px;
            font-size: 15px;
            font-weight: 800;
            letter-spacing: 1.4px;
            text-transform: uppercase;
            padding-bottom: 12px;
            border-bottom: 1px solid #e4e4e7;
        }
        .voucher-form { display: flex; gap: 8px; margin-bottom: 10px; }
        .voucher-form input {
            flex: 1;
            padding: 10px 12px;
            border: 1px solid #d4d4d8;
            font-family: inherit;
            font-size: 13px;
            text-transform: uppercase;
            font-weight: 700;
            outline: none;
        }
        .voucher-form button {
            padding: 10px 16px;
            background: #0a0a0a;
            color: #ffffff;
            border: none;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 1px;
            text-transform: uppercase;
            cursor: pointer;
            font-family: inherit;
        }
        .voucher-chips { display: flex; gap: 6px; flex-wrap: wrap; margin-bottom: 18px; }
        .v-chip {
            border: 1px dashed #71717a;
            background: #fafafa;
            padding: 4px 9px;
            font-size: 11px;
            font-weight: 700;
            cursor: pointer;
            font-family: inherit;
        }
        .v-chip:hover { background: #0a0a0a; color: #ffffff; border-color: #0a0a0a; }

        .sum-line {
            display: flex;
            justify-content: space-between;
            font-size: 14px;
            margin-bottom: 10px;
            color: #3f3f46;
        }
        .sum-line.discount { color: #16a34a; font-weight: 700; }
        .sum-total {
            display: flex;
            justify-content: space-between;
            font-size: 18px;
            font-weight: 800;
            padding-top: 14px;
            margin-top: 14px;
            border-top: 1.5px solid #0a0a0a;
            margin-bottom: 22px;
        }

        .checkout-form label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.6px;
            margin-bottom: 5px;
        }
        .checkout-form input {
            width: 100%;
            padding: 10px 12px;
            border: 1px solid #d4d4d8;
            margin-bottom: 14px;
            font-family: inherit;
            font-size: 14px;
            box-sizing: border-box;
        }
        .btn-checkout {
            width: 100%;
            padding: 14px;
            background: #0a0a0a;
            color: #ffffff;
            border: none;
            font-size: 12.5px;
            font-weight: 800;
            letter-spacing: 2px;
            text-transform: uppercase;
            cursor: pointer;
            font-family: inherit;
        }
        .btn-checkout:hover { background: #27272a; }

        .alert { padding: 14px 18px; margin-bottom: 20px; font-size: 13.5px; font-weight: 600; }
        .alert-ok { background: #ecfdf5; color: #065f46; border: 1px solid #a7f3d0; }
        .alert-err { background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; }

        @media (max-width: 900px) {
            .cart-layout { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <div class="cart-wrap">
        <div class="cart-head">
            <h1>Giỏ Hàng (<%= (cart != null) ? cart.size() : 0 %>)</h1>
            <a href="HomeServlet#shop">&larr; Tiếp tục mua sắm</a>
        </div>

        <% if (request.getAttribute("orderSuccess") != null) { %>
            <div class="alert alert-ok">
                <%= request.getAttribute("orderSuccess") %>
                &nbsp;&bull;&nbsp;<a href="OrderServlet" style="color:#065f46; text-decoration:underline;">Xem lịch sử đơn hàng &rarr;</a>
            </div>
        <% } %>
        <% if (request.getAttribute("orderError") != null) { %>
            <div class="alert alert-err"><%= request.getAttribute("orderError") %></div>
        <% } %>
        <% if (cartError != null) { %>
            <div class="alert alert-err"><%= cartError %></div>
        <% } %>
        <% if (voucherMsgSuccess != null) { %>
            <div class="alert alert-ok"><%= voucherMsgSuccess %></div>
        <% } %>
        <% if (voucherMsgError != null) { %>
            <div class="alert alert-err"><%= voucherMsgError %></div>
        <% } %>

        <% if (cart == null || cart.isEmpty()) { %>
            <div class="panel" style="text-align:center; padding:56px 20px;">
                <p style="font-size:15px; color:#52525b; margin:0 0 20px;">Giỏ hàng LENINN&reg; của bạn đang trống.</p>
                <a href="HomeServlet#shop" class="btn-mini" style="padding:13px 28px; text-decoration:none;">Khám Phá Bộ Sưu Tập</a>
            </div>
        <% } else { %>
            <div class="cart-layout">
                <div class="panel">
                    <% for (int i = 0; i < cart.size(); i++) {
                        CartItem item = cart.get(i);
                    %>
                        <div class="cart-row">
                            <a href="ProductDetailServlet?id=<%= item.getProduct().getId() %>">
                                <img src="<%= item.getProduct().getImage() %>" alt="<%= item.getProduct().getName() %>" />
                            </a>
                            <div>
                                <a href="ProductDetailServlet?id=<%= item.getProduct().getId() %>" class="item-title"><%= item.getProduct().getName() %></a>
                                <div class="item-meta">
                                    <span class="meta-tag">Size: <%= item.getSize() %></span>
                                    <span class="meta-tag">Màu: <%= item.getColor() %></span>
                                    <span class="meta-tag"><%= nf.format(item.getProduct().getPrice()) %> &#8363;</span>
                                    <% if (item.getProduct().getStock() <= 0) { %>
                                        <span class="meta-tag" style="background:#fee2e2; color:#991b1b;">Hết hàng</span>
                                    <% } else { %>
                                        <span class="meta-tag" style="background:#ecfdf5; color:#065f46;">Kho còn <%= item.getProduct().getStock() %></span>
                                    <% } %>
                                </div>
                                <form action="CartServlet" method="POST" class="qty-form">
                                    <input type="hidden" name="action" value="update" />
                                    <input type="hidden" name="index" value="<%= i %>" />
                                    <input type="number" name="quantity" value="<%= item.getQuantity() %>" min="1" max="<%= Math.max(1, item.getProduct().getStock()) %>" />
                                    <button type="submit" class="btn-mini">Cập nhật</button>
                                </form>
                            </div>
                            <div class="item-right">
                                <div class="item-sub"><%= nf.format(item.getSubtotal()) %> &#8363;</div>
                                <a href="CartServlet?action=remove&index=<%= i %>" class="item-del">Xóa</a>
                            </div>
                        </div>
                    <% } %>
                </div>

                <div class="panel" id="checkout">
                    <h3 class="summary-title">Tóm Tắt Đơn Hàng &amp; Voucher</h3>

                    <form action="CartServlet" method="POST" class="voucher-form" id="voucherForm">
                        <input type="hidden" name="action" value="applyVoucher" />
                        <input type="text" name="voucherCode" id="voucherInput"
                               placeholder="Nhập mã giảm giá (VD: NOIR10)"
                               value="<%= (appliedVoucher != null) ? appliedVoucher.getCode() : "" %>" />
                        <button type="submit">Áp Dụng</button>
                    </form>

                    <% if (activeVouchers != null && !activeVouchers.isEmpty()) { %>
                        <div class="voucher-chips">
                            <% for (Voucher v : activeVouchers) { %>
                                <button type="button" class="v-chip" onclick="useVoucher('<%= v.getCode() %>')"><%= v.getCode() %></button>
                            <% } %>
                            <% if (appliedVoucher != null) { %>
                                <a href="CartServlet?action=removeVoucher" style="font-size:11px; color:#dc2626; align-self:center; margin-left:4px;">Gỡ mã</a>
                            <% } %>
                        </div>
                    <% } %>

                    <div class="sum-line">
                        <span>Tạm tính</span>
                        <span><%= nf.format(subtotal) %> &#8363;</span>
                    </div>
                    <div class="sum-line">
                        <span>Phí vận chuyển</span>
                        <span>Miễn phí</span>
                    </div>
                    <% if (discount > 0 && appliedVoucher != null) { %>
                        <div class="sum-line discount">
                            <span>Giảm giá (<%= appliedVoucher.getCode() %>)</span>
                            <span>&minus;<%= nf.format(discount) %> &#8363;</span>
                        </div>
                    <% } %>
                    <div class="sum-total">
                        <span>Tổng thanh toán</span>
                        <span><%= nf.format(finalTotal) %> &#8363;</span>
                    </div>

                    <h3 class="summary-title" style="margin-top:8px;">Thông Tin Nhận Hàng</h3>
                    <% if (currentUser == null) { %>
                        <p style="font-size:14px; color:#52525b;">Vui lòng <a href="login.jsp" style="color:#0a0a0a; font-weight:800;">đăng nhập</a> để hoàn tất đặt hàng.</p>
                    <% } else { %>
                        <form action="CartServlet" method="POST" class="checkout-form">
                            <input type="hidden" name="action" value="checkout" />
                            <label>Họ và tên người nhận</label>
                            <input type="text" name="customerName" value="<%= currentUser.getFullname() %>" required />
                            <label>Địa chỉ giao hàng</label>
                            <input type="text" name="address" value="<%= currentUser.getAddress() %>" required />
                            <label>Số điện thoại</label>
                            <input type="text" name="phone" placeholder="Nhập SĐT liên hệ..." required />
                            <button type="submit" class="btn-checkout">Xác Nhận Đặt Hàng</button>
                        </form>
                    <% } %>
                </div>
            </div>
        <% } %>
    </div>

    <jsp:include page="footer.jsp" />

    <script>
        function useVoucher(code) {
            document.getElementById("voucherInput").value = code;
            document.getElementById("voucherForm").submit();
        }
    </script>
</body>
</html>
