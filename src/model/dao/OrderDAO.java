package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.bean.CartItem;
import model.bean.Order;
import model.bean.OrderDetail;

public class OrderDAO {

    private String lastError = null;

    public String getLastError() {
        return lastError;
    }

    public boolean saveOrder(String username, String customerName, String address, String phone, double totalAmount, List<CartItem> cart) {
        return saveOrder(username, customerName, address, phone, null, 0, totalAmount, cart) > 0;
    }

    public int saveOrder(String username, String customerName, String address, String phone,
                         String voucherCode, double discountAmount, double totalAmount, List<CartItem> cart) {
        lastError = null;
        if (cart == null || cart.isEmpty()) {
            lastError = "Giỏ hàng trống.";
            return 0;
        }

        String sqlLockProduct = "SELECT name, stock FROM products WHERE id = ? FOR UPDATE";
        String sqlOrder = "INSERT INTO orders(username, customer_name, shipping_address, phone, voucher_code, discount_amount, total_amount, status) VALUES(?, ?, ?, ?, ?, ?, ?, 'CHỜ XÁC NHẬN')";
        String sqlDetail = "INSERT INTO order_details(order_id, product_id, product_name, size, color, quantity, price) VALUES(?, ?, ?, ?, ?, ?, ?)";
        String sqlStock = "UPDATE products SET stock = stock - ? WHERE id = ?";

        Map<Integer, Integer> neededByProduct = new LinkedHashMap<>();
        for (CartItem item : cart) {
            int pid = item.getProduct().getId();
            neededByProduct.put(pid, neededByProduct.getOrDefault(pid, 0) + item.getQuantity());
        }

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            try (PreparedStatement psLock = conn.prepareStatement(sqlLockProduct)) {
                for (Map.Entry<Integer, Integer> entry : neededByProduct.entrySet()) {
                    psLock.setInt(1, entry.getKey());
                    try (ResultSet rs = psLock.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            lastError = "Có sản phẩm không còn tồn tại trong hệ thống.";
                            return 0;
                        }
                        String prodName = rs.getString("name");
                        int dbStock = rs.getInt("stock");
                        if (dbStock <= 0) {
                            conn.rollback();
                            lastError = "Sản phẩm \"" + prodName + "\" hiện đã hết hàng!";
                            return 0;
                        }
                        if (dbStock < entry.getValue()) {
                            conn.rollback();
                            lastError = "Sản phẩm \"" + prodName + "\" chỉ còn " + dbStock + " sản phẩm trong kho (bạn đang đặt " + entry.getValue() + ").";
                            return 0;
                        }
                    }
                }
            }

            int orderId = 0;
            try (PreparedStatement psOrder = conn.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS)) {
                psOrder.setString(1, username);
                psOrder.setString(2, customerName);
                psOrder.setString(3, address);
                psOrder.setString(4, phone);
                psOrder.setString(5, (voucherCode != null && !voucherCode.trim().isEmpty()) ? voucherCode.trim() : null);
                psOrder.setDouble(6, discountAmount);
                psOrder.setDouble(7, totalAmount);
                psOrder.executeUpdate();

                try (ResultSet rs = psOrder.getGeneratedKeys()) {
                    if (rs.next()) {
                        orderId = rs.getInt(1);
                    }
                }
            }

            try (PreparedStatement psDetail = conn.prepareStatement(sqlDetail)) {
                for (CartItem item : cart) {
                    psDetail.setInt(1, orderId);
                    psDetail.setInt(2, item.getProduct().getId());
                    psDetail.setString(3, item.getProduct().getName());
                    psDetail.setString(4, item.getSize());
                    psDetail.setString(5, item.getColor());
                    psDetail.setInt(6, item.getQuantity());
                    psDetail.setDouble(7, item.getProduct().getPrice());
                    psDetail.addBatch();
                }
                psDetail.executeBatch();
            }

            try (PreparedStatement psStock = conn.prepareStatement(sqlStock)) {
                for (Map.Entry<Integer, Integer> entry : neededByProduct.entrySet()) {
                    psStock.setInt(1, entry.getValue());
                    psStock.setInt(2, entry.getKey());
                    psStock.addBatch();
                }
                psStock.executeBatch();
            }

            conn.commit();
            ProductDAO.invalidateCache();
            return orderId;
        } catch (Exception e) {
            e.printStackTrace();
            lastError = "Có lỗi xảy ra khi đặt hàng, vui lòng thử lại!";
            try {
                if (conn != null) conn.rollback();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
            return 0;
        } finally {
            try {
                if (conn != null) conn.close();
            } catch (Exception ex) {
                ex.printStackTrace();
            }
        }
    }

    public List<Order> getOrdersByUsername(String username) {
        return fetchOrders("SELECT * FROM orders WHERE username = ? ORDER BY id DESC", username);
    }

    public List<Order> getAllOrders() {
        return fetchOrders("SELECT * FROM orders ORDER BY id DESC", null);
    }

    private List<Order> fetchOrders(String sql, String username) {
        List<Order> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            if (username != null) {
                ps.setString(1, username);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Order o = new Order();
                    o.setId(rs.getInt("id"));
                    o.setUsername(rs.getString("username"));
                    o.setCustomerName(rs.getString("customer_name"));
                    o.setShippingAddress(rs.getString("shipping_address"));
                    o.setPhone(rs.getString("phone"));
                    o.setVoucherCode(rs.getString("voucher_code"));
                    o.setDiscountAmount(rs.getDouble("discount_amount"));
                    o.setTotalAmount(rs.getDouble("total_amount"));
                    o.setStatus(rs.getString("status"));
                    o.setCreatedAt(rs.getTimestamp("created_at"));
                    o.setDetails(getOrderDetails(conn, o.getId()));
                    list.add(o);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    private List<OrderDetail> getOrderDetails(Connection conn, int orderId) {
        List<OrderDetail> details = new ArrayList<>();
        String sql = "SELECT * FROM order_details WHERE order_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, orderId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    OrderDetail d = new OrderDetail();
                    d.setId(rs.getInt("id"));
                    d.setOrderId(rs.getInt("order_id"));
                    d.setProductId(rs.getInt("product_id"));
                    d.setProductName(rs.getString("product_name"));
                    d.setSize(rs.getString("size"));
                    d.setColor(rs.getString("color"));
                    d.setQuantity(rs.getInt("quantity"));
                    d.setPrice(rs.getDouble("price"));
                    details.add(d);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return details;
    }

    private void adjustStockForOrder(Connection conn, int orderId, int sign) throws Exception {
        String sqlAdjust = (sign > 0)
                ? "UPDATE products SET stock = stock + ? WHERE id = ?"
                : "UPDATE products SET stock = GREATEST(0, stock - ?) WHERE id = ?";
        List<OrderDetail> details = getOrderDetails(conn, orderId);
        try (PreparedStatement ps = conn.prepareStatement(sqlAdjust)) {
            for (OrderDetail d : details) {
                ps.setInt(1, d.getQuantity());
                ps.setInt(2, d.getProductId());
                ps.addBatch();
            }
            ps.executeBatch();
        }
    }

    public boolean updateOrderStatus(int orderId, String newStatus) {
        if (newStatus == null) return false;
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            String oldStatus = null;
            try (PreparedStatement ps = conn.prepareStatement("SELECT status FROM orders WHERE id = ? FOR UPDATE")) {
                ps.setInt(1, orderId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        conn.rollback();
                        return false;
                    }
                    oldStatus = rs.getString("status");
                }
            }

            boolean updated;
            try (PreparedStatement ps = conn.prepareStatement("UPDATE orders SET status = ? WHERE id = ?")) {
                ps.setString(1, newStatus);
                ps.setInt(2, orderId);
                updated = ps.executeUpdate() > 0;
            }

            if (updated) {
                boolean wasCancelled = "ĐÃ HỦY".equals(oldStatus);
                boolean nowCancelled = "ĐÃ HỦY".equals(newStatus);
                if (!wasCancelled && nowCancelled) {
                    adjustStockForOrder(conn, orderId, +1);
                    ProductDAO.invalidateCache();
                } else if (wasCancelled && !nowCancelled) {
                    adjustStockForOrder(conn, orderId, -1);
                    ProductDAO.invalidateCache();
                }
            }

            conn.commit();
            return updated;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ignored) {}
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
        return false;
    }

    public boolean cancelOrderByCustomer(int orderId, String username) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            boolean cancelled;
            try (PreparedStatement ps = conn.prepareStatement(
                    "UPDATE orders SET status = 'ĐÃ HỦY' WHERE id = ? AND username = ? AND status = 'CHỜ XÁC NHẬN'")) {
                ps.setInt(1, orderId);
                ps.setString(2, username);
                cancelled = ps.executeUpdate() > 0;
            }

            if (cancelled) {
                adjustStockForOrder(conn, orderId, +1);
                ProductDAO.invalidateCache();
            }

            conn.commit();
            return cancelled;
        } catch (Exception e) {
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (Exception ignored) {}
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
        return false;
    }

    public double getTotalRevenue() {
        String sql = "SELECT COALESCE(SUM(total_amount), 0) FROM orders WHERE status <> 'ĐÃ HỦY'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getDouble(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    public int getPendingOrderCount() {
        String sql = "SELECT COUNT(*) FROM orders WHERE status = 'CHỜ XÁC NHẬN'";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }
}
