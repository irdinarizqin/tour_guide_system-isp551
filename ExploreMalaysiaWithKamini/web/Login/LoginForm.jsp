<%-- 
    Document   : LoginForm
    Created on : Dec 3, 2026, 3:21:42 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
<div class="auth-split">
    <div class="auth-main">
        <div id="loginView" class="auth-card">
            <div class="brand">
                <div class="brand-text">Explore Malaysia<br><small>with Kamini</small></div>
            </div>
            <h2>Welcome Back</h2>
            <p class="auth-subtitle">Log in to continue your adventure</p>

            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= request.getAttribute("statusMsg") %></div>
            <% } %>

            <form action="<%= request.getContextPath() %>/auth" method="post">
                <input type="hidden" name="action" value="login">
                <div class="form-group">
                    <label>Email address*</label>
                    <input type="email" name="email" id="loginEmail" class="form-control" placeholder="you@gmail.com" required>
                </div>
                <div class="form-group">
                    <label>Password*</label>
                    <input type="password" name="password" class="form-control" placeholder="Enter your password" required>
                </div>
                <div class="form-row-end">
                    <a href="<%= request.getContextPath() %>/Login/ResetPasswordForm.jsp" style="color: #1e5641;">Forgot password?</a>
                </div>
                <button type="submit" class="btn btn-primary btn-block">Log In</button>
            </form>

            <p style="text-align: center; font-size: 13px; margin-top: 16px;">
                Don't have an account? <a href="<%= request.getContextPath() %>/Login/RegistrationForm.jsp" style="color: #1e5641; font-weight: 600;">Sign Up</a>
            </p>
            <div style="margin-top: 14px; display: flex; gap: 8px; justify-content: center;">
                <a href="<%= request.getContextPath() %>/Dashboard/AdminDashboard.jsp" class="btn btn-secondary btn-sm">Preview Admin View</a>
                <a href="<%= request.getContextPath() %>/Dashboard/CustomerDashboard.jsp" class="btn btn-secondary btn-sm">Preview Customer View</a>
            </div>
        </div>
    </div>
</div>
</body>
</html>