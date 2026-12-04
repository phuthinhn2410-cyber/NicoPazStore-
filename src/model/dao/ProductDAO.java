package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import model.bean.Product;

public class ProductDAO {

    private static final long CACHE_TTL_MS = 60_000L;
    private static final Object CACHE_LOCK = new Object();
    private static volatile List<Product> cachedProducts = null;
    private static volatile long cacheExpiresAt = 0L;

    public static void invalidateCache() {
        cacheExpiresAt = 0L;
        cachedProducts = null;
    }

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

    private List<Product> getAllCached() {
        long now = System.currentTimeMillis();
        List<Product> snapshot = cachedProducts;
        if (snapshot != null && now < cacheExpiresAt) {
            return snapshot;
        }
        synchronized (CACHE_LOCK) {
            now = System.currentTimeMillis();
            if (cachedProducts != null && now < cacheExpiresAt) {
                return cachedProducts;
            }
            List<Product> fresh = new ArrayList<>();
            String sql = "SELECT * FROM products ORDER BY id ASC";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    fresh.add(mapRow(rs));
                }
                if (!fresh.isEmpty()) {
                    cachedProducts = fresh;
                    cacheExpiresAt = System.currentTimeMillis() + CACHE_TTL_MS;
                }
                return fresh;
            } catch (Exception e) {
                e.printStackTrace();
                return (cachedProducts != null) ? cachedProducts : fresh;
            }
        }
    }

    private static boolean containsIgnoreCase(String haystack, String needleLower) {
        return haystack != null && haystack.toLowerCase().contains(needleLower);
    }

    private static boolean matchesKeyword(Product p, String kwLower) {
        return containsIgnoreCase(p.getName(), kwLower)
                || containsIgnoreCase(p.getDescription(), kwLower)
                || containsIgnoreCase(p.getColors(), kwLower)
                || containsIgnoreCase(p.getBadge(), kwLower);
    }

    private static boolean matchesAnyToken(String[] tokens, List<String> targets) {
        for (String target : targets) {
            if (target == null) continue;
            String t = target.trim();
            for (String tok : tokens) {
                if (tok != null && tok.trim().equalsIgnoreCase(t)) {
                    return true;
                }
            }
        }
        return false;
    }

    private static void sortProducts(List<Product> list, String sortBy, boolean tieBreakDesc) {
        if ("price_asc".equals(sortBy)) {
            list.sort(Comparator.comparingDouble(Product::getPrice)
                    .thenComparing(tieBreakDesc ? Comparator.comparingInt(Product::getId).reversed() : Comparator.comparingInt(Product::getId)));
        } else if ("price_desc".equals(sortBy)) {
            list.sort(Comparator.comparingDouble(Product::getPrice).reversed()
                    .thenComparing(tieBreakDesc ? Comparator.comparingInt(Product::getId).reversed() : Comparator.comparingInt(Product::getId)));
        } else if ("newest".equals(sortBy)) {
            list.sort(Comparator.comparingInt(Product::getId).reversed());
        } else if ("name_asc".equals(sortBy)) {
            list.sort(Comparator.comparing(p -> p.getName() != null ? p.getName().toLowerCase() : ""));
        } else {
            list.sort(Comparator.comparingInt(Product::getId));
        }
    }

    public ArrayList<Product> getAllProducts(String keyword, String category) {
        return getAllProducts(keyword, category, null, null);
    }

    public ArrayList<Product> getAllProducts(String keyword, String category, String priceRange, String sortBy) {
        ArrayList<Product> list = new ArrayList<>();
        String kwLower = (keyword != null && !keyword.trim().isEmpty()) ? keyword.trim().toLowerCase() : null;
        String catTrim = (category != null && !category.trim().isEmpty() && !"ALL".equals(category)) ? category.trim() : null;

        for (Product p : getAllCached()) {
            if (kwLower != null && !matchesKeyword(p, kwLower)) continue;
            if (catTrim != null) {
                if ("SALE".equalsIgnoreCase(catTrim)) {
                    if (p.getOriginalPrice() <= p.getPrice()) continue;
                } else if (p.getCategory() == null || !p.getCategory().equalsIgnoreCase(catTrim)) {
                    continue;
                }
            }
            if ("under500".equals(priceRange) && p.getPrice() >= 500000) continue;
            if ("500to1000".equals(priceRange) && (p.getPrice() < 500000 || p.getPrice() > 1000000)) continue;
            if ("over1000".equals(priceRange) && p.getPrice() <= 1000000) continue;
            list.add(p);
        }
        sortProducts(list, sortBy, true);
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
        String kwLower = (keyword != null && !keyword.trim().isEmpty()) ? keyword.trim().toLowerCase() : null;
        String catTrim = (category != null && !category.trim().isEmpty() && !"ALL".equalsIgnoreCase(category)) ? category.trim() : null;
        String colTrim = (collection != null && !collection.trim().isEmpty() && !"ALL".equalsIgnoreCase(collection)) ? collection.trim() : null;

        for (Product p : getAllCached()) {
            if (kwLower != null && !matchesKeyword(p, kwLower)) continue;

            if (catTrim != null) {
                if ("SALE".equalsIgnoreCase(catTrim)) {
                    if (p.getOriginalPrice() <= p.getPrice()) continue;
                } else if (p.getCategory() == null || !p.getCategory().equalsIgnoreCase(catTrim)) {
                    continue;
                }
            }

            if (colTrim != null) {
                if ("SALE".equalsIgnoreCase(colTrim)) {
                    if (p.getOriginalPrice() <= p.getPrice()) continue;
                } else if ("Hello Kitty".equalsIgnoreCase(colTrim)) {
                    if (!containsIgnoreCase(p.getName(), "hello kitty")) continue;
                } else if ("NEW".equalsIgnoreCase(colTrim) || "BEST SELLER".equalsIgnoreCase(colTrim) || "LIMITED".equalsIgnoreCase(colTrim)) {
                    if (p.getBadge() == null || !p.getBadge().equalsIgnoreCase(colTrim)) continue;
                } else if ("JEANS".equalsIgnoreCase(colTrim)) {
                    boolean isJeans = (p.getCategory() != null && p.getCategory().equalsIgnoreCase("Jeans"))
                            || containsIgnoreCase(p.getName(), "jean")
                            || containsIgnoreCase(p.getName(), "denim");
                    if (!isJeans) continue;
                } else if (p.getCategory() == null || !p.getCategory().equalsIgnoreCase(colTrim)) {
                    continue;
                }
            }

            if (colors != null && !colors.isEmpty() && !matchesAnyToken(p.getColorList(), colors)) continue;
            if (sizes != null && !sizes.isEmpty() && !matchesAnyToken(p.getSizeList(), sizes)) continue;
            if (minPrice != null && p.getPrice() < minPrice) continue;
            if (maxPrice != null && p.getPrice() > maxPrice) continue;

            list.add(p);
        }
        sortProducts(list, sortBy, false);
        return list;
    }

    public ArrayList<Product> getRelatedProducts(String category, int excludeId, int limit) {
        ArrayList<Product> list = new ArrayList<>();
        List<Product> all = getAllCached();
        for (int i = all.size() - 1; i >= 0 && list.size() < limit; i--) {
            Product p = all.get(i);
            if (p.getId() != excludeId && category != null && category.equalsIgnoreCase(p.getCategory())) {
                list.add(p);
            }
        }
        return list;
    }

    public Product getProductById(int id) {
        for (Product p : getAllCached()) {
            if (p.getId() == id) {
                return p;
            }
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
            boolean ok = ps.executeUpdate() > 0;
            if (ok) invalidateCache();
            return ok;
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
            boolean ok = ps.executeUpdate() > 0;
            if (ok) invalidateCache();
            return ok;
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
            boolean ok = ps.executeUpdate() > 0;
            if (ok) invalidateCache();
            return ok;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean setProductStock(int id, int newStock) {
        String sql = "UPDATE products SET stock = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Math.max(0, newStock));
            ps.setInt(2, id);
            boolean ok = ps.executeUpdate() > 0;
            if (ok) invalidateCache();
            return ok;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean addProductStock(int id, int delta) {
        String sql = "UPDATE products SET stock = GREATEST(0, stock + ?) WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, delta);
            ps.setInt(2, id);
            boolean ok = ps.executeUpdate() > 0;
            if (ok) invalidateCache();
            return ok;
        } catch (Exception e) {
            e.printStackTrace();
        }
        return false;
    }
}
