package com.apartment.util;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.logging.Logger;
import java.util.logging.Level;

/**
 * ConnectionUtil - Database connection pooling using HikariCP
 */
public class ConnectionUtil {
    private static final Logger logger = Logger.getLogger(ConnectionUtil.class.getName());
    private static HikariDataSource dataSource;

    // Static initializer - runs once when class is loaded
    static {
        try {
            logger.info("🔧 Initializing database connection pool...");
            HikariConfig config = new HikariConfig();
            
            // SQL Server connection with SQL Server Authentication
            logger.info("   Setting JDBC URL...");
            // Get configuration from environment variables with fallbacks for development
            String jdbcUrl = System.getenv("DB_JDBC_URL") != null 
                ? System.getenv("DB_JDBC_URL")
                : "jdbc:sqlserver://localhost:1433;databaseName=ApartmentManagement;encrypt=true;trustServerCertificate=true";
            
            String dbUser = System.getenv("DB_USER") != null
                ? System.getenv("DB_USER")
                : "apartment";
            
            String dbPassword = System.getenv("DB_PASSWORD") != null
                ? System.getenv("DB_PASSWORD")
                : "Apartment@123!";
            
            config.setJdbcUrl(jdbcUrl);
            config.setDriverClassName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
            
            logger.info("   Setting credentials: user=" + dbUser);
            config.setUsername(dbUser);
            config.setPassword(dbPassword);
            
            // Connection pool settings
            logger.info("   Setting pool configuration...");
            config.setMaximumPoolSize(10);
            config.setMinimumIdle(2);
            config.setConnectionTimeout(30000); // 30 seconds
            config.setIdleTimeout(600000); // 10 minutes
            config.setMaxLifetime(1800000); // 30 minutes
            
            logger.info("   Creating HikariDataSource...");
            dataSource = new HikariDataSource(config);
            
            logger.info("✅ Database connection pool initialized successfully!");
        } catch (Exception e) {
            logger.log(Level.SEVERE, "❌ Failed to initialize database connection pool!", e);
        }
    }

    /**
     * Get a connection from the pool
     */
    public static Connection getConnection() throws SQLException {
        if (dataSource == null) {
            throw new SQLException("Database connection pool not initialized");
        }
        return dataSource.getConnection();
    }

    /**
     * Close a single connection
     */
    public static void closeConnection(Connection conn) {
        if (conn != null) {
            try {
                conn.close();
            } catch (SQLException e) {
                System.err.println("Error closing connection: " + e.getMessage());
            }
        }
    }

    /**
     * Get the data source (for advanced use)
     */
    public static HikariDataSource getDataSource() {
        return dataSource;
    }

    /**
     * Close the connection pool (should be called on application shutdown)
     */
    public static void shutdown() {
        if (dataSource != null && !dataSource.isClosed()) {
            dataSource.close();
            System.out.println("✓ Database connection pool closed");
        }
    }

    /**
     * Test the database connection
     */
    public static boolean testConnection() {
        try (Connection conn = getConnection()) {
            return conn.isValid(5);
        } catch (SQLException e) {
            System.err.println("✗ Database connection test failed: " + e.getMessage());
            return false;
        }
    }
}
