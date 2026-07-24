<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.baasconnect.model.User" %>
<%@ page import="com.baasconnect.model.ServiceProvider" %>
<%@ page import="com.baasconnect.model.Review" %>
<%@ page import="com.baasconnect.dao.UserDAO" %>
<%@ page import="com.baasconnect.dao.ReviewDAO" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        session.setAttribute("loginError", "Please sign in to view provider profiles.");
        response.sendRedirect("login.jsp");
        return;
    }

    String providerIdParam = request.getParameter("id");
    if (providerIdParam == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    int providerId = Integer.parseInt(providerIdParam);
    UserDAO userDAO = new UserDAO();
    ReviewDAO reviewDAO = new ReviewDAO();
    
    User userDetails = userDAO.getProviderById(providerId);
    if (userDetails == null || !"PROVIDER".equals(userDetails.getRole())) {
        out.println("<h3>Service Provider profile not found!</h3>");
        return;
    }
    
    ServiceProvider provider = (ServiceProvider) userDetails;
    List<Review> reviews = reviewDAO.getReviewsForProvider(providerId);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= provider.getName() %> - Provider Profile - Baas Connect</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        .profile-layout {
            display: grid;
            grid-template-columns: 1fr 2fr;
            gap: 30px;
            margin-top: 40px;
        }
        .review-card {
            background: rgba(255, 255, 255, 0.02);
            border: 1px solid var(--border-color);
            border-radius: var(--radius-md);
            padding: 20px;
            margin-bottom: 16px;
        }
    </style>
</head>
<body>

    <header>
        <div class="container nav-wrapper">
            <div class="logo">
                <i class="bi bi-lightning-charge-fill"></i> Baas Connect
            </div>
            <nav>
                <ul class="nav-links">
                    <li><a href="index.jsp">Home</a></li>
                    <% 
                        String dashboardUrl = "customer-dashboard.jsp";
                        if ("PROVIDER".equals(currentUser.getRole())) {
                            dashboardUrl = "provider-dashboard.jsp";
                        } else if ("ADMIN".equals(currentUser.getRole())) {
                            dashboardUrl = "admin-dashboard.jsp";
                        }
                    %>
                    <li><a href="<%= dashboardUrl %>">Dashboard</a></li>
                    <li><span style="color: var(--text-secondary); font-size:14px;">User: <strong><%= currentUser.getName() %></strong></span></li>
                    <li><a href="AuthServlet?action=logout" class="btn-nav" style="background: var(--danger)">Logout</a></li>
                </ul>
            </nav>
        </div>
    </header>

    <main class="container">
        
        <div style="margin-top: 30px;">
            <a href="javascript:history.back()" style="display: inline-flex; align-items: center; gap: 6px;">
                <i class="bi bi-arrow-left"></i> Back to Previous Page
            </a>
        </div>

        <div class="profile-layout">
            
            <div class="card" style="height: fit-content; text-align: center;">
                <div style="margin: 20px 0;"><i class="bi bi-person-workspace" style="font-size: 72px; color: var(--primary);"></i></div>
                <h2 style="font-size: 24px; margin-top: 16px; margin-bottom: 4px;"><%= provider.getName() %></h2>
                <div style="margin-bottom: 16px;">
                    <% if ("VERIFIED".equals(provider.getCertificationStatus())) { %>
                        <span class="badge badge-verified"><i class="bi bi-patch-check-fill"></i> Verified Certified</span>
                    <% } else { %>
                        <span class="badge badge-unverified"><i class="bi bi-exclamation-triangle-fill"></i> Unverified Profile</span>
                    <% } %>
                </div>

                <div class="star-rating" style="justify-content: center; font-size: 28px; margin-bottom: 8px;">
                    <i class="bi bi-star-fill"></i> <span style="color: white; font-weight: 700;"><%= String.format("%.1f", provider.getRating()) %></span>
                </div>
                <p style="font-size: 13px; color: var(--text-muted); margin-bottom: 24px;">Based on <%= reviews.size() %> customer ratings</p>

                <div style="border-top: 1px solid var(--border-color); padding-top: 20px; text-align: left;">
                    <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 10px;">
                        Specialties: <strong style="color: white;"><%= provider.getSkills() %></strong>
                    </p>
                    <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 10px;">
                        Experience: <strong style="color: white;"><%= provider.getExperienceYears() %> Years</strong>
                    </p>
                    <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 10px;">
                        Status: 
                        <% if ("AVAILABLE".equals(provider.getAvailability())) { %>
                            <span class="badge badge-success" style="padding: 2px 8px; font-size: 10px;">Available</span>
                        <% } else { %>
                            <span class="badge badge-danger" style="padding: 2px 8px; font-size: 10px;">Busy</span>
                        <% } %>
                    </p>
                    <p style="font-size: 14px; color: var(--text-secondary);">
                        Contact Phone: <strong style="color: var(--primary);"><%= provider.getPhone() %></strong>
                    </p>
                </div>
            </div>

            <div class="card">
                <h3 style="font-size: 22px; margin-bottom: 20px;">Customer Reviews & Feedback</h3>
                
                <% if (reviews.isEmpty()) { %>
                    <p style="color: var(--text-muted); text-align: center; padding: 40px 0;">
                        No reviews have been left for this provider yet.
                    </p>
                <% } else { %>
                    <div>
                        <% for (Review r : reviews) { %>
                            <div class="review-card">
                                <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px;">
                                    <h4 style="font-size: 15px;"><%= r.getHomeownerName() %></h4>
                                    <div class="star-rating" style="font-size: 14px;">
                                        <% for (int i=0; i<r.getRating(); i++) { %><i class="bi bi-star-fill"></i><% } %>
                                    </div>
                                </div>
                                <p style="font-size: 14px; color: var(--text-secondary); font-style: italic;">
                                    "<%= r.getComment() %>"
                                </p>
                                <p style="font-size: 11px; color: var(--text-muted); text-align: right; margin-top: 10px;">
                                    Submitted: <%= r.getCreatedAt().toString().substring(0, 10) %>
                                </p>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </div>

        </div>

    </main>

    <footer>
        <p>&copy; 2026 Baas Connect. All rights reserved.</p>
    </footer>

</body>
</html>
