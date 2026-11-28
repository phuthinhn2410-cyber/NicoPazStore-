package controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.Order;
import model.bean.Product;
import model.bean.User;
import model.bo.ProductBO;
import model.dao.OrderDAO;

@WebServlet("/AdminProductServlet")
public class AdminProductServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        String tab = request.getParameter("tab");
        ProductBO productBO = new ProductBO();

        if ("delete".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            productBO.deleteProduct(id);
            response.sendRedirect("AdminProductServlet");
            return;
        } else if ("edit".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            Product editProduct = productBO.getProductById(id);
            request.setAttribute("editProduct", editProduct);
            tab = "products";
        }

        OrderDAO orderDAO = new OrderDAO();
        ArrayList<Product> list = productBO.getAllProducts(null, null);
        List<Order> allOrders = orderDAO.getAllOrders();
        double totalRevenue = orderDAO.getTotalRevenue();
        int pendingOrders = orderDAO.getPendingOrderCount();
        int totalStock = 0;
        for (Product p : list) totalStock += p.getStock();

        request.setAttribute("productList", list);
        request.setAttribute("allOrders", allOrders);
        request.setAttribute("totalRevenue", totalRevenue);
        request.setAttribute("pendingOrders", pendingOrders);
        request.setAttribute("totalStock", totalStock);
        request.setAttribute("activeTab", (tab != null && !tab.isEmpty()) ? tab : "products");

        getServletContext().getRequestDispatcher("/admin-products.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("updateOrderStatus".equals(action)) {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            String status = request.getParameter("status");
            OrderDAO orderDAO = new OrderDAO();
            orderDAO.updateOrderStatus(orderId, status);
            response.sendRedirect("AdminProductServlet?tab=orders");
            return;
        }

        String idStr = request.getParameter("id");
        String name = request.getParameter("name");
        String category = request.getParameter("category");
        double price = Double.parseDouble(request.getParameter("price"));
        double originalPrice = 0;
        String origStr = request.getParameter("originalPrice");
        if (origStr != null && !origStr.trim().isEmpty()) {
            try { originalPrice = Double.parseDouble(origStr.trim()); } catch (NumberFormatException ignored) {}
        }
        int stock = Integer.parseInt(request.getParameter("stock"));
        String image = request.getParameter("image");
        String sizes = request.getParameter("sizes");
        String colors = request.getParameter("colors");
        String badge = request.getParameter("badge");
        String description = request.getParameter("description");

        ProductBO productBO = new ProductBO();
        if (idStr == null || idStr.trim().isEmpty()) {
            productBO.addProduct(new Product(0, name, category, price, originalPrice, stock, image, sizes, colors, badge, description));
        } else {
            int id = Integer.parseInt(idStr);
            productBO.updateProduct(new Product(id, name, category, price, originalPrice, stock, image, sizes, colors, badge, description));
        }
        response.sendRedirect("AdminProductServlet?tab=products");
    }
}
