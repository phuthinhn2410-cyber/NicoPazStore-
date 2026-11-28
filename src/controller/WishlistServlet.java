package controller;

import java.io.IOException;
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
import model.dao.WishlistDAO;

@WebServlet("/WishlistServlet")
public class WishlistServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String action = request.getParameter("action");
        String ajax = request.getParameter("ajax");

        if (currentUser == null) {
            if ("1".equals(ajax)) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"loginRequired\":true}");
            } else {
                response.sendRedirect("login.jsp");
            }
            return;
        }

        WishlistDAO wishlistDAO = new WishlistDAO();

        if ("toggle".equals(action) && request.getParameter("id") != null) {
            int productId = Integer.parseInt(request.getParameter("id"));
            boolean added = wishlistDAO.toggleWishlist(currentUser.getUsername(), productId);
            Set<Integer> ids = wishlistDAO.getWishlistProductIds(currentUser.getUsername());
            session.setAttribute("wishlistCount", ids.size());

            if ("1".equals(ajax)) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"liked\":" + added + ",\"count\":" + ids.size() + "}");
                return;
            }
            String referer = request.getHeader("Referer");
            response.sendRedirect((referer != null && !referer.isEmpty()) ? referer : "WishlistServlet");
            return;
        }

        List<Product> items = wishlistDAO.getWishlistProducts(currentUser.getUsername());
        session.setAttribute("wishlistCount", items.size());
        request.setAttribute("wishlistItems", items);
        getServletContext().getRequestDispatcher("/wishlist.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response);
    }
}
