package model.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.List;
import model.bean.Voucher;

public class VoucherDAO {

    public Voucher getVoucherByCode(String code) {
        if (code == null || code.trim().isEmpty()) return null;
        String sql = "SELECT * FROM vouchers WHERE UPPER(code) = UPPER(?) AND active = 1";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, code.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Voucher v = new Voucher();
                    v.setCode(rs.getString("code"));
                    v.setDiscountPercent(rs.getInt("discount_percent"));
                    v.setMaxDiscount(rs.getDouble("max_discount"));
                    v.setMinOrder(rs.getDouble("min_order"));
                    v.setDescription(rs.getString("description"));
                    v.setActive(rs.getInt("active") == 1);
                    return v;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Voucher> getActiveVouchers() {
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
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}
