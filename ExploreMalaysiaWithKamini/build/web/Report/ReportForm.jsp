<%-- 
    Document   : ReportForm
    Created on : Dec 3, 2026, 3:35:03 PM
    Author     : irdin
--%>

<%@page import="model.Booking"%>
<%@page import="model.Refund"%>
<%@page import="model.Feedback"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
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
    <title>Reports - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/AdminDashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/TourPackageForm">Packages</a></li>
                <li><a href="<%= request.getContextPath() %>/ScheduleForm">Schedules</a></li>
                <li><a href="<%= request.getContextPath() %>/ABookingForm">Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/PaymentForm">Payments</a></li>
                <li><a href="<%= request.getContextPath() %>/ReportForm" class="active">Reports</a></li>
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
            <h1>System Reports</h1>
            <p>Booking summary, revenue, refunds and customer feedback</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <form action="<%= request.getContextPath() %>/ReportForm" method="get" class="filter-bar no-print">
                <label>Booked from <input type="date" name="from" class="form-control" value="<%= h(request.getAttribute("from")) %>"></label>
                <label>to <input type="date" name="to" class="form-control" value="<%= h(request.getAttribute("to")) %>"></label>
                <button type="submit" class="btn btn-secondary">Apply</button>
                <a href="<%= request.getContextPath() %>/ReportForm" class="btn btn-secondary">All dates</a>
            </form>
            <p class="muted">Period: <%= request.getAttribute("from") != null ? h(request.getAttribute("from")) : "start" %> to <%= request.getAttribute("to") != null ? h(request.getAttribute("to")) : "today" %></p>

            <div class="stats-grid">
                <div class="stat-card"><div class="stat-number">RM<%= money((java.math.BigDecimal) request.getAttribute("netRevenue")) %></div><div class="stat-label">Net Revenue</div></div>
                <div class="stat-card"><div class="stat-number">RM<%= money((java.math.BigDecimal) request.getAttribute("refundsOwed")) %></div><div class="stat-label">Refunds Still Owed</div></div>
                <div class="stat-card">
                    <div class="stat-number">RM<%= request.getAttribute("grossRevenue") != null ? money((java.math.BigDecimal) request.getAttribute("grossRevenue")) : "0.00" %></div>
                    <div class="stat-label">Approved Payments</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number">RM<%= request.getAttribute("totalRefunds") != null ? money((java.math.BigDecimal) request.getAttribute("totalRefunds")) : "0.00" %></div>
                    <div class="stat-label">Refunds Transferred</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number"><%= request.getAttribute("avgRating") != null ? request.getAttribute("avgRating") : "-" %> / 5</div>
                    <div class="stat-label">Average Rating</div>
                </div>
                <div class="stat-card no-print">
                    <div class="stat-label" style="margin-bottom:8px;">Print or save as PDF</div>
                    <button type="button" class="btn btn-primary btn-sm btn-block" onclick="window.print()">Print Report</button>
                </div>
            </div>

            <div class="panel-card">
                <h3>Sales by Tour Package</h3>
                <table>
                    <thead><tr><th>Package</th><th>Bookings</th><th>Net Revenue</th></tr></thead>
                    <tbody>
                    <%
                        Map<String, java.math.BigDecimal[]> byPackage = (Map<String, java.math.BigDecimal[]>) request.getAttribute("byPackage");
                        if (byPackage != null && !byPackage.isEmpty()) {
                            for (Map.Entry<String, java.math.BigDecimal[]> e : byPackage.entrySet()) {
                    %>
                        <tr><td><%= h(e.getKey()) %></td><td><%= e.getValue()[0] %></td><td>RM<%= money(e.getValue()[1]) %></td></tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="3" class="empty-cell">No bookings in this period.</td></tr>
                    <%  } %>
                    </tbody>
                </table>
            </div>

            <div class="panel-card">
                <h3>Bookings Report</h3>
                <table>
                    <thead>
                        <tr><th>Booking ID</th><th>Customer</th><th>Package</th><th>Tour Date</th><th>Total</th><th>Status</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
                        if (bookings != null && !bookings.isEmpty()) {
                            for (Booking b : bookings) {
                    %>
                        <tr>
                            <td><%= h(b.getBookingId()) %></td>
                            <td><%= h(b.getCustomerName()) %></td>
                            <td><%= h(b.getPackageName()) %></td>
                            <td><%= h(b.getTourDate()) %></td>
                            <td>RM<%= money(b.getTotalPrice()) %></td>
                            <td><span class="badge <%= badge(b.getStatus()) %>"><%= label(b.getStatus()) %></span></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="6" class="empty-cell">No bookings yet.</td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>

            <div class="panel-card">
                <h3>Refunds Report</h3>
                <table>
                    <thead>
                        <tr><th>Refund ID</th><th>Booking ID</th><th>Amount</th><th>Bank Account</th><th>Status</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<Refund> refunds = (List<Refund>) request.getAttribute("refunds");
                        if (refunds != null && !refunds.isEmpty()) {
                            for (Refund r : refunds) {
                                String st = r.getStatus() != null ? r.getStatus().toUpperCase() : "";
                                String statusText = "APPROVED".equals(st) ? "Transferred" : ("PENDING".equals(st) ? "Ready to transfer" : label(st));
                    %>
                        <tr>
                            <td><%= h(r.getRefundId()) %></td>
                            <td><%= h(r.getBookingId()) %></td>
                            <td>RM<%= money(r.getAmount()) %></td>
                            <td><%= r.getBankName() != null && !r.getBankName().isEmpty() ? h(r.getBankName()) + " - " + h(r.getAccountNumber()) : "-" %></td>
                            <td><span class="badge <%= "APPROVED".equals(st) ? "badge-confirmed" : "badge-pending" %>"><%= statusText %></span></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="5" class="empty-cell">No refund records yet.</td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>

            <div class="panel-card">
                <h3>Customer Feedback Summary</h3>
                <table>
                    <thead>
                        <tr><th>Feedback ID</th><th>Package</th><th>Rating</th><th>Comments</th><th>Date</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<Feedback> feedbacks = (List<Feedback>) request.getAttribute("feedbacks");
                        if (feedbacks != null && !feedbacks.isEmpty()) {
                            for (Feedback f : feedbacks) {
                    %>
                        <tr>
                            <td><%= h(f.getFeedbackId()) %></td>
                            <td><%= h(f.getPackageName()) %></td>
                            <td><%= f.getRating() %> / 5</td>
                            <td><%= h(f.getComments()) %></td>
                            <td><%= h(f.getSubmittedDate()) %></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="5" class="empty-cell">No feedback yet.</td></tr>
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
