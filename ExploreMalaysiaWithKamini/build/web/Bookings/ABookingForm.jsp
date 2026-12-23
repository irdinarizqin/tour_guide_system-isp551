<%-- 
    Document   : ABookingForm
    Created on : Dec 3, 2026, 3:31:53 PM
    Author     : irdin
--%>

<%@page import="model.Booking"%>
<%@page import="java.util.List"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%!
    // Escapes text before it is written into the page, so names with < > & ' " display safely
    private String h(Object o) {
        if (o == null) return "";
        String s = o.toString();
        StringBuilder sb = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '<': sb.append("<"); break;
                case '>': sb.append(">"); break;
                case '&': sb.append("&"); break;
                case 39: sb.append("'"); break;
                default: sb.append(ch);
            }
        }
        return sb.toString();
    }

    private String money(java.math.BigDecimal amount) {
        return amount == null ? "0.00" : String.format("%,.2f", amount);
    }

    private String badge(String status) {
        String s = status == null ? "" : status.toUpperCase();
        if (s.equals("CONFIRMED") || s.equals("COMPLETED") || s.equals("ACTIVE") || s.equals("APPROVED")) return "badge-confirmed";
        if (s.equals("CANCELLED") || s.equals("REJECTED") || s.equals("NOT ACCEPTED") || s.equals("INACTIVE")) return "badge-cancelled";
        return "badge-pending";
    }

    private String label(String status) {
        if (status == null || status.isEmpty()) return "";
        String s = status.toUpperCase();
        if (s.equals("TO CHECK")) return "Waiting for check";
        if (s.equals("NOT ACCEPTED")) return "Rejected";
        if (s.equals("NEED BANK")) return "Needs bank details";
        String lower = s.toLowerCase();
        return Character.toUpperCase(lower.charAt(0)) + lower.substring(1);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Bookings - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        // Close a modal by clicking the dark background or pressing Esc
        document.addEventListener('click', function (e) {
            if (e.target.classList && e.target.classList.contains('modal-overlay')) {
                e.target.style.display = 'none';
            }
        });
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                document.querySelectorAll('.modal-overlay').forEach(function (m) { m.style.display = 'none'; });
            }
        });
        function filterStatus() {
            const val = document.getElementById('statusFilter').value;
            document.querySelectorAll('.booking-row').forEach(function (row) {
                row.style.display = (!val || row.dataset.status === val) ? '' : 'none';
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
                <li><a href="<%= request.getContextPath() %>/AdminDashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/TourPackageForm">Packages</a></li>
                <li><a href="<%= request.getContextPath() %>/ScheduleForm">Schedules</a></li>
                <li><a href="<%= request.getContextPath() %>/ABookingForm" class="active">Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/PaymentForm">Payments</a></li>
                <li><a href="<%= request.getContextPath() %>/ReportForm">Reports</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <a href="<%= request.getContextPath() %>/ProfileForm"
               class="nav-link"
               style="display:block;padding:10px 12px;margin-bottom:8px;border-radius:8px;text-decoration:none;font-weight:600;">
                <div>Profile</div>
                <small style="display:block;font-weight:400;opacity:0.8;">
                    <%= session.getAttribute("userName") != null ? h(session.getAttribute("userName")) : "Kamini" %>
                    (<%= session.getAttribute("userEmail") != null ? h(session.getAttribute("userEmail")) : "kamini@gmail.com" %>)
                </small>
            </a>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>Bookings</h1>
            <p>Every booking made by your customers</p>
        </header>
        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <div class="page-actions">
                <select id="statusFilter" class="form-control" style="max-width:220px;" onchange="filterStatus()">
                    <option value="">All statuses</option>
                    <option value="PENDING">Pending</option>
                    <option value="CONFIRMED">Confirmed</option>
                    <option value="COMPLETED">Completed</option>
                    <option value="CANCELLED">Cancelled</option>
                </select>
            </div>

            <div class="panel-card">
                <table>
                    <thead>
                        <tr><th>Booking Ref</th><th>Customer</th><th>Tour Package</th><th>Tour Date</th><th>Pax</th><th>Total</th><th>Status</th><th>Actions</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<Booking> list = (List<Booking>) request.getAttribute("bookings");
                        if (list != null && !list.isEmpty()) {
                            for (Booking b : list) {
                                String st = b.getStatus() != null ? b.getStatus().toUpperCase() : "";
                    %>
                        <tr class="booking-row" data-status="<%= h(st) %>">
                            <td><%= h(b.getBookingId()) %></td>
                            <td><%= h(b.getCustomerName()) %></td>
                            <td><%= h(b.getPackageName()) %></td>
                            <td><%= h(b.getTourDate()) %></td>
                            <td><%= b.getNumberOfParticipants() %></td>
                            <td>RM<%= money(b.getTotalPrice()) %></td>
                            <td><span class="badge <%= badge(st) %>"><%= label(st) %></span></td>
                            <td class="actions-cell">
                                <button type="button" class="btn btn-sm btn-secondary"
                                        data-ref="<%= h(b.getBookingId()) %>" data-cust="<%= h(b.getCustomerName()) %>"
                                        data-pkg="<%= h(b.getPackageName()) %>" data-date="<%= h(b.getTourDate()) %>"
                                        data-pax="<%= b.getNumberOfParticipants() %>" data-total="<%= money(b.getTotalPrice()) %>"
                                        data-hotel="<%= h(b.getHotelName()) %>" data-pickup="<%= h(b.getPickupDetails()) %>"
                                        data-req="<%= h(b.getSpecialRequests()) %>" data-booked="<%= h(b.getBookingDate()) %>"
                                        data-status="<%= label(st) %>"
                                        onclick="openAViewBooking(this)">View</button>
                                <% if ("CONFIRMED".equals(st)) { %>
                                    <form action="<%= request.getContextPath() %>/ABookingForm" method="post" style="display:inline;">
                                        <input type="hidden" name="action" value="complete">
                                        <input type="hidden" name="bookingId" value="<%= h(b.getBookingId()) %>">
                                        <button type="submit" class="btn btn-sm btn-info" title="Mark this tour as done so the customer can review it">Complete</button>
                                    </form>
                                <% } %>
                                <% if ("PENDING".equals(st) || "CONFIRMED".equals(st)) { %>
                                    <button type="button" class="btn btn-sm btn-danger"
                                            data-ref="<%= h(b.getBookingId()) %>" data-cust="<%= h(b.getCustomerName()) %>"
                                            data-pkg="<%= h(b.getPackageName()) %>" data-status="<%= h(st) %>"
                                            onclick="openACancelBooking(this)">Cancel</button>
                                <% } %>
                            </td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="8" class="empty-cell">No bookings yet.</td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/Bookings/AViewBookingForm.jsp" />
<jsp:include page="/Bookings/ACancelBookingForm.jsp" />
</body>
</html>