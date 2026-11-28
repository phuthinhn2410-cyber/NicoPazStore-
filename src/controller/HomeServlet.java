package controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Set;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.Product;
import model.bean.User;
import model.bean.Voucher;
import model.bo.ProductBO;
import model.dao.VoucherDAO;
import model.dao.WishlistDAO;

@WebServlet("/HomeServlet")
public class HomeServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String keyword = request.getParameter("keyword");
        String category = request.getParameter("category");
        String priceRange = request.getParameter("priceRange");
        String sort = request.getParameter("sort");

        ProductBO productBO = new ProductBO();
        ArrayList<Product> productList = productBO.getAllProducts(keyword, category, priceRange, sort);
        ArrayList<Product> collabProducts = productBO.filterProducts(null, null, "Hello Kitty", null, null, null, null, "relevance");
        ArrayList<Product> newArrivalProducts = productBO.filterProducts(null, null, "NEW", null, null, null, null, "newest");
        ArrayList<Product> bestSellerProducts = productBO.filterProducts(null, null, "BEST SELLER", null, null, null, null, "relevance");

        VoucherDAO voucherDAO = new VoucherDAO();
        List<Voucher> vouchers = voucherDAO.getActiveVouchers();

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        Set<Integer> wishlistIds = Collections.emptySet();
        if (currentUser != null) {
            WishlistDAO wishlistDAO = new WishlistDAO();
            wishlistIds = wishlistDAO.getWishlistProductIds(currentUser.getUsername());
            session.setAttribute("wishlistCount", wishlistIds.size());
        }

        request.setAttribute("productList", productList);
        request.setAttribute("collabProducts", collabProducts);
        request.setAttribute("newArrivalProducts", newArrivalProducts);
        request.setAttribute("bestSellerProducts", bestSellerProducts);
        request.setAttribute("selectedCategory", (category != null && !category.isEmpty()) ? category : "ALL");
        request.setAttribute("keyword", keyword != null ? keyword : "");
        request.setAttribute("priceRange", priceRange != null ? priceRange : "");
        request.setAttribute("sort", sort != null ? sort : "newest");
        request.setAttribute("wishlistIds", wishlistIds);
        request.setAttribute("vouchers", vouchers);

        RequestDispatcher rd = getServletContext().getRequestDispatcher("/index.jsp");
        rd.forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
