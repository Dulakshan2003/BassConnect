package com.baasconnect.dao;

import com.baasconnect.model.Bid;
import com.baasconnect.model.BidStatus;
import com.baasconnect.model.TaskStatus;
import com.baasconnect.util.DBConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class BidDAO {

    /**
     * Places a new bid on a task.
     * Updates task status to 'BIDDING_OPEN' if it was 'PENDING'.
     */
    public boolean placeBid(Bid bid) {
        String insertBidQuery = "INSERT INTO bids (task_id, provider_id, price, availability_date, duration_hours, proposal_text, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        String updateTaskQuery = "UPDATE tasks SET status = 'BIDDING_OPEN' WHERE id = ? AND status = 'PENDING'";
        
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Begin transaction
            
            try (PreparedStatement bidStmt = conn.prepareStatement(insertBidQuery, Statement.RETURN_GENERATED_KEYS);
                 PreparedStatement taskStmt = conn.prepareStatement(updateTaskQuery)) {
                
                bidStmt.setInt(1, bid.getTaskId());
                bidStmt.setInt(2, bid.getProviderId());
                bidStmt.setDouble(3, bid.getPrice());
                bidStmt.setDate(4, bid.getAvailabilityDate());
                bidStmt.setInt(5, bid.getDurationHours());
                bidStmt.setString(6, bid.getProposalText());
                bidStmt.setString(7, bid.getStatus().name());
                
                int rows = bidStmt.executeUpdate();
                if (rows > 0) {
                    try (ResultSet keys = bidStmt.getGeneratedKeys()) {
                        if (keys.next()) {
                            bid.setId(keys.getInt(1));
                        }
                    }
                    
                    taskStmt.setInt(1, bid.getTaskId());
                    taskStmt.executeUpdate();
                    
                    conn.commit(); // Commit transaction
                    return true;
                }
            } catch (SQLException e) {
                if (conn != null) conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            System.err.println("Error placing bid: " + e.getMessage());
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
     * Gets all bids for a task, joined with provider names and ratings.
     */
    public List<Bid> getBidsForTask(int taskId) {
        List<Bid> list = new ArrayList<>();
        String query = "SELECT b.*, u.name AS provider_name, u.rating AS provider_rating FROM bids b "
                + "JOIN workers u ON b.provider_id = u.id "
                + "WHERE b.task_id = ? ORDER BY b.price ASC, u.rating DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, taskId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapBidFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting bids for task: " + e.getMessage());
        }
        return list;
    }

    /**
     * Gets all bids placed by a specific provider.
     */
    public List<Bid> getBidsByProvider(int providerId) {
        List<Bid> list = new ArrayList<>();
        String query = "SELECT b.*, u.name AS provider_name, u.rating AS provider_rating FROM bids b "
                + "JOIN workers u ON b.provider_id = u.id "
                + "WHERE b.provider_id = ? ORDER BY b.created_at DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, providerId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapBidFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting bids by provider: " + e.getMessage());
        }
        return list;
    }

    /**
     * Accepts a specific bid:
     * - Marks the accepted bid as 'ACCEPTED'
     * - Marks all other bids for this task as 'REJECTED'
     * - Assigns the bid in the tasks table and changes task status to 'ACCEPTED'
     */
    public boolean acceptBid(int bidId, int taskId) {
        String acceptQuery = "UPDATE bids SET status = 'ACCEPTED' WHERE id = ?";
        String rejectQuery = "UPDATE bids SET status = 'REJECTED' WHERE task_id = ? AND id != ?";
        String assignTaskQuery = "UPDATE tasks SET selected_bid_id = ?, status = 'ACCEPTED' WHERE id = ?";
        
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // Begin transaction
            
            try (PreparedStatement acceptStmt = conn.prepareStatement(acceptQuery);
                 PreparedStatement rejectStmt = conn.prepareStatement(rejectQuery);
                 PreparedStatement taskStmt = conn.prepareStatement(assignTaskQuery)) {
                
                acceptStmt.setInt(1, bidId);
                acceptStmt.executeUpdate();
                
                rejectStmt.setInt(1, taskId);
                rejectStmt.setInt(2, bidId);
                rejectStmt.executeUpdate();
                
                taskStmt.setInt(1, bidId);
                taskStmt.setInt(2, taskId);
                taskStmt.executeUpdate();
                
                conn.commit(); // Commit transaction
                return true;
            } catch (SQLException e) {
                if (conn != null) conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            System.err.println("Error accepting bid: " + e.getMessage());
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
     * Helper to map result set rows to Bid model instances.
     */
    private Bid mapBidFromResultSet(ResultSet rs) throws SQLException {
        int id = rs.getInt("id");
        int taskId = rs.getInt("task_id");
        int providerId = rs.getInt("provider_id");
        double price = rs.getDouble("price");
        java.sql.Date date = rs.getDate("availability_date");
        int duration = rs.getInt("duration_hours");
        String proposal = rs.getString("proposal_text");
        BidStatus status = BidStatus.valueOf(rs.getString("status"));
        Timestamp createdAt = rs.getTimestamp("created_at");
        
        Bid bid = new Bid(id, taskId, providerId, price, date, duration, proposal, status, createdAt);
        bid.setProviderName(rs.getString("provider_name"));
        bid.setProviderRating(rs.getDouble("provider_rating"));
        return bid;
    }
}
