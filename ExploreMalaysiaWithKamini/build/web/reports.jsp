<%-- 
    Document   : reports
    Created on : Dec 3, 2026, 3:35:03 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Reports - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="style.css">
    <script>
        function exportSampleCsv() {
            const csv = "Booking Ref,Customer,Tour Package,Tour Date,Pax,Total\nBK-00001,Emma,Port Dickson Beach Escape,2026-7-21,5,1600.00\nBK-00002,Emily,Kuala Lumpur City Highlights,2026-7-28,4,1400.00";
            const blob = new Blob([csv], { type: 'text/csv' });
            const a = document.createElement('a');
            a.href = URL.createObjectURL(blob);
            a.download = 'explore-malaysia-report.csv';
            a.click();
        }
    </script>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="admin-dashboard.jsp">Dashboard</a></li>
                <li><a href="manage-packages.jsp">Packages</a></li>
                <li><a href="manage-schedules.jsp">Schedules</a></li>
                <li><a href="manage-bookings.jsp">Bookings</a></li>
                <li><a href="manage-payments.jsp">Payments</a></li>
                <li><a href="reports.jsp" class="active">Reports</a></li>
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
        <header class="topbar"><h1>Reports</h1></header>
        <div class="content-area">
            <div class="panel-card no-print" style="display:grid;grid-template-columns:1fr 1fr auto;gap:12px;align-items:end;">
                <div class="form-group" style="margin:0;">
                    <label>Report Type</label>
                    <select class="form-control"><option>All Reports</option><option>Bookings Summary</option><option>Financial Summary</option></select>
                </div>
                <div class="form-group" style="margin:0;">
                    <label>Date Range</label>
                    <select class="form-control"><option>Yearly</option><option>Monthly</option><option>Weekly</option></select>
                </div>
                <button class="btn btn-primary" onclick="alert('Report filtered (UI preview).')">Generate Report</button>
            </div>

            <div class="panel-card">
                <h3>All Reports Summary</h3>
                <div class="stats-grid" style="grid-template-columns:repeat(3,1fr);margin-top:14px;">
                    <div class="stat-card" style="background:#f9fafb;"><div class="stat-label">TOTAL BOOKINGS</div><div class="stat-number">2</div></div>
                    <div class="stat-card" style="background:#f9fafb;"><div class="stat-label">CANCELLATIONS</div><div class="stat-number">1</div></div>
                    <div class="stat-card" style="background:#f9fafb;"><div class="stat-label">GROSS PAYMENTS</div><div class="stat-number">RM 3,000.00</div></div>
                    <div class="stat-card" style="background:#f9fafb;"><div class="stat-label">REFUNDS PAID</div><div class="stat-number" style="color:#dc2626;">-RM 1,400.00</div></div>
                    <div class="stat-card" style="background:#f9fafb;"><div class="stat-label">NET REVENUE</div><div class="stat-number" style="color:#1e5641;">RM 1,600.00</div></div>
                </div>

                <table>
                    <thead><tr><th>Booking Ref</th><th>Customer</th><th>Tour Package</th><th>Tour Date</th><th>Pax</th><th>Total</th></tr></thead>
                    <tbody>
                        <tr><td><strong style="color:#1e5641;">BK-00001</strong></td><td>Emma</td><td>Port Dickson Beach Escape</td><td>2026-7-21</td><td>5</td><td><strong style="color:#1e5641;">RM 1,600.00</strong></td></tr>
                        <tr><td><strong style="color:#dc2626;">BK-00002</strong></td><td>Emily</td><td>Kuala Lumpur City Highlights</td><td>2026-7-28</td><td>4</td><td><strong style="color:#dc2626;">RM 1,400.00</strong></td></tr>
                    </tbody>
                </table>

                <div class="no-print" style="margin-top:18px;display:flex;gap:10px;">
                    <button class="btn btn-primary" onclick="window.print()">Print Report</button>
                    <button class="btn btn-secondary" onclick="exportSampleCsv()">Export CSV</button>
                </div>
            </div>
        </div>
    </main>
</div>
</body>
</html>
