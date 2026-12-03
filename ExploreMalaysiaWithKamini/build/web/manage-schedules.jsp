<%-- 
    Document   : manage-schedules
    Created on : Dec 3, 2026, 3:29:56 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Schedule - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="style.css">
    <script>
        function showFormBox(boxId) {
            document.getElementById('addSchedBox').style.display = 'none';
            document.getElementById('editSchedBox').style.display = 'none';
            document.getElementById('cancelSchedBox').style.display = 'none';
            if (boxId) document.getElementById(boxId).style.display = 'block';
        }
        function filterSchedules() {
            const val = document.getElementById('pkgFilter').value;
            document.querySelectorAll('.sched-row').forEach(row => {
                row.style.display = (!val || row.dataset.pkg === val) ? '' : 'none';
            });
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
                <li><a href="manage-schedules.jsp" class="active">Schedules</a></li>
                <li><a href="manage-bookings.jsp">Bookings</a></li>
                <li><a href="manage-payments.jsp">Payments</a></li>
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
            <h1>Manage Schedule</h1>
            <p>Filter by package</p>
        </header>

        <div class="content-area">
            <div style="display:flex;justify-content:space-between;margin-bottom:16px;">
                <select id="pkgFilter" class="form-control" style="max-width:320px;" onchange="filterSchedules()">
                    <option value="">All Packages</option>
                    <option>Kuala Lumpur City Highlights</option>
                    <option>Port Dickson Beach Escape</option>
                    <option>Malacca Heritage Day Trip</option>
                    <option>Batu Cave and Cultural Tour</option>
                    <option>FRIM Rain Forest Adventure</option>
                    <option>Traditional Food Experience</option>
                    <option>Aquaria KLCC and Petrosains Discovery Tour</option>
                </select>
                <button class="btn btn-primary" onclick="showFormBox('addSchedBox')">+ Add Schedule</button>
            </div>

            <!-- Add New Schedule -->
            <div id="addSchedBox" class="panel-card" style="display:none;">
                <h3>Add New Schedule</h3>
                <form onsubmit="event.preventDefault(); alert('Schedule saved (UI preview).'); showFormBox(null);">
                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:10px;">
                        <div class="form-group">
                            <label>Tour Package</label>
                            <select class="form-control">
                                <option>Select a package</option>
                                <option>Port Dickson Beach Escape</option>
                                <option>Kuala Lumpur City Highlights</option>
                            </select>
                        </div>
                        <div class="form-group"><label>Tour Date</label><input type="date" class="form-control" required></div>
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">save schedule</button>
                    <button type="button" class="btn btn-danger btn-sm" onclick="showFormBox(null)">cancel</button>
                </form>
            </div>

            <!-- Edit Schedule -->
            <div id="editSchedBox" class="panel-card" style="display:none;">
                <h3>Edit Schedule</h3>
                <form onsubmit="event.preventDefault(); alert('Schedule updated. (UI preview)'); showFormBox(null);">
                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:10px;">
                        <div class="form-group"><label>Tour Package</label><input type="text" class="form-control" value="Port Dickson Beach Escape" readonly></div>
                        <div class="form-group"><label>Tour Date</label><input type="date" class="form-control" value="2026-07-21" required></div>
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">update schedule</button>
                    <button type="button" class="btn btn-danger btn-sm" onclick="showFormBox(null)">cancel</button>
                </form>
            </div>

            <!-- Cancel Schedule -->
            <div id="cancelSchedBox" class="panel-card" style="display:none;border:1px solid #fca5a5;">
                <h3>Cancel Schedule</h3>
                <p style="font-size:13px;color:#6b7280;">Port Dickson Beach Escape - 21 July 2026</p>
                <div class="alert-banner alert-yellow" style="margin-top:10px;">0 bookings are affected</div>
                <form onsubmit="event.preventDefault(); alert('Schedule cancelled (UI preview).'); showFormBox(null);">
                    <div class="form-group">
                        <label>Reason</label>
                        <select class="form-control"><option>Select a reason</option><option>Weather or safety concerns</option><option>Guide unavailable</option></select>
                    </div>
                    <div class="form-group"><label>Message to the customers (optional)</label><input type="text" class="form-control"></div>
                    <button type="submit" class="btn btn-danger btn-sm">Yes, cancel this tour date</button>
                    <button type="button" class="btn btn-secondary btn-sm" onclick="showFormBox(null)">back</button>
                </form>
            </div>

            <div class="panel-card">
                <table>
                    <thead><tr><th>Package</th><th>Date</th><th>Booked</th><th>Status</th><th>Action</th></tr></thead>
                    <tbody>
                        <tr class="sched-row" data-pkg="Port Dickson Beach Escape">
                            <td>Port Dickson Beach Escape</td><td>16 July 2026</td><td>0</td>
                            <td><span class="badge badge-active">Active</span></td>
                            <td>
                                <button class="btn btn-primary btn-sm" onclick="showFormBox('editSchedBox')">Edit</button>
                                <button class="btn btn-sm" style="background:#fed7aa;color:#9a3412;" onclick="showFormBox('cancelSchedBox')">cancel</button>
                            </td>
                        </tr>
                        <tr class="sched-row" data-pkg="Port Dickson Beach Escape">
                            <td>Port Dickson Beach Escape</td><td>21 July 2026</td><td>0</td>
                            <td><span class="badge badge-active">Active</span></td>
                            <td>
                                <button class="btn btn-primary btn-sm" onclick="showFormBox('editSchedBox')">Edit</button>
                                <button class="btn btn-sm" style="background:#fed7aa;color:#9a3412;" onclick="showFormBox('cancelSchedBox')">cancel</button>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>
</body>
</html>