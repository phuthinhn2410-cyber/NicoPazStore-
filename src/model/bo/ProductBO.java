package model.bo;

import java.util.ArrayList;
import java.util.List;
import model.bean.Product;
import model.dao.ProductDAO;

public class ProductBO {
    private ProductDAO productDAO = new ProductDAO();

    public ArrayList<Product> getAllProducts(String keyword, String category) {
        return productDAO.getAllProducts(keyword, category);
    }

    public ArrayList<Product> getAllProducts(String keyword, String category, String priceRange, String sortBy) {
        return productDAO.getAllProducts(keyword, category, priceRange, sortBy);
    }

    public ArrayList<Product> filterProducts(String keyword, String category, String collection,
                                             String color, String size, Double minPrice, Double maxPrice, String sortBy) {
        return productDAO.filterProducts(keyword, category, collection, color, size, minPrice, maxPrice, sortBy);
    }

    public ArrayList<Product> filterProductsMulti(String keyword, String category, String collection,
                                                  List<String> colors, List<String> sizes, Double minPrice, Double maxPrice, String sortBy) {
        return productDAO.filterProductsMulti(keyword, category, collection, colors, sizes, minPrice, maxPrice, sortBy);
    }

    public ArrayList<Product> getRelatedProducts(String category, int excludeId, int limit) {
        return productDAO.getRelatedProducts(category, excludeId, limit);
    }

    public Product getProductById(int id) {
        return productDAO.getProductById(id);
    }

    public boolean addProduct(Product p) {
        return productDAO.addProduct(p);
    }

    public boolean updateProduct(Product p) {
        return productDAO.updateProduct(p);
    }

    public boolean deleteProduct(int id) {
        return productDAO.deleteProduct(id);
    }
}
