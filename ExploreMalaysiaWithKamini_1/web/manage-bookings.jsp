<%-- 
    Document   : manage-bookings
    Created on : Dec 3, 2026, 3:31:53 PM
    Author     : irdin
--%>

<%@page import="model.Booking"%>
<%@page import="java.util.List"%>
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
        function openCancel(bookingId) {
            document.getElementById('cancelBookingId').value = bookingId;
            toggleModal('cancelBookingModal', true);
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
                <li><a href="<%= request.getContextPath() %>/manage-schedules">Schedules</a></li>
                <li><a href="<%= request.getContextPath() %>/manage-bookings" class="active">Bookings</a></li>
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
        <header class="topbar"><h1>Manage Bookings</h1></header>
        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= request.getAttribute("statusMsg") %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <div class="panel-card">
                <table>
                    <thead>
                        <tr><th>Booking Ref</th><th>Customer</th><th>Tour Package</th><th>Tour Date</th><th>Participants</th><th>Total</th><th>Status</th><th>Actions</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<Booking> list = (List<Booking>) request.getAttribute("bookings");
                        if (list != null && !list.isEmpty()) {
                            for (Booking b : list) {
                    %>
                        <tr>
                            <td><%= b.getBookingId() %></td>
                            <td><%= b.getCustomerName() != null ? b.getCustomerName() : b.getCustomerId() %></td>
                            <td><%= b.getPackageName() != null ? b.getPackageName() : b.getScheduleId() %></td>
                            <td><%= b.getTourDate() != null ? b.getTourDate() : b.getBookingDate() %></td>
                            <td><%= b.getNumberOfParticipants() %></td>
                            <td>RM<%= b.getTotalPrice() %></td>
                            <td><span class="badge badge-confirmed"><%= b.getStatus() %></span></td>
                            <td>
                                <form action="<%= request.getContextPath() %>/manage-bookings" method="post" style="display:inline;">
                                    <input type="hidden" name="action" value="complete">
                                    <input type="hidden" name="bookingId" value="<%= b.getBookingId() %>">
                                    <button type="submit" class="btn btn-sm btn-info">Complete</button>
                                </form>
                                <button type="button" class="btn btn-sm btn-danger" onclick="openCancel('<%= b.getBookingId() %>')">Cancel</button>
                            </td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr>
                            <td>BK-00001</td><td>Hasya Damia</td><td>Port Dickson Beach Escape</td><td>20 Oct 2026</td><td>6</td><td>RM1,920.00</td>
                            <td><span class="badge badge-confirmed">Confirmed</span></td>
                            <td><button type="button" class="btn btn-sm btn-danger" onclick="openCancel('BK-00001')">Cancel</button></td>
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

<div id="cancelBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Cancel Booking</h3>
        <form action="<%= request.getContextPath() %>/manage-bookings" method="post">
            <input type="hidden" name="action" value="cancel">
            <input type="hidden" name="bookingId" id="cancelBookingId">
            <div class="form-group">
                <label>Reason*</label>
                <input type="text" name="reason" class="form-control" value="Weather or safety concerns" required>
            </div>
            <div class="form-group">
                <label>Message to the customer (optional)</label>
                <textarea name="note" class="form-control" rows="2"></textarea>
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
