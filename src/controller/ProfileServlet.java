package controller;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.User;
import model.bo.UserBO;

@WebServlet("/ProfileServlet")
public class ProfileServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            response.sendRedirect("login.jsp?authRequired=1");
            return;
        }

        UserBO userBO = new UserBO();
        User fresh = userBO.getUserByUsername(currentUser.getUsername());
        if (fresh != null) {
            currentUser = fresh;
            session.setAttribute("currentUser", fresh);
        }
        request.setAttribute("profileUser", currentUser);
        request.setAttribute("profileLoaded", Boolean.TRUE);
        getServletContext().getRequestDispatcher("/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;
        if (currentUser == null) {
            response.sendRedirect("login.jsp?authRequired=1");
            return;
        }

        String action = request.getParameter("action");
        UserBO userBO = new UserBO();

        if ("updateProfile".equals(action)) {
            String fullname = request.getParameter("fullname");
            String address = request.getParameter("address");
            if (fullname == null || fullname.trim().isEmpty() || address == null || address.trim().isEmpty()) {
                request.setAttribute("profileError", "Vui lòng nhập đầy đủ họ tên và địa chỉ giao hàng.");
            } else if (userBO.updateProfile(currentUser.getUsername(), fullname, address)) {
                User updated = userBO.getUserByUsername(currentUser.getUsername());
                if (updated != null) {
                    session.setAttribute("currentUser", updated);
                    currentUser = updated;
                }
                request.setAttribute("profileSuccess", "Cập nhật thông tin cá nhân thành công!");
            } else {
                request.setAttribute("profileError", "Không thể cập nhật thông tin, vui lòng thử lại.");
            }
        } else if ("changePassword".equals(action)) {
            String oldPass = request.getParameter("oldPassword");
            String newPass = request.getParameter("newPassword");
            String confirmPass = request.getParameter("confirmPassword");
            if (oldPass == null || newPass == null || newPass.trim().length() < 4) {
                request.setAttribute("passError", "Mật khẩu mới phải có ít nhất 4 ký tự.");
            } else if (!newPass.equals(confirmPass)) {
                request.setAttribute("passError", "Xác nhận mật khẩu mới không khớp.");
            } else if (userBO.changePassword(currentUser.getUsername(), oldPass, newPass)) {
                User updated = userBO.getUserByUsername(currentUser.getUsername());
                if (updated != null) {
                    session.setAttribute("currentUser", updated);
                    currentUser = updated;
                }
                request.setAttribute("passSuccess", "Đổi mật khẩu thành công!");
            } else {
                request.setAttribute("passError", "Mật khẩu hiện tại không đúng.");
            }
        }

        request.setAttribute("profileUser", currentUser);
        request.setAttribute("profileLoaded", Boolean.TRUE);
        getServletContext().getRequestDispatcher("/profile.jsp").forward(request, response);
    }
}
