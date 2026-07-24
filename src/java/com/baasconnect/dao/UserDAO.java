package com.baasconnect.dao;

import com.baasconnect.model.Admin;
import com.baasconnect.model.Homeowner;
import com.baasconnect.model.ServiceProvider;
import com.baasconnect.model.User;
import com.baasconnect.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

public class UserDAO {

    /**
     * Registers a new User (Homeowner or ServiceProvider) in the database.
     */
    public boolean registerUser(User user) {
        String query;
        if (user instanceof ServiceProvider) {
            query = "INSERT INTO workers (name, email, password, phone, certification_status, skills, experience, rating, availability, address) "
                    + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        } else if (user instanceof Homeowner) {
            query = "INSERT INTO customers (name, email, password, phone, address) VALUES (?, ?, ?, ?, ?)";
        } else {
            query = "INSERT INTO admins (name, email, password, phone) VALUES (?, ?, ?, ?)";
        }
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setString(1, user.getName());
            stmt.setString(2, user.getEmail());
            stmt.setString(3, user.getPassword()); // In production, hash the password
            stmt.setString(4, user.getPhone());

            if (user instanceof ServiceProvider) {
                ServiceProvider sp = (ServiceProvider) user;
                stmt.setString(5, sp.getCertificationStatus());
                stmt.setString(6, sp.getSkills());
                stmt.setInt(7, sp.getExperienceYears());
                stmt.setDouble(8, sp.getRating());
                stmt.setString(9, sp.getAvailability());
                stmt.setString(10, sp.getAddress());
            } else if (user instanceof Homeowner) {
                stmt.setString(5, user.getAddress());
            }
            
            int rowsAffected = stmt.executeUpdate();
            if (rowsAffected > 0) {
                try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        user.setId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("Error registering user: " + e.getMessage());
        }
        return false;
    }

    /**
     * Authenticates a user and returns a specific subclass instance of User.
     */
    public User authenticateUser(String email, String password) {
        String customerQuery = "SELECT * FROM customers WHERE email = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(customerQuery)) {
            stmt.setString(1, email);
            stmt.setString(2, password);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Homeowner homeowner = new Homeowner(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("phone")
                    );
                    homeowner.setAddress(rs.getString("address"));
                    return homeowner;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error authenticating customer: " + e.getMessage());
        }

        String workerQuery = "SELECT * FROM workers WHERE email = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(workerQuery)) {
            stmt.setString(1, email);
            stmt.setString(2, password);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    ServiceProvider sp = new ServiceProvider(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("phone"),
                        rs.getString("skills"),
                        rs.getDouble("rating"),
                        rs.getString("certification_status"),
                        rs.getString("availability"),
                        rs.getInt("experience")
                    );
                    sp.setAddress(rs.getString("address"));
                    return sp;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error authenticating worker: " + e.getMessage());
        }

        String adminQuery = "SELECT * FROM admins WHERE email = ? AND password = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(adminQuery)) {
            stmt.setString(1, email);
            stmt.setString(2, password);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Admin admin = new Admin(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("phone")
                    );
                    return admin;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error authenticating admin: " + e.getMessage());
        }

        return null;
    }

    /**
     * Retrieves a customer by their ID.
     */
    public Homeowner getCustomerById(int id) {
        String query = "SELECT * FROM customers WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Homeowner homeowner = new Homeowner(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("phone")
                    );
                    homeowner.setAddress(rs.getString("address"));
                    return homeowner;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting customer by ID: " + e.getMessage());
        }
        return null;
    }

    /**
     * Retrieves a service provider (worker) by their ID.
     */
    public ServiceProvider getProviderById(int id) {
        String query = "SELECT * FROM workers WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    ServiceProvider sp = new ServiceProvider(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("phone"),
                        rs.getString("skills"),
                        rs.getDouble("rating"),
                        rs.getString("certification_status"),
                        rs.getString("availability"),
                        rs.getInt("experience")
                    );
                    sp.setAddress(rs.getString("address"));
                    return sp;
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting provider by ID: " + e.getMessage());
        }
        return null;
    }

    /**
     * Retrieves an admin by their ID.
     */
    public Admin getAdminById(int id) {
        String query = "SELECT * FROM admins WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            stmt.setInt(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return new Admin(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("email"),
                        rs.getString("password"),
                        rs.getString("phone")
                    );
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting admin by ID: " + e.getMessage());
        }
        return null;
    }

    /**
     * Retrieves a user by their ID.
     * Note: Deprecated as IDs are no longer unique across customers/workers/admins.
     */
    @Deprecated
    public User getUserById(int id) {
        User u = getCustomerById(id);
        if (u != null) return u;
        u = getProviderById(id);
        if (u != null) return u;
        return getAdminById(id);
    }

    /**
     * Updates certification status for a service provider.
     */
    public boolean verifyProvider(int providerId, String status) {
        String query = "UPDATE workers SET certification_status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, providerId);
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            System.err.println("Error verifying provider: " + e.getMessage());
        }
        return false;
    }

    /**
     * Updates availability status for a service provider.
     */
    public boolean updateAvailability(int providerId, String availability) {
        String query = "UPDATE workers SET availability = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, availability);
            stmt.setInt(2, providerId);
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            System.err.println("Error updating availability: " + e.getMessage());
        }
        return false;
    }

    /**
     * Fetches all unverified service providers for administrative review.
     */
    public List<ServiceProvider> getUnverifiedProviders() {
        List<ServiceProvider> list = new ArrayList<>();
        String query = "SELECT * FROM workers WHERE certification_status = 'UNVERIFIED'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                ServiceProvider sp = new ServiceProvider(
                    rs.getInt("id"),
                    rs.getString("name"),
                    rs.getString("email"),
                    rs.getString("password"),
                    rs.getString("phone"),
                    rs.getString("skills"),
                    rs.getDouble("rating"),
                    rs.getString("certification_status"),
                    rs.getString("availability"),
                    rs.getInt("experience")
                );
                sp.setAddress(rs.getString("address"));
                list.add(sp);
            }
        } catch (SQLException e) {
            System.err.println("Error listing unverified providers: " + e.getMessage());
        }
        return list;
    }

    /**
     * Fetches all service providers.
     */
    public List<ServiceProvider> getAllProviders() {
        List<ServiceProvider> list = new ArrayList<>();
        String query = "SELECT * FROM workers";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
             
            while (rs.next()) {
                ServiceProvider sp = new ServiceProvider(
                    rs.getInt("id"),
                    rs.getString("name"),
                    rs.getString("email"),
                    rs.getString("password"),
                    rs.getString("phone"),
                    rs.getString("skills"),
                    rs.getDouble("rating"),
                    rs.getString("certification_status"),
                    rs.getString("availability"),
                    rs.getInt("experience")
                );
                sp.setAddress(rs.getString("address"));
                list.add(sp);
            }
        } catch (SQLException e) {
            System.err.println("Error listing all providers: " + e.getMessage());
        }
        return list;
    }

    /**
     * Recalculates and updates the provider's overall rating.
     */
    public boolean updateProviderRating(int providerId, double avgRating) {
        String query = "UPDATE workers SET rating = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setDouble(1, avgRating);
            stmt.setInt(2, providerId);
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            System.err.println("Error updating provider rating: " + e.getMessage());
        }
        return false;
    }
}
