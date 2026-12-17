<%-- 
    Document   : ResetPasswordForm
    Created on : Dec 13, 2026, 1:46:09 PM
    Author     : irdin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Reset Password - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
<div class="auth-split">
    <div class="auth-main">
        <div id="resetView" class="auth-card">
            <div class="brand">
                <div class="brand-text">Explore Malaysia<br><small>with Kamini</small></div>
            </div>
            <h2>Reset password</h2>
            <p class="auth-subtitle">We'll email you a link to reset it</p>

            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= request.getAttribute("statusMsg") %></div>
            <% } %>

            <form action="<%= request.getContextPath() %>/auth" method="post">
                <input type="hidden" name="action" value="reset">
                <div class="form-group">
                    <label>Email address*</label>
                    <input type="email" name="email" class="form-control" placeholder="you@gmail.com" required>
                </div>
                <button type="submit" class="btn btn-primary btn-block">Send Reset Link</button>
            </form>

            <p style="text-align: center; font-size: 13px; margin-top: 16px;">
                Remembered it? <a href="<%= request.getContextPath() %>/Login/LoginForm.jsp" style="color: #1e5641; font-weight: 600;">Log In</a>
            </p>
        </div>
    </div>
</div>
</body>
</html>