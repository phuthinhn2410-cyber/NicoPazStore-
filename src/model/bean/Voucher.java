package model.bean;

public class Voucher {
    private String code;
    private int discountPercent;
    private double maxDiscount;
    private double minOrder;
    private String description;
    private boolean active;

    public Voucher() {
    }

    public String getCode() { return code; }
    public void setCode(String code) { this.code = code; }

    public int getDiscountPercent() { return discountPercent; }
    public void setDiscountPercent(int discountPercent) { this.discountPercent = discountPercent; }

    public double getMaxDiscount() { return maxDiscount; }
    public void setMaxDiscount(double maxDiscount) { this.maxDiscount = maxDiscount; }

    public double getMinOrder() { return minOrder; }
    public void setMinOrder(double minOrder) { this.minOrder = minOrder; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public boolean isActive() { return active; }
    public void setActive(boolean active) { this.active = active; }

    public double calculateDiscount(double subtotal) {
        if (!active || subtotal < minOrder) return 0;
        double disc = subtotal * (discountPercent / 100.0);
        if (maxDiscount > 0 && disc > maxDiscount) {
            disc = maxDiscount;
        }
        return Math.min(disc, subtotal);
    }
}
