package com.baasconnect.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;

public class DBConnection {
    private static final String BASE_URL = "jdbc:mysql://localhost:3306/?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String URL = "jdbc:mysql://localhost:3306/baas_connect_db?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";
    private static final String USER = "root";
    private static final String PASSWORD = "Dulakshan2003@#"; // Default password for local MySQL

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("Baas Connect Error: MySQL JDBC Driver not found in classpath. " + e.getMessage());
            try {
                Class.forName("com.mysql.jdbc.Driver");
            } catch (ClassNotFoundException ex) {
                System.err.println("Baas Connect Error: Older MySQL JDBC Driver fallback also failed. " + ex.getMessage());
            }
        }
    }

    /**
     * Ensures the database exists on MySQL server.
     */
    private static synchronized void ensureDatabaseExists() {
        try (Connection conn = DriverManager.getConnection(BASE_URL, USER, PASSWORD);
             Statement stmt = conn.createStatement()) {
            stmt.executeUpdate("CREATE DATABASE IF NOT EXISTS baas_connect_db;");
        } catch (SQLException e) {
            System.err.println("Baas Connect Error: Auto database creation attempt failed. " + e.getMessage());
        }
    }

    /**
     * Get a connection to the MySQL database
     * @return Connection object
     * @throws SQLException if connection fails
     */
    public static Connection getConnection() throws SQLException {
        try {
            return DriverManager.getConnection(URL, USER, PASSWORD);
        } catch (SQLException e) {
            if (e.getErrorCode() == 1049 || (e.getMessage() != null && e.getMessage().contains("Unknown database"))) {
                ensureDatabaseExists();
                return DriverManager.getConnection(URL, USER, PASSWORD);
            }
            throw e;
        }
    }
}

