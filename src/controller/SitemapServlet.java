package controller;

import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.bean.Product;
import model.bo.ProductBO;

@WebServlet("/sitemap.xml")
public class SitemapServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private static String getBaseUrl(HttpServletRequest req) {
        String proto = req.getHeader("X-Forwarded-Proto");
        String scheme = (proto != null && !proto.trim().isEmpty()) ? proto.trim() : req.getScheme();
        String hostHeader = req.getHeader("X-Forwarded-Host");
        String host = (hostHeader != null && !hostHeader.trim().isEmpty()) ? hostHeader.trim() : req.getServerName();
        int port = req.getServerPort();
        StringBuilder base = new StringBuilder(scheme).append("://").append(host);
        if (hostHeader == null && (("http".equalsIgnoreCase(scheme) && port != 80)
                || ("https".equalsIgnoreCase(scheme) && port != 443))) {
            base.append(":").append(port);
        }
        base.append(req.getContextPath());
        return base.toString();
    }

    private static String escapeXml(String s) {
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&apos;");
    }

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/xml;charset=UTF-8");
        String base = getBaseUrl(request);

        String[] staticPaths = {
            "/HomeServlet",
            "/ShopServlet",
            "/ShopServlet?collection=Hello+Kitty",
            "/ShopServlet?collection=NEW",
            "/ShopServlet?collection=BEST+SELLER",
            "/ShopServlet?collection=JEANS",
            "/ShopServlet?collection=%C3%81o+Thun",
            "/ShopServlet?collection=Baby+Tee",
            "/ShopServlet?collection=Hoodie+%26+Jacket",
            "/ShopServlet?collection=Qu%E1%BA%A7n",
            "/ShopServlet?collection=Ph%E1%BB%A5+Ki%E1%BB%87n"
        };

        PrintWriter out = response.getWriter();
        out.println("<?xml version=\"1.0\" encoding=\"UTF-8\"?>");
        out.println("<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">");

        for (int i = 0; i < staticPaths.length; i++) {
            String prio = (i == 0) ? "1.0" : "0.9";
            out.println("  <url><loc>" + escapeXml(base + staticPaths[i]) + "</loc><changefreq>daily</changefreq><priority>" + prio + "</priority></url>");
        }

        ProductBO productBO = new ProductBO();
        List<Product> products = productBO.filterProducts(null, null, null, (String) null, (String) null, null, null, "newest");
        for (Product p : products) {
            out.println("  <url><loc>" + escapeXml(base + "/ProductDetailServlet?id=" + p.getId()) + "</loc><changefreq>weekly</changefreq><priority>0.8</priority></url>");
        }

        out.println("</urlset>");
    }
}
