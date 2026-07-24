package com.baasconnect.controller;

import com.baasconnect.dao.ReviewDAO;
import com.baasconnect.model.Review;
import com.baasconnect.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/ReviewServlet")
public class ReviewServlet extends HttpServlet {
    private final ReviewDAO reviewDAO = new ReviewDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("index.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null || !"CUSTOMER".equals(currentUser.getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }

        String taskIdStr = request.getParameter("taskId");
        String providerIdStr = request.getParameter("providerId");
        String ratingStr = request.getParameter("rating");
        String comment = request.getParameter("comment");

        try {
            int taskId = Integer.parseInt(taskIdStr);
            int providerId = Integer.parseInt(providerIdStr);
            int rating = Integer.parseInt(ratingStr);

            Review review = new Review();
            review.setTaskId(taskId);
            review.setHomeownerId(currentUser.getId());
            review.setProviderId(providerId);
            review.setRating(rating);
            review.setComment(comment);

            boolean success = reviewDAO.addReview(review);
            if (success) {
                session.setAttribute("taskMsg", "Feedback submitted! Task completed successfully.");
            } else {
                session.setAttribute("taskMsg", "Error: Failed to submit your review.");
            }
            response.sendRedirect("task-details.jsp?id=" + taskId);
        } catch (Exception e) {
            response.sendRedirect("customer-dashboard.jsp");
        }
    }
}
