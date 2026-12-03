<%-- 
    Document   : manage-bookings
    Created on : Dec 3, 2026, 3:31:53 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Bookings - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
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
                <li><a href="manage-bookings.jsp" class="active">Bookings</a></li>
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
        <header class="topbar"><h1>Manage Bookings</h1></header>
        <div class="content-area">
            <div class="panel-card">
                <div class="tabs">
                    <span class="tab-item active">All(24)</span>
                    <span class="tab-item">Pending(6)</span>
                    <span class="tab-item">Confirmed(12)</span>
                    <span class="tab-item">Completed(3)</span>
                    <span class="tab-item">Cancelled(1)</span>
                    <span class="tab-item">Rejected(0)</span>
                </div>
                <input type="text" class="form-control" style="margin-bottom:14px;" placeholder="Search...">

                <table>
                    <thead>
                        <tr><th>Booking Ref</th><th>Customer</th><th>Tour Package</th><th>Tour Date</th><th>Participants</th><th>Total</th><th>Status</th><th>Actions</th></tr>
                    </thead>
                    <tbody>
                        <tr>
                            <td>BK-00001</td><td>Hasya Damia</td><td>Port Dickson Beach Escape</td><td>20 Oct 2026</td><td>6</td><td>RM1,920.00</td>
                            <td><span class="badge badge-confirmed">Confirmed</span></td>
                            <td><button class="btn btn-sm btn-secondary" onclick="toggleModal('bookingDetailsModal', true)">View</button></td>
                        </tr>
                        <tr>
                            <td>BK-00006</td><td>Theo</td><td>Kuala Lumpur City Highlights</td><td>27 Oct 2026</td><td>2</td><td>RM700.00</td>
                            <td><span class="badge badge-pending">Pending</span></td>
                            <td>
                                <button class="btn btn-sm btn-secondary" onclick="toggleModal('bookingDetailsModal', true)">View</button>
                                <button class="btn btn-sm btn-danger" onclick="toggleModal('cancelBookingModal', true)">Cancel</button>
                            </td>
                        </tr>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<!-- Booking Details Modal -->
<div id="bookingDetailsModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Booking Details</h3>
        <p style="font-size:12px;color:#6b7280;margin-bottom:12px;">Ref: BK-00001</p>
        <div class="alert-banner alert-green"><span><strong>What this means:</strong> Paid and approved. After the tour, click Complete.</span></div>
        <p><strong>Customer:</strong> Hasya Damia (011-23424453, hasyadamia@gmail.com)</p>
        <p><strong>Tour Package:</strong> Port Dickson Beach Escape | <strong>Tour Date:</strong> 20 Oct 2026</p>
        <p><strong>Participants:</strong> 6 | <strong>Total Price:</strong> RM1,920.00</p>
        <p><strong>Hotel:</strong> PD Hotel | <strong>Pickup:</strong> Hotel lobby | <strong>Special Requests:</strong> Child Seats</p>
        <div style="text-align:right;margin-top:16px;">
            <button class="btn btn-secondary" onclick="toggleModal('bookingDetailsModal', false)">Close</button>
            <button class="btn btn-info" onclick="if(confirm('Mark this booking as completed? Only do this after the tour has taken place.')) alert('Marked Completed (UI preview).')">Complete Booking</button>
            <button class="btn btn-danger" onclick="toggleModal('bookingDetailsModal', false); toggleModal('cancelBookingModal', true);">Cancel Booking</button>
        </div>
    </div>
</div>

<!-- Cancel Booking Modal -->
<div id="cancelBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Cancel Booking</h3>
        <p style="font-size:13px;color:#6b7280;margin-bottom:10px;">Theo BK-00006</p>
        <div class="alert-banner alert-yellow"><span><strong>What will happen:</strong> The booking is paid. The customer will be asked to choose another date or a full refund of RM700.00 within 7 days.</span></div>
        <form onsubmit="event.preventDefault(); alert('Cancellation confirmed (UI preview).'); toggleModal('cancelBookingModal', false);">
            <div class="form-group">
                <label>Reason*</label>
                <input type="text" class="form-control" value="Weather or safety concerns" required>
            </div>
            <div class="form-group">
                <label>Message to the customer (optional)</label>
                <textarea class="form-control" rows="2"></textarea>
            </div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('cancelBookingModal', false)">Close</button>
                <button type="submit" class="btn btn-danger">Confirm Cancellation</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>
