<%-- 
    Document   : PaymentForm
    Created on : Dec 3, 2026, 3:34:18 PM
    Author     : irdin
--%>

<%@page import="model.Payment"%>
<%@page import="model.Refund"%>
<%@page import="java.util.List"%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%!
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
    <title>Manage Payments - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        function openReceipt(payId, bookingId, amount) {
            document.getElementById('recPaymentId').value = payId;
            document.getElementById('recMeta').innerText = 'Payment: ' + payId + ' | Booking: ' + bookingId + ' | Amount: RM' + amount;
            toggleModal('receiptModal', true);
        }
        function openRefund(refundId, bookingId, amount) {
            document.getElementById('refId').value = refundId;
            document.getElementById('refMeta').innerText = 'Refund: ' + refundId + ' | Booking: ' + bookingId + ' | Amount: RM' + amount;
            toggleModal('refundModal', true);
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
                <li><a href="<%= request.getContextPath() %>/ABookingForm">Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/PaymentForm" class="active">Payments <span>1</span></a></li>
                <li><a href="<%= request.getContextPath() %>/ReportForm">Reports</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <a href="<%= request.getContextPath() %>/ProfileForm"
               class="nav-link"
               style="display:block;padding:10px 12px;margin-bottom:8px;border-radius:8px;text-decoration:none;font-weight:600;">
                <div>Profile</div>
                <small style="display:block;font-weight:400;opacity:0.8;">
                    <%= session.getAttribute("userName") != null ? escHtml(session.getAttribute("userName").toString()) : "Kamini" %>
                    (<%= session.getAttribute("userEmail") != null ? escHtml(session.getAttribute("userEmail").toString()) : "kamini@gmail.com" %>)
                </small>
            </a>
            <a href="<%= request.getContextPath() %>/auth?action=logout" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>Manage Payments</h1>
            <p>Check receipts and send refunds</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= request.getAttribute("statusMsg") %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= request.getAttribute("errorMsg") %></div>
            <% } %>

            <div class="panel-card">
                <h3>Payment Receipts</h3>
                <%
                    List<Payment> payments = (List<Payment>) request.getAttribute("payments");
                    if (payments != null && !payments.isEmpty()) {
                        for (Payment p : payments) {
                %>
                    <div class="panel-card" style="border:1px solid #e5e7eb;display:flex;justify-content:space-between;align-items:center;">
                        <div>
                            <span class="badge badge-pending"><%= p.getStatus() %></span> <strong><%= p.getBookingId() %></strong><br>
                            <small style="color:#6b7280;">Payment ID: <%= p.getPaymentId() %></small>
                        </div>
                        <div style="text-align:right;">
                            <strong>RM<%= p.getAmount() %></strong><br>
                            <button type="button" class="btn btn-primary btn-sm" style="margin-top:6px;" onclick="openReceipt('<%= p.getPaymentId() %>','<%= p.getBookingId() %>','<%= p.getAmount() %>')">Review</button>
                        </div>
                    </div>
                <%
                        }
                    } else {
                %>
                    <div class="panel-card" style="border:1px solid #e5e7eb;display:flex;justify-content:space-between;align-items:center;">
                        <div>
                            <span class="badge badge-pending">Waiting for Check</span> <strong>BK-00022</strong><br>
                            <strong>Batu Caves &amp; Cultural Tour</strong><br>
                            <small style="color:#6b7280;">Sarah Lee - 28 Oct 2026, 22:01</small>
                        </div>
                        <div style="text-align:right;">
                            <strong>RM500.00</strong><br>
                            <button type="button" class="btn btn-primary btn-sm" style="margin-top:6px;" onclick="openReceipt('PAY001','BK-00022','500.00')">Review</button>
                        </div>
                    </div>
                <%
                    }
                %>

                <h3 style="margin-top:18px;">Refunds Queue</h3>
                <%
                    List<Refund> refunds = (List<Refund>) request.getAttribute("refunds");
                    if (refunds != null && !refunds.isEmpty()) {
                        for (Refund rf : refunds) {
                %>
                    <div class="panel-card" style="border:1px solid #e5e7eb;display:flex;justify-content:space-between;align-items:center;">
                        <div>
                            <span class="badge badge-pending"><%= rf.getStatus() %></span> <strong><%= rf.getBookingId() %></strong><br>
                            <small style="color:#6b7280;"><%= rf.getBankName() %> - <%= rf.getAccountHolder() %> - <%= rf.getAccountNumber() %></small>
                        </div>
                        <div style="text-align:right;">
                            <strong>RM<%= rf.getAmount() %></strong><br>
                            <button type="button" class="btn btn-primary btn-sm" style="margin-top:6px;" onclick="openRefund('<%= rf.getRefundId() %>','<%= rf.getBookingId() %>','<%= rf.getAmount() %>')">Process</button>
                        </div>
                    </div>
                <%
                        }
                    } else {
                %>
                    <div class="panel-card" style="border:1px solid #e5e7eb;display:flex;justify-content:space-between;align-items:center;">
                        <div>
                            <span class="badge badge-pending">Ready to Transfer</span> <strong>BK-00026</strong><br>
                            <strong>Malacca Heritage Day Trip</strong><br>
                            <small style="color:#6b7280;">Refund Queue - Sarah Lee</small>
                        </div>
                        <div style="text-align:right;">
                            <strong>RM1,260.00</strong><br>
                            <button type="button" class="btn btn-primary btn-sm" style="margin-top:6px;" onclick="openRefund('RFD001','BK-00026','1260.00')">Process</button>
                        </div>
                    </div>
                <%
                    }
                %>
            </div>
        </div>
    </main>
</div>

<div id="receiptModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Check Payment Receipt</h3>
        <p id="recMeta" style="font-size:12px;color:#6b7280;"></p>
        <div class="tour-img-box" style="margin:12px 0;">Uploaded Receipt Preview</div>
        <form action="<%= request.getContextPath() %>/PaymentForm" method="post">
            <input type="hidden" name="action" value="verify">
            <input type="hidden" name="paymentId" id="recPaymentId">
            <div class="form-group">
                <label>Decision</label>
                <select name="decision" class="form-control">
                    <option value="APPROVED">Approve Receipt</option>
                    <option value="NOT ACCEPTED">Reject Receipt</option>
                </select>
            </div>
            <div class="form-group"><label>Reason / Note</label><input type="text" name="reason" class="form-control"></div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('receiptModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Decision</button>
            </div>
        </form>
    </div>
</div>

<div id="refundModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Complete Refund</h3>
        <p id="refMeta" style="font-size:12px;color:#6b7280;"></p>
        <form action="<%= request.getContextPath() %>/PaymentForm" method="post">
            <input type="hidden" name="action" value="refund">
            <input type="hidden" name="refundId" id="refId">
            <div class="form-group"><label>Transaction Reference*</label><input type="text" name="transferRef" class="form-control" required></div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('refundModal', false)">Close</button>
                <button type="submit" class="btn btn-primary">Complete Refund</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>