<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.baasconnect.model.User" %>
<%@ page import="com.baasconnect.model.ServiceProvider" %>
<%@ page import="com.baasconnect.model.Task" %>
<%@ page import="com.baasconnect.model.TaskStatus" %>
<%@ page import="com.baasconnect.dao.UserDAO" %>
<%@ page import="com.baasconnect.dao.TaskDAO" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"ADMIN".equals(currentUser.getRole())) {
        session.setAttribute("loginError", "Administrative access required.");
        response.sendRedirect("login.jsp");
        return;
    }

    UserDAO userDAO = new UserDAO();
    TaskDAO taskDAO = new TaskDAO();
    List<ServiceProvider> pendingProviders = userDAO.getUnverifiedProviders();
    List<Task> openTasks = taskDAO.getAllOpenTasks();
    List<ServiceProvider> allProviders = userDAO.getAllProviders();
    List<Task> pendingApprovals = taskDAO.getTasksByStatus(TaskStatus.AWAITING_APPROVAL);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard - Baas Connect</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        .admin-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }
        .admin-table th, .admin-table td {
            padding: 12px 16px;
            text-align: left;
            border-bottom: 1px solid var(--border-color);
        }
        .admin-table th {
            font-family: var(--font-heading);
            font-weight: 600;
            color: var(--text-secondary);
            background: rgba(255,255,255,0.02);
        }
    </style>
</head>
<body>

    <header>
        <div class="container nav-wrapper">
            <div class="logo">
                <i class="bi bi-lightning-charge-fill"></i> Baas Connect <span class="badge badge-danger" style="font-size:10px; margin-left:8px; vertical-align: middle;">Admin</span>
            </div>
            <nav>
                <ul class="nav-links">
                    <li><a href="index.jsp">Home</a></li>
                    <li><a href="admin-dashboard.jsp" class="active">Dashboard</a></li>
                    <li><span style="color: var(--text-secondary); font-size:14px;">Welcome, <strong><%= currentUser.getName() %></strong></span></li>
                    <li><a href="AuthServlet?action=logout" class="btn-nav" style="background: var(--danger)">Logout</a></li>
                </ul>
            </nav>
        </div>
    </header>

    <main class="container" style="padding-top: 40px;">
        
        <h2>Platform Control Center</h2>
        
        <%
            String adminMsg = (String) session.getAttribute("adminMsg");
            if (adminMsg != null) {
        %>
            <div class="alert alert-success" style="margin-top: 20px;">
                <i class="bi bi-check-circle-fill"></i> <%= adminMsg %>
            </div>
        <%
                session.removeAttribute("adminMsg");
            }
        %>

        <div style="display: grid; grid-template-columns: 1fr 3fr; gap: 30px; margin-top: 30px;">
            
            <div class="card" style="height: fit-content;">
                <h3 style="font-size: 18px; margin-bottom: 16px; color: var(--primary);">Platform Summary</h3>
                <div style="display: flex; flex-direction: column; gap: 14px;">
                    <div>
                        <p style="font-size: 13px; color: var(--text-secondary);">Awaiting Verification</p>
                        <div class="stat-value" style="font-size: 28px; color: var(--secondary);"><%= pendingProviders.size() %></div>
                    </div>
                    <div style="border-top: 1px solid var(--border-color); padding-top: 14px;">
                        <p style="font-size: 13px; color: var(--text-secondary);">Awaiting Approval (Paid)</p>
                        <div class="stat-value" style="font-size: 28px; color: var(--accent);"><%= pendingApprovals.size() %></div>
                    </div>
                    <div style="border-top: 1px solid var(--border-color); padding-top: 14px;">
                        <p style="font-size: 13px; color: var(--text-secondary);">Admin Session</p>
                        <p style="font-size: 13px; font-weight:600; margin-top: 4px;"><%= currentUser.getEmail() %></p>
                    </div>
                </div>
            </div>

            <div class="card">
                <h3 style="font-size: 22px; margin-bottom: 10px;">Pending Service Provider Certifications</h3>
                <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 20px;">
                    Verify and certify trade credentials for new workers to allow bidding on homeowner tasks.
                </p>

                <% if (pendingProviders.isEmpty()) { %>
                    <p style="color: var(--text-muted); text-align: center; padding: 40px 0;">
                        No pending provider accounts require verification.
                    </p>
                <% } else { %>
                    <table class="admin-table">
                        <thead>
                            <tr>
                                <th>Name</th>
                                <th>Skills</th>
                                <th>Experience</th>
                                <th>Phone Number</th>
                                <th>Email</th>
                                <th>Action</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (ServiceProvider sp : pendingProviders) { %>
                                <tr>
                                    <td style="font-weight: 600;"><%= sp.getName() %></td>
                                    <td><%= sp.getSkills() %></td>
                                    <td><%= sp.getExperienceYears() %> Years</td>
                                    <td><%= sp.getPhone() %></td>
                                    <td><%= sp.getEmail() %></td>
                                    <td>
                                        <form action="AdminServlet" method="POST">
                                            <input type="hidden" name="action" value="verify">
                                            <input type="hidden" name="providerId" value="<%= sp.getId() %>">
                                            <button type="submit" class="btn btn-primary" style="padding: 6px 12px; font-size: 12px; border-radius: var(--radius-sm);">
                                                Verify & Certify
                                            </button>
                                        </form>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } %>
            </div>

        </div>

        <div class="card" style="margin-top: 30px;">
            <h3 style="font-size: 22px; margin-bottom: 10px;">Paid Bookings Awaiting Admin Approval (1,000 LKR Paid)</h3>
            <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 20px;">
                Review repair bookings that have completed the 1000 LKR deposit. Approve to publish them for bidding or reject to cancel.
            </p>

            <% if (pendingApprovals.isEmpty()) { %>
                <p style="color: var(--text-muted); text-align: center; padding: 40px 0;">
                    No pending bookings require approval at this time.
                </p>
            <% } else { %>
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th>Job Title</th>
                            <th>Homeowner</th>
                            <th>Category</th>
                            <th>Description</th>
                            <th>Date Paid</th>
                            <th style="width: 180px;">Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Task t : pendingApprovals) { %>
                            <tr>
                                <td style="font-weight: 600;"><%= t.getTitle() %></td>
                                <td><%= t.getHomeownerName() %></td>
                                <td><span class="badge badge-active" style="background: var(--accent-light); color: var(--accent);"><%= t.getCategory() %></span></td>
                                <td style="font-size: 13px; color: var(--text-secondary); max-width: 250px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;"><%= t.getDescription() %></td>
                                <td><%= t.getCreatedAt().toString().substring(0, 16) %></td>
                                <td>
                                    <div style="display: flex; gap: 8px;">
                                        <form action="AdminServlet" method="POST" style="margin: 0;">
                                            <input type="hidden" name="action" value="approveTask">
                                            <input type="hidden" name="taskId" value="<%= t.getId() %>">
                                            <button type="submit" class="btn btn-primary" style="padding: 6px 12px; font-size: 12px; border-radius: var(--radius-sm); background: var(--success); border-color: var(--success);">
                                                Approve
                                            </button>
                                        </form>
                                        <form action="AdminServlet" method="POST" style="margin: 0;">
                                            <input type="hidden" name="action" value="rejectTask">
                                            <input type="hidden" name="taskId" value="<%= t.getId() %>">
                                            <button type="submit" class="btn btn-primary" style="padding: 6px 12px; font-size: 12px; border-radius: var(--radius-sm); background: var(--danger); border-color: var(--danger);">
                                                Reject
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>

        <div class="card" style="margin-top: 30px;">
            <h3 style="font-size: 22px; margin-bottom: 10px;">Assign Service Providers directly to Repair Tasks</h3>
            <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 20px;">
                Directly place trade professionals into active homeowner requests based on their categories.
            </p>

            <% if (openTasks.isEmpty()) { %>
                <p style="color: var(--text-muted); text-align: center; padding: 40px 0;">
                    No active/open homeowner tasks available for assignment.
                </p>
            <% } else { %>
                <table class="admin-table">
                    <thead>
                        <tr>
                            <th>Job Details</th>
                            <th>Homeowner</th>
                            <th>Category</th>
                            <th>Date Posted</th>
                            <th>Place Worker</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Task t : openTasks) { %>
                            <tr>
                                <td>
                                    <div style="font-weight: 600;"><%= t.getTitle() %></div>
                                    <div style="font-size: 12px; color: var(--text-secondary); max-width: 300px; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;">
                                        <%= t.getDescription() %>
                                    </div>
                                </td>
                                <td><%= t.getHomeownerName() %></td>
                                <td><span class="badge badge-active"><%= t.getCategory() %></span></td>
                                <td><%= t.getCreatedAt().toString().substring(0, 16) %></td>
                                <td>
                                    <form action="AdminServlet" method="POST" style="display: flex; gap: 8px; align-items: center;">
                                        <input type="hidden" name="action" value="assignWorker">
                                        <input type="hidden" name="taskId" value="<%= t.getId() %>">
                                        <select name="providerId" class="form-control" style="font-size: 13px; padding: 6px 12px; max-width: 220px;" required>
                                            <option value="">-- Choose <%= t.getCategory() %> --</option>
                                            <% 
                                                boolean foundProvider = false;
                                                for (ServiceProvider sp : allProviders) {
                                                    // Filter providers to only match the category of the task
                                                    if (sp.getSkills() != null && sp.getSkills().toLowerCase().contains(t.getCategory().toLowerCase())) {
                                                        foundProvider = true;
                                            %>
                                                        <option value="<%= sp.getId() %>"><%= sp.getName() %> (Exp: <%= sp.getExperienceYears() %> yrs, Rating: <%= String.format("%.1f", sp.getRating()) %>★)</option>
                                            <% 
                                                    }
                                                }
                                                if (!foundProvider) {
                                            %>
                                                <option value="" disabled>No available <%= t.getCategory() %>s</option>
                                            <% } %>
                                        </select>
                                        <button type="submit" class="btn btn-primary" style="padding: 6px 12px; font-size: 12px; white-space: nowrap; border-radius: var(--radius-sm);" <%= !foundProvider ? "disabled" : "" %>>
                                            Assign
                                        </button>
                                    </form>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>

        <div class="card" style="margin-top: 30px;">
            <h3 style="font-size: 22px; margin-bottom: 10px;">Registered Service Providers by Specialty</h3>
            <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 20px;">
                Directory of all registered trade professionals categorized by their skills.
            </p>

            <% 
                String[] categories = {"Plumber", "Electrician", "Carpenter", "Painter", "Welder"};
                for (String category : categories) {
            %>
                <h4 style="font-size: 16px; margin-top: 25px; margin-bottom: 10px; color: var(--secondary); display: flex; align-items: center; gap: 8px;">
                    <% if ("Plumber".equals(category)) { %>
                        <i class="bi bi-wrench-adjustable"></i>
                    <% } else if ("Electrician".equals(category)) { %>
                        <i class="bi bi-lightning-fill"></i>
                    <% } else if ("Carpenter".equals(category)) { %>
                        <i class="bi bi-tools"></i>
                    <% } else if ("Painter".equals(category)) { %>
                        <i class="bi bi-paint-bucket"></i>
                    <% } else { %>
                        <i class="bi bi-fire"></i>
                    <% } %>
                    <%= category %>s
                </h4>
                
                <table class="admin-table" style="margin-top: 5px; margin-bottom: 20px;">
                    <thead>
                        <tr>
                            <th>Name</th>
                            <th>Experience</th>
                            <th>Rating</th>
                            <th>Status</th>
                            <th>Phone</th>
                            <th>Email</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% 
                            boolean foundSp = false;
                            for (ServiceProvider sp : allProviders) {
                                if (sp.getSkills() != null && sp.getSkills().toLowerCase().contains(category.toLowerCase())) {
                                    foundSp = true;
                        %>
                                    <tr>
                                        <td style="font-weight: 600;"><%= sp.getName() %></td>
                                        <td><%= sp.getExperienceYears() %> Years</td>
                                        <td><%= String.format("%.1f", sp.getRating()) %> ★</td>
                                        <td>
                                            <% if ("VERIFIED".equals(sp.getCertificationStatus())) { %>
                                                <span class="badge badge-success" style="font-size: 11px; padding: 3px 8px;">Verified</span>
                                            <% } else { %>
                                                <span class="badge badge-pending" style="font-size: 11px; padding: 3px 8px;">Pending</span>
                                            <% } %>
                                        </td>
                                        <td><%= sp.getPhone() %></td>
                                        <td><%= sp.getEmail() %></td>
                                    </tr>
                        <% 
                                }
                            }
                            if (!foundSp) {
                        %>
                            <tr>
                                <td colspan="6" style="text-align: center; color: var(--text-muted); padding: 15px 0;">No registered <%= category %>s found.</td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } %>
        </div>

    </main>

    <footer>
        <p>&copy; 2026 Baas Connect. Platform Administrator console.</p>
    </footer>

</body>
</html>
