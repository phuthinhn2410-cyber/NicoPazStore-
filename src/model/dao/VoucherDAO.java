package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.bean.Voucher;

public class VoucherDAO {

    private static final long CACHE_TTL_MS = 60_000L;
    private static final Object CACHE_LOCK = new Object();
    private static volatile List<Voucher> cachedActiveVouchers = null;
    private static volatile long cacheExpiresAt = 0L;

    public Voucher getVoucherByCode(String code) {
        if (code == null || code.trim().isEmpty()) return null;
        String target = code.trim();
        for (Voucher v : getActiveVouchers()) {
            if (v.getCode() != null && v.getCode().equalsIgnoreCase(target)) {
                return v;
            }
        }
        return null;
    }

    public List<Voucher> getActiveVouchers() {
        long now = System.currentTimeMillis();
        List<Voucher> snapshot = cachedActiveVouchers;
        if (snapshot != null && now < cacheExpiresAt) {
            return snapshot;
        }
        synchronized (CACHE_LOCK) {
            now = System.currentTimeMillis();
            if (cachedActiveVouchers != null && now < cacheExpiresAt) {
                return cachedActiveVouchers;
            }
            List<Voucher> list = new ArrayList<>();
            String sql = "SELECT * FROM vouchers WHERE active = 1 ORDER BY min_order ASC";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Voucher v = new Voucher();
                    v.setCode(rs.getString("code"));
                    v.setDiscountPercent(rs.getInt("discount_percent"));
                    v.setMaxDiscount(rs.getDouble("max_discount"));
                    v.setMinOrder(rs.getDouble("min_order"));
                    v.setDescription(rs.getString("description"));
                    v.setActive(rs.getInt("active") == 1);
                    list.add(v);
                }
                cachedActiveVouchers = list;
                cacheExpiresAt = System.currentTimeMillis() + CACHE_TTL_MS;
                return list;
            } catch (Exception e) {
                e.printStackTrace();
                return (cachedActiveVouchers != null) ? cachedActiveVouchers : list;
            }
        }
    }
}
