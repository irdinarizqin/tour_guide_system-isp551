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
    <title>Customer Dashboard - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/Dashboard/CustomerDashboard.jsp" class="active">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/BrowseTours/BrowseToursForm.jsp">Browse Tours</a></li>
                <li><a href="<%= request.getContextPath() %>/MyBooking/CBookingForm.jsp">My Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/Review/ReviewForm.jsp">Reviews &amp; Feedback</a></li>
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
            <h1>Customer Dashboard</h1>
            <p>Your upcoming trips, payment status, and tour shortcuts</p>
        </header>

        <div class="content-area">
            <div class="welcome-banner">
                <h2>Welcome, <%= request.getAttribute("customerName") != null ? request.getAttribute("customerName") : (session.getAttribute("userName") != null ? session.getAttribute("userName") : "Traveller") %>!</h2>
                <p>Ready for your next trip across Malaysia? Track your bookings or explore new tour packages below.</p>
            </div>

            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <%
                Integer upCountObj = (Integer) request.getAttribute("upcomingCount");
                Integer compCountObj = (Integer) request.getAttribute("completedCount");
                Integer pendPayObj = (Integer) request.getAttribute("pendingPaymentCount");
                BigDecimal spentObj = (BigDecimal) request.getAttribute("totalSpent");

                int upcomingCount = (upCountObj != null) ? upCountObj : 1;
                int completedCount = (compCountObj != null) ? compCountObj : 0;
                int pendingPaymentCount = (pendPayObj != null) ? pendPayObj : 1;
                BigDecimal totalSpent = (spentObj != null) ? spentObj : BigDecimal.ZERO;
            %>

            <% if (pendingPaymentCount > 0) { %>
                <div class="alert-banner alert-yellow">
                    <span><strong>Payment Reminder:</strong> You have <%= pendingPaymentCount %> pending booking(s) awaiting receipt upload.</span>
                    <a href="<%= request.getContextPath() %>/MyBooking/CBookingForm.jsp" style="color: #856404; font-weight: 700;">Go to My Bookings -></a>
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
                    <div class="stat-number">RM<%= totalSpent %></div>
                    <div class="stat-label">Total Spent</div>
                </div>
                <div class="stat-card">
                    <div style="font-size:13px;font-weight:700;margin-bottom:8px;">Plan Next Trip</div>
                    <a href="<%= request.getContextPath() %>/BrowseTours/BrowseToursForm.jsp" class="btn btn-primary btn-sm btn-block">Browse Tours</a>
                </div>
            </div>

            <div class="panel-card">
                <div style="display:flex;justify-content:space-between;align-items:center;">
                    <h3>My Recent Bookings</h3>
                    <a href="<%= request.getContextPath() %>/MyBooking/CBookingForm.jsp" class="btn btn-secondary btn-sm">View All</a>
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
                                String st = (b.getStatus() != null) ? b.getStatus() : "PENDING";
                                String badgeClass = "badge-pending";
                                if ("CONFIRMED".equalsIgnoreCase(st) || "COMPLETED".equalsIgnoreCase(st)) {
                                    badgeClass = "badge-confirmed";
                                } else if ("CANCELLED".equalsIgnoreCase(st) || "REJECTED".equalsIgnoreCase(st)) {
                                    badgeClass = "badge-cancelled";
                                }
                    %>
                        <tr>
                            <td><%= b.getBookingId() %></td>
                            <td><%= b.getPackageName() != null ? b.getPackageName() : b.getScheduleId() %></td>
                            <td><%= b.getTourDate() != null ? b.getTourDate() : b.getBookingDate() %></td>
                            <td><%= b.getNumberOfParticipants() %></td>
                            <td>RM<%= b.getTotalPrice() %></td>
                            <td><span class="badge <%= badgeClass %>"><%= st %></span></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr>
                            <td>BK00001</td>
                            <td>Port Dickson Beach Escape</td>
                            <td>2026-07-21</td>
                            <td>2</td>
                            <td>RM640.00</td>
                            <td><span class="badge badge-confirmed">CONFIRMED</span></td>
                        </tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>

            <div class="panel-card">
                <div style="display:flex;justify-content:space-between;align-items:center;">
                    <h3>Recommended Tour Packages</h3>
                    <a href="<%= request.getContextPath() %>/BrowseTours/BrowseToursForm.jsp" class="btn btn-primary btn-sm">Explore All Tours</a>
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
                            <div class="tour-img-box"><%= p.getCategory() %></div>
                            <div class="tour-body">
                                <h4><%= p.getTourName() %></h4>
                                <p style="font-size:12px;color:#6b7280;margin:4px 0 8px;"><%= p.getDestination() %></p>
                                <p style="font-size:13px;"><%= p.getDescription() %></p>
                            </div>
                        </div>
                        <div class="tour-footer">
                            <div><span style="font-size:11px;color:#6b7280;">FROM</span><br><strong>RM<%= p.getPrice() %>/pax</strong></div>
                            <a href="<%= request.getContextPath() %>/BrowseTours/BrowseToursForm.jsp" class="btn btn-primary btn-sm">Book Now</a>
                        </div>
                    </div>
                <%
                        }
                    } else {
                %>
                    <div class="tour-card">
                        <div>
                            <div class="tour-img-box">Beach &amp; Island</div>
                            <div class="tour-body">
                                <h4>Port Dickson Beach Escape</h4>
                                <p style="font-size:12px;color:#6b7280;margin:4px 0 8px;">Port Dickson, Negeri Sembilan</p>
                                <p style="font-size:13px;">Relax by the beach, enjoy swimming and seaside activities, and savour fresh seafood.</p>
                            </div>
                        </div>
                        <div class="tour-footer">
                            <div><span style="font-size:11px;color:#6b7280;">FROM</span><br><strong>RM320.00/pax</strong></div>
                            <a href="<%= request.getContextPath() %>/BrowseTours/BrowseToursForm.jsp" class="btn btn-primary btn-sm">Book Now</a>
                        </div>
                    </div>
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