<%-- 
    Document   : RegistrationForm
    Created on : Dec 13, 2026, 1:45:19 PM
    Author     : irdin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
<div class="auth-split">
    <div class="auth-main">
        <div id="signupView" class="auth-card">
            <div class="brand">
                <div class="brand-text">Explore Malaysia<br><small>with Kamini</small></div>
            </div>
            <h2>Create an Account</h2>
            <p class="auth-subtitle">Start planning your Malaysia tour</p>

            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= request.getAttribute("statusMsg") %></div>
            <% } %>

            <form action="<%= request.getContextPath() %>/auth" method="post">
                <input type="hidden" name="action" value="register">
                <div class="form-group">
                    <label>Full Name*</label>
                    <input type="text" name="name" class="form-control" placeholder="Your full name" required>
                </div>
                <div class="form-group">
                    <label>Email address*</label>
                    <input type="email" name="email" class="form-control" placeholder="you@gmail.com" required>
                </div>
                <div class="form-group">
                    <label>Phone Number*</label>
                    <input type="text" name="phone" class="form-control" placeholder="e.g. 012-3456789" required>
                </div>
                <div class="form-group">
                    <label>Password*</label>
                    <input type="password" name="password" class="form-control" placeholder="Create a password" required>
                </div>
                <button type="submit" class="btn btn-primary btn-block">Sign Up</button>
            </form>

            <p style="text-align: center; font-size: 13px; margin-top: 16px;">
                Already have an account? <a href="<%= request.getContextPath() %>/Login/LoginForm.jsp" style="color: #1e5641; font-weight: 600;">Log In</a>
            </p>
        </div>
    </div>
</div>
</body>
</html>