package com.baasconnect.dao;

import com.baasconnect.model.Review;
import com.baasconnect.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class ReviewDAO {

    /**
     * Adds a review for a completed task and updates the average rating of the provider.
     */
    public boolean addReview(Review review) {
        String insertReview = "INSERT INTO reviews (task_id, homeowner_id, provider_id, rating, comment) VALUES (?, ?, ?, ?, ?)";
        String updateTask = "UPDATE tasks SET status = 'COMPLETED' WHERE id = ?";
        
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Begin transaction
            
            try (PreparedStatement revStmt = conn.prepareStatement(insertReview, Statement.RETURN_GENERATED_KEYS);
                 PreparedStatement taskStmt = conn.prepareStatement(updateTask)) {
                
                revStmt.setInt(1, review.getTaskId());
                revStmt.setInt(2, review.getHomeownerId());
                revStmt.setInt(3, review.getProviderId());
                revStmt.setInt(4, review.getRating());
                revStmt.setString(5, review.getComment());
                
                int rows = revStmt.executeUpdate();
                if (rows > 0) {
                    try (ResultSet keys = revStmt.getGeneratedKeys()) {
                        if (keys.next()) {
                            review.setId(keys.getInt(1));
                        }
                    }
                    
                    taskStmt.setInt(1, review.getTaskId());
                    taskStmt.executeUpdate();
                    
                    conn.commit(); // Commit transaction
                    
                    updateProviderAverageRating(review.getProviderId());
                    return true;
                }
            } catch (SQLException e) {
                if (conn != null) conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            System.err.println("Error adding review: " + e.getMessage());
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true);
                    conn.close();
                } catch (SQLException ex) {
                    System.err.println("Error closing connection: " + ex.getMessage());
                }
            }
        }
        return false;
    }

    /**
     * Retrieves all reviews submitted for a specific service provider, showing the homeowner's name.
     */
    public List<Review> getReviewsForProvider(int providerId) {
        List<Review> list = new ArrayList<>();
        String query = "SELECT r.*, u.name AS homeowner_name FROM reviews r "
                + "JOIN customers u ON r.homeowner_id = u.id "
                + "WHERE r.provider_id = ? ORDER BY r.created_at DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, providerId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    Review review = new Review();
                    review.setId(rs.getInt("id"));
                    review.setTaskId(rs.getInt("task_id"));
                    review.setHomeownerId(rs.getInt("homeowner_id"));
                    review.setHomeownerName(rs.getString("homeowner_name"));
                    review.setProviderId(rs.getInt("provider_id"));
                    review.setRating(rs.getInt("rating"));
                    review.setComment(rs.getString("comment"));
                    review.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(review);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting reviews for provider: " + e.getMessage());
        }
        return list;
    }

    /**
     * Recalculates provider's average rating based on the reviews table and updates users table.
     */
    private void updateProviderAverageRating(int providerId) {
        String calcQuery = "SELECT AVG(rating) FROM reviews WHERE provider_id = ?";
        double avgRating = 0.0;
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(calcQuery)) {
            
            stmt.setInt(1, providerId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    avgRating = rs.getDouble(1);
                }
            }
            
            avgRating = Math.round(avgRating * 10.0) / 10.0;
            
            UserDAO userDAO = new UserDAO();
            userDAO.updateProviderRating(providerId, avgRating);
            
        } catch (SQLException e) {
            System.err.println("Error recalculating provider rating: " + e.getMessage());
        }
    }
}
