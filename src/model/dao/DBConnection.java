package model.dao;

import java.lang.reflect.InvocationHandler;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.concurrent.ArrayBlockingQueue;
import java.util.concurrent.BlockingQueue;

public class DBConnection {

    private static final int POOL_SIZE = 6;
    private static final long VALIDATE_IDLE_MS = 20_000L;
    private static final BlockingQueue<PooledSlot> POOL = new ArrayBlockingQueue<>(POOL_SIZE);
    private static volatile boolean driverLoaded = false;

    private static final class PooledSlot {
        final Connection raw;
        long lastUsedMs;

        PooledSlot(Connection raw) {
            this.raw = raw;
            this.lastUsedMs = System.currentTimeMillis();
        }
    }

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
                .append("?useUnicode=true&characterEncoding=UTF-8&allowPublicKeyRetrieval=true&connectTimeout=8000&socketTimeout=15000");
        if (!sslMode.isEmpty()) {
            sb.append("&sslMode=").append(sslMode);
        } else {
            sb.append("&useSSL=false");
        }
        return sb.toString();
    }

    private static void ensureDriver() throws ClassNotFoundException {
        if (!driverLoaded) {
            try {
                Class.forName("com.mysql.cj.jdbc.Driver");
            } catch (ClassNotFoundException e) {
                Class.forName("com.mysql.jdbc.Driver");
            }
            driverLoaded = true;
        }
    }

    private static Connection openRawConnection() throws ClassNotFoundException, SQLException {
        ensureDriver();
        String url = buildJdbcUrl();
        String user = firstEnv("root", "DB_USER", "MYSQLUSER");
        String pass = firstEnv("", "DB_PASS", "MYSQLPASSWORD");
        return DriverManager.getConnection(url, user, pass);
    }

    private static void closeQuietly(Connection c) {
        if (c != null) {
            try {
                c.close();
            } catch (SQLException ignored) {}
        }
    }

    private static Connection wrapPooled(final PooledSlot slot) {
        return (Connection) Proxy.newProxyInstance(
                Connection.class.getClassLoader(),
                new Class<?>[] { Connection.class },
                new InvocationHandler() {
                    private boolean logicallyClosed = false;

                    @Override
                    public Object invoke(Object proxy, Method method, Object[] args) throws Throwable {
                        String name = method.getName();
                        if ("close".equals(name)) {
                            if (!logicallyClosed) {
                                logicallyClosed = true;
                                releaseSlot(slot);
                            }
                            return null;
                        }
                        if ("isClosed".equals(name)) {
                            return logicallyClosed || slot.raw.isClosed();
                        }
                        if ("unwrap".equals(name) && args != null && args.length == 1 && args[0] == Connection.class) {
                            return slot.raw;
                        }
                        if (logicallyClosed) {
                            throw new SQLException("Connection already closed");
                        }
                        try {
                            return method.invoke(slot.raw, args);
                        } catch (InvocationTargetException e) {
                            throw e.getTargetException();
                        }
                    }
                });
    }

    private static void releaseSlot(PooledSlot slot) {
        try {
            if (slot.raw.isClosed()) {
                return;
            }
            if (!slot.raw.getAutoCommit()) {
                try {
                    slot.raw.rollback();
                } catch (SQLException ignored) {}
                slot.raw.setAutoCommit(true);
            }
            slot.lastUsedMs = System.currentTimeMillis();
            if (!POOL.offer(slot)) {
                closeQuietly(slot.raw);
            }
        } catch (SQLException e) {
            closeQuietly(slot.raw);
        }
    }

    /**
     * Borrows a pooled JDBC connection (avoiding repeated remote SSL handshakes).
     */
    public static Connection getConnection() throws ClassNotFoundException, SQLException {
        long now = System.currentTimeMillis();
        PooledSlot slot;
        while ((slot = POOL.poll()) != null) {
            try {
                if (slot.raw.isClosed()) {
                    continue;
                }
                if (now - slot.lastUsedMs > VALIDATE_IDLE_MS && !slot.raw.isValid(2)) {
                    closeQuietly(slot.raw);
                    continue;
                }
                slot.lastUsedMs = now;
                return wrapPooled(slot);
            } catch (SQLException e) {
                closeQuietly(slot.raw);
            }
        }
        return wrapPooled(new PooledSlot(openRawConnection()));
    }
}
