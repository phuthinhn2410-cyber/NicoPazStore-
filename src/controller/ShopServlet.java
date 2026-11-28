package controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.Product;
import model.bean.User;
import model.bo.ProductBO;
import model.dao.WishlistDAO;

@WebServlet("/ShopServlet")
public class ShopServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String keyword = request.getParameter("keyword");
        String category = request.getParameter("category");
        String collection = request.getParameter("collection");
        String[] colorParams = request.getParameterValues("color");
        String[] sizeParams = request.getParameterValues("size");
        String minPriceStr = request.getParameter("minPrice");
        String maxPriceStr = request.getParameter("maxPrice");
        String sort = request.getParameter("sort");
        String title = request.getParameter("title");

        Set<String> selectedColors = new LinkedHashSet<>();
        if (colorParams != null) {
            for (String cp : colorParams) {
                if (cp != null && !cp.trim().isEmpty()) selectedColors.add(cp.trim());
            }
        }
        Set<String> selectedSizes = new LinkedHashSet<>();
        if (sizeParams != null) {
            for (String sp : sizeParams) {
                if (sp != null && !sp.trim().isEmpty()) selectedSizes.add(sp.trim());
            }
        }
        String color = selectedColors.isEmpty() ? "" : selectedColors.iterator().next();
        String size = selectedSizes.isEmpty() ? "" : selectedSizes.iterator().next();

        Double minPrice = null;
        Double maxPrice = null;
        try {
            if (minPriceStr != null && !minPriceStr.trim().isEmpty()) {
                minPrice = Double.parseDouble(minPriceStr.trim());
            }
        } catch (NumberFormatException ignored) {}
        try {
            if (maxPriceStr != null && !maxPriceStr.trim().isEmpty()) {
                maxPrice = Double.parseDouble(maxPriceStr.trim());
            }
        } catch (NumberFormatException ignored) {}

        ProductBO productBO = new ProductBO();
        ArrayList<Product> scopeProducts = productBO.filterProductsMulti(keyword, category, collection, Collections.emptyList(), Collections.emptyList(), null, null, null);
        Set<String> availableColors = new LinkedHashSet<>();
        Set<String> availableSizes = new LinkedHashSet<>();
        for (Product sp : scopeProducts) {
            for (String c : sp.getColorList()) {
                String trimmed = c.trim();
                if (!trimmed.isEmpty()) availableColors.add(trimmed);
            }
            for (String s : sp.getSizeList()) {
                String trimmed = s.trim();
                if (!trimmed.isEmpty()) availableSizes.add(trimmed);
            }
        }
        availableColors.addAll(selectedColors);
        availableSizes.addAll(selectedSizes);

        List<String> colorListParam = new ArrayList<>(selectedColors);
        List<String> sizeListParam = new ArrayList<>(selectedSizes);
        ArrayList<Product> allProducts = productBO.filterProductsMulti(keyword, category, collection, colorListParam, sizeListParam, minPrice, maxPrice, sort);

        final int PAGE_SIZE = 12;
        int totalProducts = allProducts.size();
        int totalPages = Math.max(1, (int) Math.ceil((double) totalProducts / PAGE_SIZE));
        int currentPage = 1;
        String pageParam = request.getParameter("page");
        try {
            if (pageParam != null && !pageParam.trim().isEmpty()) {
                currentPage = Integer.parseInt(pageParam.trim());
            }
        } catch (NumberFormatException ignored) {}
        if (currentPage < 1) currentPage = 1;
        if (currentPage > totalPages) currentPage = totalPages;

        int fromIndex = (currentPage - 1) * PAGE_SIZE;
        int toIndex = Math.min(fromIndex + PAGE_SIZE, totalProducts);
        ArrayList<Product> products = (totalProducts > 0)
                ? new ArrayList<>(allProducts.subList(fromIndex, toIndex))
                : new ArrayList<>();

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        Set<Integer> wishlistIds = Collections.emptySet();
        if (currentUser != null) {
            WishlistDAO wishlistDAO = new WishlistDAO();
            wishlistIds = wishlistDAO.getWishlistProductIds(currentUser.getUsername());
            session.setAttribute("wishlistCount", wishlistIds.size());
        }

        String pageLabel = "ALL PRODUCTS";
        if (title != null && !title.trim().isEmpty()) {
            pageLabel = title.trim().toUpperCase();
        } else if (collection != null && !collection.trim().isEmpty() && !"ALL".equalsIgnoreCase(collection)) {
            if ("Hello Kitty".equalsIgnoreCase(collection)) pageLabel = "LENINN® x HELLO KITTY";
            else if ("BEST SELLER".equalsIgnoreCase(collection)) pageLabel = "BEST SELLERS";
            else if ("NEW".equalsIgnoreCase(collection)) pageLabel = "NEW ARRIVAL";
            else if ("JEANS".equalsIgnoreCase(collection)) pageLabel = "LENINN® JEANS";
            else pageLabel = collection.toUpperCase();
        } else if (category != null && !category.trim().isEmpty() && !"ALL".equalsIgnoreCase(category)) {
            pageLabel = category.toUpperCase();
        } else if (keyword != null && !keyword.trim().isEmpty()) {
            pageLabel = "TÌM KIẾM: " + keyword.trim().toUpperCase();
        }

        request.setAttribute("products", products);
        request.setAttribute("availableColors", availableColors);
        request.setAttribute("availableSizes", availableSizes);
        request.setAttribute("totalProducts", totalProducts);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("pageSize", PAGE_SIZE);
        request.setAttribute("pageLabel", pageLabel);
        request.setAttribute("keyword", keyword != null ? keyword : "");
        request.setAttribute("category", category != null ? category : "");
        request.setAttribute("collection", collection != null ? collection : "");
        request.setAttribute("color", color);
        request.setAttribute("size", size);
        request.setAttribute("selectedColors", selectedColors);
        request.setAttribute("selectedSizes", selectedSizes);
        request.setAttribute("minPrice", minPriceStr != null ? minPriceStr : "");
        request.setAttribute("maxPrice", maxPriceStr != null ? maxPriceStr : "");
        request.setAttribute("sort", sort != null ? sort : "relevance");
        request.setAttribute("wishlistIds", wishlistIds);

        getServletContext().getRequestDispatcher("/shop.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
