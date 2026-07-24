<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Register - Baas Connect</title>
    <link rel="stylesheet" href="css/style.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <style>
        .skills-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
            gap: 10px;
            margin-top: 8px;
        }
        .skill-checkbox-label {
            display: flex;
            align-items: center;
            gap: 8px;
            background: rgba(255, 255, 255, 0.02);
            border: 1px solid var(--border-color);
            padding: 10px;
            border-radius: var(--radius-sm);
            cursor: pointer;
            font-size: 14px;
            transition: all 0.2s ease;
        }
        .skill-checkbox-label:hover {
            background: rgba(255, 255, 255, 0.05);
            border-color: var(--primary);
        }
        .skill-checkbox-label input {
            accent-color: var(--primary);
            width: 16px;
            height: 16px;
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
                    <li><a href="login.jsp">Login</a></li>
                    <li><a href="register.jsp" class="active">Get Started</a></li>
                </ul>
            </nav>
        </div>
    </header>

    <main class="container" style="max-width: 600px; padding-top: 60px; padding-bottom: 60px;">
        <div class="card">
            <h2 style="font-size: 28px; margin-bottom: 8px; text-align: center;">Create Your Account</h2>
            <p style="color: var(--text-secondary); text-align: center; margin-bottom: 24px; font-size: 14px;">
                Join Baas Connect to post tasks or start bidding on jobs
            </p>

            <%
                String regError = (String) session.getAttribute("regError");
                if (regError != null) {
            %>
                <div class="alert alert-danger">
                    <i class="bi bi-exclamation-triangle-fill"></i> <%= regError %>
                </div>
            <%
                    session.removeAttribute("regError");
                }
            %>

            <form action="AuthServlet" method="POST" id="reg-form">
                <input type="hidden" name="action" value="register">

                <div class="form-group">
                    <label for="role">Account Type</label>
                    <select id="role" name="role" class="form-control" onchange="toggleRoleFields()" required>
                        <option value="CUSTOMER">Homeowner (Customer)</option>
                        <option value="PROVIDER" <%= "provider".equals(request.getParameter("role")) ? "selected" : "" %>>Service Provider (Worker)</option>
                    </select>
                </div>
                
                <div class="form-group">
                    <label for="name">Full Name</label>
                    <input type="text" id="name" name="name" class="form-control" placeholder="John Doe" required>
                </div>

                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input type="email" id="email" name="email" class="form-control" placeholder="john@example.com" pattern="[a-z0-9._%+\-]+@[a-z0-9.\-]+\.[a-z]{2,}$" title="Please enter a valid email address" required>
                </div>

                <div class="form-group">
                    <label for="phone">Phone Number</label>
                    <input type="tel" id="phone" name="phone" class="form-control" placeholder="e.g. 0771234567" pattern="[0-9]{10}" title="Please enter a valid 10-digit phone number" required>
                </div>

                <div class="form-group">
                    <label for="address">Address</label>
                    <input type="text" id="address" name="address" class="form-control" placeholder="e.g. 123 Main St, Colombo" required>
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <input type="password" id="password" name="password" class="form-control" placeholder="At least 6 characters" required>
                </div>

                <div id="provider-fields" style="display: none; border-top: 1px solid var(--border-color); padding-top: 20px; margin-top: 20px;">
                    <h4 style="margin-bottom: 16px; color: var(--secondary);">Provider Trade Profile</h4>
                    
                    <div class="form-group">
                        <label>Select Trade Specialties (Skills)</label>
                        <div class="skills-grid">
                            <label class="skill-checkbox-label">
                                <input type="checkbox" name="skills" value="Plumber">
                                <span><i class="bi bi-wrench-adjustable"></i> Plumber</span>
                            </label>
                            <label class="skill-checkbox-label">
                                <input type="checkbox" name="skills" value="Electrician">
                                <span><i class="bi bi-lightning-fill"></i> Electrician</span>
                            </label>
                            <label class="skill-checkbox-label">
                                <input type="checkbox" name="skills" value="Carpenter">
                                <span><i class="bi bi-tools"></i> Carpenter</span>
                            </label>
                            <label class="skill-checkbox-label">
                                <input type="checkbox" name="skills" value="Painter">
                                <span><i class="bi bi-paint-bucket"></i> Painter</span>
                            </label>
                            <label class="skill-checkbox-label">
                                <input type="checkbox" name="skills" value="Welder">
                                <span><i class="bi bi-fire"></i> Welder</span>
                            </label>
                        </div>
                    </div>

                    <div class="form-group">
                        <label for="experience">Years of Professional Experience</label>
                        <input type="number" id="experience" name="experience" class="form-control" min="0" max="60" value="0">
                    </div>
                </div>

                <button type="submit" class="btn btn-primary" style="width: 100%; margin-top: 20px;">Create Account</button>
            </form>

            <p style="text-align: center; margin-top: 24px; font-size: 14px; color: var(--text-secondary);">
                Already have an account? <a href="login.jsp" style="font-weight: 600;">Sign In</a>
            </p>
        </div>
    </main>

    <footer>
        <p>&copy; 2026 Baas Connect. All rights reserved.</p>
    </footer>

    <script>
        function toggleRoleFields() {
            var roleSelect = document.getElementById("role");
            var providerFields = document.getElementById("provider-fields");
            var experienceInput = document.getElementById("experience");
            
            if (roleSelect.value === "PROVIDER") {
                providerFields.style.display = "block";
                experienceInput.setAttribute("required", "required");
            } else {
                providerFields.style.display = "none";
                experienceInput.removeAttribute("required");
            }
        }
        // Run on load to handle pre-selected roles
        window.onload = toggleRoleFields;
    </script>

</body>
</html>
