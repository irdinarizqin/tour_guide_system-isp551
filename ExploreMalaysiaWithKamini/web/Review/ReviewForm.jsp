<%-- 
    Document   : ReviewForm
    Created on : Dec 3, 2026, 3:38:09 PM
    Author     : irdin
--%>

<%@page import="model.Feedback"%>
<%@page import="java.util.List"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%!
    private String escHtml(String val) {
        if (val == null) return "";
        return val
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Reviews and Feedback - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
    </script>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/CustomerDashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/BrowseToursForm">Browse Tours</a></li>
                <li><a href="<%= request.getContextPath() %>/CBookingForm">My Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/ReviewForm" class="active">Reviews &amp; Feedback</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <a href="<%= request.getContextPath() %>/ProfileForm"
               class="nav-link"
               style="display:block;padding:10px 12px;margin-bottom:8px;border-radius:8px;text-decoration:none;font-weight:600;">
                <div>Profile</div>
                <small style="display:block;font-weight:400;opacity:0.8;">
                    <%= session.getAttribute("userName") != null ? escHtml(session.getAttribute("userName").toString()) : "Customer" %> &middot; Traveller Account
                </small>
            </a>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>Reviews and Feedback</h1>
            <p>Share your experiences and help other travellers.</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= escHtml(String.valueOf(request.getAttribute("statusMsg"))) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= escHtml(String.valueOf(request.getAttribute("errorMsg"))) %></div>
            <% } %>

            <%
                List<Feedback> reviews = (List<Feedback>) request.getAttribute("reviews");
                int revCount = (reviews != null) ? reviews.size() : 1;
            %>
            <div class="stats-grid">
                <div class="stat-card"><div class="stat-number"><%= revCount %></div><div class="stat-label">My Reviews</div></div>
                <div class="stat-card"><div class="stat-number">4.0</div><div class="stat-label">Average Rating</div></div>
                <div class="stat-card"><div class="stat-number">1</div><div class="stat-label">Completed Tours</div></div>
                <div class="stat-card">
                    <div style="font-size:13px;font-weight:700;margin-bottom:8px;">Write a Review</div>
                    <button type="button" class="btn btn-primary btn-sm btn-block" onclick="toggleModal('reviewModal', true)">Write a Review</button>
                </div>
            </div>

            <div class="panel-card">
                <h3>My Reviews</h3>
                <%
                    if (reviews != null && !reviews.isEmpty()) {
                        for (Feedback f : reviews) {
                %>
                    <div style="border-bottom:1px solid #e5e7eb;padding:10px 0;">
                        <p style="font-size:13px;"><strong><%= escHtml(f.getPackageName()) %></strong> - <%= escHtml(String.valueOf(f.getSubmittedDate())) %> - <strong><%= f.getRating() %>.0 / 5</strong></p>
                        <p style="font-size:13px;color:#4b5563;margin-top:4px;"><%= escHtml(f.getComments()) %></p>
                    </div>
                <%
                        }
                    } else {
                %>
                    <p style="font-size:13px;margin-top:8px;"><strong>Port Dickson Beach Escape</strong> - 12 July 2026 - <strong>4.0 / 5</strong></p>
                    <p style="font-size:13px;color:#4b5563;margin-top:4px;">Amazing experience with Kamini! Friendly, patient, and well organized.</p>
                <%
                    }
                %>
            </div>
        </div>
    </main>
</div>

<div id="reviewModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Write a Review</h3>
        <p style="font-size:12px;color:#6b7280;margin-bottom:12px;">Share your experience to help other travellers.</p>
        <form action="<%= request.getContextPath() %>/ReviewForm" method="post">
            <div class="form-group">
                <label>Select Tour</label>
                <select name="packageId" class="form-control">
                    <option value="PKG001">Port Dickson Beach Escape</option>
                    <option value="PKG002">Kuala Lumpur City Highlights</option>
                </select>
            </div>
            <div class="form-group">
                <label>Your Rating</label>
                <select name="rating" class="form-control">
                    <option value="5">5 - Excellent</option>
                    <option value="4" selected>4 - Very Good</option>
                    <option value="3">3 - Good</option>
                    <option value="2">2 - Fair</option>
                    <option value="1">1 - Poor</option>
                </select>
            </div>
            <div class="form-group">
                <label>Your Review</label>
                <textarea name="comments" class="form-control" rows="3" placeholder="What did you love? How was your guide? Share your best experiences." required></textarea>
            </div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('reviewModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Submit Review</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>