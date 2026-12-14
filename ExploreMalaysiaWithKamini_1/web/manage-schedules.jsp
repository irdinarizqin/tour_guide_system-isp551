<%-- 
    Document   : manage-schedules
    Created on : Dec 3, 2026, 3:29:56 PM
    Author     : irdin
--%>

<%@page import="model.Schedule"%>
<%@page import="model.TourPackage"%>
<%@page import="java.util.List"%>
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
        function openEditSched(id, pkgName, dateStr) {
            document.getElementById('editSchedId').value = id;
            document.getElementById('editPkgName').value = pkgName;
            document.getElementById('editTourDate').value = dateStr;
            showFormBox('editSchedBox');
        }
        function openCancelSched(id, label) {
            document.getElementById('cancelSchedId').value = id;
            document.getElementById('cancelSchedLabel').innerText = label;
            showFormBox('cancelSchedBox');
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
                <li><a href="<%= request.getContextPath() %>/admin-dashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-packages">Packages</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-schedules" class="active">Schedules</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-bookings">Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-payments">Payments</a></li>
                <li><a href="<%= request.getContextPath() %>/reports">Reports</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <div class="sidebar-user-info">
                <strong>Kamini</strong><br>
                <span>kamini@gmail.com</span>
            </div>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>Manage Schedule</h1>
            <p>Filter by package</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= request.getAttribute("statusMsg") %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <div style="display:flex;justify-content:space-between;margin-bottom:16px;">
                <select id="pkgFilter" class="form-control" style="max-width:320px;" onchange="filterSchedules()">
                    <option value="">All Packages</option>
                    <option>Port Dickson Beach Escape</option>
                    <option>Kuala Lumpur City Highlights</option>
                </select>
                <button type="button" class="btn btn-primary" onclick="showFormBox('addSchedBox')">+ Add Schedule</button>
            </div>

            <div id="addSchedBox" class="panel-card" style="display:none;">
                <h3>Add New Schedule</h3>
                <form action="<%= request.getContextPath() %>/manage-schedules" method="post">
                    <input type="hidden" name="action" value="add">
                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:10px;">
                        <div class="form-group">
                            <label>Tour Package</label>
                            <select name="packageId" class="form-control" required>
                            <%
                                List<TourPackage> pkgs = (List<TourPackage>) request.getAttribute("packages");
                                if (pkgs != null && !pkgs.isEmpty()) {
                                    for (TourPackage p : pkgs) {
                            %>
                                <option value="<%= p.getPackageId() %>"><%= p.getTourName() %></option>
                            <%
                                    }
                                } else {
                            %>
                                <option value="PKG001">Port Dickson Beach Escape</option>
                                <option value="PKG002">Kuala Lumpur City Highlights</option>
                            <%
                                }
                            %>
                            </select>
                        </div>
                        <div class="form-group"><label>Tour Date</label><input type="date" name="tourDate" class="form-control" required></div>
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">save schedule</button>
                    <button type="button" class="btn btn-danger btn-sm" onclick="showFormBox(null)">cancel</button>
                </form>
            </div>

            <div id="editSchedBox" class="panel-card" style="display:none;">
                <h3>Edit Schedule</h3>
                <form action="<%= request.getContextPath() %>/manage-schedules" method="post">
                    <input type="hidden" name="action" value="edit">
                    <input type="hidden" name="scheduleId" id="editSchedId">
                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:10px;">
                        <div class="form-group"><label>Tour Package</label><input type="text" id="editPkgName" class="form-control" readonly></div>
                        <div class="form-group"><label>Tour Date</label><input type="date" name="tourDate" id="editTourDate" class="form-control" required></div>
                    </div>
                    <button type="submit" class="btn btn-primary btn-sm">update schedule</button>
                    <button type="button" class="btn btn-danger btn-sm" onclick="showFormBox(null)">cancel</button>
                </form>
            </div>

            <div id="cancelSchedBox" class="panel-card" style="display:none;border:1px solid #fca5a5;">
                <h3>Cancel Schedule</h3>
                <p id="cancelSchedLabel" style="font-size:13px;color:#6b7280;"></p>
                <form action="<%= request.getContextPath() %>/manage-schedules" method="post">
                    <input type="hidden" name="action" value="cancel">
                    <input type="hidden" name="scheduleId" id="cancelSchedId">
                    <div class="form-group">
                        <label>Reason</label>
                        <select name="reason" class="form-control"><option>Weather or safety concerns</option><option>Guide unavailable</option></select>
                    </div>
                    <div class="form-group"><label>Message to the customers (optional)</label><input type="text" name="note" class="form-control"></div>
                    <button type="submit" class="btn btn-danger btn-sm">Yes, cancel this tour date</button>
                    <button type="button" class="btn btn-secondary btn-sm" onclick="showFormBox(null)">back</button>
                </form>
            </div>

            <div class="panel-card">
                <table>
                    <thead><tr><th>Package</th><th>Date</th><th>Booked</th><th>Status</th><th>Action</th></tr></thead>
                    <tbody>
                    <%
                        List<Schedule> scheds = (List<Schedule>) request.getAttribute("schedules");
                        if (scheds != null && !scheds.isEmpty()) {
                            for (Schedule s : scheds) {
                                String pkgTitle = s.getPackageName() != null ? s.getPackageName() : s.getPackageId();
                    %>
                        <tr class="sched-row" data-pkg="<%= pkgTitle %>">
                            <td><%= pkgTitle %></td>
                            <td><%= s.getTourDate() %></td>
                            <td><%= s.getBookedCount() %></td>
                            <td><span class="badge badge-active"><%= s.getStatus() %></span></td>
                            <td>
                                <button type="button" class="btn btn-primary btn-sm" onclick="openEditSched('<%= s.getScheduleId() %>','<%= pkgTitle.replace("'", "\'") %>','<%= s.getTourDate() %>')">Edit</button>
                                <button type="button" class="btn btn-sm" style="background:#fed7aa;color:#9a3412;" onclick="openCancelSched('<%= s.getScheduleId() %>','<%= pkgTitle.replace("'", "\'") %> - <%= s.getTourDate() %>')">cancel</button>
                            </td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr class="sched-row" data-pkg="Port Dickson Beach Escape">
                            <td>Port Dickson Beach Escape</td><td>16 July 2026</td><td>0</td>
                            <td><span class="badge badge-active">Active</span></td>
                            <td><button type="button" class="btn btn-primary btn-sm" onclick="openEditSched('SCH001','Port Dickson Beach Escape','2026-07-16')">Edit</button></td>
                        </tr>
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
