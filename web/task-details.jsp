<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.baasconnect.model.User" %>
<%@ page import="com.baasconnect.model.Task" %>
<%@ page import="com.baasconnect.model.TaskStatus" %>
<%@ page import="com.baasconnect.model.Bid" %>
<%@ page import="com.baasconnect.model.BidStatus" %>
<%@ page import="com.baasconnect.model.Review" %>
<%@ page import="com.baasconnect.model.ServiceProvider" %>
<%@ page import="com.baasconnect.dao.TaskDAO" %>
<%@ page import="com.baasconnect.dao.BidDAO" %>
<%@ page import="com.baasconnect.dao.ReviewDAO" %>
<%@ page import="com.baasconnect.dao.UserDAO" %>
<%@ page import="java.util.List" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null) {
        session.setAttribute("loginError", "Please sign in to view task details.");
        response.sendRedirect("login.jsp");
        return;
    }

    String taskIdParam = request.getParameter("id");
    if (taskIdParam == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    
    int taskId = Integer.parseInt(taskIdParam);
    TaskDAO taskDAO = new TaskDAO();
    BidDAO bidDAO = new BidDAO();
    ReviewDAO reviewDAO = new ReviewDAO();
    UserDAO userDAO = new UserDAO();
    
    Task task = taskDAO.getTaskById(taskId);
    if (task == null) {
        out.println("<h3>Task not found!</h3>");
        return;
    }
    
    List<Bid> bids = bidDAO.getBidsForTask(taskId);
    
    // Check if the current user is the owner
    boolean isOwner = "CUSTOMER".equals(currentUser.getRole()) && (currentUser.getId() == task.getHomeownerId());
    
    // Check if current user is a provider who has already bid
    Bid existingProviderBid = null;
    if ("PROVIDER".equals(currentUser.getRole())) {
        for (Bid b : bids) {
            if (b.getProviderId() == currentUser.getId()) {
                existingProviderBid = b;
                break;
            }
        }
    }
    
    // Fetch review if completed
    Review reviewDetails = null;
    if (task.getStatus() == TaskStatus.COMPLETED) {
        // Load review
        List<Review> reviews = reviewDAO.getReviewsForProvider(
            (task.getSelectedBidId() != null && !bids.isEmpty()) ? bids.get(0).getProviderId() : 0
        );
        for (Review r : reviews) {
            if (r.getTaskId() == task.getId()) {
                reviewDetails = r;
                break;
            }
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Task Details - Baas Connect</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        .details-grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 30px;
            margin-top: 40px;
        }
        .bids-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 16px;
        }
        .bids-table th, .bids-table td {
            padding: 14px 16px;
            text-align: left;
            border-bottom: 1px solid var(--border-color);
        }
        .bids-table th {
            font-family: var(--font-heading);
            color: var(--text-secondary);
            font-weight: 600;
            background: rgba(255, 255, 255, 0.02);
        }
        .bids-table tr:hover td {
            background: rgba(255, 255, 255, 0.01);
        }
        .progress-bar-container {
            width: 100%;
            background: rgba(255, 255, 255, 0.05);
            border-radius: 30px;
            height: 12px;
            margin: 20px 0;
            overflow: hidden;
            border: 1px solid var(--border-color);
        }
        .progress-bar-fill {
            height: 100%;
            background: var(--primary-gradient);
            transition: width 0.5s ease;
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
            <a href="<%= dashboardUrl %>" style="display: inline-flex; align-items: center; gap: 6px;">
                <i class="bi bi-arrow-left"></i> Back to Dashboard
            </a>
        </div>

        <div class="details-grid">
            
            <div style="display: flex; flex-direction: column; gap: 30px;">
                
                <div class="card task-header-card">
                    <div style="display: flex; justify-content: space-between; align-items: flex-start;">
                        <div>
                            <span class="badge badge-active" style="margin-bottom: 8px;"><%= task.getCategory() %></span>
                            <h2 style="font-size: 28px; margin-bottom: 6px;"><%= task.getTitle() %></h2>
                            <p style="font-size: 13px; color: var(--text-secondary);">
                                Posted by homeowner: <strong><%= task.getHomeownerName() %></strong> on <%= task.getCreatedAt().toString().substring(0, 16) %>
                            </p>
                        </div>
                    </div>

                    <div class="task-description">
                        <%= task.getDescription() %>
                    </div>
                </div>

                <% 
                    if ("PROVIDER".equals(currentUser.getRole()) && existingProviderBid != null) { 
                        User customerObj = userDAO.getCustomerById(task.getHomeownerId());
                        if (customerObj != null) {
                %>
                    <div class="card" style="border-left: 4px solid var(--secondary);">
                        <h3 style="font-size: 18px; margin-bottom: 12px; color: var(--secondary); display: flex; align-items: center; gap: 8px;">
                            <i class="bi bi-person-lines-fill"></i> Customer Contact Information
                        </h3>
                        <p style="font-size: 14px; margin-bottom: 6px;">Customer Name: <strong><%= customerObj.getName() %></strong></p>
                        <p style="font-size: 14px; margin-bottom: 6px;">Phone Number: <strong><%= customerObj.getPhone() %></strong></p>
                        <p style="font-size: 14px;">Address: <strong><%= customerObj.getAddress() != null && !customerObj.getAddress().trim().isEmpty() ? customerObj.getAddress() : "No address specified" %></strong></p>
                    </div>
                <% 
                        }
                    } 
                %>

                <% if (isOwner) { %>
                    <div class="card">
                        <h3 style="font-size: 20px; margin-bottom: 8px;">Incoming Professional Bids</h3>
                        <p style="font-size: 14px; color: var(--text-secondary); margin-bottom: 20px;">
                            Review quotes. Tap on worker profiles to see their ratings, certifications, and past reviews.
                        </p>

                        <% if (bids.isEmpty()) { %>
                            <p style="color: var(--text-muted); text-align: center; padding: 30px 0;">
                                No bids received yet. Service providers will submit quotes shortly.
                            </p>
                        <% } else { %>
                            <table class="bids-table">
                                <thead>
                                    <tr>
                                        <th>Provider</th>
                                        <th>Rating</th>
                                        <th>Quote Price</th>
                                        <th>Est. Duration</th>
                                        <th>Availability</th>
                                        <% if (task.getStatus() == TaskStatus.PENDING || task.getStatus() == TaskStatus.BIDDING_OPEN) { %>
                                            <th>Action</th>
                                        <% } else { %>
                                            <th>Status</th>
                                        <% } %>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% for (Bid b : bids) { %>
                                        <tr>
                                            <td>
                                                <a href="provider-profile.jsp?id=<%= b.getProviderId() %>" style="font-weight: 600;">
                                                    <%= b.getProviderName() %>
                                                </a>
                                            </td>
                                            <td>
                                                <div class="star-rating">
                                                    <i class="bi bi-star-fill"></i> <%= String.format("%.1f", b.getProviderRating()) %>
                                                </div>
                                            </td>
                                            <td style="color: var(--secondary); font-weight: 700;">LKR <%= String.format("%.2f", b.getPrice()) %></td>
                                            <td><%= b.getDurationHours() %> Hours</td>
                                            <td><%= b.getAvailabilityDate().toString() %></td>
                                            
                                            <% if (task.getStatus() == TaskStatus.PENDING || task.getStatus() == TaskStatus.BIDDING_OPEN) { %>
                                                <td>
                                                    <form action="BidServlet" method="POST">
                                                        <input type="hidden" name="action" value="accept">
                                                        <input type="hidden" name="bidId" value="<%= b.getId() %>">
                                                        <input type="hidden" name="taskId" value="<%= task.getId() %>">
                                                        <button type="submit" class="btn btn-primary" style="padding: 6px 12px; font-size: 12px; border-radius: var(--radius-sm);">
                                                            Accept Bid
                                                        </button>
                                                    </form>
                                                </td>
                                            <% } else { %>
                                                <td>
                                                    <% if (b.getStatus() == BidStatus.ACCEPTED) { %>
                                                        <span class="badge badge-success">Won</span>
                                                    <% } else { %>
                                                        <span class="badge badge-danger">Rejected</span>
                                                    <% } %>
                                                </td>
                                            <% } %>
                                        </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        <% } %>
                    </div>
                <% } %>

                <% if (!isOwner && "PROVIDER".equals(currentUser.getRole())) { %>
                    <% ServiceProvider sp = (ServiceProvider) currentUser; %>
                    
                    <div class="card">
                        <% if (!"VERIFIED".equals(sp.getCertificationStatus())) { %>
                            <div class="alert alert-danger" style="margin-bottom: 0;">
                                <i class="bi bi-exclamation-triangle-fill"></i> Bidding is locked because your service provider profile is unverified. Please wait for the administrator to certify your account.
                            </div>
                        <% } else if (task.getStatus() != TaskStatus.PENDING && task.getStatus() != TaskStatus.BIDDING_OPEN) { %>
                            <div class="alert alert-danger" style="margin-bottom: 0;">
                                <i class="bi bi-lock-fill"></i> Bidding has ended. This job has already been assigned or completed.
                            </div>
                        <% } else if (existingProviderBid != null) { %>
                            <h3 style="font-size: 20px; margin-bottom: 12px;">Your Submitted Quote</h3>
                            <div style="background: rgba(255,255,255,0.02); border: 1px solid var(--border-color); padding: 20px; border-radius: var(--radius-md);">
                                <p style="font-size: 14px; color: var(--text-secondary);">Price Offered: <strong style="color: var(--secondary); font-size:18px;">LKR <%= String.format("%.2f", existingProviderBid.getPrice()) %></strong></p>
                                <p style="font-size: 14px; color: var(--text-secondary); margin-top: 8px;">Estimated Duration: <strong><%= existingProviderBid.getDurationHours() %> Hours</strong></p>
                                <p style="font-size: 14px; color: var(--text-secondary); margin-top: 8px;">Start Date: <strong><%= existingProviderBid.getAvailabilityDate() %></strong></p>
                                <p style="font-size: 14px; color: var(--text-secondary); margin-top: 8px;">Proposal: <em>"<%= existingProviderBid.getProposalText() %>"</em></p>
                                <div style="margin-top: 16px;">
                                    <span class="badge badge-pending">Status: <%= existingProviderBid.getStatus() %></span>
                                </div>
                            </div>
                        <% } else { %>
                            <h3 style="font-size: 22px; margin-bottom: 16px;">Submit a Bidding Quote</h3>
                            
                            <form action="BidServlet" method="POST">
                                <input type="hidden" name="action" value="submit">
                                <input type="hidden" name="taskId" value="<%= task.getId() %>">
                                
                                <div style="display: grid; grid-template-columns: 1fr 1fr 1fr; gap: 15px;">
                                    <div class="form-group">
                                        <label for="price">Quote Price (LKR)</label>
                                        <input type="number" id="price" name="price" class="form-control" min="1.00" step="0.01" placeholder="Enter bid price" required>
                                    </div>
                                    <div class="form-group">
                                        <label for="availDate">Your Available Date</label>
                                        <input type="date" id="availDate" name="availDate" class="form-control" required>
                                    </div>
                                    <div class="form-group">
                                        <label for="duration">Est. Duration (Hours)</label>
                                        <input type="number" id="duration" name="duration" class="form-control" min="1" max="100" placeholder="e.g. 3" required>
                                    </div>
                                </div>
                                
                                <div class="form-group">
                                    <label for="proposal">Proposal Note (Optional)</label>
                                    <textarea id="proposal" name="proposal" class="form-control" rows="3" placeholder="Briefly describe your approach, tools you'll bring, or certifications..."></textarea>
                                </div>
                                
                                <button type="submit" class="btn btn-secondary">Submit Quote</button>
                            </form>
                        <% } %>
                    </div>
                <% } %>
            </div>

            <div style="display: flex; flex-direction: column; gap: 30px;">
                
                <div class="card">
                    <h3 style="font-size: 18px; margin-bottom: 12px;">Job Timeline Status</h3>
                    
                    <%
                        int percent = 10;
                        String statusDesc = "Awaiting bids from professionals.";
                        if (task.getStatus() == TaskStatus.BIDDING_OPEN) {
                            percent = 35;
                            statusDesc = "Bidding active. Reviewing submissions.";
                        } else if (task.getStatus() == TaskStatus.ACCEPTED) {
                            percent = 70;
                            statusDesc = "Assigned to provider. Work in progress.";
                        } else if (task.getStatus() == TaskStatus.COMPLETED) {
                            percent = 100;
                            statusDesc = "Service completed & verified.";
                        } else if (task.getStatus() == TaskStatus.CANCELLED) {
                            percent = 0;
                            statusDesc = "Task cancelled by customer.";
                        }
                    %>
                    <div style="font-weight: 600; color: var(--primary); font-size: 15px;"><%= task.getStatus().name() %></div>
                    <div class="progress-bar-container">
                        <div class="progress-bar-fill" style="width: <%= percent %>%;"></div>
                    </div>
                    <p style="font-size: 13px; color: var(--text-secondary);"><%= statusDesc %></p>
                    
                    <% if (task.getStatus() == TaskStatus.ACCEPTED || task.getStatus() == TaskStatus.COMPLETED) {
                        Bid wonBid = null;
                        for (Bid b : bids) {
                            if (b.getStatus() == BidStatus.ACCEPTED) {
                                wonBid = b;
                                break;
                            }
                        }
                        if (wonBid != null) {
                    %>
                        <div style="border-top: 1px solid var(--border-color); margin-top: 20px; padding-top: 20px;">
                            <h4 style="font-size: 14px; margin-bottom: 8px;">Assigned Trade Professional</h4>
                            <p style="font-size: 13px;">Name: <a href="provider-profile.jsp?id=<%= wonBid.getProviderId() %>" style="font-weight: 600;"><%= wonBid.getProviderName() %></a></p>
                            <p style="font-size: 13px; margin-top: 4px;">Quote Accepted: <strong>LKR <%= String.format("%.2f", wonBid.getPrice()) %></strong></p>
                            
                            <% if (isOwner && task.getStatus() == TaskStatus.ACCEPTED) { %>
                                <div style="margin-top: 20px; border-top: 1px dotted var(--border-color); padding-top: 15px;">
                                    <h4 style="font-size: 14px; margin-bottom: 12px; color: var(--secondary);">Complete & Rate Service</h4>
                                    
                                    <form action="ReviewServlet" method="POST">
                                        <input type="hidden" name="taskId" value="<%= task.getId() %>">
                                        <input type="hidden" name="providerId" value="<%= wonBid.getProviderId() %>">
                                        
                                        <div class="form-group">
                                            <label>Select Rating (1 to 5 Stars)</label>
                                            <select name="rating" class="form-control" style="padding: 6px 12px;" required>
                                                <option value="5">5 Stars (Excellent)</option>
                                                <option value="4">4 Stars (Good)</option>
                                                <option value="3">3 Stars (Average)</option>
                                                <option value="2">2 Stars (Poor)</option>
                                                <option value="1">1 Star (Terrible)</option>
                                            </select>
                                        </div>
                                        <div class="form-group">
                                            <label for="comment">Review Feedback Comment</label>
                                            <textarea id="comment" name="comment" class="form-control" rows="2" placeholder="Describe the quality of their work..." required></textarea>
                                        </div>
                                        <button type="submit" class="btn btn-secondary" style="width: 100%; padding: 8px 16px; font-size:13px;">Confirm Completion</button>
                                    </form>
                                </div>
                            <% } %>
                        </div>
                    <% } } %>
                </div>

                <% if (task.getStatus() == TaskStatus.COMPLETED && reviewDetails != null) { %>
                    <div class="card" style="border-left: 4px solid var(--success);">
                        <h3 style="font-size: 18px; margin-bottom: 12px; color: var(--success);">Customer Review Feedback</h3>
                        <div class="star-rating" style="margin-bottom: 8px; font-size: 20px;">
                            <% for(int i=0; i<reviewDetails.getRating(); i++) { %><i class="bi bi-star-fill"></i><% } %>
                        </div>
                        <p style="font-size:14px; font-style: italic; color: var(--text-secondary);">
                            "<%= reviewDetails.getComment() %>"
                        </p>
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
