<%-- 
    Document   : manage-packages
    Created on : Dec 3, 2026, 3:28:40 PM
    Author     : irdin
--%>

<%@page import="model.TourPackage"%>
<%@page import="java.util.List"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en"> 
<head>
    <meta charset="UTF-8">
    <title>Manage Packages - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        function openDetails(name, dest, price, dur, cat, desc, itin) {
            document.getElementById('detName').innerText = name;
            document.getElementById('detDest').innerText = dest;
            document.getElementById('detPrice').innerText = price;
            document.getElementById('detDur').innerText = dur;
            document.getElementById('detCat').innerText = cat;
            document.getElementById('detDesc').innerText = desc;
            document.getElementById('detItin').innerText = itin;
            toggleModal('detailsModal', true);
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
                <li><a href="<%= request.getContextPath() %>/manage-packages" class="active">Packages</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-schedules">Schedules</a></li>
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
        <header class="topbar"><h1>Manage Packages</h1></header>
        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= request.getAttribute("statusMsg") %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <div style="display: flex; justify-content: space-between; margin-bottom: 16px;">
                <form action="<%= request.getContextPath() %>/manage-packages" method="get" style="display:flex;gap:8px;">
                    <input type="text" name="search" class="form-control" style="width: 300px;" placeholder="Search by package name or destination...">
                    <button type="submit" class="btn btn-secondary">Search</button>
                </form>
                <button type="button" class="btn btn-primary" onclick="toggleModal('addModal', true)">+ Add New Package</button>
            </div>

            <div class="panel-card">
                <table>
                    <thead>
                        <tr><th>Image</th><th>Package</th><th>Price</th><th>Duration</th><th>Category</th><th>Status</th><th>Actions</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<TourPackage> pkgs = (List<TourPackage>) request.getAttribute("packages");
                        if (pkgs != null && !pkgs.isEmpty()) {
                            for (TourPackage p : pkgs) {
                    %>
                        <tr>
                            <td><div class="tour-img-box" style="width:60px;height:45px;">IMG</div></td>
                            <td><strong><%= p.getTourName() %></strong></td>
                            <td><%= p.getPrice() %></td>
                            <td><%= p.getDuration() %></td>
                            <td><span class="badge badge-active"><%= p.getCategory() %></span></td>
                            <td><span class="badge badge-active"><%= p.getStatus() %></span></td>
                            <td>
                                <button type="button" class="btn btn-sm btn-info" onclick="openDetails('<%= p.getTourName().replace("'", "\'") %>','<%= p.getDestination().replace("'", "\'") %>','<%= p.getPrice() %>','<%= p.getDuration() %>','<%= p.getCategory().replace("'", "\'") %>','<%= p.getDescription().replace("'", "\'") %>','<%= p.getItinerary().replace(" ", "\n").replace("'", "\'") %>')">View</button>
                                <form action="<%= request.getContextPath() %>/manage-packages" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="packageId" value="<%= p.getPackageId() %>">
                                    <button type="submit" class="btn btn-sm btn-danger">Delete</button>
                                </form>
                            </td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr>
                            <td><div class="tour-img-box" style="width:60px;height:45px;">IMG</div></td>
                            <td><strong>Port Dickson Beach Escape</strong></td>
                            <td>320.00</td>
                            <td>1 Day</td>
                            <td><span class="badge badge-active">Beach &amp; Island</span></td>
                            <td><span class="badge badge-active">Active</span></td>
                            <td><button type="button" class="btn btn-sm btn-info" onclick="openDetails('Port Dickson Beach Escape','Port Dickson, Negeri Sembilan','320.00','1 Day','Beach & Island','Relax by the beach.','8:00 AM - Pickup')">View</button></td>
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

<div id="addModal" class="modal-overlay">
    <div class="modal-box">
        <h3 style="margin-bottom: 14px;">Add New Tour Package</h3>
        <form action="<%= request.getContextPath() %>/manage-packages" method="post">
            <input type="hidden" name="action" value="create">
            <div class="form-group"><label>Package Name*</label><input type="text" name="tourName" class="form-control" required></div>
            <div class="form-group"><label>Destination*</label><input type="text" name="destination" class="form-control" required></div>
            <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px;">
                <div class="form-group"><label>Price (RM)*</label><input type="number" step="0.01" name="price" class="form-control" required></div>
                <div class="form-group"><label>Duration*</label><input type="text" name="duration" class="form-control" placeholder="e.g. 3 Days 2 Nights" required></div>
                <div class="form-group"><label>Status*</label><select name="status" class="form-control"><option value="ACTIVE">Active</option><option value="INACTIVE">Inactive</option></select></div>
            </div>
            <div class="form-group"><label>Category*</label><select name="category" class="form-control"><option>Nature &amp; Adventure</option><option>Beach &amp; Island</option><option>City &amp; Sightseeing</option><option>Cultural &amp; Heritage</option></select></div>
            <div class="form-group"><label>Description*</label><textarea name="description" class="form-control" rows="2" required></textarea></div>
            <div class="form-group"><label>Itinerary*</label><textarea name="itinerary" class="form-control" rows="3" required></textarea></div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('addModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Create Package</button>
            </div>
        </form>
    </div>
</div>

<div id="detailsModal" class="modal-overlay">
    <div class="modal-box">
        <h3 style="margin-bottom: 12px;">Package Details</h3>
        <p><strong>Package Name:</strong> <span id="detName"></span></p>
        <p><strong>Destination:</strong> <span id="detDest"></span></p>
        <p><strong>Price:</strong> RM <span id="detPrice"></span> | <strong>Duration:</strong> <span id="detDur"></span></p>
        <p><strong>Category:</strong> <span id="detCat"></span></p>
        <p style="margin-top:10px;"><strong>Description</strong></p>
        <div class="panel-card" style="padding:10px;background:#f9fafb;" id="detDesc"></div>
        <p><strong>Itinerary</strong></p>
        <div class="panel-card" style="padding:10px;background:#f9fafb;white-space:pre-line;" id="detItin"></div>
        <div style="text-align:right;"><button type="button" class="btn btn-secondary" onclick="toggleModal('detailsModal', false)">Close</button></div>
    </div>
</div>
</body>
</html>
