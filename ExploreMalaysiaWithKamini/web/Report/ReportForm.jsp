<%-- 
    Document   : ReportForm
    Created on : Dec 3, 2026, 3:35:03 PM
    Author     : irdin
--%>

<%@page import="model.Booking"%>
<%@page import="model.Refund"%>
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
            <p>Booking summary, revenue, refunds, and customer feedback</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-number">RM<%= request.getAttribute("grossRevenue") != null ? request.getAttribute("grossRevenue") : "0.00" %></div>
                    <div class="stat-label">Approved Payments</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number">RM<%= request.getAttribute("totalRefunds") != null ? request.getAttribute("totalRefunds") : "0.00" %></div>
                    <div class="stat-label">Refunds Recorded</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number"><%= request.getAttribute("avgRating") != null ? request.getAttribute("avgRating") : "4.0" %> / 5</div>
                    <div class="stat-label">Average Rating</div>
                </div>
                <div class="stat-card">
                    <div style="font-size:13px;font-weight:700;margin-bottom:8px;">Print / Save</div>
                    <button type="button" class="btn btn-primary btn-sm btn-block" onclick="window.print()">Print Report</button>
                </div>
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
                            <td><%= b.getBookingId() %></td>
                            <td><%= b.getCustomerName() != null ? b.getCustomerName() : b.getCustomerId() %></td>
                            <td><%= b.getPackageName() != null ? b.getPackageName() : b.getScheduleId() %></td>
                            <td><%= b.getTourDate() != null ? b.getTourDate() : b.getBookingDate() %></td>
                            <td>RM<%= b.getTotalPrice() %></td>
                            <td><span class="badge badge-confirmed"><%= b.getStatus() %></span></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td>BK00001</td><td>Sarah Lee</td><td>Port Dickson Beach Escape</td><td>2026-07-21</td><td>RM640.00</td><td><span class="badge badge-confirmed">CONFIRMED</span></td></tr>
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
                    %>
                        <tr>
                            <td><%= r.getRefundId() %></td>
                            <td><%= r.getBookingId() %></td>
                            <td>RM<%= r.getAmount() %></td>
                            <td><%= r.getBankName() %> - <%= r.getAccountNumber() %></td>
                            <td><span class="badge badge-pending"><%= r.getStatus() %></span></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="5">No refund records yet.</td></tr>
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
                            <td><%= f.getFeedbackId() %></td>
                            <td><%= f.getPackageName() %></td>
                            <td><%= f.getRating() %> / 5</td>
                            <td><%= f.getComments() %></td>
                            <td><%= f.getSubmittedDate() %></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td>FBK001</td><td>Port Dickson Beach Escape</td><td>4 / 5</td><td>Amazing experience with Kamini! Friendly, patient, and well organized.</td><td>2026-07-12</td></tr>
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