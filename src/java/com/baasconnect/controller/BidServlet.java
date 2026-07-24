package com.baasconnect.controller;

import com.baasconnect.dao.BidDAO;
import com.baasconnect.model.Bid;
import com.baasconnect.model.BidStatus;
import com.baasconnect.model.User;
import java.io.IOException;
import java.sql.Date;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/BidServlet")
public class BidServlet extends HttpServlet {
    private final BidDAO bidDAO = new BidDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("index.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        if ("submit".equals(action)) {
            if (!"PROVIDER".equals(currentUser.getRole())) {
                response.sendRedirect("index.jsp");
                return;
            }

            String taskIdStr = request.getParameter("taskId");
            String priceStr = request.getParameter("price");
            String availDateStr = request.getParameter("availDate");
            String durationStr = request.getParameter("duration");
            String proposal = request.getParameter("proposal");

            try {
                int taskId = Integer.parseInt(taskIdStr);
                double price = Double.parseDouble(priceStr);
                Date availDate = Date.valueOf(availDateStr);
                int duration = Integer.parseInt(durationStr);

                Bid bid = new Bid();
                bid.setTaskId(taskId);
                bid.setProviderId(currentUser.getId());
                bid.setPrice(price);
                bid.setAvailabilityDate(availDate);
                bid.setDurationHours(duration);
                bid.setProposalText(proposal);
                bid.setStatus(BidStatus.PENDING);

                boolean success = bidDAO.placeBid(bid);
                if (success) {
                    session.setAttribute("bidMsg", "Quote submitted successfully! The customer has been notified.");
                } else {
                    session.setAttribute("bidMsg", "Error: Failed to submit your quote.");
                }
                response.sendRedirect("provider-dashboard.jsp");
            } catch (Exception e) {
                session.setAttribute("bidMsg", "Error: Invalid form parameters. " + e.getMessage());
                response.sendRedirect("provider-dashboard.jsp");
            }

        } else if ("accept".equals(action)) {
            if (!"CUSTOMER".equals(currentUser.getRole())) {
                response.sendRedirect("index.jsp");
                return;
            }

            String bidIdStr = request.getParameter("bidId");
            String taskIdStr = request.getParameter("taskId");

            try {
                int bidId = Integer.parseInt(bidIdStr);
                int taskId = Integer.parseInt(taskIdStr);

                boolean success = bidDAO.acceptBid(bidId, taskId);
                if (success) {
                    session.setAttribute("taskMsg", "Provider assigned successfully! Work is now in progress.");
                } else {
                    session.setAttribute("taskMsg", "Error: Failed to accept this bid.");
                }
                response.sendRedirect("task-details.jsp?id=" + taskId);
            } catch (Exception e) {
                response.sendRedirect("customer-dashboard.jsp");
            }
        }
    }
}
