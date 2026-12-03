<%-- 
    Document   : manage-packages
    Created on : Dec 3, 2026, 3:28:40 PM
    Author     : irdin
--%>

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
                <li><a href="admin-dashboard.jsp">Dashboard</a></li>
                <li><a href="manage-packages.jsp" class="active">Packages</a></li>
                <li><a href="manage-schedules.jsp">Schedules</a></li>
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
        <header class="topbar"><h1>Manage Packages</h1></header>
        <div class="content-area">
            <div style="display: flex; justify-content: space-between; margin-bottom: 16px;">
                <input type="text" class="form-control" style="max-width: 340px;" placeholder="Search by package name or destination...">
                <button class="btn btn-primary" onclick="toggleModal('addModal', true)">+ Add New Package</button>
            </div>

            <div class="panel-card">
                <table>
                    <thead>
                        <tr><th>Image</th><th>Package</th><th>Price</th><th>Duration</th><th>Category</th><th>Status</th><th>Actions</th></tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td><div class="tour-img-box" style="width:60px;height:45px;">IMG</div></td>
                            <td><strong>Port Dickson Beach Escape</strong></td>
                            <td>320.00</td>
                            <td>1 Day</td>
                            <td><span class="badge badge-active">Beach &amp; Island</span></td>
                            <td><span class="badge badge-active">Active</span></td>
                            <td>
                                <button class="btn btn-sm btn-info" onclick="openDetails('Port Dickson Beach Escape','Port Dickson, Negeri Sembilan','320.00','1 Day','Beach &amp; Island','Relax by the beach, enjoy swimming and seaside activities.','8:00 AM - Hotel Pickup\n9:00 AM - Blue Lagoon Beach\n2:00 PM - Seafood Lunch')">View</button>
                                <button class="btn btn-sm btn-secondary" onclick="toggleModal('editModal', true)">Edit</button>
                                <button class="btn btn-sm btn-danger" onclick="if(confirm('Delete &quot;Port Dickson Beach Escape&quot;? This cannot be undone.')) alert('Deleted (UI preview).')">Delete</button>
                            </td>
                        </tr>
                        <tr>
                            <td><div class="tour-img-box" style="width:60px;height:45px;">IMG</div></td>
                            <td><strong>Kuala Lumpur City Highlights</strong></td>
                            <td>350.00</td>
                            <td>1 Day</td>
                            <td><span class="badge badge-active">City &amp; Sightseeing</span></td>
                            <td><span class="badge badge-active">Active</span></td>
                            <td>
                                <button class="btn btn-sm btn-info" onclick="openDetails('Kuala Lumpur City Highlights','Kuala Lumpur','350.00','1 Day (8 Hours)','City &amp; Sightseeing','Discover Kuala Lumpur iconic landmarks.','9:00 AM - Hotel Pickup\n9:30 AM - Petronas Twin Towers\n5:00 PM - Return')">View</button>
                                <button class="btn btn-sm btn-secondary" onclick="toggleModal('editModal', true)">Edit</button>
                                <button class="btn btn-sm btn-danger" onclick="if(confirm('Delete &quot;Kuala Lumpur City Highlights&quot;? This cannot be undone.')) alert('Deleted (UI preview).')">Delete</button>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<!-- Add New Package Modal -->
<div id="addModal" class="modal-overlay">
    <div class="modal-box">
        <h3 style="margin-bottom: 14px;">Add New Tour Package</h3>
        <form onsubmit="event.preventDefault(); alert('Package created (UI preview).'); toggleModal('addModal', false);">
            <div class="form-group"><label>Package Name*</label><input type="text" class="form-control" required></div>
            <div class="form-group"><label>Destination*</label><input type="text" class="form-control" required></div>
            <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px;">
                <div class="form-group"><label>Price (RM)*</label><input type="text" class="form-control" required></div>
                <div class="form-group"><label>Duration*</label><input type="text" class="form-control" placeholder="e.g. 3 Days 2 Nights" required></div>
                <div class="form-group"><label>Status*</label><select class="form-control"><option>Active</option><option>Inactive</option></select></div>
            </div>
            <div class="form-group"><label>Category*</label><select class="form-control"><option>Nature &amp; Adventure</option><option>Beach &amp; Island</option><option>City &amp; Sightseeing</option><option>Cultural &amp; Heritage</option></select></div>
            <div class="form-group"><label>Description*</label><textarea class="form-control" rows="2" required></textarea></div>
            <div class="form-group"><label>Itinerary*</label><textarea class="form-control" rows="3" required></textarea></div>
            <div class="form-group"><label>Package Image</label><input type="file" class="form-control"></div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('addModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Create Package</button>
            </div>
        </form>
    </div>
</div>

<!-- Package Details Modal -->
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
        <div style="text-align:right;"><button class="btn btn-secondary" onclick="toggleModal('detailsModal', false)">Close</button></div>
    </div>
</div>

<!-- Edit Package Modal -->
<div id="editModal" class="modal-overlay">
    <div class="modal-box">
        <h3 style="margin-bottom: 14px;">Edit Tour Package</h3>
        <form onsubmit="event.preventDefault(); alert('Changes saved (UI preview).'); toggleModal('editModal', false);">
            <div class="form-group"><label>Package Name*</label><input type="text" class="form-control" value="Port Dickson Beach Escape" required></div>
            <div class="form-group"><label>Destination*</label><input type="text" class="form-control" value="Port Dickson, Negeri Sembilan" required></div>
            <div class="form-group"><label>Price (RM)*</label><input type="text" class="form-control" value="320.00" required></div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('editModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Changes</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>