<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.baasconnect.model.User" %>
<%@ page import="com.baasconnect.model.ServiceProvider" %>
<%@ page import="com.baasconnect.model.Task" %>
<%@ page import="com.baasconnect.model.Bid" %>
<%@ page import="com.baasconnect.dao.TaskDAO" %>
<%@ page import="com.baasconnect.dao.BidDAO" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"PROVIDER".equals(currentUser.getRole())) {
        session.setAttribute("loginError", "Please sign in as a Service Provider to access this dashboard.");
        response.sendRedirect("login.jsp");
        return;
    }

    ServiceProvider provider = (ServiceProvider) currentUser;
    
    TaskDAO taskDAO = new TaskDAO();
    BidDAO bidDAO = new BidDAO();
    
    // Fetch bids placed by this provider
    List<Bid> myBids = bidDAO.getBidsByProvider(provider.getId());
    
    // Fetch open tasks matching provider's skills
    List<Task> matchedTasks = new ArrayList<Task>();
    List<Task> allOpenTasks = taskDAO.getAllOpenTasks();
    List<String> mySkills = provider.getSkillsList();
    
    for (Task t : allOpenTasks) {
        if (mySkills.contains(t.getCategory())) {
            matchedTasks.add(t);
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Provider Dashboard - Baas Connect</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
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
                    <li><a href="provider-dashboard.jsp" class="active">Dashboard</a></li>
                    <li><span style="color: var(--text-secondary); font-size:14px;">Welcome, <strong><%= provider.getName() %></strong></span></li>
                    <li><a href="AuthServlet?action=logout" class="btn-nav" style="background: var(--danger)">Logout</a></li>
                </ul>
            </nav>
        </div>
    </header>

    <main class="container dashboard-grid">
        <aside class="sidebar">
            <div class="card" style="position: sticky; top: 100px; display: flex; flex-direction: column; gap: 20px;">
                <div>
                    <h3 style="font-size: 20px; margin-bottom: 8px; color: var(--secondary);">Provider Details</h3>
                    <p style="font-size: 13px; color: var(--text-secondary); margin-bottom: 6px;">Skills: <strong><%= provider.getSkills() %></strong></p>
                    <p style="font-size: 13px; color: var(--text-secondary);">Exp: <strong><%= provider.getExperienceYears() %> Years</strong></p>
                </div>
                
                <div style="border-top: 1px solid var(--border-color); padding-top: 16px;">
                    <h4 style="font-size: 14px; margin-bottom: 8px;">Account Status</h4>
                    <% if ("VERIFIED".equals(provider.getCertificationStatus())) { %>
                        <span class="badge badge-verified"><i class="bi bi-patch-check-fill"></i> Certified Provider</span>
                    <% } else { %>
                        <span class="badge badge-unverified"><i class="bi bi-exclamation-triangle-fill"></i> Unverified Account</span>
                        <p style="font-size: 11px; color: var(--text-muted); margin-top: 6px;">
                            Awaiting admin verification of trade credentials. Bidding is locked.
                        </p>
                    <% } %>
                </div>

                <div style="border-top: 1px solid var(--border-color); padding-top: 16px;">
                    <h4 style="font-size: 14px; margin-bottom: 8px;">Availability Status</h4>
                    <form action="AuthServlet" method="POST">
                        <input type="hidden" name="action" value="toggleAvailability">
                        <select name="availability" class="form-control" onchange="this.form.submit()" style="padding: 8px 12px; font-size: 13px;">
                            <option value="AVAILABLE" <%= "AVAILABLE".equals(provider.getAvailability()) ? "selected" : "" %>>Available for Work</option>
                            <option value="BUSY" <%= "BUSY".equals(provider.getAvailability()) ? "selected" : "" %>>Busy / Scheduled</option>
                        </select>
                    </form>
                </div>
            </div>
        </aside>

        <div class="main-content">
            <div class="page-title-row">
                <h2>Worker Dashboard</h2>
            </div>

            <%
                String bidMsg = (String) session.getAttribute("bidMsg");
                if (bidMsg != null) {
            %>
                <div class="alert alert-success">
                    <i class="bi bi-check-circle-fill"></i> <%= bidMsg %>
                </div>
            <%
                    session.removeAttribute("bidMsg");
                }
            %>

            <div class="stats-row">
                <div class="stat-card">
                    <p style="font-size: 14px; color: var(--text-secondary);">Overall Rating</p>
                    <div class="star-rating" style="font-size: 24px; margin-top: 6px;">
                        <i class="bi bi-star-fill"></i> <span style="font-size: 32px; color: white;"><%= String.format("%.1f", provider.getRating()) %></span>
                    </div>
                </div>
                <div class="stat-card">
                    <p style="font-size: 14px; color: var(--text-secondary);">Bids Placed</p>
                    <div class="stat-value" style="color: var(--primary);"><%= myBids.size() %></div>
                </div>
                <div class="stat-card">
                    <p style="font-size: 14px; color: var(--text-secondary);">Matched Tasks</p>
                    <div class="stat-value" style="color: var(--secondary);"><%= matchedTasks.size() %></div>
                </div>
            </div>

            <section class="card">
                <h3 style="font-size: 22px; margin-bottom: 8px;">Open Tasks Matching Your Skills (<%= provider.getSkills() %>)</h3>
                <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 20px;">
                    Submit competitive bids to win clients. Higher ratings and lower prices help you win!
                </p>

                <% if (matchedTasks.isEmpty()) { %>
                    <p style="color: var(--text-secondary); text-align: center; padding: 40px 0;">
                        No open tasks match your skills at the moment. Try updating your profile or check back later.
                    </p>
                <% } else { %>
                    <div class="task-list">
                        <% for (Task t : matchedTasks) { %>
                            <div class="task-item" style="border-left: 3px solid var(--secondary);">
                                <div class="item-details">
                                    <h4 style="font-size: 18px; margin-bottom: 4px;"><%= t.getTitle() %></h4>
                                    <p style="font-size: 13px; color: var(--text-muted); margin-bottom: 6px;">
                                        Posted by: <%= t.getHomeownerName() %>
                                    </p>
                                    <div class="item-meta">
                                        <span>Date: <%= t.getCreatedAt().toString().substring(0, 16) %></span>
                                    </div>
                                </div>
                                <div class="item-actions">
                                    <a href="TaskServlet?action=details&id=<%= t.getId() %>" class="btn btn-primary" style="padding: 8px 16px; font-size:13px;">Bid On Task</a>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </section>

            <section class="card">
                <h3 style="font-size: 22px; margin-bottom: 20px;">Your Placed Bids Status</h3>
                
                <% if (myBids.isEmpty()) { %>
                    <p style="color: var(--text-secondary); text-align: center; padding: 40px 0;">
                        You have not submitted any bids yet.
                    </p>
                <% } else { %>
                    <div class="bid-list">
                        <% 
                            for (Bid b : myBids) { 
                                Task taskObj = taskDAO.getTaskById(b.getTaskId());
                                String displayTitle = (taskObj != null) ? taskObj.getTitle() : "Task #" + b.getTaskId();
                                boolean isAdminAssigned = b.getProposalText() != null && b.getProposalText().contains("Direct assignment by administrator");
                        %>
                            <div class="bid-item">
                                <div class="item-details">
                                    <h4 style="font-size: 16px; margin-bottom: 4px;"><%= displayTitle %></h4>
                                    <div class="item-meta">
                                        <% if (isAdminAssigned) { %>
                                            <span style="color: var(--secondary); font-weight: 600;"><i class="bi bi-shield-check"></i> Assigned by Administrator</span>
                                        <% } else { %>
                                            <span>Your Bid: <strong>LKR <%= String.format("%.2f", b.getPrice()) %></strong></span>
                                            <span>Duration: <strong><%= b.getDurationHours() %> Hrs</strong></span>
                                            <span>Available: <strong><%= b.getAvailabilityDate() %></strong></span>
                                        <% } %>
                                        <span>Date: <%= b.getCreatedAt().toString().substring(0, 16) %></span>
                                    </div>
                                </div>
                                <div class="item-actions">
                                    <% if (b.getStatus() == com.baasconnect.model.BidStatus.PENDING) { %>
                                        <span class="badge badge-pending">Pending Review</span>
                                    <% } else if (b.getStatus() == com.baasconnect.model.BidStatus.ACCEPTED) { %>
                                        <% if (isAdminAssigned) { %>
                                            <span class="badge badge-success" style="background: rgba(99, 102, 241, 0.2); color: var(--primary);">Assigned Job</span>
                                        <% } else { %>
                                            <span class="badge badge-success">✓ Bid Won</span>
                                        <% } %>
                                    <% } else { %>
                                        <span class="badge badge-danger">Rejected</span>
                                    <% } %>
                                    <a href="TaskServlet?action=details&id=<%= b.getTaskId() %>" class="btn btn-outline" style="padding: 8px 16px; font-size:13px;">View Task</a>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } %>
            </section>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 Baas Connect. All rights reserved.</p>
    </footer>

</body>
</html>
