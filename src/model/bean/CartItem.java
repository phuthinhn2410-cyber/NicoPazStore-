package model.bean;

public class CartItem {
    private Product product;
    private String size;
    private String color;
    private int quantity;

    public CartItem() {
    }

    public CartItem(Product product, int quantity) {
        this.product = product;
        this.size = (product != null && product.getSizeList().length > 0) ? product.getSizeList()[0] : "L";
        this.color = (product != null && product.getColorList().length > 0) ? product.getColorList()[0] : "Đen";
        this.quantity = quantity;
    }

    public CartItem(Product product, String size, String color, int quantity) {
        this.product = product;
        this.size = (size != null && !size.trim().isEmpty()) ? size.trim() : "L";
        this.color = (color != null && !color.trim().isEmpty()) ? color.trim() : "Đen";
        this.quantity = quantity;
    }

    public Product getProduct() { return product; }
    public void setProduct(Product product) { this.product = product; }

    public String getSize() { return size; }
    public void setSize(String size) { this.size = size; }

    public String getColor() { return color; }
    public void setColor(String color) { this.color = color; }

    public int getQuantity() { return quantity; }
    public void setQuantity(int quantity) { this.quantity = quantity; }

    public double getSubtotal() {
        return product.getPrice() * quantity;
    }

    public boolean matches(int productId, String size, String color) {
        String s = (size != null && !size.trim().isEmpty()) ? size.trim() : "L";
        String c = (color != null && !color.trim().isEmpty()) ? color.trim() : "Đen";
        return this.product != null
                && this.product.getId() == productId
                && this.size.equalsIgnoreCase(s)
                && this.color.equalsIgnoreCase(c);
    }
}
