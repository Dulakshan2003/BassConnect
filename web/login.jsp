<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Baas Connect</title>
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
                    <li><a href="login.jsp" class="active">Login</a></li>
                    <li><a href="register.jsp" class="btn-nav">Get Started</a></li>
                </ul>
            </nav>
        </div>
    </header>

    <main class="container" style="max-width: 500px; padding-top: 80px;">
        <div class="card">
            <h2 style="font-size: 28px; margin-bottom: 8px; text-align: center;">Welcome Back</h2>
            <p style="color: var(--text-secondary); text-align: center; margin-bottom: 24px; font-size: 14px;">
                Enter your credentials to access your dashboard
            </p>

            <%
                String loginError = (String) session.getAttribute("loginError");
                if (loginError != null) {
            %>
                <div class="alert alert-danger">
                    <i class="bi bi-exclamation-triangle-fill"></i> <%= loginError %>
                </div>
            <%
                    session.removeAttribute("loginError");
                }
            %>

            <%
                String regSuccess = (String) session.getAttribute("regSuccess");
                if (regSuccess != null) {
            %>
                <div class="alert alert-success">
                    <i class="bi bi-check-circle-fill"></i> <%= regSuccess %>
                </div>
            <%
                    session.removeAttribute("regSuccess");
                }
            %>

            <form action="AuthServlet" method="POST">
                <input type="hidden" name="action" value="login">
                
                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="name@domain.com" required>
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="••••••••" required>
                </div>

                <button type="submit" class="btn btn-primary" style="width: 100%; margin-top: 10px;">Sign In</button>
            </form>

            <p style="text-align: center; margin-top: 24px; font-size: 14px; color: var(--text-secondary);">
                Don't have an account? <a href="register.jsp" style="font-weight: 600;">Create Account</a>
            </p>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 Baas Connect. All rights reserved.</p>
    </footer>

</body>
</html>
