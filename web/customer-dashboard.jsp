<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.baasconnect.model.User" %>
<%@ page import="com.baasconnect.model.Task" %>
<%@ page import="com.baasconnect.model.TaskStatus" %>
<%@ page import="com.baasconnect.dao.TaskDAO" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"CUSTOMER".equals(currentUser.getRole())) {
        session.setAttribute("loginError", "Please sign in as a Customer to access the dashboard.");
        response.sendRedirect("login.jsp");
        return;
    }

    TaskDAO taskDAO = new TaskDAO();
    List<Task> myTasks = taskDAO.getTasksByHomeowner(currentUser.getId());

    // Calculate quick stats
    int totalPosted = myTasks.size();
    int activeJobs = 0;
    int completedJobs = 0;
    for (Task t : myTasks) {
        if (t.getStatus() == TaskStatus.ACCEPTED || t.getStatus() == TaskStatus.BIDDING_OPEN || t.getStatus() == TaskStatus.PENDING) {
            activeJobs++;
        } else if (t.getStatus() == TaskStatus.COMPLETED) {
            completedJobs++;
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Customer Dashboard - Baas Connect</title>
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
                    <li><a href="customer-dashboard.jsp" class="active">Dashboard</a></li>
                    <li><span style="color: var(--text-secondary); font-size:14px;">Welcome, <strong><%= currentUser.getName() %></strong></span></li>
                    <li><a href="AuthServlet?action=logout" class="btn-nav" style="background: var(--danger)">Logout</a></li>
                </ul>
            </nav>
        </div>
    </header>

    <main class="container dashboard-grid">
        <aside class="sidebar">
            <div class="card" style="position: sticky; top: 100px;">
                <h3 style="font-size: 20px; margin-bottom: 20px; color: var(--primary);">Actions</h3>
                <a href="#post-task-section" class="btn btn-primary" style="width: 100%; margin-bottom: 12px;">Post New Task</a>
                <div style="border-top: 1px solid var(--border-color); padding-top: 20px; margin-top: 20px;">
                    <p style="font-size: 13px; color: var(--text-secondary);">Role: <span class="badge badge-active" style="padding: 2px 8px; font-size:10px;">Homeowner</span></p>
                    <p style="font-size: 13px; color: var(--text-secondary); margin-top: 8px;">Phone: <%= currentUser.getPhone() %></p>
                </div>
            </div>
        </aside>

        <div class="main-content">
            <div class="page-title-row">
                <h2>Homeowner Dashboard</h2>
            </div>

            <%
                String taskMsg = (String) session.getAttribute("taskMsg");
                if (taskMsg != null) {
            %>
                <div class="alert alert-success">
                    <i class="bi bi-check-circle-fill"></i> <%= taskMsg %>
                </div>
            <%
                    session.removeAttribute("taskMsg");
                }
            %>

            <div class="stats-row">
                <div class="stat-card">
                    <p style="font-size: 14px; color: var(--text-secondary);">Total Tasks Posted</p>
                    <div class="stat-value" style="color: var(--primary);"><%= totalPosted %></div>
                </div>
                <div class="stat-card">
                    <p style="font-size: 14px; color: var(--text-secondary);">Active / Bidding</p>
                    <div class="stat-value" style="color: var(--secondary);"><%= activeJobs %></div>
                </div>
                <div class="stat-card">
                    <p style="font-size: 14px; color: var(--text-secondary);">Completed Repairs</p>
                    <div class="stat-value" style="color: var(--success);"><%= completedJobs %></div>
                </div>
            </div>

            <section class="card" id="post-task-section" style="border-left: 4px solid var(--primary);">
                <h3 style="font-size: 22px; margin-bottom: 16px;">Post a New Repair Job</h3>
                <form action="TaskServlet" method="POST">
                    <input type="hidden" name="action" value="create">
                    <div style="display: grid; grid-template-columns: 2fr 1fr; gap: 15px; margin-bottom: 20px;">
                        <div class="form-group" style="margin-bottom: 0;">
                            <label for="title">Job Title</label>
                            <input type="text" id="title" name="title" class="form-control" placeholder="e.g. Fix Kitchen Sink Leak" required>
                        </div>
                        <div class="form-group" style="margin-bottom: 0;">
                            <label for="category">Category</label>
                             <select id="category" name="category" class="form-control" required>
                                <option value="Plumber">Plumber</option>
                                <option value="Electrician">Electrician</option>
                                <option value="Carpenter">Carpenter</option>
                                <option value="Painter">Painter</option>
                                <option value="Welder">Welder</option>
                            </select>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="description">Task Description & Requirements</label>
                        <textarea id="description" name="description" class="form-control" rows="4" placeholder="Describe the problem, specific details, tools needed, or preferred timings..." required></textarea>
                    </div>

                    <button type="submit" class="btn btn-primary">Publish Bidding Task</button>
                </form>
            </section>

            <section class="card">
                <h3 style="font-size: 22px; margin-bottom: 20px;">Your Posted Repair Jobs</h3>
                
                <% if (myTasks.isEmpty()) { %>
                    <p style="color: var(--text-secondary); text-align: center; padding: 40px 0;">
                        You have not posted any repair tasks yet. Use the form above to post your first task.
                    </p>
                <% } else { %>
                    <div class="task-list">
                        <% for (Task t : myTasks) { %>
                            <div class="task-item">
                                <div class="item-details">
                                    <h4 style="font-size: 18px; margin-bottom: 4px;"><%= t.getTitle() %></h4>
                                    <div class="item-meta">
                                        <span>Category: <strong><%= t.getCategory() %></strong></span>
                                        <span>Date: <%= t.getCreatedAt().toString().substring(0, 16) %></span>
                                    </div>
                                </div>
                                <div class="item-actions">
                                    <% if (t.getStatus() == TaskStatus.AWAITING_PAYMENT) { %>
                                        <span class="badge badge-pending" style="background: rgba(220,38,38,0.1); color: var(--danger); border-color: rgba(220,38,38,0.2);">Unpaid</span>
                                        <a href="payment.jsp?taskId=<%= t.getId() %>" class="btn btn-primary" style="padding: 8px 16px; font-size:13px; background: var(--accent); color: white !important;">Pay 1000 LKR</a>
                                    <% } else if (t.getStatus() == TaskStatus.AWAITING_APPROVAL) { %>
                                        <span class="badge badge-pending">Awaiting Approval</span>
                                    <% } else if (t.getStatus() == TaskStatus.PENDING) { %>
                                        <span class="badge badge-pending">Pending Bids</span>
                                    <% } else if (t.getStatus() == TaskStatus.BIDDING_OPEN) { %>
                                        <span class="badge badge-active">Bidding Active</span>
                                    <% } else if (t.getStatus() == TaskStatus.ACCEPTED) { %>
                                        <span class="badge badge-success">Assigned</span>
                                    <% } else if (t.getStatus() == TaskStatus.COMPLETED) { %>
                                        <span class="badge badge-success" style="background: rgba(16, 185, 129, 0.3);">Completed</span>
                                    <% } else { %>
                                        <span class="badge badge-danger">Cancelled</span>
                                    <% } %>
                                    
                                    <% if (t.getStatus() != TaskStatus.AWAITING_PAYMENT) { %>
                                        <a href="TaskServlet?action=details&id=<%= t.getId() %>" class="btn btn-outline" style="padding: 8px 16px; font-size:13px;">View Details</a>
                                    <% } %>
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
