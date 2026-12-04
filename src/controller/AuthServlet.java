package controller;

import java.io.IOException;
import java.util.Set;
import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.User;
import model.bo.UserBO;
import model.dao.WishlistDAO;

@WebServlet("/AuthServlet")
public class AuthServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("logout".equals(action)) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            response.sendRedirect("HomeServlet");
        } else {
            response.sendRedirect("login.jsp");
        }
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");
        UserBO userBO = new UserBO();

        if ("login".equals(action)) {
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            User user = userBO.checkLogin(username, password);
            if (user != null && !user.isActive()) {
                request.setAttribute("error", "Tài khoản này đã bị khóa bởi quản trị viên!");
                RequestDispatcher rd = getServletContext().getRequestDispatcher("/login.jsp");
                rd.forward(request, response);
                return;
            }
            if (user != null) {
                HttpSession session = request.getSession();
                session.setAttribute("currentUser", user);
                session.setAttribute("lastUserSyncMs", System.currentTimeMillis());

                WishlistDAO wishlistDAO = new WishlistDAO();
                Set<Integer> wishIds = wishlistDAO.getWishlistProductIds(user.getUsername());
                session.setAttribute("wishlistCount", wishIds.size());

                String redirectTarget = (String) session.getAttribute("redirectAfterLogin");
                session.removeAttribute("redirectAfterLogin");
                if (redirectTarget != null && !redirectTarget.isEmpty()
                        && !redirectTarget.startsWith("http://")
                        && !redirectTarget.startsWith("https://")
                        && !redirectTarget.startsWith("//")) {
                    response.sendRedirect(redirectTarget);
                } else {
                    response.sendRedirect("HomeServlet");
                }
            } else {
                request.setAttribute("error", "Sai tên đăng nhập hoặc mật khẩu!");
                RequestDispatcher rd = getServletContext().getRequestDispatcher("/login.jsp");
                rd.forward(request, response);
            }
        } else if ("register".equals(action)) {
            String username = request.getParameter("username");
            String password = request.getParameter("password");
            String fullname = request.getParameter("fullname");
            String address = request.getParameter("address");

            User newUser = new User(username, password, fullname, address, "CUSTOMER", true);
            if (userBO.registerUser(newUser)) {
                request.setAttribute("success", "Đăng ký tài khoản Khách hàng thành công! Vui lòng đăng nhập.");
                RequestDispatcher rd = getServletContext().getRequestDispatcher("/login.jsp");
                rd.forward(request, response);
            } else {
                request.setAttribute("error", "Tên đăng nhập đã tồn tại hoặc dữ liệu không hợp lệ!");
                RequestDispatcher rd = getServletContext().getRequestDispatcher("/register.jsp");
                rd.forward(request, response);
            }
        }
    }
}
