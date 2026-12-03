<%-- 
    Document   : admin-dashboard
    Created on : Dec 3, 2026, 3:22:20 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Admin Dashboard - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="admin-dashboard.jsp" class="active">Dashboard</a></li>
                <li><a href="manage-packages.jsp">Packages</a></li>
                <li><a href="manage-schedules.jsp">Schedules</a></li>
                <li><a href="manage-bookings.jsp">Bookings</a></li>
                <li><a href="manage-payments.jsp">Payments <span>1</span></a></li>
                <li><a href="reports.jsp">Reports</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <div class="sidebar-user-info">
                <strong>Kamini</strong><br>
                <span>kamini@gmail.com</span>
            </div>
            <a href="login.jsp" type="button" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>Admin Dashboard</h1>
        </header>

        <div class="content-area">
            <div class="welcome-banner">
                <h2>Good Morning, Kamini!</h2>
                <p>Here is a live overview of the system.</p>
            </div>

            <div class="alert-banner alert-red">
                <span><strong>Action Required:</strong> 1 payment receipt waiting for your verification</span>
                <a href="manage-payments.jsp" style="color: #721c24; font-weight: 700;">Verify Payments -></a>
            </div>

            <div class="alert-banner alert-yellow">
                <span><strong>Awaiting Customer Payment:</strong> 2 bookings are pending but the customer has not submitted a payment receipt yet.</span>
                <a href="manage-payments.jsp" style="color: #856404; font-weight: 700;">View in Manage Payments -></a>
            </div>

            <div class="stats-grid">
                <div class="stat-card"><div class="stat-number">2</div><div class="stat-label">Total Customers</div></div>
                <div class="stat-card"><div class="stat-number">5</div><div class="stat-label">Active Packages</div></div>
                <div class="stat-card"><div class="stat-number">5</div><div class="stat-label">Total Bookings</div></div>
                <div class="stat-card"><div class="stat-number">1</div><div class="stat-label">Receipts to verify (+2 awaiting)</div></div>
                <div class="stat-card"><div class="stat-number">2</div><div class="stat-label">Pending Bookings</div></div>
                <div class="stat-card"><div class="stat-number">0</div><div class="stat-label">Confirmed Bookings</div></div>
                <div class="stat-card"><div class="stat-number">1</div><div class="stat-label">Completed Tours</div></div>
                <div class="stat-card"><div class="stat-number">4.0 / 5</div><div class="stat-label">Avg Feedback Rating</div></div>
            </div>

            <div class="panel-card">
                <h3>Recent Bookings</h3>
                <table>
                    <thead>
                        <tr><th>Customer</th><th>Package</th><th>Tour Date</th><th>Status</th></tr>
                    </thead>
                    <tbody>
                        <tr><td>Sarah Lee</td><td>Port Dickson Beach Escape</td><td>20 July 2026</td><td><span class="badge badge-pending">Pending</span></td></tr>
                        <tr><td>Irdina</td><td>Malacca Heritage Day Trip</td><td>13 Aug 2026</td><td><span class="badge badge-pending">Pending</span></td></tr>
                        <tr><td>Sarah Lee</td><td>Batu Caves & Cultural Tour</td><td>14 Aug 2026</td><td><span class="badge badge-confirmed">Completed</span></td></tr>
                        <tr><td>Sarah Lee</td><td>Port Dickson Beach Escape</td><td>20 Oct 2026</td><td><span class="badge badge-cancelled">Cancelled</span></td></tr>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>
</body>
</html>