package com.baasconnect.controller;

import com.baasconnect.dao.TaskDAO;
import com.baasconnect.model.Task;
import com.baasconnect.model.TaskStatus;
import com.baasconnect.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/TaskServlet")
public class TaskServlet extends HttpServlet {
    private final TaskDAO taskDAO = new TaskDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("details".equals(action)) {
            String idStr = request.getParameter("id");
            if (idStr != null) {
                response.sendRedirect("task-details.jsp?id=" + idStr);
            } else {
                response.sendRedirect("index.jsp");
            }
        } else {
            response.sendRedirect("index.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null || !"CUSTOMER".equals(currentUser.getRole())) {
            response.sendRedirect("login.jsp");
            return;
        }

        if ("create".equals(action)) {
            String title = request.getParameter("title");
            String category = request.getParameter("category");
            String description = request.getParameter("description");

            double budget = 999999.0;

            Task task = new Task();
            task.setHomeownerId(currentUser.getId());
            task.setTitle(title);
            task.setCategory(category);
            task.setBudget(budget);
            task.setDescription(description);
            task.setStatus(TaskStatus.AWAITING_PAYMENT);

            boolean success = taskDAO.createTask(task);
            if (success) {
                response.sendRedirect("payment.jsp?taskId=" + task.getId());
            } else {
                session.setAttribute("taskMsg", "Error: Failed to post the task.");
                response.sendRedirect("customer-dashboard.jsp");
            }
        } else if ("pay".equals(action)) {
            String taskIdStr = request.getParameter("taskId");
            try {
                int taskId = Integer.parseInt(taskIdStr);
                boolean success = taskDAO.updateTaskStatus(taskId, TaskStatus.AWAITING_APPROVAL);
                if (success) {
                    session.setAttribute("taskMsg", "Payment of 1000 LKR received! Booking sent to administration for approval.");
                } else {
                    session.setAttribute("taskMsg", "Error: Failed to register payment.");
                }
            } catch (NumberFormatException e) {
                session.setAttribute("taskMsg", "Error: Invalid task ID.");
            }
            response.sendRedirect("customer-dashboard.jsp");
        } else {
            response.sendRedirect("customer-dashboard.jsp");
        }
    }
}
