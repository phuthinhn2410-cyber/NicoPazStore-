<%@page import="java.text.NumberFormat"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Locale"%>
<%@page import="java.util.List"%>
<%@page import="model.bean.Order"%>
<%@page import="model.bean.OrderDetail"%>
<%@page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    List<Order> orders = (List<Order>) request.getAttribute("orders");
    NumberFormat nf = NumberFormat.getInstance(new Locale("vi", "VN"));
    SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy HH:mm");
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đơn Hàng Của Tôi — LENINN&reg; STUDIO</title>
    <style>
        body { background: #fafafa; margin: 0; color: #0a0a0a; }
        .ord-wrap { max-width: 1080px; margin: 36px auto 72px; padding: 0 24px; }
        .ord-head {
            display: flex; justify-content: space-between; align-items: baseline;
            padding-bottom: 16px; border-bottom: 2px solid #0a0a0a; margin-bottom: 26px;
        }
        .ord-head h1 { margin: 0; font-size: 24px; font-weight: 800; letter-spacing: 2px; text-transform: uppercase; }
        .ord-card {
            background: #ffffff;
            border: 1px solid #e4e4e7;
            margin-bottom: 20px;
        }
        .ord-top {
            padding: 16px 22px;
            background: #fafafa;
            border-bottom: 1px solid #e4e4e7;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }
        .ord-id { font-size: 14px; font-weight: 800; letter-spacing: 0.8px; }
        .ord-date { font-size: 12.5px; color: #71717a; margin-left: 10px; }
        .status-pill {
            padding: 5px 12px;
            font-size: 11px;
            font-weight: 800;
            letter-spacing: 1px;
            text-transform: uppercase;
        }
        .st-pending { background: #fef3c7; color: #92400e; }
        .st-shipping { background: #dbeafe; color: #1e40af; }
        .st-done { background: #dcfce7; color: #166534; }
        .st-cancel { background: #fee2e2; color: #991b1b; }

        .ord-body { padding: 18px 22px; }
        .ord-table { width: 100%; border-collapse: collapse; font-size: 13.5px; margin-bottom: 14px; }
        .ord-table th, .ord-table td { padding: 10px 8px; border-bottom: 1px solid #f4f4f5; text-align: left; }
        .ord-table th { font-size: 11px; text-transform: uppercase; color: #71717a; letter-spacing: 0.8px; }
        .ord-foot {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            padding-top: 12px;
            border-top: 1px solid #e4e4e7;
        }
        .ord-addr { font-size: 13px; color: #52525b; }
        .ord-total { font-size: 17px; font-weight: 800; }
        .btn-cancel {
            display: inline-block;
            margin-left: 12px;
            padding: 7px 14px;
            border: 1px solid #dc2626;
            color: #dc2626;
            text-decoration: none;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
        }
        .btn-cancel:hover { background: #dc2626; color: #ffffff; }
    </style>
</head>
<body>
    <jsp:include page="header.jsp" />

    <div class="ord-wrap">
        <div class="ord-head">
            <h1>Đơn Hàng Của Tôi</h1>
            <a href="HomeServlet#shop" style="color:#52525b; font-size:13px; font-weight:700; text-decoration:none;">&larr; Tiếp tục mua sắm</a>
        </div>

        <% if (orders == null || orders.isEmpty()) { %>
            <div class="ord-card" style="padding:52px 20px; text-align:center; color:#71717a;">
                <p style="margin:0 0 18px;">Bạn chưa có đơn hàng nào tại LENINN&reg; Studio.</p>
                <a href="HomeServlet#shop" style="display:inline-block; padding:12px 26px; background:#0a0a0a; color:#ffffff; text-decoration:none; font-size:12px; font-weight:800; letter-spacing:1.5px; text-transform:uppercase;">Mua Sắm Ngay</a>
            </div>
        <% } else { %>
            <% for (Order o : orders) {
                String stClass = "st-pending";
                if ("ĐANG GIAO".equals(o.getStatus())) stClass = "st-shipping";
                else if ("HOÀN THÀNH".equals(o.getStatus())) stClass = "st-done";
                else if ("ĐÃ HỦY".equals(o.getStatus())) stClass = "st-cancel";
            %>
                <div class="ord-card">
                    <div class="ord-top">
                        <div>
                            <span class="ord-id">ĐƠN HÀNG #<%= o.getId() %></span>
                            <span class="ord-date"><%= (o.getCreatedAt() != null) ? sdf.format(o.getCreatedAt()) : "" %></span>
                        </div>
                        <div>
                            <span class="status-pill <%= stClass %>"><%= o.getStatus() %></span>
                            <% if ("CHỜ XÁC NHẬN".equals(o.getStatus())) { %>
                                <a href="OrderServlet?action=cancel&id=<%= o.getId() %>" class="btn-cancel" onclick="return confirm('Bạn chắc chắn muốn hủy đơn hàng #<%= o.getId() %>?');">Hủy Đơn</a>
                            <% } %>
                        </div>
                    </div>
                    <div class="ord-body">
                        <table class="ord-table">
                            <thead>
                                <tr>
                                    <th>Sản phẩm</th>
                                    <th>Phân loại</th>
                                    <th>SL</th>
                                    <th>Đơn giá</th>
                                    <th>Thành tiền</th>
                                </tr>
                            </thead>
                            <tbody>
                                <% for (OrderDetail d : o.getDetails()) { %>
                                    <tr>
                                        <td><a href="ProductDetailServlet?id=<%= d.getProductId() %>" style="color:#0a0a0a; font-weight:700; text-decoration:none;"><%= d.getProductName() %></a></td>
                                        <td>Size <strong><%= d.getSize() %></strong> &bull; <%= d.getColor() %></td>
                                        <td>&times;<%= d.getQuantity() %></td>
                                        <td><%= nf.format(d.getPrice()) %> &#8363;</td>
                                        <td style="font-weight:700;"><%= nf.format(d.getSubtotal()) %> &#8363;</td>
                                    </tr>
                                <% } %>
                            </tbody>
                        </table>

                        <div class="ord-foot">
                            <div class="ord-addr">
                                <strong>Giao tới:</strong> <%= o.getCustomerName() %> (<%= o.getPhone() %>) &mdash; <%= o.getShippingAddress() %>
                                <% if (o.getVoucherCode() != null && !o.getVoucherCode().isEmpty()) { %>
                                    <div style="color:#16a34a; font-weight:700; margin-top:4px;">Đã dùng mã <%= o.getVoucherCode() %> (&minus;<%= nf.format(o.getDiscountAmount()) %> &#8363;)</div>
                                <% } %>
                            </div>
                            <div class="ord-total">Tổng thanh toán: <%= nf.format(o.getTotalAmount()) %> &#8363;</div>
                        </div>
                    </div>
                </div>
            <% } %>
        <% } %>
    </div>

    <jsp:include page="footer.jsp" />
</body>
</html>
