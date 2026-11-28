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
import model.bean.CartItem;
import model.bean.Product;
import model.bean.User;
import model.bean.Voucher;
import model.bo.ProductBO;
import model.dao.OrderDAO;
import model.dao.VoucherDAO;

@WebServlet("/CartServlet")
public class CartServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @SuppressWarnings("unchecked")
    private List<CartItem> getOrCreateCart(HttpSession session) {
        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        if (cart == null) {
            cart = new ArrayList<>();
            session.setAttribute("cart", cart);
        }
        return cart;
    }

    private void addItemToCart(List<CartItem> cart, int id, String size, String color, int qty) {
        ProductBO productBO = new ProductBO();
        Product p = productBO.getProductById(id);
        if (p == null) return;

        String chosenSize = (size != null && !size.trim().isEmpty()) ? size.trim() : p.getSizeList()[0];
        String chosenColor = (color != null && !color.trim().isEmpty()) ? color.trim() : p.getColorList()[0];
        int addQty = Math.max(1, qty);

        for (CartItem item : cart) {
            if (item.matches(id, chosenSize, chosenColor)) {
                item.setQuantity(item.getQuantity() + addQty);
                return;
            }
        }
        cart.add(new CartItem(p, chosenSize, chosenColor, addQty));
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        List<CartItem> cart = getOrCreateCart(session);

        if ("add".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            String size = request.getParameter("size");
            String color = request.getParameter("color");
            int qty = 1;
            try {
                if (request.getParameter("quantity") != null) {
                    qty = Integer.parseInt(request.getParameter("quantity"));
                }
            } catch (NumberFormatException ignored) {}
            addItemToCart(cart, id, size, color, qty);
            session.setAttribute("cart", cart);
            response.sendRedirect("cart.jsp");
        } else if ("remove".equals(action)) {
            String idxStr = request.getParameter("index");
            if (idxStr != null) {
                try {
                    int idx = Integer.parseInt(idxStr);
                    if (idx >= 0 && idx < cart.size()) {
                        cart.remove(idx);
                    }
                } catch (NumberFormatException ignored) {}
            } else if (request.getParameter("id") != null) {
                int id = Integer.parseInt(request.getParameter("id"));
                for (int i = 0; i < cart.size(); i++) {
                    if (cart.get(i).getProduct().getId() == id) {
                        cart.remove(i);
                        break;
                    }
                }
            }
            session.setAttribute("cart", cart);
            response.sendRedirect("cart.jsp");
        } else if ("removeVoucher".equals(action)) {
            session.removeAttribute("appliedVoucher");
            response.sendRedirect("cart.jsp");
        } else {
            response.sendRedirect("cart.jsp");
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        List<CartItem> cart = getOrCreateCart(session);

        if ("add".equals(action)) {
            int id = Integer.parseInt(request.getParameter("id"));
            String size = request.getParameter("size");
            String color = request.getParameter("color");
            int qty = 1;
            try {
                qty = Integer.parseInt(request.getParameter("quantity"));
            } catch (Exception ignored) {}
            addItemToCart(cart, id, size, color, qty);
            session.setAttribute("cart", cart);

            String buyNow = request.getParameter("buyNow");
            if ("true".equals(buyNow)) {
                response.sendRedirect("cart.jsp#checkout");
            } else {
                response.sendRedirect("cart.jsp");
            }
        } else if ("update".equals(action)) {
            String idxStr = request.getParameter("index");
            int qty = Integer.parseInt(request.getParameter("quantity"));
            if (idxStr != null) {
                int idx = Integer.parseInt(idxStr);
                if (idx >= 0 && idx < cart.size() && qty > 0) {
                    cart.get(idx).setQuantity(qty);
                }
            } else if (request.getParameter("id") != null) {
                int id = Integer.parseInt(request.getParameter("id"));
                for (CartItem item : cart) {
                    if (item.getProduct().getId() == id && qty > 0) {
                        item.setQuantity(qty);
                        break;
                    }
                }
            }
            session.setAttribute("cart", cart);
            response.sendRedirect("cart.jsp");
        } else if ("applyVoucher".equals(action)) {
            String code = request.getParameter("voucherCode");
            double subtotal = 0;
            for (CartItem item : cart) subtotal += item.getSubtotal();

            VoucherDAO voucherDAO = new VoucherDAO();
            Voucher v = voucherDAO.getVoucherByCode(code);
            if (v == null) {
                session.removeAttribute("appliedVoucher");
                session.setAttribute("voucherMsgError", "Mã giảm giá \"" + (code != null ? code : "") + "\" không tồn tại hoặc đã hết hạn.");
            } else if (subtotal < v.getMinOrder()) {
                session.removeAttribute("appliedVoucher");
                session.setAttribute("voucherMsgError", "Mã " + v.getCode() + " áp dụng cho đơn từ " + String.format("%,.0f", v.getMinOrder()) + "₫.");
            } else {
                session.setAttribute("appliedVoucher", v);
                session.setAttribute("voucherMsgSuccess", "Áp dụng thành công mã " + v.getCode() + " (" + v.getDescription() + ")!");
            }
            response.sendRedirect("cart.jsp");
        } else if ("checkout".equals(action)) {
            User currentUser = (User) session.getAttribute("currentUser");
            if (currentUser == null) {
                response.sendRedirect("login.jsp");
                return;
            }
            if (cart.isEmpty()) {
                response.sendRedirect("cart.jsp");
                return;
            }
            String customerName = request.getParameter("customerName");
            String address = request.getParameter("address");
            String phone = request.getParameter("phone");

            double subtotal = 0;
            for (CartItem item : cart) subtotal += item.getSubtotal();

            Voucher appliedVoucher = (Voucher) session.getAttribute("appliedVoucher");
            double discount = 0;
            String voucherCode = null;
            if (appliedVoucher != null && subtotal >= appliedVoucher.getMinOrder()) {
                discount = appliedVoucher.calculateDiscount(subtotal);
                voucherCode = appliedVoucher.getCode();
            }
            double finalTotal = Math.max(0, subtotal - discount);

            OrderDAO orderDAO = new OrderDAO();
            int orderId = orderDAO.saveOrder(currentUser.getUsername(), customerName, address, phone,
                    voucherCode, discount, finalTotal, cart);
            if (orderId > 0) {
                session.removeAttribute("cart");
                session.removeAttribute("appliedVoucher");
                request.setAttribute("orderSuccess", "Đặt hàng thành công (Mã đơn #" + orderId + ")! Cảm ơn " + customerName + " đã mua sắm tại LENINN® STUDIO.");
                request.setAttribute("lastOrderId", orderId);
            } else {
                request.setAttribute("orderError", "Có lỗi xảy ra khi đặt hàng, vui lòng thử lại!");
            }
            getServletContext().getRequestDispatcher("/cart.jsp").forward(request, response);
        }
    }
}
