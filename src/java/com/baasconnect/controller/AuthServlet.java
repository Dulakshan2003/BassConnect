package com.baasconnect.controller;

import com.baasconnect.dao.UserDAO;
import com.baasconnect.model.Homeowner;
import com.baasconnect.model.ServiceProvider;
import com.baasconnect.model.User;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/AuthServlet")
public class AuthServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if ("logout".equals(action)) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            response.sendRedirect("login.jsp");
        } else {
            response.sendRedirect("index.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession();

        if ("login".equals(action)) {
            String email = request.getParameter("email");
            String password = request.getParameter("password");

            User user = userDAO.authenticateUser(email, password);
            if (user != null) {
                session.setAttribute("user", user);
                if ("CUSTOMER".equals(user.getRole())) {
                    response.sendRedirect("customer-dashboard.jsp");
                } else if ("PROVIDER".equals(user.getRole())) {
                    response.sendRedirect("provider-dashboard.jsp");
                } else if ("ADMIN".equals(user.getRole())) {
                    response.sendRedirect("admin-dashboard.jsp");
                } else {
                    response.sendRedirect("index.jsp");
                }
            } else {
                session.setAttribute("loginError", "Invalid email or password.");
                response.sendRedirect("login.jsp");
            }
            
        } else if ("register".equals(action)) {
            String name = request.getParameter("name");
            String email = request.getParameter("email");
            String password = request.getParameter("password");
            String phone = request.getParameter("phone");
            String role = request.getParameter("role");
            String address = request.getParameter("address");

            if (email == null || !email.matches("[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}")) {
                session.setAttribute("regError", "Invalid email format. Please provide a valid email.");
                response.sendRedirect("register.jsp");
                return;
            }
            if (phone == null || !phone.matches("[0-9]{10}")) {
                session.setAttribute("regError", "Invalid phone number. Must be exactly 10 digits.");
                response.sendRedirect("register.jsp");
                return;
            }

            User newUser;
            if ("PROVIDER".equals(role)) {
                String[] skillsArray = request.getParameterValues("skills");
                String skillsString = "";
                if (skillsArray != null && skillsArray.length > 0) {
                    skillsString = String.join(",", skillsArray);
                }
                
                int experience = 0;
                try {
                    experience = Integer.parseInt(request.getParameter("experience"));
                } catch (NumberFormatException e) {
                }
                
                newUser = new ServiceProvider(0, name, email, password, phone, skillsString, 0.0, "UNVERIFIED", "AVAILABLE", experience);
            } else {
                newUser = new Homeowner(0, name, email, password, phone);
            }
            newUser.setAddress(address);

            boolean registered = userDAO.registerUser(newUser);
            if (registered) {
                session.setAttribute("regSuccess", "Registration successful! Please login.");
                response.sendRedirect("login.jsp");
            } else {
                session.setAttribute("regError", "Email is already registered or signup failed.");
                response.sendRedirect("register.jsp");
            }
            
        } else if ("toggleAvailability".equals(action)) {
            User user = (User) session.getAttribute("user");
            if (user != null && "PROVIDER".equals(user.getRole())) {
                String availability = request.getParameter("availability");
                boolean updated = userDAO.updateAvailability(user.getId(), availability);
                if (updated) {
                    ServiceProvider sp = (ServiceProvider) user;
                    sp.setAvailability(availability);
                    session.setAttribute("user", sp);
                }
                response.sendRedirect("provider-dashboard.jsp");
            } else {
                response.sendRedirect("login.jsp");
            }
        } else {
            response.sendRedirect("index.jsp");
        }
    }
}
