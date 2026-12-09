<%-- 
    Document   : login
    Created on : Dec 3, 2026, 3:21:42 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"> 
    <title>Login - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="style.css">
    <script>
        function showAuthView(viewId) {
            document.getElementById('loginView').style.display = 'none';
            document.getElementById('signupView').style.display = 'none';
            document.getElementById('resetView').style.display = 'none';
            document.getElementById(viewId).style.display = 'block';
        }
    </script>
</head>
<body>
<div class="auth-wrapper">
    <div id="loginView" class="auth-card">
        <div class="brand-title">Explore Malaysia<br>with Kamini</div>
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
            <div style="text-align: right; margin-bottom: 16px;">
                <a href="javascript:void(0)" onclick="showAuthView('resetView')" style="font-size: 12px; color: #1e5641;">Forgot password?</a>
            </div>
            <button type="submit" class="btn btn-primary btn-block">Log In</button>
        </form>

        <p style="text-align: center; font-size: 13px; margin-top: 16px;">
            Don't have an account? <a href="javascript:void(0)" onclick="showAuthView('signupView')" style="color: #1e5641; font-weight: 600;">Sign Up</a>
        </p>
        <div style="margin-top: 14px; display: flex; gap: 8px; justify-content: center;">
            <a href="<%= request.getContextPath() %>/admin-dashboard" class="btn btn-secondary btn-sm">Preview Admin View</a>
            <a href="<%= request.getContextPath() %>/browse-tours" class="btn btn-secondary btn-sm">Preview Customer View</a>
        </div>
    </div>

    <div id="signupView" class="auth-card" style="display: none;">
        <div class="brand-title">Explore Malaysia<br>with Kamini</div>
        <h2>Create an Account</h2>
        <p class="auth-subtitle">Start planning your Malaysia tour</p>
        <form action="<%= request.getContextPath() %>/auth" method="post">
            <input type="hidden" name="action" value="register">
            <div class="form-group"><label>Full Name*</label><input type="text" name="name" class="form-control" required></div>
            <div class="form-group"><label>Email address*</label><input type="email" name="email" class="form-control" required></div>
            <div class="form-group"><label>Phone Number*</label><input type="text" name="phone" class="form-control" required></div>
            <div class="form-group"><label>Password*</label><input type="password" name="password" class="form-control" required></div>
            <button type="submit" class="btn btn-primary btn-block">Sign Up</button>
        </form>
        <p style="text-align: center; font-size: 13px; margin-top: 16px;">
            Already have an account? <a href="javascript:void(0)" onclick="showAuthView('loginView')" style="color: #1e5641; font-weight: 600;">Log In</a>
        </p>
    </div>

    <div id="resetView" class="auth-card" style="display: none;">
        <div class="brand-title">Explore Malaysia<br>with Kamini</div>
        <h2>Reset password</h2>
        <p class="auth-subtitle">We'll email you a link to reset it</p>
        <form action="<%= request.getContextPath() %>/auth" method="post">
            <input type="hidden" name="action" value="reset">
            <div class="form-group"><label>Email address*</label><input type="email" name="email" class="form-control" placeholder="you@gmail.com" required></div>
            <button type="submit" class="btn btn-primary btn-block">Send Reset Link</button>
        </form>
        <p style="text-align: center; font-size: 13px; margin-top: 16px;">
            Remembered it? <a href="javascript:void(0)" onclick="showAuthView('loginView')" style="color: #1e5641; font-weight: 600;">Log In</a>
        </p>
    </div>
</div>
</body>
</html>
