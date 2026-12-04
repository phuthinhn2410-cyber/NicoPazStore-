package controller;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.bean.User;
import model.bo.UserBO;

@WebFilter("/*")
public class AuthFilter implements Filter {

    private static final long SESSION_SYNC_INTERVAL_MS = 30_000L;

    @Override
    public void init(FilterConfig filterConfig) throws ServletException {}

    @Override
    public void destroy() {}

    private boolean isAdminRoute(String path) {
        return "/AdminProductServlet".equals(path) || "/admin-products.jsp".equals(path);
    }

    private boolean isAuthRequiredRoute(HttpServletRequest req, String path) {
        if ("/OrderServlet".equals(path) || "/orders.jsp".equals(path)
                || "/WishlistServlet".equals(path) || "/wishlist.jsp".equals(path)
                || "/ProfileServlet".equals(path) || "/profile.jsp".equals(path)) {
            return true;
        }
        if ("/CartServlet".equals(path) && "checkout".equals(req.getParameter("action"))) {
            return true;
        }
        if ("/ProductDetailServlet".equals(path) && "POST".equalsIgnoreCase(req.getMethod())) {
            return true;
        }
        return false;
    }

    private String buildSafeRedirectTarget(HttpServletRequest req, String path) {
        if ("/CartServlet".equals(path) && "checkout".equals(req.getParameter("action"))) {
            return "cart.jsp#checkout";
        }
        if ("/ProductDetailServlet".equals(path) && "POST".equalsIgnoreCase(req.getMethod())) {
            String pid = req.getParameter("productId");
            if (pid != null && !pid.trim().isEmpty()) {
                return "ProductDetailServlet?id=" + pid.trim() + "#reviews";
            }
            return "HomeServlet";
        }
        String target = path.startsWith("/") ? path.substring(1) : path;
        if (target.isEmpty()) target = "HomeServlet";
        String qs = req.getQueryString();
        if (qs != null && !qs.trim().isEmpty()) {
            target = target + "?" + qs;
        }
        return target;
    }

    private void redirectToLogin(HttpServletRequest req, HttpServletResponse res, String path, boolean accountLocked) throws IOException {
        if ("1".equals(req.getParameter("ajax"))) {
            res.setContentType("application/json;charset=UTF-8");
            res.getWriter().write("{\"loginRequired\":true}");
            return;
        }
        HttpSession session = req.getSession();
        session.setAttribute("redirectAfterLogin", buildSafeRedirectTarget(req, path));
        res.sendRedirect("login.jsp?" + (accountLocked ? "locked=1" : "authRequired=1"));
    }

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest req = (HttpServletRequest) request;
        HttpServletResponse res = (HttpServletResponse) response;
        req.setCharacterEncoding("UTF-8");

        String ctx = req.getContextPath();
        String uri = req.getRequestURI();
        String path = (ctx != null && !ctx.isEmpty() && uri.startsWith(ctx)) ? uri.substring(ctx.length()) : uri;

        boolean adminRoute = isAdminRoute(path);
        boolean authRoute = adminRoute || isAuthRequiredRoute(req, path);

        if (authRoute) {
            res.setHeader("Cache-Control", "no-store, no-cache, must-revalidate");
            res.setHeader("Pragma", "no-cache");
            res.setDateHeader("Expires", 0);

            HttpSession session = req.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

            if (currentUser == null) {
                redirectToLogin(req, res, path, false);
                return;
            }

            // Periodically sync role & lock state with DB (immediate on admin/checkout/profile)
            long now = System.currentTimeMillis();
            Long lastSync = (Long) session.getAttribute("lastUserSyncMs");
            boolean forceSync = adminRoute || "/ProfileServlet".equals(path)
                    || ("/CartServlet".equals(path) && "checkout".equals(req.getParameter("action")));
            if (forceSync || lastSync == null || (now - lastSync) > SESSION_SYNC_INTERVAL_MS) {
                UserBO userBO = new UserBO();
                User fresh = userBO.getUserByUsername(currentUser.getUsername());
                if (fresh == null || !fresh.isActive()) {
                    session.invalidate();
                    redirectToLogin(req, res, path, true);
                    return;
                }
                currentUser = fresh;
                session.setAttribute("currentUser", fresh);
                session.setAttribute("lastUserSyncMs", now);
            }

            if (adminRoute && !currentUser.isAdmin()) {
                res.setStatus(HttpServletResponse.SC_FORBIDDEN);
                req.getRequestDispatcher("/403.jsp").forward(req, res);
                return;
            }

            // Guard against bypassing Servlets by typing protected JSP URLs directly
            if ("/admin-products.jsp".equals(path) && req.getAttribute("productList") == null) {
                res.sendRedirect("AdminProductServlet");
                return;
            }
            if ("/orders.jsp".equals(path) && req.getAttribute("orders") == null) {
                res.sendRedirect("OrderServlet");
                return;
            }
            if ("/wishlist.jsp".equals(path) && req.getAttribute("wishlistItems") == null) {
                res.sendRedirect("WishlistServlet");
                return;
            }
            if ("/profile.jsp".equals(path) && req.getAttribute("profileLoaded") == null) {
                res.sendRedirect("ProfileServlet");
                return;
            }
        }

        chain.doFilter(request, response);
    }
}
