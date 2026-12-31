<%-- 
    Document   : CustomerDashboard
    Created on : Dec 9, 2026, 11:34:58 PM
    Author     : irdin
--%>

<%@page import="java.math.BigDecimal"%>
<%@page import="model.Booking"%>
<%@page import="model.TourPackage"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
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
    <title>Customer Dashboard - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/CustomerDashboard" class="active">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/BrowseToursForm">Browse Tours</a></li>
                <li><a href="<%= request.getContextPath() %>/CBookingForm">My Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/ReviewForm">Reviews and Feedback</a></li>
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
            <h1>Dashboard</h1>
            <p>Your upcoming trips, payments and tour ideas</p>
        </header>

        <div class="content-area">
            <div class="welcome-banner">
                <h2>Welcome, <%= h(request.getAttribute("customerName") != null ? request.getAttribute("customerName") : "Traveller") %>!</h2>
                <p>Ready for your next trip across Malaysia? Track your bookings or explore new tours below.</p>
            </div>

            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <%
                Integer upCountObj = (Integer) request.getAttribute("upcomingCount");
                Integer compCountObj = (Integer) request.getAttribute("completedCount");
                Integer pendPayObj = (Integer) request.getAttribute("pendingPaymentCount");
                BigDecimal spentObj = (BigDecimal) request.getAttribute("totalSpent");

                int upcomingCount = (upCountObj != null) ? upCountObj : 0;
                int completedCount = (compCountObj != null) ? compCountObj : 0;
                int pendingPaymentCount = (pendPayObj != null) ? pendPayObj : 0;
                BigDecimal totalSpent = (spentObj != null) ? spentObj : BigDecimal.ZERO;
            %>

            <% if (pendingPaymentCount > 0) { %>
                <div class="alert-banner alert-yellow">
                    <span><strong>Payment reminder:</strong> <%= pendingPaymentCount %> booking(s) still need a payment receipt.</span>
                    <a href="<%= request.getContextPath() %>/CBookingForm" style="font-weight: 600;">Go to My Bookings</a>
                </div>
            <% } %>

            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-number"><%= upcomingCount %></div>
                    <div class="stat-label">Upcoming Tours</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number"><%= completedCount %></div>
                    <div class="stat-label">Completed Tours</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number">RM<%= money(totalSpent) %></div>
                    <div class="stat-label">Total Spent</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label" style="margin-bottom:8px;">Plan your next trip</div>
                    <a href="<%= request.getContextPath() %>/BrowseToursForm" class="btn btn-primary btn-sm btn-block">Browse Tours</a>
                </div>
            </div>

            <div class="panel-card">
                <div class="panel-head">
                    <h3>My Recent Bookings</h3>
                    <a href="<%= request.getContextPath() %>/CBookingForm" class="btn btn-secondary btn-sm">View All</a>
                </div>
                <table>
                    <thead>
                        <tr><th>Booking Ref</th><th>Tour Package</th><th>Tour Date</th><th>Pax</th><th>Total</th><th>Status</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<Booking> myBookings = (List<Booking>) request.getAttribute("myBookings");
                        if (myBookings != null && !myBookings.isEmpty()) {
                            int limit = Math.min(myBookings.size(), 5);
                            for (int i = 0; i < limit; i++) {
                                Booking b = myBookings.get(i);
                    %>
                        <tr>
                            <td><%= h(b.getBookingId()) %></td>
                            <td><%= h(b.getPackageName()) %></td>
                            <td><%= h(b.getTourDate()) %></td>
                            <td><%= b.getNumberOfParticipants() %></td>
                            <td>RM<%= money(b.getTotalPrice()) %></td>
                            <td><span class="badge <%= badge(b.getStatus()) %>"><%= label(b.getStatus()) %></span></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="6" class="empty-cell">You haven't booked a tour yet. <a href="<%= request.getContextPath() %>/BrowseToursForm">Browse tours</a></td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>

            <div class="panel-card">
                <div class="panel-head">
                    <h3>Recommended Tours</h3>
                    <a href="<%= request.getContextPath() %>/BrowseToursForm" class="btn btn-primary btn-sm">Explore All Tours</a>
                </div>
                <div class="tours-grid">
                <%
                    List<TourPackage> pkgs = (List<TourPackage>) request.getAttribute("featuredPackages");
                    if (pkgs != null && !pkgs.isEmpty()) {
                        int pLimit = Math.min(pkgs.size(), 3);
                        for (int i = 0; i < pLimit; i++) {
                            TourPackage p = pkgs.get(i);
                %>
                    <div class="tour-card">
                        <div>
                            <% if (p.getImageURL() != null && p.getImageURL().startsWith("Pic/")) { %>
                            <img class="tour-img-box" style="width:100%; object-fit:cover; display:block;"
                                 src="<%= request.getContextPath() %>/<%= h(p.getImageURL()) %>" alt="<%= h(p.getCategory()) %>">
                            <% } else { %>
                                <div class="tour-img-box"><%= h(p.getCategory()) %></div>
                            <% } %>
                            <div class="tour-body">
                                <h4><%= h(p.getTourName()) %></h4>
                                <p class="muted small" style="margin:4px 0 8px;"><%= h(p.getDestination()) %></p>
                                <p style="font-size:13px;"><%= h(p.getDescription()) %></p>
                            </div>
                        </div>
                        <div class="tour-footer">
                            <div><span class="muted small">From</span><br><strong>RM<%= money(p.getPrice()) %>/pax</strong></div>
                            <a href="<%= request.getContextPath() %>/BrowseToursForm?search=<%= java.net.URLEncoder.encode(p.getTourName() != null ? p.getTourName() : "", "UTF-8") %>" class="btn btn-primary btn-sm">Book Now</a>
                        </div>
                    </div>
                <%
                        }
                    } else {
                %>
                    <p class="muted">New tours are coming soon.</p>
                <%
                    }
                %>
                </div>
            </div>
        </div>
    </main>
</div>
</body>
</html>
