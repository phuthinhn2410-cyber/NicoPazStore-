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
import model.bo.UserBO;
import model.dao.OrderDAO;

@WebServlet("/AdminProductServlet")
public class AdminProductServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private boolean ensureAdmin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            response.sendRedirect("login.jsp?authRequired=1");
            return false;
        }
        if (!currentUser.isAdmin()) {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            getServletContext().getRequestDispatcher("/403.jsp").forward(request, response);
            return false;
        }
        return true;
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        if (!ensureAdmin(request, response)) {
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
        UserBO userBO = new UserBO();
        ArrayList<Product> list = productBO.getAllProducts(null, null);
        List<Order> allOrders = orderDAO.getAllOrders();
        List<User> allUsers = userBO.getAllUsers();
        double totalRevenue = orderDAO.getTotalRevenue();
        int pendingOrders = orderDAO.getPendingOrderCount();
        int totalStock = 0;
        for (Product p : list) totalStock += p.getStock();

        HttpSession session = request.getSession(false);
        if (session != null) {
            Object flashOk = session.getAttribute("adminUserSuccess");
            Object flashErr = session.getAttribute("adminUserError");
            if (flashOk != null) {
                request.setAttribute("adminUserSuccess", flashOk);
                session.removeAttribute("adminUserSuccess");
            }
            if (flashErr != null) {
                request.setAttribute("adminUserError", flashErr);
                session.removeAttribute("adminUserError");
            }
        }

        request.setAttribute("productList", list);
        request.setAttribute("allOrders", allOrders);
        request.setAttribute("allUsers", allUsers);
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

        if (!ensureAdmin(request, response)) {
            return;
        }

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        String action = request.getParameter("action");

        if ("updateOrderStatus".equals(action)) {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            String status = request.getParameter("status");
            OrderDAO orderDAO = new OrderDAO();
            orderDAO.updateOrderStatus(orderId, status);
            response.sendRedirect("AdminProductServlet?tab=orders");
            return;
        }

        if ("quickStock".equals(action)) {
            int pid = Integer.parseInt(request.getParameter("id"));
            model.dao.ProductDAO productDAO = new model.dao.ProductDAO();
            String deltaStr = request.getParameter("delta");
            String setStr = request.getParameter("stockValue");
            if (setStr != null && !setStr.trim().isEmpty()) {
                productDAO.setProductStock(pid, Integer.parseInt(setStr.trim()));
            } else if (deltaStr != null && !deltaStr.trim().isEmpty()) {
                productDAO.addProductStock(pid, Integer.parseInt(deltaStr.trim()));
            }
            response.sendRedirect("AdminProductServlet?tab=products");
            return;
        }

        if ("updateUserRole".equals(action)) {
            String targetUsername = request.getParameter("username");
            String newRole = request.getParameter("role");
            boolean active = "1".equals(request.getParameter("active"));
            if (currentUser != null && currentUser.getUsername().equalsIgnoreCase(targetUsername)
                    && (!"ADMIN".equalsIgnoreCase(newRole) || !active)) {
                session.setAttribute("adminUserError", "Không thể tự hạ quyền hoặc tự khóa tài khoản đang đăng nhập!");
            } else {
                UserBO userBO = new UserBO();
                if (userBO.updateUserRoleAndStatus(targetUsername, newRole, active)) {
                    session.setAttribute("adminUserSuccess", "Đã cập nhật quyền & trạng thái cho tài khoản \"" + targetUsername + "\".");
                } else {
                    session.setAttribute("adminUserError", "Cập nhật tài khoản thất bại.");
                }
            }
            response.sendRedirect("AdminProductServlet?tab=users");
            return;
        }

        if ("createUser".equals(action)) {
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            String fullname = request.getParameter("fullname");
            String address = request.getParameter("address");
            String role = request.getParameter("role");
            UserBO userBO = new UserBO();
            User u = new User(username, password, fullname, address, role, true);
            if (userBO.createUserByAdmin(u)) {
                session.setAttribute("adminUserSuccess", "Đã tạo tài khoản \"" + username + "\" (" + ("ADMIN".equalsIgnoreCase(role) ? "ADMIN" : "CUSTOMER") + ").");
            } else {
                session.setAttribute("adminUserError", "Tên đăng nhập đã tồn tại hoặc thông tin không hợp lệ.");
            }
            response.sendRedirect("AdminProductServlet?tab=users");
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
