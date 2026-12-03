<%-- 
    Document   : manage-payments
    Created on : Dec 3, 2026, 3:34:18 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Payments - Explore Malaysia with Kamini</title>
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
                <li><a href="manage-bookings.jsp">Bookings</a></li>
                <li><a href="manage-payments.jsp" class="active">Payments <span>1</span></a></li>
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
            <h1>Manage Payments</h1>
            <p>Check receipts and send refunds</p>
        </header>

        <div class="content-area">
            <div class="alert-banner alert-red"><span>2 bookings have not uploaded a payment receipt yet. Nothing for you to do.</span></div>

            <div class="panel-card">
                <div class="tabs">
                    <span class="tab-item">Not Paid Yet (2)</span>
                    <span class="tab-item">To Check (1)</span>
                    <span class="tab-item">Approved (7)</span>
                    <span class="tab-item">Not Accepted (0)</span>
                    <span class="tab-item active">All Receipts (10)</span>
                    <span class="tab-item">Refunds (2)</span>
                </div>

                <div class="panel-card" style="border:1px solid #e5e7eb;display:flex;justify-content:space-between;align-items:center;">
                    <div>
                        <span class="badge badge-pending">Waiting for Check</span> <strong>BK-00022</strong><br>
                        <strong>Batu Caves &amp; Cultural Tour</strong><br>
                        <small style="color:#6b7280;">Sarah Lee - 28 Oct 2026, 22:01</small>
                    </div>
                    <div style="text-align:right;">
                        <strong>RM500.00</strong><br>
                        <button class="btn btn-primary btn-sm" style="margin-top:6px;" onclick="toggleModal('receiptModal', true)">Review</button>
                    </div>
                </div>

                <div class="panel-card" style="border:1px solid #e5e7eb;display:flex;justify-content:space-between;align-items:center;">
                    <div>
                        <span class="badge badge-pending">Ready to Transfer</span> <strong>BK-00026</strong><br>
                        <strong>Malacca Heritage Day Trip</strong><br>
                        <small style="color:#6b7280;">Refund Queue - Sarah Lee</small>
                    </div>
                    <div style="text-align:right;">
                        <strong>RM1,260.00</strong><br>
                        <button class="btn btn-primary btn-sm" style="margin-top:6px;" onclick="toggleModal('refundModal', true)">Process</button>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<!-- Check Payment Receipt Modal -->
<div id="receiptModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Check Payment Receipt</h3>
        <p style="font-size:12px;color:#6b7280;">Booking Ref: BK-00022 | Customer: Sarah Lee | Amount: RM500.00</p>
        <div class="tour-img-box" style="margin:12px 0;">Uploaded Receipt Preview (receipt.jpg)</div>
        <div class="form-group">
            <label>Reason for rejecting (if rejecting)</label>
            <select class="form-control"><option value="">-- Select a reason --</option><option>Receipt is unclear or incomplete</option><option>Amount does not match</option></select>
        </div>
        <div class="form-group"><label>Message to the customer (optional)</label><input type="text" class="form-control"></div>
        <div style="display:flex;justify-content:space-between;margin-top:14px;">
            <button class="btn btn-secondary" onclick="toggleModal('receiptModal', false)">Cancel</button>
            <div>
                <button class="btn btn-danger" onclick="if(confirm('Reject this receipt? The customer will see your reason and can upload one more receipt.')) { alert('Receipt rejected (UI preview).'); toggleModal('receiptModal', false); }">Reject</button>
                <button class="btn btn-primary" onclick="if(confirm('Approve this receipt? Only approve if the full amount is in your bank account. The booking will be confirmed.')) { alert('Receipt approved (UI preview).'); toggleModal('receiptModal', false); }">Approve</button>
            </div>
        </div>
    </div>
</div>

<!-- Refund Modal -->
<div id="refundModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Refund</h3>
        <p style="font-size:12px;color:#6b7280;">Booking Ref: BK-00026 - Ready to Transfer</p>
        <div class="panel-card" style="background:#f9fafb;padding:12px;margin:10px 0;">
            <strong>Customer:</strong> Sarah Lee | <strong>Refund Amount:</strong> RM1,260.00<br>
            <strong>Bank Account:</strong> MAYBANK ISLAMIC BERHAD - SARAH LEE - 512345678900
        </div>
        <form onsubmit="event.preventDefault(); if(confirm('Have you already transferred the money? Once completed, this refund is locked and cannot be changed.')) { alert('Refund completed (UI preview).'); toggleModal('refundModal', false); }">
            <div class="form-group"><label>Transaction Reference</label><input type="text" class="form-control" required></div>
            <div class="form-group"><label>Transfer Date</label><input type="date" class="form-control" required></div>
            <div class="form-group"><label>Bank Transfer Receipt</label><input type="file" class="form-control"></div>
            <div class="form-group"><label>Notes (optional)</label><input type="text" class="form-control"></div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('refundModal', false)">Close</button>
                <button type="submit" class="btn btn-primary">Complete Refund</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>