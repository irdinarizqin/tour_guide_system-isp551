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
        function handlePreviewLogin(e) {
            e.preventDefault();
            const email = document.getElementById('loginEmail').value.toLowerCase();
            if (email.includes('kamini') || email.includes('admin')) {
                window.location.href = 'admin-dashboard.jsp';
            } else {
                window.location.href = 'browse-tours.jsp';
            }
        }
    </script>
</head>
<body>
<div class="auth-wrapper">
    <!-- FRAME 1: LOG IN -->
    <div id="loginView" class="auth-card">
        <div class="brand-title">Explore Malaysia<br>with Kamini</div>
        <h2>Welcome Back</h2>
        <p class="auth-subtitle">Log in to continue your adventure</p>

        <form onsubmit="handlePreviewLogin(event)">
            <div class="form-group">
                <label>Email address*</label>
                <input type="email" id="loginEmail" class="form-control" placeholder="you@gmail.com" required>
            </div>
            <div class="form-group">
                <label>Password*</label>
                <input type="password" class="form-control" placeholder="Enter your password" required>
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
            <a href="admin-dashboard.jsp" class="btn btn-secondary btn-sm">Preview Admin View</a>
            <a href="browse-tours.jsp" class="btn btn-secondary btn-sm">Preview Customer View</a>
        </div>
    </div>

    <!-- FRAME 2: SIGN UP -->
    <div id="signupView" class="auth-card" style="display: none;">
        <div class="brand-title">Explore Malaysia<br>with Kamini</div>
        <h2>Create an Account</h2>
        <p class="auth-subtitle">Start planning your Malaysia tour</p>
        <form onsubmit="event.preventDefault(); alert('Account created (front-end preview).'); showAuthView('loginView');">
            <div class="form-group">
                <label>Full Name*</label>
                <input type="text" class="form-control" required>
            </div>
            <div class="form-group">
                <label>Email address*</label>
                <input type="email" class="form-control" required>
            </div>
            <div class="form-group">
                <label>Phone Number*</label>
                <input type="text" class="form-control" required>
            </div>
            <div class="form-group">
                <label>Password*</label>
                <input type="password" class="form-control" required>
            </div>
            <button type="submit" class="btn btn-primary btn-block">Sign Up</button>
        </form>
        <p style="text-align: center; font-size: 13px; margin-top: 16px;">
            Already have an account? <a href="javascript:void(0)" onclick="showAuthView('loginView')" style="color: #1e5641; font-weight: 600;">Log In</a>
        </p>
    </div>

    <!-- FRAME 3: RESET PASSWORD -->
    <div id="resetView" class="auth-card" style="display: none;">
        <div class="brand-title">Explore Malaysia<br>with Kamini</div>
        <h2>Reset password</h2>
        <p class="auth-subtitle">We'll email you a link to reset it</p>
        <form onsubmit="event.preventDefault(); alert('Reset link sent (front-end preview).'); showAuthView('loginView');">
            <div class="form-group">
                <label>Email address*</label>
                <input type="email" class="form-control" placeholder="you@gmail.com" required>
            </div>
            <button type="submit" class="btn btn-primary btn-block">Send Reset Link</button>
        </form>
        <p style="text-align: center; font-size: 13px; margin-top: 16px;">
            Remembered it? <a href="javascript:void(0)" onclick="showAuthView('loginView')" style="color: #1e5641; font-weight: 600;">Log In</a>
        </p>
    </div>
</div>
</body>
</html>
