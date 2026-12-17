<%-- 
    Document   : ProfileForm
    Created on : Dec 17, 2026, 1:13:55 PM
    Author     : irdin
--%>

<%@page contentType="text/html;charset=UTF-8" language="java" %>
<%!
    private String esc(String val) {
        if (val == null) return "";
        return val
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }

    private String attrOrSession(HttpServletRequest req, HttpSession ses, String key, String fallback) {
        Object rVal = (req != null) ? req.getAttribute(key) : null;
        if (rVal != null && !rVal.toString().trim().isEmpty()) {
            return rVal.toString().trim();
        }
        Object sVal = (ses != null) ? ses.getAttribute(key) : null;
        if (sVal != null && !sVal.toString().trim().isEmpty()) {
            return sVal.toString().trim();
        }
        return fallback;
    }
%>
<%
    String roleRaw = attrOrSession(request, session, "userRole", "CUSTOMER");
    boolean isAdmin = "ADMIN".equalsIgnoreCase(roleRaw);

    String userId = attrOrSession(request, session, "userId", isAdmin ? "ADM001" : "CUS001");
    String userName = attrOrSession(request, session, "userName", isAdmin ? "Kamini" : "Customer");
    String userEmail = attrOrSession(request, session, "userEmail", isAdmin ? "kamini@gmail.com" : "customer@example.com");
    String userPhone = attrOrSession(request, session, "userPhone", "");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Profile - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function switchProfileTab(tabName) {
            document.getElementById('viewAccountSection').style.display = (tabName === 'view') ? 'block' : 'none';
            document.getElementById('editAccountSection').style.display = (tabName === 'edit') ? 'block' : 'none';
            document.getElementById('deleteAccountSection').style.display = (tabName === 'delete') ? 'block' : 'none';
        }

        function confirmAccountDelete() {
            return confirm('Are you sure you want to permanently delete your account? This action cannot be undone.');
        }
    </script>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <% if (isAdmin) { %>
                <ul class="nav-links">
                    <li><a href="<%= request.getContextPath() %>/AdminDashboard">Dashboard</a></li>
                    <li><a href="<%= request.getContextPath() %>/TourPackageForm">Packages</a></li>
                    <li><a href="<%= request.getContextPath() %>/ScheduleForm">Schedules</a></li>
                    <li><a href="<%= request.getContextPath() %>/ABookingForm">Bookings</a></li>
                    <li><a href="<%= request.getContextPath() %>/PaymentForm">Payments</a></li>
                    <li><a href="<%= request.getContextPath() %>/ReportForm">Reports</a></li>
                </ul>
            <% } else { %>
                <ul class="nav-links">
                    <li><a href="<%= request.getContextPath() %>/CustomerDashboard">Dashboard</a></li>
                    <li><a href="<%= request.getContextPath() %>/BrowseToursForm">Browse Tours</a></li>
                    <li><a href="<%= request.getContextPath() %>/CBookingForm">My Bookings</a></li>
                    <li><a href="<%= request.getContextPath() %>/ReviewForm">Reviews &amp; Feedback</a></li>
                </ul>
            <% } %>
        </div>

        <div class="sidebar-footer">
            <a href="<%= request.getContextPath() %>/ProfileForm"
               class="nav-link active"
               style="display:block;padding:10px 12px;margin-bottom:8px;border-radius:8px;text-decoration:none;font-weight:600;">
                <div>Profile</div>
                <small style="display:block;font-weight:400;opacity:0.85;">
                    <%= esc(userName) %> &middot; <%= isAdmin ? "Admin" : "Traveller Account" %>
                </small>
            </a>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>Account Profile</h1>
            <p><%= isAdmin ? "Manage administrator account details." : "Manage your traveller account details." %></p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= esc(String.valueOf(request.getAttribute("statusMsg"))) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= esc(String.valueOf(request.getAttribute("errorMsg"))) %></div>
            <% } %>

            <!-- Account Action Selector -->
            <div class="panel-card" style="padding:12px 16px;margin-bottom:16px;display:flex;gap:8px;flex-wrap:wrap;">
                <button type="button" class="btn btn-secondary btn-sm" onclick="switchProfileTab('view')">View Account Details</button>
                <button type="button" class="btn btn-primary btn-sm" onclick="switchProfileTab('edit')">Update Account Details</button>
                <button type="button" class="btn btn-danger btn-sm" onclick="switchProfileTab('delete')">Delete Account</button>
            </div>

            <!-- 1. View Account Details -->
            <div id="viewAccountSection" class="panel-card" style="max-width:720px;">
                <h3 style="margin-bottom:14px;">Account Details</h3>
                <div style="display:grid;grid-template-columns:1fr 1fr;gap:14px;font-size:13px;">
                    <div>
                        <div style="font-size:11px;font-weight:700;color:#6b7280;">ACCOUNT ID</div>
                        <div style="margin-top:4px;font-weight:600;"><%= esc(userId) %></div>
                    </div>
                    <div>
                        <div style="font-size:11px;font-weight:700;color:#6b7280;">ROLE</div>
                        <div style="margin-top:4px;"><span class="badge badge-active"><%= isAdmin ? "ADMIN" : "CUSTOMER" %></span></div>
                    </div>
                    <div>
                        <div style="font-size:11px;font-weight:700;color:#6b7280;">FULL NAME</div>
                        <div style="margin-top:4px;font-weight:600;"><%= esc(userName) %></div>
                    </div>
                    <div>
                        <div style="font-size:11px;font-weight:700;color:#6b7280;">EMAIL ADDRESS</div>
                        <div style="margin-top:4px;"><%= esc(userEmail) %></div>
                    </div>
                    <div>
                        <div style="font-size:11px;font-weight:700;color:#6b7280;">PHONE NUMBER</div>
                        <div style="margin-top:4px;"><%= !userPhone.isEmpty() ? esc(userPhone) : "Not set" %></div>
                    </div>
                </div>
            </div>

            <!-- 2. Update Account Details -->
            <div id="editAccountSection" class="panel-card" style="max-width:720px;display:none;">
                <h3 style="margin-bottom:14px;">Update Account Details</h3>
                <form action="<%= request.getContextPath() %>/ProfileForm" method="post">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="userId" value="<%= esc(userId) %>">
                    <input type="hidden" name="role" value="<%= isAdmin ? "ADMIN" : "CUSTOMER" %>">

                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
                        <div class="form-group">
                            <label>Full Name*</label>
                            <input type="text" name="name" value="<%= esc(userName) %>" class="form-control" required>
                        </div>
                        <div class="form-group">
                            <label>Email Address*</label>
                            <input type="email" name="email" value="<%= esc(userEmail) %>" class="form-control" required>
                        </div>
                    </div>

                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;">
                        <div class="form-group">
                            <label>Phone Number</label>
                            <input type="text" name="phone" value="<%= esc(userPhone) %>" class="form-control" placeholder="e.g. 012-3456789">
                        </div>
                        <div class="form-group">
                            <label>New Password (optional)</label>
                            <input type="password" name="password" class="form-control" placeholder="Leave blank to keep current password">
                        </div>
                    </div>

                    <div style="display:flex;justify-content:flex-end;gap:8px;margin-top:14px;">
                        <button type="button" class="btn btn-secondary" onclick="switchProfileTab('view')">Cancel</button>
                        <button type="submit" class="btn btn-primary">Save Account Changes</button>
                    </div>
                </form>
            </div>

            <!-- 3. Delete Account -->
            <div id="deleteAccountSection" class="panel-card" style="max-width:720px;display:none;border:1px solid #fca5a5;">
                <h3 style="margin-bottom:10px;">Delete Account</h3>
                <div class="alert-banner alert-red" style="margin-bottom:14px;">
                    Warning: Deleting your account (<strong><%= esc(userEmail) %></strong>) is permanent and cannot be undone.
                </div>

                <form action="<%= request.getContextPath() %>/ProfileForm" method="post" onsubmit="return confirmAccountDelete();">
                    <input type="hidden" name="action" value="delete">
                    <input type="hidden" name="userId" value="<%= esc(userId) %>">
                    <input type="hidden" name="role" value="<%= isAdmin ? "ADMIN" : "CUSTOMER" %>">

                    <div class="form-group">
                        <label>Confirm Current Password (if required)</label>
                        <input type="password" name="confirmPassword" class="form-control" placeholder="Enter password to confirm">
                    </div>

                    <div style="display:flex;justify-content:flex-end;gap:8px;margin-top:14px;">
                        <button type="button" class="btn btn-secondary" onclick="switchProfileTab('view')">Cancel</button>
                        <button type="submit" class="btn btn-danger">Delete My Account</button>
                    </div>
                </form>
            </div>
        </div>
    </main>
</div>
</body>
</html>