<%-- 
    Document   : CBookingForm
    Created on : Dec 3, 2026, 3:36:52 PM
    Author     : irdin
--%>

<%@page import="java.math.BigDecimal"%>
<%@page import="model.Booking"%>
<%@page import="model.Schedule"%>
<%@page import="java.util.List"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%!
    private String escJs(String val) {
        if (val == null) return "";
        return val
            .replace("\\", "\\\\")
            .replace("'", "\\'")
            .replace("\r\n", "\\n")
            .replace("\n", "\\n")
            .replace("\r", "\\n");
    }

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
    <title>My Bookings - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        function openPaymentModal(bookingId, pkgName, amount) {
            document.getElementById('payBookingId').value = bookingId;
            document.getElementById('payBookingRefLabel').innerText = 'Booking Ref: ' + bookingId;
            document.getElementById('payPkgLabel').innerText = pkgName;
            document.getElementById('payAmountLabel').innerText = 'RM' + Number(amount).toFixed(2);
            document.getElementById('payAmountInput').value = amount;
            toggleModal('paymentModal', true);
        }
        function openEditModal(bookingId, pax, hotelName, pickupDetails, specialRequests) {
            document.getElementById('editBookingId').value = bookingId;
            document.getElementById('editPax').value = pax;
            document.getElementById('editHotelName').value = hotelName || '';
            document.getElementById('editPickupDetails').value = pickupDetails || '';
            document.getElementById('editSpecialRequests').value = specialRequests || '';
            toggleModal('editBookingModal', true);
        }
        function openRescheduleModal(bookingId, pkgName, amount) {
            document.getElementById('reschedBookingId').value = bookingId;
            document.getElementById('refundBookingId').value = bookingId;
            document.getElementById('refundAmountInput').value = amount;
            document.getElementById('reschedMeta').innerText = pkgName + ' - ' + bookingId;
            document.getElementById('refundAmtLabel').innerText = 'Full refund of RM' + Number(amount).toFixed(2);
            toggleModal('rescheduleModal', true);
        }
    </script>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="<%= request.getContextPath() %>/CustomerDashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/BrowseToursForm">Browse Tours</a></li>
                <li><a href="<%= request.getContextPath() %>/CBookingForm" class="active">My Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/ReviewForm">Reviews &amp; Feedback</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <a href="<%= request.getContextPath() %>/ProfileForm"
               class="nav-link"
               style="display:block;padding:10px 12px;margin-bottom:8px;border-radius:8px;text-decoration:none;font-weight:600;">
                <div>Profile</div>
                <small style="display:block;font-weight:400;opacity:0.8;">
                    <%= session.getAttribute("userName") != null ? escHtml(session.getAttribute("userName").toString()) : "Customer" %> &middot; Traveller Account
                </small>
            </a>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>My Bookings</h1>
            <p>Manage your bookings and look forward to your next adventure</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= escHtml(String.valueOf(request.getAttribute("statusMsg"))) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= escHtml(String.valueOf(request.getAttribute("errorMsg"))) %></div>
            <% } %>

            <%
                List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
                int totalCount = (bookings != null) ? bookings.size() : 1;
            %>

            <div class="tabs">
                <span class="tab-item active">All Bookings (<%= totalCount %>)</span>
                <span class="tab-item">Upcoming</span>
                <span class="tab-item">Completed</span>
                <span class="tab-item">Cancelled/Closed</span>
            </div>

            <%
                if (bookings != null && !bookings.isEmpty()) {
                    for (Booking b : bookings) {
                        String st = b.getStatus() != null ? b.getStatus() : "PENDING";
                        String badgeClass = ("CONFIRMED".equalsIgnoreCase(st) || "COMPLETED".equalsIgnoreCase(st))
                                ? "badge-confirmed" : ("CANCELLED".equalsIgnoreCase(st) ? "badge-cancelled" : "badge-pending");
                        String pkgTitle = b.getPackageName() != null ? b.getPackageName() : b.getScheduleId();
                        BigDecimal amt = b.getTotalPrice() != null ? b.getTotalPrice() : BigDecimal.ZERO;
            %>
                <div class="panel-card" style="display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap;">
                    <div style="display:flex;gap:14px;align-items:center;">
                        <div class="tour-img-box" style="width:120px;height:80px;">Tour Image</div>
                        <div>
                            <span class="badge <%= badgeClass %>"><%= escHtml(st) %></span>
                            <h3 style="margin:4px 0;"><%= escHtml(pkgTitle) %></h3>
                            <p style="font-size:12px;margin-top:6px;">
                                <strong>Tour Date:</strong> <%= escHtml(String.valueOf(b.getTourDate() != null ? b.getTourDate() : b.getBookingDate())) %> &nbsp;|&nbsp;
                                <strong>Booking Ref:</strong> <%= escHtml(b.getBookingId()) %> &nbsp;|&nbsp;
                                <strong>Total Price:</strong> RM<%= escHtml(String.valueOf(amt)) %>
                            </p>
                        </div>
                    </div>
                    <div style="display:flex;gap:8px;flex-wrap:wrap;">
                        <button type="button" class="btn btn-secondary btn-sm"
                                onclick="openEditModal('<%= escJs(b.getBookingId()) %>', <%= b.getNumberOfParticipants() %>, '<%= escJs(b.getHotelName()) %>', '<%= escJs(b.getPickupDetails()) %>', '<%= escJs(b.getSpecialRequests()) %>')">Details / Edit</button>
                        <button type="button" class="btn btn-primary btn-sm"
                                onclick="openPaymentModal('<%= escJs(b.getBookingId()) %>', '<%= escJs(pkgTitle) %>', '<%= escJs(String.valueOf(amt)) %>')">Pay Now</button>
                        <button type="button" class="btn btn-secondary btn-sm"
                                onclick="openRescheduleModal('<%= escJs(b.getBookingId()) %>', '<%= escJs(pkgTitle) %>', '<%= escJs(String.valueOf(amt)) %>')">New Date / Refund</button>
                    </div>
                </div>
            <%
                    }
                } else {
            %>
                <div class="panel-card" style="display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap;">
                    <div style="display:flex;gap:14px;align-items:center;">
                        <div class="tour-img-box" style="width:120px;height:80px;">Tour Image</div>
                        <div>
                            <span class="badge badge-pending">Pending</span>
                            <h3 style="margin:4px 0;">Kuala Lumpur City Highlights</h3>
                            <p style="font-size:12px;margin-top:6px;">
                                <strong>Tour Date:</strong> 8 Dec 2026 &nbsp;|&nbsp;
                                <strong>Booking Ref:</strong> ADD2765 &nbsp;|&nbsp;
                                <strong>Total Price:</strong> RM700.00
                            </p>
                        </div>
                    </div>
                    <div style="display:flex;gap:8px;">
                        <button type="button" class="btn btn-secondary btn-sm" onclick="openEditModal('ADD2765', 2, 'Shangri-La Kuala Lumpur', 'Hotel Lobby', 'None')">Details / Edit</button>
                        <button type="button" class="btn btn-primary btn-sm" onclick="openPaymentModal('ADD2765', 'Kuala Lumpur City Highlights', '700.00')">Pay Now</button>
                        <button type="button" class="btn btn-secondary btn-sm" onclick="openRescheduleModal('ADD2765', 'Kuala Lumpur City Highlights', '700.00')">New Date / Refund</button>
                    </div>
                </div>
            <%
                }
            %>
        </div>
    </main>
</div>

<div id="paymentModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Complete Payment</h3>
        <p id="payBookingRefLabel" style="font-size:12px;color:#6b7280;">Booking Ref: ADD2765</p>
        <div class="panel-card" style="background:#f9fafb;padding:12px;margin:10px 0;">
            <strong>Tour Package:</strong> <span id="payPkgLabel">Kuala Lumpur City Highlights</span> &nbsp;|&nbsp;
            <strong>Payable:</strong> <strong id="payAmountLabel" style="color:#1e5641;">RM700.00</strong>
        </div>
        <form action="<%= request.getContextPath() %>/PaymentForm" method="post">
            <input type="hidden" name="action" value="uploadReceipt">
            <input type="hidden" name="bookingId" id="payBookingId" value="ADD2765">
            <input type="hidden" name="amount" id="payAmountInput" value="700.00">
            <div class="form-group">
                <label>Receipt File Name / Reference*</label>
                <input type="text" name="filePath" class="form-control" placeholder="e.g. receipts/transfer.jpg" required>
            </div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('paymentModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Submit Payment Proof</button>
            </div>
        </form>
    </div>
</div>

<div id="editBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Booking Details &amp; Edit</h3>
        <form action="<%= request.getContextPath() %>/CBookingForm" method="post">
            <input type="hidden" name="action" value="updateDetails">
            <input type="hidden" name="bookingId" id="editBookingId" value="ADD2765">
            <div class="form-group"><label>Num of Pax*</label><input type="number" name="pax" id="editPax" class="form-control" value="2" min="1" required></div>
            <div class="form-group"><label>Hotel Name*</label><input type="text" name="hotelName" id="editHotelName" class="form-control" required></div>
            <div class="form-group"><label>Pickup Details &amp; Address*</label><input type="text" name="pickupDetails" id="editPickupDetails" class="form-control" required></div>
            <div class="form-group"><label>Special Requests</label><input type="text" name="specialRequests" id="editSpecialRequests" class="form-control"></div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('editBookingModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Changes</button>
            </div>
        </form>
    </div>
</div>

<div id="rescheduleModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Choose a New Date or Refund</h3>
        <p id="reschedMeta" style="font-size:12px;color:#6b7280;">Kuala Lumpur City Highlights Tour - ADD2765</p>
        <form action="<%= request.getContextPath() %>/CBookingForm" method="post" style="margin:12px 0;">
            <input type="hidden" name="action" value="reschedule">
            <input type="hidden" name="bookingId" id="reschedBookingId" value="ADD2765">
            <div class="form-group">
                <label>Move to a new schedule date</label>
                <select name="newScheduleId" class="form-control" style="margin-top:6px;">
                <%
                    List<Schedule> scheds = (List<Schedule>) request.getAttribute("schedules");
                    if (scheds != null && !scheds.isEmpty()) {
                        for (Schedule sc : scheds) {
                %>
                    <option value="<%= escHtml(sc.getScheduleId()) %>"><%= escHtml(String.valueOf(sc.getTourDate())) %> (<%= escHtml(sc.getPackageName()) %>)</option>
                <%
                        }
                    } else {
                %>
                    <option value="SCH001">21 July 2026 - Port Dickson Beach Escape</option>
                <%
                    }
                %>
                </select>
            </div>
            <button type="submit" class="btn btn-primary btn-sm">Confirm New Date</button>
        </form>
        <hr style="margin:12px 0;border:none;border-top:1px solid #e5e7eb;">
        <form action="<%= request.getContextPath() %>/CBookingForm" method="post">
            <input type="hidden" name="action" value="requestRefund">
            <input type="hidden" name="bookingId" id="refundBookingId" value="ADD2765">
            <input type="hidden" name="amount" id="refundAmountInput" value="700.00">
            <div class="form-group">
                <label id="refundAmtLabel">Full refund of RM700.00</label>
            </div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('rescheduleModal', false)">Close</button>
                <button type="submit" class="btn btn-danger">Request Refund</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>