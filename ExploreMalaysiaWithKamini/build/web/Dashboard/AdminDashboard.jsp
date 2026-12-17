<%-- 
    Document   : AdminDashboard
    Created on : Dec 3, 2026, 3:22:20 PM
    Author     : irdin
--%>

<%@page import="model.Booking"%>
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
    <title>Admin Dashboard - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/Dashboard/AdminDashboard.jsp" class="active">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/Packages/TourPackageForm.jsp">Packages</a></li>
                <li><a href="<%= request.getContextPath() %>/Schedule/ScheduleForm.jsp">Schedules</a></li>
                <li><a href="<%= request.getContextPath() %>/Bookings/ABookingForm.jsp">Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/Payment/PaymentForm.jsp">Payments <span>1</span></a></li>
                <li><a href="<%= request.getContextPath() %>/Report/ReportForm.jsp">Reports</a></li>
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
            <div class="welcome-banner">
                <h2>Good Morning, <%= session.getAttribute("userName") != null ? session.getAttribute("userName") : "Kamini" %>!</h2>
                <p>Here is a live overview of the system.</p>
            </div>

            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <div class="alert-banner alert-red">
                <span><strong>Action Required:</strong> 1 payment receipt waiting for your verification</span>
                <a href="<%= request.getContextPath() %>/Payment/PaymentForm.jsp" style="color: #721c24; font-weight: 700;">Verify Payments -></a>
            </div>

            <div class="alert-banner alert-yellow">
                <span><strong>Awaiting Customer Payment:</strong> 2 bookings are pending payment receipt submission.</span>
                <a href="<%= request.getContextPath() %>/Payment/PaymentForm.jsp" style="color: #856404; font-weight: 700;">View in Manage Payments -></a>
            </div>

            <div class="stats-grid">
                <div class="stat-card"><div class="stat-number"><%= request.getAttribute("totalCustomers") != null ? request.getAttribute("totalCustomers") : 2 %></div><div class="stat-label">Total Customers</div></div>
                <div class="stat-card"><div class="stat-number"><%= request.getAttribute("activePackages") != null ? request.getAttribute("activePackages") : 5 %></div><div class="stat-label">Active Packages</div></div>
                <div class="stat-card"><div class="stat-number"><%= request.getAttribute("totalBookings") != null ? request.getAttribute("totalBookings") : 5 %></div><div class="stat-label">Total Bookings</div></div>
                <div class="stat-card"><div class="stat-number">4.0 / 5</div><div class="stat-label">Avg Feedback Rating</div></div>
            </div>

            <div class="panel-card">
                <h3>Recent Bookings</h3>
                <table>
                    <thead>
                        <tr><th>Customer</th><th>Package</th><th>Tour Date</th><th>Status</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
                        if (bookings != null && !bookings.isEmpty()) {
                            for (Booking b : bookings) {
                    %>
                        <tr>
                            <td><%= b.getCustomerName() != null ? b.getCustomerName() : b.getCustomerId() %></td>
                            <td><%= b.getPackageName() != null ? b.getPackageName() : b.getScheduleId() %></td>
                            <td><%= b.getTourDate() != null ? b.getTourDate() : b.getBookingDate() %></td>
                            <td><span class="badge badge-confirmed"><%= b.getStatus() %></span></td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td>Sarah Lee</td><td>Port Dickson Beach Escape</td><td>20 July 2026</td><td><span class="badge badge-pending">Pending</span></td></tr>
                        <tr><td>Irdina</td><td>Malacca Heritage Day Trip</td><td>13 Aug 2026</td><td><span class="badge badge-pending">Pending</span></td></tr>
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