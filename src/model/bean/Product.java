package model.bean;

public class Product {
    private int id;
    private String name;
    private String category;
    private double price;
    private double originalPrice;
    private int stock;
    private String image;
    private String sizes;
    private String colors;
    private String badge;
    private String description;

    public Product() {
    }

    public Product(int id, String name, String category, double price, int stock, String image, String description) {
        this(id, name, category, price, 0, stock, image, "S,M,L,XL", "Đen,Trắng", "", description);
    }

    public Product(int id, String name, String category, double price, double originalPrice, int stock,
                   String image, String sizes, String colors, String badge, String description) {
        this.id = id;
        this.name = name;
        this.category = category;
        this.price = price;
        this.originalPrice = originalPrice;
        this.stock = stock;
        this.image = image;
        this.sizes = (sizes != null && !sizes.trim().isEmpty()) ? sizes : "S,M,L,XL";
        this.colors = (colors != null && !colors.trim().isEmpty()) ? colors : "Đen,Trắng";
        this.badge = (badge != null) ? badge : "";
        this.description = description;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getCategory() { return category; }
    public void setCategory(String category) { this.category = category; }

    public double getPrice() { return price; }
    public void setPrice(double price) { this.price = price; }

    public double getOriginalPrice() { return originalPrice; }
    public void setOriginalPrice(double originalPrice) { this.originalPrice = originalPrice; }

    public int getDiscountPercent() {
        if (originalPrice > price && originalPrice > 0) {
            return (int) Math.round(((originalPrice - price) / originalPrice) * 100.0);
        }
        return 0;
    }

    public int getStock() { return stock; }
    public void setStock(int stock) { this.stock = stock; }

    public String getImage() {
        String[] imgs = getGalleryImages();
        return imgs.length > 0 ? imgs[0] : "";
    }
    public String getRawImage() { return image != null ? image : ""; }
    public String[] getGalleryImages() {
        if (image == null || image.trim().isEmpty()) return new String[0];
        String[] parts = image.split("\\s*\\|\\s*");
        java.util.List<String> valid = new java.util.ArrayList<>();
        for (String s : parts) {
            if (s != null && !s.trim().isEmpty()) valid.add(s.trim());
        }
        return valid.toArray(new String[0]);
    }
    public void setImage(String image) { this.image = image; }

    public String getSizes() { return sizes; }
    public void setSizes(String sizes) { this.sizes = sizes; }

    public String[] getSizeList() {
        if (sizes == null || sizes.trim().isEmpty()) return new String[] { "S", "M", "L", "XL" };
        return sizes.split("\\s*,\\s*");
    }

    public String getColors() { return colors; }
    public void setColors(String colors) { this.colors = colors; }

    public String[] getColorList() {
        if (colors == null || colors.trim().isEmpty()) return new String[] { "Đen" };
        return colors.split("\\s*,\\s*");
    }

    public String getBadge() { return badge; }
    public void setBadge(String badge) { this.badge = badge; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
}
