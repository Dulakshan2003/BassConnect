package com.baasconnect.controller;

import com.baasconnect.dao.UserDAO;
import com.baasconnect.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AdminServlet")
public class AdminServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("admin-dashboard.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if ("verify".equals(action)) {
            String providerIdStr = request.getParameter("providerId");
            try {
                int providerId = Integer.parseInt(providerIdStr);
                boolean success = userDAO.verifyProvider(providerId, "VERIFIED");
                
                if (success) {
                    session.setAttribute("adminMsg", "Service Provider profile verified and certified successfully!");
                } else {
                    session.setAttribute("adminMsg", "Error: Failed to verify this provider.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("adminMsg", "Error: Invalid Provider ID format.");
            }
            response.sendRedirect("admin-dashboard.jsp");
        } else if ("assignWorker".equals(action)) {
            String taskIdStr = request.getParameter("taskId");
            String providerIdStr = request.getParameter("providerId");
            try {
                int taskId = Integer.parseInt(taskIdStr);
                int providerId = Integer.parseInt(providerIdStr);
                
                com.baasconnect.dao.BidDAO bidDAO = new com.baasconnect.dao.BidDAO();
                com.baasconnect.model.Bid bid = new com.baasconnect.model.Bid();
                bid.setTaskId(taskId);
                bid.setProviderId(providerId);
                bid.setPrice(0.0); // Direct assignment
                bid.setAvailabilityDate(new java.sql.Date(System.currentTimeMillis()));
                bid.setDurationHours(1);
                bid.setProposalText("Direct assignment by administrator");
                bid.setStatus(com.baasconnect.model.BidStatus.PENDING);
                
                boolean placed = bidDAO.placeBid(bid);
                if (placed) {
                    boolean accepted = bidDAO.acceptBid(bid.getId(), taskId);
                    if (accepted) {
                        session.setAttribute("adminMsg", "Worker successfully assigned to the task!");
                    } else {
                        session.setAttribute("adminMsg", "Error: Failed to accept assignment bid.");
                    }
                } else {
                    session.setAttribute("adminMsg", "Error: Failed to place assignment bid.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("adminMsg", "Error: Invalid task or provider ID.");
            }
            response.sendRedirect("admin-dashboard.jsp");
        } else if ("approveTask".equals(action)) {
            String taskIdStr = request.getParameter("taskId");
            try {
                int taskId = Integer.parseInt(taskIdStr);
                com.baasconnect.dao.TaskDAO taskDAO = new com.baasconnect.dao.TaskDAO();
                boolean success = taskDAO.updateTaskStatus(taskId, com.baasconnect.model.TaskStatus.PENDING);
                if (success) {
                    session.setAttribute("adminMsg", "Task request approved successfully! It is now active for bidding.");
                } else {
                    session.setAttribute("adminMsg", "Error: Failed to approve this task.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("adminMsg", "Error: Invalid task ID.");
            }
            response.sendRedirect("admin-dashboard.jsp");
        } else if ("rejectTask".equals(action)) {
            String taskIdStr = request.getParameter("taskId");
            try {
                int taskId = Integer.parseInt(taskIdStr);
                com.baasconnect.dao.TaskDAO taskDAO = new com.baasconnect.dao.TaskDAO();
                boolean success = taskDAO.updateTaskStatus(taskId, com.baasconnect.model.TaskStatus.CANCELLED);
                if (success) {
                    session.setAttribute("adminMsg", "Task request rejected and marked as cancelled.");
                } else {
                    session.setAttribute("adminMsg", "Error: Failed to reject this task.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("adminMsg", "Error: Invalid task ID.");
            }
            response.sendRedirect("admin-dashboard.jsp");
        } else {
            response.sendRedirect("admin-dashboard.jsp");
        }
    }
}
