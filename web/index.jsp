<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.baasconnect.model.User" %>
<%
    User currentUser = (User) session.getAttribute("user");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Baas Connect - Professional Bidding Platform for Domestic Repairs</title>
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
                    <li><a href="index.jsp" class="active">Home</a></li>
                    <li><a href="#services">Services</a></li>
                    <li><a href="#how-it-works">How It Works</a></li>
                    <% if (currentUser == null) { %>
                        <li><a href="login.jsp">Login</a></li>
                        <li><a href="register.jsp" class="btn-nav">Get Started</a></li>
                    <% } else { %>
                        <% 
                            String dashboardUrl = "customer-dashboard.jsp";
                            if ("PROVIDER".equals(currentUser.getRole())) {
                                dashboardUrl = "provider-dashboard.jsp";
                            } else if ("ADMIN".equals(currentUser.getRole())) {
                                dashboardUrl = "admin-dashboard.jsp";
                            }
                        %>
                        <li><a href="<%= dashboardUrl %>">Dashboard</a></li>
                        <li><a href="AuthServlet?action=logout" class="btn-nav" style="background: var(--danger)">Logout</a></li>
                    <% } %>
                </ul>
            </nav>
            <div class="header-contact">
                <div class="contact-icon">
                    <i class="bi bi-telephone-fill"></i>
                </div>
                <div class="contact-details">
                    <span class="contact-label">Call Us Anytime</span>
                    <span class="contact-phone">+94 77 123 4567</span>
                </div>
            </div>
        </div>
    </header>

    <section class="hero-section">
        <div class="container hero-wrapper">
            <div class="hero-content">
                <div class="hero-tag">Fast. Reliable. Affordable.</div>
                <h1 class="hero-title">An On Demand<br>Domestic Repair Services</h1>
                <p class="hero-subtitle">
                    Professional repair and maintenance services at your doorstep. Book in minutes, we'll handle the rest.
                </p>
                <div class="hero-actions">
                    <% if (currentUser == null) { %>
                        <a href="login.jsp" class="btn btn-primary">Book a Service <i class="bi bi-arrow-right"></i></a>
                        <a href="#services" class="btn btn-secondary-outline">Explore Services</a>
                    <% } else { %>
                        <% if ("CUSTOMER".equals(currentUser.getRole())) { %>
                            <a href="customer-dashboard.jsp" class="btn btn-primary">Post a New Task <i class="bi bi-arrow-right"></i></a>
                        <% } else if ("PROVIDER".equals(currentUser.getRole())) { %>
                            <a href="provider-dashboard.jsp" class="btn btn-primary">Browse Open Bids <i class="bi bi-arrow-right"></i></a>
                        <% } else { %>
                            <a href="admin-dashboard.jsp" class="btn btn-primary">Admin Control Panel <i class="bi bi-arrow-right"></i></a>
                        <% } %>
                    <% } %>
                </div>
                <div class="hero-trust-badges">
                    <div class="trust-badge">
                        <i class="bi bi-shield-fill-check"></i>
                        <span>Verified Professionals</span>
                    </div>
                    <div class="trust-badge">
                        <i class="bi bi-clock-fill"></i>
                        <span>On-Time Service</span>
                    </div>
                    <div class="trust-badge">
                        <i class="bi bi-hand-thumbs-up-fill"></i>
                        <span>Satisfaction Guaranteed</span>
                    </div>
                </div>
            </div>
            <div class="hero-image-wrapper">
                <div class="hero-image-container">
                    <img src="images/handyman_kitchen.png" alt="Professional Handyman Repairing Kitchen Range Hood" class="hero-img-kitchen">
                    <div class="floating-promo-card">
                        <div class="promo-star-badge">
                            <i class="bi bi-star-fill"></i>
                        </div>
                        <div class="promo-text-wrapper">
                            <span class="promo-offer-label">Special Offer</span>
                            <span class="promo-offer-value">10% OFF</span>
                            <span class="promo-offer-sub">For your first booking!</span>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>

    <main class="container" id="services" style="margin-top: 60px;">
        <div class="services-header">
            <span class="services-tag">OUR SERVICES</span>
            <h2 class="services-title">We Repair It, You Relax</h2>
            <p class="services-subtitle">Wide range of home repair and maintenance services</p>
        </div>

        <div class="features-grid">
            <div class="card service-card">
                <div class="service-icon-wrapper">
                    <i class="bi bi-droplet-fill"></i>
                </div>
                <h3>Plumbing</h3>
                <p>Leak fix, pipe fitting, water heater & more</p>
            </div>
            
            <div class="card service-card">
                <div class="service-icon-wrapper">
                    <i class="bi bi-lightning-charge-fill"></i>
                </div>
                <h3>Electrical</h3>
                <p>Wiring, light fitting, switches & more</p>
            </div>

            <div class="card service-card">
                <div class="service-icon-wrapper">
                    <i class="bi bi-cpu"></i>
                </div>
                <h3>Appliance Repair</h3>
                <p>Washing machine, fridge, AC & more</p>
            </div>

            <div class="card service-card">
                <div class="service-icon-wrapper">
                    <i class="bi bi-tools"></i>
                </div>
                <h3>Carpentry</h3>
                <p>Furniture repair, doors, windows & more</p>
            </div>

            <div class="card service-card">
                <div class="service-icon-wrapper">
                    <i class="bi bi-paint-bucket"></i>
                </div>
                <h3>Painting</h3>
                <p>Interior & exterior painting services</p>
            </div>

            <div class="card service-card">
                <div class="service-icon-wrapper">
                    <i class="bi bi-wrench-adjustable"></i>
                </div>
                <h3>General Repairs</h3>
                <p>All kinds of general home repairs</p>
            </div>
        </div>

        <section id="how-it-works" style="margin-top: 100px; padding: 60px; background: var(--bg-card); border-radius: var(--radius-lg); border: 1px solid var(--border-color);">
            <h2 style="text-align: center; font-size: 32px; margin-bottom: 40px; color: var(--text-primary);">How Competitive Bidding Empowers You</h2>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 30px;">
                <div>
                    <h4 style="color: var(--accent); font-size: 18px; margin-bottom: 8px;">1. Post Your Repair Task</h4>
                    <p style="color: var(--text-secondary); font-size: 14px;">
                        Specify the category, urgency, and describe the damage details.
                    </p>
                </div>
                <div>
                    <h4 style="color: var(--primary); font-size: 18px; margin-bottom: 8px;">2. Workers Submit Bids</h4>
                    <p style="color: var(--text-secondary); font-size: 14px;">
                        Verified trade professionals evaluate your job and submit pricing offers with availability timelines.
                    </p>
                </div>
                <div>
                    <h4 style="color: var(--success); font-size: 18px; margin-bottom: 8px;">3. Select & Review</h4>
                    <p style="color: var(--text-secondary); font-size: 14px;">
                        Compare bids based on price, rating, and availability. Mark the job finished and rate their execution.
                    </p>
                </div>
            </div>
        </section>
    </main>

    <footer>
        <p>&copy; 2026 Baas Connect. Built with Enterprise Java OOP & GlassFish Server.</p>
    </footer>

</body>
</html>
