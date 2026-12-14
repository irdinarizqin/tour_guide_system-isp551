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
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="style.css">
    <script>
        function showAuthView(viewId) {
            ['loginView', 'signupView', 'resetView'].forEach(function (id) {
                document.getElementById(id).style.display = 'none';
                document.getElementById(id + 'Aside').style.display = 'none';
            });
            document.getElementById(viewId).style.display = 'block';
            document.getElementById(viewId + 'Aside').style.display = 'block';
        }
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
        window.addEventListener('DOMContentLoaded', function () {
            const view = new URLSearchParams(window.location.search).get('view');
            if (view === 'signup') showAuthView('signupView');
            if (view === 'reset') showAuthView('resetView');
        });
    </script>
</head>
<body>
<div class="auth-split">

    <!-- Left: forms -->
    <main class="auth-main">
        <a href="index.html" class="back-link">
            <svg viewBox="0 0 24 24"><path d="M19 12H5M11 18l-6-6 6-6"/></svg>
            Back
        </a>

        <!-- Log in -->
        <div id="loginView" class="auth-card">
            <a href="index.html" class="brand">
                <img src="images/logo.png" alt="" class="brand-logo" onerror="this.style.display='none'">
                <span class="brand-text">Explore Malaysia<br><small>with Kamini</small></span>
            </a>
            <h2>Welcome Back</h2>
            <p class="auth-subtitle">Log in to continue your adventure.</p>

            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= request.getAttribute("statusMsg") %></div>
            <% } %>

            <form action="<%= request.getContextPath() %>/auth" method="post">
                <input type="hidden" name="action" value="login">
                <div class="form-group">
                    <label for="loginEmail">Email address <span class="req">*</span></label>
                    <input type="email" name="email" id="loginEmail" class="form-control" placeholder="you@example.com" required>
                </div>
                <div class="form-group">
                    <label for="loginPassword">Password <span class="req">*</span></label>
                    <div class="password-field">
                        <input type="password" name="password" id="loginPassword" class="form-control" placeholder="Enter your password" required>
                        <button type="button" class="eye-btn" onclick="togglePassword(this)" aria-label="Show password">
                            <svg viewBox="0 0 24 24"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>
                        </button>
                    </div>
                </div>
                <div class="form-row-end">
                    <a href="javascript:void(0)" onclick="showAuthView('resetView')">Forgot password?</a>
                </div>
                <button type="submit" class="btn btn-primary btn-pill btn-block">Log In</button>
            </form>

            <p class="auth-switch">
                Don't have an account? <a href="javascript:void(0)" onclick="showAuthView('signupView')">Sign Up</a>
            </p>
            <p class="auth-preview">
                Preview:
                <a href="<%= request.getContextPath() %>/admin-dashboard">Admin view</a> |
                <a href="<%= request.getContextPath() %>/browse-tours">Customer view</a>
            </p>
        </div>

        <!-- Sign up -->
        <div id="signupView" class="auth-card" style="display: none;">
            <a href="index.html" class="brand">
                <img src="images/logo.png" alt="" class="brand-logo" onerror="this.style.display='none'">
                <span class="brand-text">Explore Malaysia<br><small>with Kamini</small></span>
            </a>
            <h2>Create an Account</h2>
            <p class="auth-subtitle">Join free and start exploring tours.</p>
            <form action="<%= request.getContextPath() %>/auth" method="post" onsubmit="return checkPasswords(this)">
                <input type="hidden" name="action" value="register">
                <div class="form-group">
                    <label for="suName">Name <span class="req">*</span></label>
                    <input type="text" name="name" id="suName" class="form-control" placeholder="e.g. Siti Nurhaliza" required>
                </div>
                <div class="form-group">
                    <label for="suEmail">Email address <span class="req">*</span></label>
                    <input type="email" name="email" id="suEmail" class="form-control" placeholder="you@example.com" required>
                </div>
                <div class="form-group">
                    <label for="suPhone">Phone number <span class="req">*</span></label>
                    <input type="tel" name="phone" id="suPhone" class="form-control" placeholder="e.g. 012-3456789" required>
                </div>
                <div class="form-group">
                    <label for="suPassword">Password <span class="req">*</span></label>
                    <div class="password-field">
                        <input type="password" name="password" id="suPassword" class="form-control" placeholder="At least 8 characters" minlength="8" required>
                        <button type="button" class="eye-btn" onclick="togglePassword(this)" aria-label="Show password">
                            <svg viewBox="0 0 24 24"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>
                        </button>
                    </div>
                    <small class="field-hint">Minimum 8 characters.</small>
                </div>
                <div class="form-group">
                    <label for="suConfirm">Confirm password <span class="req">*</span></label>
                    <input type="password" name="confirmPassword" id="suConfirm" class="form-control" placeholder="Re-enter your password" required>
                    <small id="confirmError" class="field-error" style="display:none;">Passwords don't match.</small>
                </div>
                <button type="submit" class="btn btn-primary btn-pill btn-block">Create Account</button>
            </form>
            <p class="auth-switch">
                Already have an account? <a href="javascript:void(0)" onclick="showAuthView('loginView')">Log In</a>
            </p>
        </div>

        <!-- Reset password -->
        <div id="resetView" class="auth-card" style="display: none;">
            <a href="index.html" class="brand">
                <img src="images/logo.png" alt="" class="brand-logo" onerror="this.style.display='none'">
                <span class="brand-text">Explore Malaysia<br><small>with Kamini</small></span>
            </a>
            <h2>Reset Password</h2>
            <p class="auth-subtitle">Enter your email and we'll send you a reset link.</p>
            <form action="<%= request.getContextPath() %>/auth" method="post">
                <input type="hidden" name="action" value="reset">
                <div class="form-group">
                    <label for="rsEmail">Email address <span class="req">*</span></label>
                    <input type="email" name="email" id="rsEmail" class="form-control" placeholder="you@example.com" required>
                </div>
                <button type="submit" class="btn btn-primary btn-pill btn-block">Send Reset Link</button>
            </form>
            <p class="auth-switch">
                Remembered it? <a href="javascript:void(0)" onclick="showAuthView('loginView')">Log In</a>
            </p>
        </div>
    </main>

    <!-- Right: green panel -->
    <aside class="auth-aside">
        <div id="loginViewAside" class="aside-content">
            <div class="aside-icon">
                <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="m15.5 8.5-2 5-5 2 2-5z"/></svg>
            </div>
            <h2>Your next adventure awaits</h2>
            <p>Everything you need for a smooth tour experience.</p>
            <ul class="aside-list">
                <li>Browse 50+ curated tours</li>
                <li>Real-time availability</li>
                <li>Easy payment uploads</li>
                <li>Leave reviews after your trip</li>
            </ul>
            <span class="aside-pill">Secure login</span>
        </div>
        <div id="signupViewAside" class="aside-content" style="display: none;">
            <div class="aside-icon">
                <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.5 2.5 3.5 5.5 3.5 9s-1 6.5-3.5 9c-2.5-2.5-3.5-5.5-3.5-9s1-6.5 3.5-9z"/></svg>
            </div>
            <h2>Start your journey today</h2>
            <p>Join hundreds of travellers exploring Malaysia with us.</p>
            <ul class="aside-list">
                <li>Free account, no credit card</li>
                <li>Access all tour packages</li>
                <li>Booking status updates</li>
                <li>Share your experience</li>
            </ul>
            <span class="aside-pill">Free to join</span>
        </div>
        <div id="resetViewAside" class="aside-content" style="display: none;">
            <div class="aside-icon">
                <svg viewBox="0 0 24 24"><rect x="5" y="11" width="14" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>
            </div>
            <h2>Locked out?</h2>
            <p>It happens. We'll get you back to your bookings in a minute.</p>
            <ul class="aside-list">
                <li>Check your inbox for the reset link</li>
                <li>Use the email you signed up with</li>
                <li>Your bookings stay safe</li>
            </ul>
            <span class="aside-pill">Secure reset</span>
        </div>
    </aside>
</div>
</body>
</html>
