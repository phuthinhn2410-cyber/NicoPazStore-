package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import model.bean.Product;

public class WishlistDAO {

    public Set<Integer> getWishlistProductIds(String username) {
        Set<Integer> ids = new HashSet<>();
        if (username == null || username.trim().isEmpty()) return ids;
        String sql = "SELECT product_id FROM wishlist WHERE username = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getInt("product_id"));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return ids;
    }

    public List<Product> getWishlistProducts(String username) {
        List<Product> list = new ArrayList<>();
        if (username == null || username.trim().isEmpty()) return list;
        String sql = "SELECT p.* FROM products p INNER JOIN wishlist w ON p.id = w.product_id WHERE w.username = ? ORDER BY w.id DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, username);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Product(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("category"),
                        rs.getDouble("price"),
                        rs.getDouble("original_price"),
                        rs.getInt("stock"),
                        rs.getString("image"),
                        rs.getString("sizes"),
                        rs.getString("colors"),
                        rs.getString("badge"),
                        rs.getString("description")
                    ));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean toggleWishlist(String username, int productId) {
        String checkSql = "SELECT id FROM wishlist WHERE username = ? AND product_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement checkPs = conn.prepareStatement(checkSql)) {
            checkPs.setString(1, username);
            checkPs.setInt(2, productId);
            boolean exists = false;
            try (ResultSet rs = checkPs.executeQuery()) {
                exists = rs.next();
            }
            if (exists) {
                try (PreparedStatement delPs = conn.prepareStatement("DELETE FROM wishlist WHERE username = ? AND product_id = ?")) {
                    delPs.setString(1, username);
                    delPs.setInt(2, productId);
                    delPs.executeUpdate();
                }
                return false; // removed
            } else {
                try (PreparedStatement insPs = conn.prepareStatement("INSERT INTO wishlist(username, product_id) VALUES(?, ?)")) {
                    insPs.setString(1, username);
                    insPs.setInt(2, productId);
                    insPs.executeUpdate();
                }
                return true; // added
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
