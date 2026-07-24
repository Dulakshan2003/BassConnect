package com.baasconnect.dao;

import com.baasconnect.model.Task;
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

public class TaskDAO {

    /**
     * Inserts a new task posting.
     */
    public boolean createTask(Task task) {
        String query = "INSERT INTO tasks (homeowner_id, title, description, category, budget, status) VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query, Statement.RETURN_GENERATED_KEYS)) {
            
            stmt.setInt(1, task.getHomeownerId());
            stmt.setString(2, task.getTitle());
            stmt.setString(3, task.getDescription());
            stmt.setString(4, task.getCategory());
            stmt.setDouble(5, task.getBudget());
            stmt.setString(6, task.getStatus().name());
            
            int rowsAffected = stmt.executeUpdate();
            if (rowsAffected > 0) {
                try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        task.setId(generatedKeys.getInt(1));
                    }
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("Error creating task: " + e.getMessage());
        }
        return false;
    }

    /**
     * Gets a single task by ID, including the posting homeowner's name.
     */
    public Task getTaskById(int id) {
        String query = "SELECT t.*, u.name AS homeowner_name FROM tasks t "
                + "JOIN customers u ON t.homeowner_id = u.id WHERE t.id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, id);
            
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapTaskFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting task by ID: " + e.getMessage());
        }
        return null;
    }

    /**
     * Lists all tasks (sorted by newest first).
     */
    public List<Task> getAllTasks() {
        List<Task> list = new ArrayList<>();
        String query = "SELECT t.*, u.name AS homeowner_name FROM tasks t "
                + "JOIN customers u ON t.homeowner_id = u.id ORDER BY t.created_at DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                list.add(mapTaskFromResultSet(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error getting all tasks: " + e.getMessage());
        }
        return list;
    }

    /**
     * Lists tasks belonging to a specific homeowner.
     */
    public List<Task> getTasksByHomeowner(int homeownerId) {
        List<Task> list = new ArrayList<>();
        String query = "SELECT t.*, u.name AS homeowner_name FROM tasks t "
                + "JOIN customers u ON t.homeowner_id = u.id WHERE t.homeowner_id = ? ORDER BY t.created_at DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, homeownerId);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTaskFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error getting tasks by homeowner: " + e.getMessage());
        }
        return list;
    }

    /**
     * Lists open bidding tasks filtered by trade category.
     */
    public List<Task> getOpenTasksByCategory(String category) {
        List<Task> list = new ArrayList<>();
        String query = "SELECT t.*, u.name AS homeowner_name FROM tasks t "
                + "JOIN customers u ON t.homeowner_id = u.id "
                + "WHERE t.category = ? AND t.status IN ('PENDING', 'BIDDING_OPEN') "
                + "ORDER BY t.created_at DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, category);
            
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTaskFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error filtering open tasks: " + e.getMessage());
        }
        return list;
    }

    /**
     * Lists all open bidding tasks (for general browse).
     */
    public List<Task> getAllOpenTasks() {
        List<Task> list = new ArrayList<>();
        String query = "SELECT t.*, u.name AS homeowner_name FROM tasks t "
                + "JOIN customers u ON t.homeowner_id = u.id "
                + "WHERE t.status IN ('PENDING', 'BIDDING_OPEN') "
                + "ORDER BY t.created_at DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                list.add(mapTaskFromResultSet(rs));
            }
        } catch (SQLException e) {
            System.err.println("Error listing open tasks: " + e.getMessage());
        }
        return list;
    }

    /**
     * Lists all tasks under a specific status.
     */
    public List<Task> getTasksByStatus(TaskStatus status) {
        List<Task> list = new ArrayList<>();
        String query = "SELECT t.*, u.name AS homeowner_name FROM tasks t "
                + "JOIN customers u ON t.homeowner_id = u.id "
                + "WHERE t.status = ? "
                + "ORDER BY t.created_at DESC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, status.name());
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) {
                    list.add(mapTaskFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            System.err.println("Error listing tasks by status: " + e.getMessage());
        }
        return list;
    }

    /**
     * Updates the status of a task.
     */
    public boolean updateTaskStatus(int taskId, TaskStatus status) {
        String query = "UPDATE tasks SET status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setString(1, status.name());
            stmt.setInt(2, taskId);
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            System.err.println("Error updating task status: " + e.getMessage());
        }
        return false;
    }

    /**
     * Assigns the selected bid to the task, changing status to ACCEPTED.
     */
    public boolean selectBidForTask(int taskId, int bidId) {
        String query = "UPDATE tasks SET selected_bid_id = ?, status = 'ACCEPTED' WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(query)) {
            
            stmt.setInt(1, bidId);
            stmt.setInt(2, taskId);
            return stmt.executeUpdate() > 0;
            
        } catch (SQLException e) {
            System.err.println("Error selecting bid for task: " + e.getMessage());
        }
        return false;
    }

    /**
     * Helper to map result set rows to Task model instances.
     */
    private Task mapTaskFromResultSet(ResultSet rs) throws SQLException {
        int id = rs.getInt("id");
        int homeownerId = rs.getInt("homeowner_id");
        String title = rs.getString("title");
        String description = rs.getString("description");
        String category = rs.getString("category");
        double budget = rs.getDouble("budget");
        TaskStatus status = TaskStatus.valueOf(rs.getString("status"));
        Timestamp createdAt = rs.getTimestamp("created_at");
        
        int selectedBid = rs.getInt("selected_bid_id");
        Integer selectedBidId = rs.wasNull() ? null : selectedBid;
        
        Task task = new Task(id, homeownerId, title, description, category, budget, status, createdAt, selectedBidId);
        task.setHomeownerName(rs.getString("homeowner_name"));
        return task;
    }
}
