<%-- 
    Document   : RegistrationForm
    Created on : Dec 13, 2026, 1:45:19 PM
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

    private String money(java.math.BigDecimal amount) {
        return amount == null ? "0.00" : String.format("%,.2f", amount);
    }

    private String badge(String status) {
        String s = status == null ? "" : status.toUpperCase();
        if (s.equals("CONFIRMED") || s.equals("COMPLETED") || s.equals("ACTIVE") || s.equals("APPROVED")) return "badge-confirmed";
        if (s.equals("CANCELLED") || s.equals("REJECTED") || s.equals("NOT ACCEPTED") || s.equals("INACTIVE")) return "badge-cancelled";
        return "badge-pending";
    }

    private String label(String status) {
        if (status == null || status.isEmpty()) return "";
        String s = status.toUpperCase();
        if (s.equals("TO CHECK")) return "Waiting for check";
        if (s.equals("NOT ACCEPTED")) return "Rejected";
        if (s.equals("NEED BANK")) return "Needs bank details";
        String lower = s.toLowerCase();
        return Character.toUpperCase(lower.charAt(0)) + lower.substring(1);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign Up - Explore Malaysia with Kamini</title>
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
        <a href="<%= request.getContextPath() %>/index.html" class="back-link">
            <svg viewBox="0 0 24 24"><path d="M19 12H5M11 18l-6-6 6-6"/></svg>
            Back
        </a>

        <div class="auth-card">
            <a href="<%= request.getContextPath() %>/index.html" class="brand">
                <img src="<%= request.getContextPath() %>/images/logo.png" alt="" class="brand-logo" onerror="this.style.display='none'">
                <span class="brand-text">Explore Malaysia<br><small>with Kamini</small></span>
            </a>
            <h2>Create an Account</h2>
            <p class="auth-subtitle">Join free and start exploring tours.</p>

            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>

            <form action="<%= request.getContextPath() %>/auth" method="post" onsubmit="return checkPasswords(this)">
                <input type="hidden" name="action" value="register">
                <div class="form-group">
                    <label for="suName">Name <span class="req">*</span></label>
                    <input type="text" name="name" id="suName" class="form-control" placeholder="e.g. Siti Nurhaliza" value="<%= h(request.getParameter("name")) %>" required>
                </div>
                <div class="form-group">
                    <label for="suEmail">Email address <span class="req">*</span></label>
                    <input type="email" name="email" id="suEmail" class="form-control" placeholder="you@example.com" value="<%= h(request.getParameter("email")) %>" required>
                </div>
                <div class="form-group">
                    <label for="suPhone">Phone number <span class="req">*</span></label>
                    <input type="tel" name="phone" id="suPhone" class="form-control" placeholder="e.g. 012-3456789" value="<%= h(request.getParameter("phone")) %>" required>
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
                Already have an account? <a href="<%= request.getContextPath() %>/auth">Log In</a>
            </p>
        </div>
    </main>

    <aside class="auth-aside">
        <div class="aside-content">
            <div class="aside-icon">
                <svg viewBox="0 0 24 24"><circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c2.5 2.5 3.5 5.5 3.5 9s-1 6.5-3.5 9c-2.5-2.5-3.5-5.5-3.5-9s1-6.5 3.5-9z"/></svg>
            </div>
            <h2>Start your journey today</h2>
            <p>Join travellers exploring Malaysia with Kamini.</p>
            <ul class="aside-list">
                <li>Free account, no credit card</li>
                <li>Access all tour packages</li>
                <li>Booking status updates</li>
                <li>Share your experience</li>
            </ul>
            <span class="aside-pill">Free to join</span>
        </div>
    </aside>
</div>
</body>
</html>
