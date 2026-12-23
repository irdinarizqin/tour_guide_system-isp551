<%-- 
    Document   : ResetPasswordForm
    Created on : Dec 13, 2026, 1:46:09 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%!
    // Escapes text before it is written into the page, so names with < > & ' " display safely
    private String h(Object o) {
        if (o == null) return "";
        String s = o.toString();
        StringBuilder sb = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '<': sb.append("&lt;"); break;
                case '>': sb.append("&gt;"); break;
                case '&': sb.append("&amp;"); break;
                case '"': sb.append("&quot;"); break;
                case '\'': sb.append("&#39;"); break;
                default: sb.append(ch);
            }
        }
        return sb.toString();
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reset Password - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function togglePassword(btn) {
            const input = btn.previousElementSibling;
            const show = input.type === 'password';
            input.type = show ? 'text' : 'password';
            btn.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
        }
        function checkPasswords(form) {
            if (form.password.value !== form.confirmPassword.value) {
                document.getElementById('confirmError').style.display = 'block';
                form.confirmPassword.focus();
                return false;
            }
            return true;
        }
    </script>
</head>
<body>
<div class="auth-split">
    <main class="auth-main">
        <a href="<%= request.getContextPath() %>/auth" class="back-link">
            <svg viewBox="0 0 24 24"><path d="M19 12H5M11 18l-6-6 6-6"/></svg>
            Back to log in
        </a>

        <div class="auth-card">
            <a href="<%= request.getContextPath() %>/index.html" class="brand">
                <img src="<%= request.getContextPath() %>/images/logo.png" alt="" class="brand-logo" onerror="this.style.display='none'">
                <span class="brand-text">Explore Malaysia<br><small>with Kamini</small></span>
            </a>
            <h2>Reset Password</h2>
            <p class="auth-subtitle">Enter your email and choose a new password</p>

            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>

            <form action="<%= request.getContextPath() %>/auth" method="post" onsubmit="return checkPasswords(this)">
                <input type="hidden" name="action" value="reset">
                <div class="form-group">
                    <label for="rsEmail">Email address <span class="req">*</span></label>
                    <input type="email" name="email" id="rsEmail" class="form-control" placeholder="you@gmail.com" value="<%= h(request.getParameter("email")) %>" required>
                </div>
                <div class="form-group">
                    <label for="rsPassword">New Password <span class="req">*</span></label>
                    <div class="password-field">
                        <input type="password" name="password" id="rsPassword" class="form-control" placeholder="At least 6 characters" minlength="6" required>
                        <button type="button" class="eye-btn" onclick="togglePassword(this)" aria-label="Show password">
                            <svg viewBox="0 0 24 24"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>
                        </button>
                    </div>
                </div>
                <div class="form-group">
                    <label for="rsConfirm">Confirm New Password <span class="req">*</span></label>
                    <div class="password-field">
                        <input type="password" name="confirmPassword" id="rsConfirm" class="form-control" placeholder="Re-enter your new password" required>
                        <button type="button" class="eye-btn" onclick="togglePassword(this)" aria-label="Show password">
                            <svg viewBox="0 0 24 24"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>
                        </button>
                    </div>
                    <small id="confirmError" class="field-error" style="display:none;">Passwords don't match.</small>
                </div>
                <button type="submit" class="btn btn-primary btn-block">Reset Password</button>
            </form>
            <p class="auth-switch" style="text-align:center;">
                Remembered it? <a href="<%= request.getContextPath() %>/auth">Log In</a>
            </p>
        </div>
    </main>

    <aside class="auth-aside">
        <div class="aside-content">
            <div class="aside-icon">
                <svg viewBox="0 0 24 24"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>
            </div>
            <h2>Locked out?</h2>
            <p>It happens. Choose a new password and get back to your bookings.</p>
            <ul class="aside-list">
                <li>Use the email you signed up with</li>
                <li>Pick a password you haven't used before</li>
                <li>Your bookings stay safe</li>
            </ul>
            <span class="aside-pill">Secure reset</span>
        </div>
    </aside>
</div>
</body>
</html>