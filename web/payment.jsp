<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.baasconnect.model.User" %>
<%@ page import="com.baasconnect.model.Task" %>
<%@ page import="com.baasconnect.dao.TaskDAO" %>
<%
    User currentUser = (User) session.getAttribute("user");
    if (currentUser == null || !"CUSTOMER".equals(currentUser.getRole())) {
        session.setAttribute("loginError", "Please sign in as a Customer to make a payment.");
        response.sendRedirect("login.jsp");
        return;
    }

    String taskIdStr = request.getParameter("taskId");
    if (taskIdStr == null) {
        response.sendRedirect("customer-dashboard.jsp");
        return;
    }

    TaskDAO taskDAO = new TaskDAO();
    Task task = null;
    try {
        int taskId = Integer.parseInt(taskIdStr);
        task = taskDAO.getTaskById(taskId);
    } catch (NumberFormatException e) {
        // Handled below
    }

    if (task == null || task.getHomeownerId() != currentUser.getId()) {
        session.setAttribute("taskMsg", "Error: Task not found or unauthorized access.");
        response.sendRedirect("customer-dashboard.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Booking Payment - Baas Connect</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body>

    <header>
        <div class="container nav-wrapper">
            <div class="logo">
                <i class="bi bi-house-gear-fill logo-icon"></i>
                <div class="logo-text">
                    <span class="logo-main">Baas Connect</span>
                    <span class="logo-sub">Domestic Repair Services</span>
                </div>
            </div>
            <nav>
                <ul class="nav-links">
                    <li><a href="index.jsp">Home</a></li>
                    <li><a href="customer-dashboard.jsp">Dashboard</a></li>
                    <li><span style="color: var(--text-secondary); font-size:14px;">Welcome, <strong><%= currentUser.getName() %></strong></span></li>
                </ul>
            </nav>
        </div>
    </header>

    <main class="container" style="max-width: 600px; padding: 60px 0;">
        <div class="card" style="border-top: 5px solid var(--accent); box-shadow: var(--shadow-lg);">
            
            <div style="text-align: center; margin-bottom: 30px;">
                <div style="width: 64px; height: 64px; background: var(--accent-light); color: var(--accent); border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: 28px; margin: 0 auto 16px auto;">
                    <i class="bi bi-credit-card-2-front-fill"></i>
                </div>
                <h2 style="font-size: 26px; font-weight: 800; color: var(--primary);">Secure Booking Payment</h2>
                <p style="color: var(--text-secondary); font-size: 14px; margin-top: 6px;">
                    Please pay the fixed booking fee to submit your repair request for administrative approval.
                </p>
            </div>

            <div style="background: var(--bg-main); border: 1px solid var(--border-color); border-radius: var(--radius-sm); padding: 18px; margin-bottom: 24px;">
                <h4 style="font-size: 14px; text-transform: uppercase; letter-spacing: 0.05em; color: var(--text-muted); margin-bottom: 8px;">Repair Request</h4>
                <div style="font-weight: 700; font-size: 17px; color: var(--primary); margin-bottom: 4px;"><%= task.getTitle() %></div>
                <div style="font-size: 13px; color: var(--text-secondary); margin-bottom: 12px;"><i class="bi bi-tag-fill" style="color: var(--accent); margin-right: 4px;"></i> <%= task.getCategory() %></div>
                
                <div style="border-top: 1px dashed var(--border-color); padding-top: 12px; display: flex; justify-content: space-between; align-items: center;">
                    <span style="font-weight: 600; color: var(--text-secondary); font-size: 14px;">Booking Fee:</span>
                    <span style="font-size: 20px; font-weight: 800; color: var(--primary);">1,000 LKR</span>
                </div>
            </div>

            <form action="TaskServlet" method="POST">
                <input type="hidden" name="action" value="pay">
                <input type="hidden" name="taskId" value="<%= task.getId() %>">

                <div class="form-group">
                    <label for="cardname">Cardholder Name</label>
                    <input type="text" id="cardname" class="form-control" placeholder="e.g. John Doe" required>
                </div>

                <div class="form-group">
                    <label for="cardnumber">Card Number</label>
                    <div style="position: relative;">
                        <input type="text" id="cardnumber" class="form-control" placeholder="4111 2222 3333 4444" pattern="\d{16}" maxlength="16" style="padding-left: 45px;" required>
                        <i class="bi bi-credit-card" style="position: absolute; left: 16px; top: 50%; transform: translateY(-50%); color: var(--text-muted); font-size: 18px;"></i>
                    </div>
                </div>

                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px; margin-bottom: 25px;">
                    <div class="form-group" style="margin-bottom: 0;">
                        <label for="expiry">Expiration Date</label>
                        <input type="text" id="expiry" class="form-control" placeholder="MM/YY" maxlength="5" required>
                    </div>
                    <div class="form-group" style="margin-bottom: 0;">
                        <label for="cvv">CVV</label>
                        <input type="password" id="cvv" class="form-control" placeholder="123" pattern="\d{3}" maxlength="3" required>
                    </div>
                </div>

                <button type="submit" class="btn btn-primary" style="width: 100%; justify-content: center; padding: 14px; font-size: 16px;">
                    <i class="bi bi-shield-lock-fill"></i> Pay 1,000 LKR & Submit Booking
                </button>
            </form>

            <div style="text-align: center; margin-top: 20px;">
                <a href="customer-dashboard.jsp" style="font-size: 13px; color: var(--text-muted); font-weight: 500;"><i class="bi bi-chevron-left"></i> Cancel and Return to Dashboard</a>
            </div>

        </div>
    </main>

    <footer>
        <p>&copy; 2026 Baas Connect. Secure Mock Checkout.</p>
    </footer>

</body>
</html>
