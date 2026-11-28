package model.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    private static String firstEnv(String fallback, String... keys) {
        for (String key : keys) {
            String val = System.getenv(key);
            if (val != null && !val.trim().isEmpty()) {
                return val.trim();
            }
        }
        return fallback;
    }

    private static String buildJdbcUrl() {
        String explicitUrl = firstEnv(null, "DB_URL", "JDBC_DATABASE_URL");
        if (explicitUrl != null) {
            return explicitUrl;
        }
        String host = firstEnv("localhost", "DB_HOST", "MYSQLHOST");
        String port = firstEnv("3307", "DB_PORT", "MYSQLPORT");
        String name = firstEnv("noithat_db", "DB_NAME", "MYSQLDATABASE");
        String sslMode = firstEnv("", "DB_SSL_MODE");
        StringBuilder sb = new StringBuilder("jdbc:mysql://")
                .append(host).append(":").append(port).append("/").append(name)
                .append("?useUnicode=true&characterEncoding=UTF-8&allowPublicKeyRetrieval=true");
        if (!sslMode.isEmpty()) {
            sb.append("&sslMode=").append(sslMode);
        } else {
            sb.append("&useSSL=false");
        }
        return sb.toString();
    }

    public static Connection getConnection() throws ClassNotFoundException, SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            Class.forName("com.mysql.jdbc.Driver");
        }
        String url = buildJdbcUrl();
        String user = firstEnv("root", "DB_USER", "MYSQLUSER");
        String pass = firstEnv("", "DB_PASS", "MYSQLPASSWORD");
        return DriverManager.getConnection(url, user, pass);
    }
}
