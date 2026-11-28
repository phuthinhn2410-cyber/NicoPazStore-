package model.bean;

import java.sql.Timestamp;

public class Review {
    private int id;
    private int productId;
    private String username;
    private String fullname;
    private int rating;
    private String comment;
    private Timestamp createdAt;

    public Review() {
    }

    public Review(int productId, String username, String fullname, int rating, String comment) {
        this.productId = productId;
        this.username = username;
        this.fullname = fullname;
        this.rating = rating;
        this.comment = comment;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getFullname() { return fullname; }
    public void setFullname(String fullname) { this.fullname = fullname; }

    public int getRating() { return rating; }
    public void setRating(int rating) { this.rating = rating; }

    public String getComment() { return comment; }
    public void setComment(String comment) { this.comment = comment; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }
}
