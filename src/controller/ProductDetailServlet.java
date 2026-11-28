package controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.Product;
import model.bean.Review;
import model.bean.User;
import model.bo.ProductBO;
import model.dao.ReviewDAO;
import model.dao.WishlistDAO;

@WebServlet("/ProductDetailServlet")
public class ProductDetailServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String idStr = request.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect("HomeServlet");
            return;
        }

        int id;
        try {
            id = Integer.parseInt(idStr.trim());
        } catch (NumberFormatException e) {
            response.sendRedirect("HomeServlet");
            return;
        }

        ProductBO productBO = new ProductBO();
        Product product = productBO.getProductById(id);
        if (product == null) {
            response.sendRedirect("HomeServlet");
            return;
        }

        ReviewDAO reviewDAO = new ReviewDAO();
        List<Review> reviews = reviewDAO.getReviewsByProduct(id);
        double avgRating = 0.0;
        if (!reviews.isEmpty()) {
            int sum = 0;
            for (Review rv : reviews) {
                sum += rv.getRating();
            }
            avgRating = (double) sum / reviews.size();
        }
        ArrayList<Product> related = productBO.getRelatedProducts(product.getCategory(), id, 4);

        ArrayList<Product> kittyProducts = new ArrayList<>();
        for (Product kp : productBO.filterProducts(null, null, "Hello Kitty", null, null, null, null, "relevance")) {
            if (kp.getId() != id) kittyProducts.add(kp);
        }
        ArrayList<Product> newArrivalProducts = new ArrayList<>();
        for (Product np : productBO.filterProducts(null, null, "NEW", null, null, null, null, "newest")) {
            if (np.getId() != id) newArrivalProducts.add(np);
        }

        boolean wishlisted = false;
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser != null) {
            WishlistDAO wishlistDAO = new WishlistDAO();
            Set<Integer> ids = wishlistDAO.getWishlistProductIds(currentUser.getUsername());
            wishlisted = ids.contains(id);
            session.setAttribute("wishlistCount", ids.size());
        }

        request.setAttribute("product", product);
        request.setAttribute("reviews", reviews);
        request.setAttribute("avgRating", avgRating);
        request.setAttribute("relatedProducts", related);
        request.setAttribute("kittyProducts", kittyProducts);
        request.setAttribute("newArrivalProducts", newArrivalProducts);
        request.setAttribute("wishlisted", wishlisted);

        getServletContext().getRequestDispatcher("/product-detail.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String idStr = request.getParameter("productId");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            int productId = Integer.parseInt(idStr);
            int rating = Integer.parseInt(request.getParameter("rating"));
            String comment = request.getParameter("comment");
            if (comment != null && !comment.trim().isEmpty()) {
                ReviewDAO reviewDAO = new ReviewDAO();
                reviewDAO.addReview(new Review(productId, currentUser.getUsername(), currentUser.getFullname(), rating, comment.trim()));
            }
            response.sendRedirect("ProductDetailServlet?id=" + productId + "#reviews");
        } catch (Exception e) {
            response.sendRedirect("HomeServlet");
        }
    }
}
