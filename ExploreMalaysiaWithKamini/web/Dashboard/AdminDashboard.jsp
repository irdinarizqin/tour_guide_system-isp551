<%-- 
    Document   : AdminDashboard
    Created on : Dec 3, 2026, 3:22:20 PM
    Author     : irdin
--%>

<%@page import="model.Booking"%>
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
    <title>Admin Dashboard - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand"> Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/AdminDashboard" class="active">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/TourPackageForm">Packages</a></li>
                <li><a href="<%= request.getContextPath() %>/ScheduleForm">Schedules</a></li>
                <li><a href="<%= request.getContextPath() %>/ABookingForm">Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/PaymentForm">Payments</a></li>
                <li><a href="<%= request.getContextPath() %>/ReportForm">Reports</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <a href="<%= request.getContextPath() %>/ProfileForm"
               class="nav-link"
               style="display:block;padding:10px 12px;margin-bottom:8px;border-radius:8px;text-decoration:none;font-weight:600;">
                <div>Profile</div>
                <small style="display:block;font-weight:400;opacity:0.8;">
                    <%= session.getAttribute("userName") != null ? escHtml(session.getAttribute("userName").toString()) : "Kamini" %>
                    (<%= session.getAttribute("userEmail") != null ? escHtml(session.getAttribute("userEmail").toString()) : "kamini@gmail.com" %>)
                </small>
            </a>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>Admin Dashboard</h1>
        </header>

        <div class="content-area">
            <%
                int hour = java.time.LocalTime.now().getHour();
                String greeting = hour < 12 ? "Good morning" : (hour < 18 ? "Good afternoon" : "Good evening");
                Object adminName = session.getAttribute("userName") != null ? session.getAttribute("userName") : "Kamini";
            %>
            <div class="welcome-banner">
                <h2><%= greeting %>, <%= h(adminName) %>!</h2>
                <p>Here's what needs your attention today.</p>
            </div>

            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <%
                int receiptsToCheck = request.getAttribute("receiptsToCheck") != null ? (Integer) request.getAttribute("receiptsToCheck") : 0;
                int awaitingPayment = request.getAttribute("awaitingPayment") != null ? (Integer) request.getAttribute("awaitingPayment") : 0;
                int refundsToTransfer = request.getAttribute("refundsToTransfer") != null ? (Integer) request.getAttribute("refundsToTransfer") : 0;
            %>
            <% if (receiptsToCheck > 0) { %>
                <div class="alert-banner alert-red">
                    <span><strong>Action required:</strong> <%= receiptsToCheck %> payment receipt(s) waiting for your check.</span>
                    <a href="<%= request.getContextPath() %>/PaymentForm" style="font-weight: 600;">Check receipts</a>
                </div>
            <% } %>
            <% if (refundsToTransfer > 0) { %>
                <div class="alert-banner alert-yellow">
                    <span><strong>Refunds to transfer:</strong> <%= refundsToTransfer %> refund(s) have bank details and are ready to pay out.</span>
                    <a href="<%= request.getContextPath() %>/RefundForm" style="font-weight: 600;">View refunds</a>
                </div>
            <% } %>
            <% Integer needBank = (Integer) request.getAttribute("refundsNeedBank");
               if (needBank != null && needBank > 0) { %>
                <div class="alert-banner alert-yellow">
                    <span><strong>Waiting for customers:</strong> <%= needBank %> refund(s) still need bank details.</span>
                    <a href="<%= request.getContextPath() %>/RefundForm" style="font-weight: 600;">View refunds</a>
                </div>
            <% } %>
            <% if (awaitingPayment > 0) { %>
                <div class="alert-banner alert-yellow">
                    <span><strong>Awaiting customer payment:</strong> <%= awaitingPayment %> booking(s) have no receipt uploaded yet.</span>
                    <a href="<%= request.getContextPath() %>/ABookingForm" style="font-weight: 600;">View bookings</a>
                </div>
            <% } %>

            <div class="stats-grid">
                <div class="stat-card"><div class="stat-number">RM<%= money((java.math.BigDecimal) request.getAttribute("netRevenue")) %></div><div class="stat-label">Net Revenue</div></div>
                <div class="stat-card"><div class="stat-number"><%= request.getAttribute("totalCustomers") != null ? request.getAttribute("totalCustomers") : 0 %></div><div class="stat-label">Total Customers</div></div>
                <div class="stat-card"><div class="stat-number"><%= request.getAttribute("activePackages") != null ? request.getAttribute("activePackages") : 0 %></div><div class="stat-label">Active Packages</div></div>
                <div class="stat-card"><div class="stat-number"><%= request.getAttribute("totalBookings") != null ? request.getAttribute("totalBookings") : 0 %></div><div class="stat-label">Total Bookings</div></div>
                <div class="stat-card"><div class="stat-number"><%= request.getAttribute("avgRating") != null ? request.getAttribute("avgRating") : "-" %> / 5</div><div class="stat-label">Average Feedback Rating</div></div>
            </div>

            <div class="panel-card">
                <div class="panel-head">
                    <h3>Recent Bookings</h3>
                    <a href="<%= request.getContextPath() %>/ABookingForm" class="btn btn-secondary btn-sm">View all</a>
                </div>
                <table>
                    <thead>
                        <tr><th>Booking Ref</th><th>Customer</th><th>Package</th><th>Tour Date</th><th>Status</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
                        if (bookings != null && !bookings.isEmpty()) {
                            int limit = Math.min(bookings.size(), 5);
                            for (int i = 0; i < limit; i++) {
                                Booking b = bookings.get(i);
                    %>
                        <tr>
                            <td><%= h(b.getBookingId()) %></td>
                            <td><%= h(b.getCustomerName()) %></td>
                            <td><%= h(b.getPackageName()) %></td>
                            <td><%= h(b.getTourDate()) %></td>
                            <td><span class="badge <%= badge(b.getStatus()) %>"><%= label(b.getStatus()) %></span></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="5" class="empty-cell">No bookings yet.</td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>
</body>
</html>
