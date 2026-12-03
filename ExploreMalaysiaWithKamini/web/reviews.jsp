<%-- 
    Document   : reviews
    Created on : Dec 3, 2026, 3:38:09 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Reviews and Feedback - Explore Malaysia with Kamini</title>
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
                <li><a href="my-bookings.jsp">My Bookings</a></li>
                <li><a href="reviews.jsp" class="active">Reviews &amp; Feedback</a></li>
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
            <h1>Reviews and Feedback</h1>
            <p>Share your experiences and help other travellers.</p>
        </header>

        <div class="content-area">
            <div class="stats-grid">
                <div class="stat-card"><div class="stat-number">1</div><div class="stat-label">My Reviews</div></div>
                <div class="stat-card"><div class="stat-number">4.0</div><div class="stat-label">Average Rating</div></div>
                <div class="stat-card"><div class="stat-number">0</div><div class="stat-label">Completed Tours</div></div>
                <div class="stat-card">
                    <div style="font-size:13px;font-weight:700;margin-bottom:8px;">Write a Review</div>
                    <button class="btn btn-primary btn-sm btn-block" onclick="toggleModal('reviewModal', true)">Write a Review</button>
                </div>
            </div>

            <div class="panel-card">
                <h3>My Reviews</h3>
                <p style="font-size:13px;margin-top:8px;"><strong>Port Dickson Beach Escape</strong> - 12 July 2026 - <strong>4.0 / 5</strong></p>
                <p style="font-size:13px;color:#4b5563;margin-top:4px;">Amazing experience with Kamini! Friendly, patient, and well organized.</p>
            </div>
        </div>
    </main>
</div>

<div id="reviewModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Write a Review</h3>
        <p style="font-size:12px;color:#6b7280;margin-bottom:12px;">Share your experience to help other travellers.</p>
        <form onsubmit="event.preventDefault(); alert('Review submitted (UI preview).'); toggleModal('reviewModal', false);">
            <div class="form-group">
                <label>Select Tour</label>
                <select class="form-control"><option>-- Choose a completed tour --</option><option>Port Dickson Beach Escape</option></select>
            </div>
            <div class="form-group">
                <label>Your Rating</label>
                <select class="form-control"><option>5 - Excellent</option><option selected>4 - Very Good</option><option>3 - Good</option><option>2 - Fair</option><option>1 - Poor</option></select>
            </div>
            <div class="form-group">
                <label>Your Review</label>
                <textarea class="form-control" rows="3" placeholder="What did you love? How was your guide? Share your best experiences." required></textarea>
            </div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('reviewModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Submit Review</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>