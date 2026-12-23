<%-- 
    Document   : ReviewForm
    Created on : Dec 3, 2026, 3:38:09 PM
    Author     : irdin
--%>

<%@page import="model.Booking"%>
<%@page import="model.Feedback"%>
<%@page import="java.util.List"%>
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
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Reviews and Feedback - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        // Close a modal by clicking the dark background or pressing Esc
        document.addEventListener('click', function (e) {
            if (e.target.classList && e.target.classList.contains('modal-overlay')) {
                e.target.style.display = 'none';
            }
        });
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                document.querySelectorAll('.modal-overlay').forEach(function (m) { m.style.display = 'none'; });
            }
        });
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
                <li><a href="<%= request.getContextPath() %>/ReviewForm" class="active">Reviews and Feedback</a></li>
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
            <p>Share your experience and help other travellers</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <%
                List<Feedback> reviews = (List<Feedback>) request.getAttribute("reviews");
                List<Booking> eligible = (List<Booking>) request.getAttribute("eligibleBookings");
                boolean canReview = eligible != null && !eligible.isEmpty();
            %>
            <div class="stats-grid">
                <div class="stat-card"><div class="stat-number"><%= reviews != null ? reviews.size() : 0 %></div><div class="stat-label">My Reviews</div></div>
                <div class="stat-card"><div class="stat-number"><%= request.getAttribute("avgRating") != null ? request.getAttribute("avgRating") : "-" %></div><div class="stat-label">My Average Rating</div></div>
                <div class="stat-card"><div class="stat-number"><%= request.getAttribute("completedCount") != null ? request.getAttribute("completedCount") : 0 %></div><div class="stat-label">Completed Tours</div></div>
                <div class="stat-card">
                    <div class="stat-label" style="margin-bottom:8px;"><%= canReview ? eligible.size() + " tour(s) waiting for your review" : "Review a tour after it's completed" %></div>
                    <button type="button" class="btn btn-primary btn-sm btn-block" onclick="toggleModal('writeReviewModal', true)" <%= canReview ? "" : "disabled" %>>Write a Review</button>
                </div>
            </div>

            <div class="panel-card">
                <h3>My Reviews</h3>
                <%
                    if (reviews != null && !reviews.isEmpty()) {
                        for (Feedback f : reviews) {
                %>
                    <div class="review-item">
                        <div class="review-head">
                            <strong><%= h(f.getPackageName()) %></strong>
                            <span class="stars" title="<%= f.getRating() %> out of 5">
                                <% for (int i = 1; i <= 5; i++) { %><%= i <= f.getRating() ? "&#9733;" : "&#9734;" %><% } %>
                            </span>
                        </div>
                        <p class="muted small"><%= h(f.getSubmittedDate()) %></p>
                        <p style="margin-top:4px;"><%= h(f.getComments()) %></p>
                    </div>
                <%
                        }
                    } else {
                %>
                    <p class="muted" style="margin-top:8px;">You haven't written any reviews yet.</p>
                <%
                    }
                %>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/Review/WriteReviewForm.jsp" />
<jsp:include page="/Review/SubmitReviewForm.jsp" />
</body>
</html>
