package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import model.bean.Product;

public class ProductDAO {

    private Product mapRow(ResultSet rs) throws SQLException {
        return new Product(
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
        );
    }

    public ArrayList<Product> getAllProducts(String keyword, String category) {
        return getAllProducts(keyword, category, null, null);
    }

    public ArrayList<Product> getAllProducts(String keyword, String category, String priceRange, String sortBy) {
        ArrayList<Product> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM products WHERE 1=1");

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (name LIKE ? OR description LIKE ? OR colors LIKE ? OR badge LIKE ?)");
        }
        if (category != null && !category.trim().isEmpty() && !"ALL".equals(category)) {
            if ("SALE".equalsIgnoreCase(category)) {
                sql.append(" AND original_price > price");
            } else {
                sql.append(" AND category = ?");
            }
        }
        if ("under500".equals(priceRange)) {
            sql.append(" AND price < 500000");
        } else if ("500to1000".equals(priceRange)) {
            sql.append(" AND price >= 500000 AND price <= 1000000");
        } else if ("over1000".equals(priceRange)) {
            sql.append(" AND price > 1000000");
        }

        if ("price_asc".equals(sortBy)) {
            sql.append(" ORDER BY price ASC, id DESC");
        } else if ("price_desc".equals(sortBy)) {
            sql.append(" ORDER BY price DESC, id DESC");
        } else if ("name_asc".equals(sortBy)) {
            sql.append(" ORDER BY name ASC");
        } else {
            sql.append(" ORDER BY id ASC");
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int idx = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                String kw = "%" + keyword.trim() + "%";
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
            }
            if (category != null && !category.trim().isEmpty() && !"ALL".equals(category) && !"SALE".equalsIgnoreCase(category)) {
                ps.setString(idx++, category.trim());
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public ArrayList<Product> filterProducts(String keyword, String category, String collection,
                                             String color, String size, Double minPrice, Double maxPrice, String sortBy) {
        List<String> colors = (color != null && !color.trim().isEmpty())
                ? Collections.singletonList(color.trim())
                : Collections.emptyList();
        List<String> sizes = (size != null && !size.trim().isEmpty())
                ? Collections.singletonList(size.trim())
                : Collections.emptyList();
        return filterProductsMulti(keyword, category, collection, colors, sizes, minPrice, maxPrice, sortBy);
    }

    public ArrayList<Product> filterProductsMulti(String keyword, String category, String collection,
                                                  List<String> colors, List<String> sizes, Double minPrice, Double maxPrice, String sortBy) {
        ArrayList<Product> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder("SELECT * FROM products WHERE 1=1");

        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append(" AND (name LIKE ? OR description LIKE ? OR colors LIKE ? OR badge LIKE ?)");
        }
        if (category != null && !category.trim().isEmpty() && !"ALL".equalsIgnoreCase(category)) {
            if ("SALE".equalsIgnoreCase(category)) {
                sql.append(" AND original_price > price");
            } else {
                sql.append(" AND category = ?");
            }
        }
        if (collection != null && !collection.trim().isEmpty() && !"ALL".equalsIgnoreCase(collection)) {
            if ("SALE".equalsIgnoreCase(collection)) {
                sql.append(" AND original_price > price");
            } else if ("Hello Kitty".equalsIgnoreCase(collection)) {
                sql.append(" AND name LIKE ?");
            } else if ("NEW".equalsIgnoreCase(collection) || "BEST SELLER".equalsIgnoreCase(collection) || "LIMITED".equalsIgnoreCase(collection)) {
                sql.append(" AND badge = ?");
            } else if ("JEANS".equalsIgnoreCase(collection)) {
                sql.append(" AND (category = 'Jeans' OR name LIKE ? OR name LIKE ?)");
            } else {
                sql.append(" AND category = ?");
            }
        }
        if (colors != null && !colors.isEmpty()) {
            sql.append(" AND (");
            for (int i = 0; i < colors.size(); i++) {
                if (i > 0) sql.append(" OR ");
                sql.append("FIND_IN_SET(?, REPLACE(REPLACE(colors, ', ', ','), ' ,', ',')) > 0");
            }
            sql.append(")");
        }
        if (sizes != null && !sizes.isEmpty()) {
            sql.append(" AND (");
            for (int i = 0; i < sizes.size(); i++) {
                if (i > 0) sql.append(" OR ");
                sql.append("FIND_IN_SET(?, REPLACE(REPLACE(sizes, ', ', ','), ' ,', ',')) > 0");
            }
            sql.append(")");
        }
        if (minPrice != null) {
            sql.append(" AND price >= ?");
        }
        if (maxPrice != null) {
            sql.append(" AND price <= ?");
        }

        if ("price_asc".equals(sortBy)) {
            sql.append(" ORDER BY price ASC, id ASC");
        } else if ("price_desc".equals(sortBy)) {
            sql.append(" ORDER BY price DESC, id ASC");
        } else if ("newest".equals(sortBy)) {
            sql.append(" ORDER BY id DESC");
        } else if ("name_asc".equals(sortBy)) {
            sql.append(" ORDER BY name ASC");
        } else {
            sql.append(" ORDER BY id ASC");
        }

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {
            int idx = 1;
            if (keyword != null && !keyword.trim().isEmpty()) {
                String kw = "%" + keyword.trim() + "%";
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
            }
            if (category != null && !category.trim().isEmpty() && !"ALL".equalsIgnoreCase(category) && !"SALE".equalsIgnoreCase(category)) {
                ps.setString(idx++, category.trim());
            }
            if (collection != null && !collection.trim().isEmpty() && !"ALL".equalsIgnoreCase(collection) && !"SALE".equalsIgnoreCase(collection)) {
                if ("Hello Kitty".equalsIgnoreCase(collection)) {
                    ps.setString(idx++, "%Hello Kitty%");
                } else if ("NEW".equalsIgnoreCase(collection) || "BEST SELLER".equalsIgnoreCase(collection) || "LIMITED".equalsIgnoreCase(collection)) {
                    ps.setString(idx++, collection.trim().toUpperCase());
                } else if ("JEANS".equalsIgnoreCase(collection)) {
                    ps.setString(idx++, "%Jean%");
                    ps.setString(idx++, "%Denim%");
                } else {
                    ps.setString(idx++, collection.trim());
                }
            }
            if (colors != null && !colors.isEmpty()) {
                for (String c : colors) {
                    ps.setString(idx++, c.trim());
                }
            }
            if (sizes != null && !sizes.isEmpty()) {
                for (String s : sizes) {
                    ps.setString(idx++, s.trim());
                }
            }
            if (minPrice != null) {
                ps.setDouble(idx++, minPrice);
            }
            if (maxPrice != null) {
                ps.setDouble(idx++, maxPrice);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public ArrayList<Product> getRelatedProducts(String category, int excludeId, int limit) {
        ArrayList<Product> list = new ArrayList<>();
        String sql = "SELECT * FROM products WHERE category = ? AND id <> ? ORDER BY id DESC LIMIT ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, category);
            ps.setInt(2, excludeId);
            ps.setInt(3, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public Product getProductById(int id) {
        String sql = "SELECT * FROM products WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean addProduct(Product p) {
        String sql = "INSERT INTO products(name, category, price, original_price, stock, image, sizes, colors, badge, description) VALUES(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getName());
            ps.setString(2, p.getCategory());
            ps.setDouble(3, p.getPrice());
            ps.setDouble(4, p.getOriginalPrice());
            ps.setInt(5, p.getStock());
            ps.setString(6, p.getRawImage());
            ps.setString(7, p.getSizes());
            ps.setString(8, p.getColors());
            ps.setString(9, p.getBadge());
            ps.setString(10, p.getDescription());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean updateProduct(Product p) {
        String sql = "UPDATE products SET name=?, category=?, price=?, original_price=?, stock=?, image=?, sizes=?, colors=?, badge=?, description=? WHERE id=?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, p.getName());
            ps.setString(2, p.getCategory());
            ps.setDouble(3, p.getPrice());
            ps.setDouble(4, p.getOriginalPrice());
            ps.setInt(5, p.getStock());
            ps.setString(6, p.getRawImage());
            ps.setString(7, p.getSizes());
            ps.setString(8, p.getColors());
            ps.setString(9, p.getBadge());
            ps.setString(10, p.getDescription());
            ps.setInt(11, p.getId());
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean deleteProduct(int id) {
        String sql = "DELETE FROM products WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
