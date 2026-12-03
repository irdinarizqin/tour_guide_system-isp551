<%-- 
    Document   : my-bookings
    Created on : Dec 3, 2026, 3:36:52 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>My Bookings - Explore Malaysia with Kamini</title>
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
                <li><a href="browse-tours.jsp">Browse Tours</a></li>
                <li><a href="my-bookings.jsp" class="active">My Bookings</a></li>
                <li><a href="reviews.jsp">Reviews &amp; Feedback</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <div class="sidebar-user-info">
                <strong>Customer</strong><br>
                <span>Traveller Account</span>
            </div>
            <a href="login.jsp" type="button" class="btn-logout">Log Out</a>
        </div>
    </aside>

    <main class="main-content">
        <header class="topbar">
            <h1>My Bookings</h1>
            <p>Manage your bookings and look forward to your next adventure</p>
        </header>

        <div class="content-area">
            <div class="tabs">
                <span class="tab-item active">All Bookings (1)</span>
                <span class="tab-item">Upcoming (1)</span>
                <span class="tab-item">Completed (0)</span>
                <span class="tab-item">Cancelled/Closed (0)</span>
            </div>

            <input type="text" class="form-control" style="margin-bottom:16px;" placeholder="Search by tour name or destination...">

            <div class="panel-card" style="display:flex;justify-content:space-between;align-items:center;gap:16px;flex-wrap:wrap;">
                <div style="display:flex;gap:14px;align-items:center;">
                    <div class="tour-img-box" style="width:120px;height:80px;">Tour Image</div>
                    <div>
                        <span class="badge badge-pending">Pending</span>
                        <h3 style="margin:4px 0;">Kuala Lumpur City Highlights</h3>
                        <p style="font-size:12px;color:#6b7280;">Kuala Lumpur</p>
                        <p style="font-size:12px;margin-top:6px;">
                            <strong>Tour Date:</strong> 8 Dec 2026 &nbsp;|&nbsp;
                            <strong>Booking Ref:</strong> ADD2765 &nbsp;|&nbsp;
                            <strong>Total Price:</strong> RM700.00
                        </p>
                        <div class="alert-banner alert-yellow" style="margin:8px 0 0;padding:8px 12px;font-size:12px;">
                            Upload your payment receipt by the deadline, or this booking will expire.
                        </div>
                    </div>
                </div>
                <div style="display:flex;gap:8px;">
                    <button class="btn btn-secondary btn-sm" onclick="toggleModal('editBookingModal', true)">Details / Edit</button>
                    <button class="btn btn-primary btn-sm" onclick="toggleModal('paymentModal', true)">Pay Now</button>
                    <button class="btn btn-secondary btn-sm" onclick="toggleModal('rescheduleModal', true)">New Date / Refund</button>
                </div>
            </div>

            <div class="panel-card" style="max-width:260px;">
                <h4 style="font-size:12px;color:#6b7280;margin-bottom:10px;">BOOKING SUMMARY</h4>
                <p style="font-size:13px;">Total Bookings: <strong>1</strong></p>
                <p style="font-size:13px;">Upcoming Tours: <strong>1</strong></p>
                <p style="font-size:13px;">Completed Tours: <strong>0</strong></p>
                <p style="font-size:13px;">Total Spent: <strong>RM0.00</strong></p>
            </div>
        </div>
    </main>
</div>

<!-- Complete Payment Modal (UCD220 Frame 2-3) -->
<div id="paymentModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Complete Payment</h3>
        <p style="font-size:12px;color:#6b7280;">Booking Ref: ADD2765</p>
        <div class="alert-banner alert-yellow" style="margin:10px 0;"><span>Upload your payment receipt before the deadline. You have 2 tries if a receipt is not accepted.</span></div>
        <div class="panel-card" style="background:#f9fafb;padding:12px;">
            <strong>Tour Package:</strong> Kuala Lumpur City Highlights &nbsp;|&nbsp; <strong>Payable:</strong> <strong style="color:#1e5641;">RM700.00</strong><br>
            <hr style="margin:8px 0;border:none;border-top:1px solid #e5e7eb;">
            <strong>Bank Transfer Details</strong><br>
            Bank Name: Maybank (Malayan Banking Berhad)<br>
            Account Number: 1234 5678 9012<br>
            Account Holder: Tour Guide System Sdn Bhd
        </div>
        <form onsubmit="event.preventDefault(); alert('Payment proof submitted (UI preview).'); toggleModal('paymentModal', false);">
            <div class="form-group">
                <label>Upload Transfer Receipt (JPG, PNG, PDF - max 2MB)</label>
                <input type="file" class="form-control" accept=".jpg,.jpeg,.png,.pdf" required>
            </div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('paymentModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Submit Payment Proof</button>
            </div>
        </form>
    </div>
</div>

<!-- Edit Booking Modal (UCD200 Frame 6-7) -->
<div id="editBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Booking Details &amp; Edit</h3>
        <form onsubmit="event.preventDefault(); alert('Booking changes saved (UI preview).'); toggleModal('editBookingModal', false);">
            <div class="form-group"><label>Select Tour Date*</label><input type="date" class="form-control" value="2026-12-08" required></div>
            <div class="form-group"><label>Num of Pax*</label><input type="number" class="form-control" value="2" min="1" required></div>
            <div class="form-group"><label>Hotel Name*</label><input type="text" class="form-control" value="Shangri-La Kuala Lumpur" required></div>
            <div class="form-group"><label>Pickup Details &amp; Address*</label><input type="text" class="form-control" value="Hotel Lobby" required></div>
            <div class="form-group"><label>Special Requests</label><input type="text" class="form-control" value="None"></div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('editBookingModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Changes</button>
            </div>
        </form>
    </div>
</div>

<!-- Choose New Date or Refund Modal (UCD200 Frame 8-11) -->
<div id="rescheduleModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Choose a New Date or Refund</h3>
        <p style="font-size:12px;color:#6b7280;">Kuala Lumpur City Highlights Tour - ADD2765</p>
        <div class="alert-banner alert-red" style="margin:10px 0;"><span>If a tour date is cancelled, choose a new date or request a full refund within 7 days.</span></div>
        <form onsubmit="event.preventDefault(); alert('Choice submitted (UI preview).'); toggleModal('rescheduleModal', false);">
            <div class="form-group">
                <label><input type="radio" name="opt" checked> Move to a new date (no extra payment needed)</label>
                <select class="form-control" style="margin-top:6px;"><option>Thu, 10 Dec 2026 - 15 seats left</option></select>
            </div>
            <div class="form-group">
                <label><input type="radio" name="opt"> Full refund of RM700.00</label>
                <div class="panel-card" style="background:#f9fafb;padding:10px;margin-top:6px;font-size:12px;">
                    MAYBANK ISLAMIC BERHAD | SARAH LEE | 1234 5678 9034
                </div>
            </div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('rescheduleModal', false)">Close</button>
                <button type="submit" class="btn btn-primary">Confirm Selection</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>
