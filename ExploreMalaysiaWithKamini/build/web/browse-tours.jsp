<%-- 
    Document   : browse-tours
    Created on : Dec 3, 2026, 3:36:02 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Browse Tours - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="style.css">
    <script>
        let unitPrice = 350;
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        function openDetails(title, loc, price, dur, desc, itin) {
            document.getElementById('dTitle').innerText = title;
            document.getElementById('dLoc').innerText = loc;
            document.getElementById('dPrice').innerText = 'RM' + price.toFixed(2);
            document.getElementById('dDur').innerText = dur;
            document.getElementById('dDesc').innerText = desc;
            document.getElementById('dItin').innerText = itin;
            toggleModal('tourDetailsModal', true);
        }
        function openBook(title, price) {
            unitPrice = price;
            document.getElementById('bTourName').innerText = 'Tour: ' + title;
            document.getElementById('bPax').value = 2;
            updateTotal();
            toggleModal('bookModal', true);
        }
        function updateTotal() {
            const pax = parseInt(document.getElementById('bPax').value || 1);
            document.getElementById('bTotal').innerText = 'RM' + (unitPrice * pax).toFixed(2);
        }
    </script>
</head>
<body>
<div class="app-layout">
    <aside class="sidebar">
        <div>
            <div class="sidebar-brand">Explore Malaysia with Kamini</div>
            <ul class="nav-links">
                <li><a href="browse-tours.jsp" class="active">Browse Tours</a></li>
                <li><a href="my-bookings.jsp">My Bookings</a></li>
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
            <h1>Browse Tours</h1>
            <p>Find the perfect tour for your next adventure</p>
        </header>

        <div class="content-area">
            <div class="panel-card" style="display:flex;gap:12px;align-items:center;flex-wrap:wrap;">
                <input type="text" class="form-control" style="flex:1;min-width:220px;" placeholder="Search destinations or tour name...">
                <select class="form-control" style="max-width:180px;"><option>Latest Added</option><option>Price: Low to High</option></select>
                <button class="btn btn-secondary">Clear Filters</button>
            </div>

            <div class="tabs">
                <span class="tab-item active">All Tours</span>
                <span class="tab-item">Nature &amp; Adventure</span>
                <span class="tab-item">Cultural &amp; Heritage</span>
                <span class="tab-item">City &amp; Sightseeing</span>
                <span class="tab-item">Beach &amp; Island</span>
            </div>

            <div class="tours-grid">
                <div class="tour-card">
                    <div>
                        <div class="tour-img-box">Beach &amp; Island</div>
                        <div class="tour-body">
                            <h3>Port Dickson Beach Escape</h3>
                            <p style="font-size:12px;color:#6b7280;margin-bottom:8px;">Port Dickson, Negeri Sembilan</p>
                            <p style="font-size:13px;">Relax by the beach, enjoy swimming and seaside activities, and savour fresh seafood during a peaceful coastal getaway.</p>
                        </div>
                    </div>
                    <div class="tour-footer">
                        <div><span style="font-size:11px;color:#6b7280;">FROM</span><br><strong>RM320.00/pax</strong></div>
                        <div>
                            <button class="btn btn-secondary btn-sm" onclick="openDetails('Port Dickson Beach Escape','Port Dickson, Negeri Sembilan',320,'1 Day','Relax by the beach, enjoy swimming and seaside activities.','8:00 AM - Hotel Pickup\n9:00 AM - Blue Lagoon Beach\n2:00 PM - Seafood Lunch')">Details</button>
                            <button class="btn btn-primary btn-sm" onclick="openBook('Port Dickson Beach Escape',320)">Book Now</button>
                        </div>
                    </div>
                </div>

                <div class="tour-card">
                    <div>
                        <div class="tour-img-box">Nature &amp; Adventure</div>
                        <div class="tour-body">
                            <h3>FRIM Rainforest Adventure</h3>
                            <p style="font-size:12px;color:#6b7280;margin-bottom:8px;">FRIM, Kepong, Selangor</p>
                            <p style="font-size:13px;">Reconnect with nature on a guided rainforest adventure through FRIM.</p>
                        </div>
                    </div>
                    <div class="tour-footer">
                        <div><span style="font-size:11px;color:#6b7280;">FROM</span><br><strong>RM280.00/pax</strong></div>
                        <div>
                            <button class="btn btn-secondary btn-sm" onclick="openDetails('FRIM Rainforest Adventure','FRIM, Kepong, Selangor',280,'1 Day','Guided rainforest adventure through FRIM.','8:30 AM - Hotel Pickup\n9:30 AM - Canopy Walk\n1:00 PM - Lunch')">Details</button>
                            <button class="btn btn-primary btn-sm" onclick="openBook('FRIM Rainforest Adventure',280)">Book Now</button>
                        </div>
                    </div>
                </div>

                <div class="tour-card">
                    <div>
                        <div class="tour-img-box">City &amp; Sightseeing</div>
                        <div class="tour-body">
                            <h3>Kuala Lumpur City Highlights</h3>
                            <p style="font-size:12px;color:#6b7280;margin-bottom:8px;">Kuala Lumpur</p>
                            <p style="font-size:13px;">Discover Kuala Lumpur's iconic landmarks and experience the city's rich blend of modern architecture, history, and culture.</p>
                        </div>
                    </div>
                    <div class="tour-footer">
                        <div><span style="font-size:11px;color:#6b7280;">FROM</span><br><strong>RM350.00/pax</strong></div>
                        <div>
                            <button class="btn btn-secondary btn-sm" onclick="openDetails('Kuala Lumpur City Highlights','Kuala Lumpur',350,'1 Day (8 Hours)','Discover Kuala Lumpur iconic landmarks.','9:00 AM - Hotel Pickup\n9:30 AM - Petronas Twin Towers\n5:00 PM - Return to hotel')">Details</button>
                            <button class="btn btn-primary btn-sm" onclick="openBook('Kuala Lumpur City Highlights',350)">Book Now</button>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </main>
</div>

<!-- Package Details Modal (UCD180 Frame 2) -->
<div id="tourDetailsModal" class="modal-overlay">
    <div class="modal-box">
        <div class="tour-img-box" style="margin-bottom:12px;">Tour Photo</div>
        <h3 id="dTitle"></h3>
        <p id="dLoc" style="font-size:12px;color:#6b7280;margin-bottom:10px;"></p>
        <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px;margin-bottom:12px;">
            <div class="stat-card" style="padding:10px;margin:0;"><small>PRICE</small><br><strong id="dPrice"></strong></div>
            <div class="stat-card" style="padding:10px;margin:0;"><small>DURATION</small><br><strong id="dDur"></strong></div>
            <div class="stat-card" style="padding:10px;margin:0;"><small>RATING</small><br><strong>New</strong></div>
        </div>
        <p><strong>Overview</strong></p>
        <p id="dDesc" style="font-size:13px;margin-bottom:10px;"></p>
        <p><strong>Itinerary</strong></p>
        <div id="dItin" class="panel-card" style="padding:10px;background:#f9fafb;white-space:pre-line;font-size:13px;"></div>
        <div style="text-align:right;">
            <button class="btn btn-secondary" onclick="toggleModal('tourDetailsModal', false)">Close</button>
            <button class="btn btn-primary" onclick="toggleModal('tourDetailsModal', false); openBook(document.getElementById('dTitle').innerText, unitPrice);">Book Now</button>
        </div>
    </div>
</div>

<!-- Confirm Your Booking Modal (UCD200 & UCD210) -->
<div id="bookModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Confirm Your Booking</h3>
        <p id="bTourName" style="font-size:13px;color:#1e5641;font-weight:600;margin-bottom:12px;"></p>
        <form onsubmit="event.preventDefault(); if(confirm('Before you confirm: Upload your payment receipt within the deadline, you have 2 tries to upload a valid receipt, and cancellation refund depends on days left before the tour. Proceed?')) { alert('Booking created (UI preview).'); toggleModal('bookModal', false); window.location.href='my-bookings.jsp'; }">
            <div class="form-group">
                <label>Select Tour Date* (Pick an available date)</label>
                <input type="date" class="form-control" value="2026-12-08" required>
            </div>
            <div class="form-group">
                <label>Num of Pax*</label>
                <input type="number" id="bPax" class="form-control" value="2" min="1" max="15" oninput="updateTotal()" required>
            </div>
            <div class="form-group">
                <label>Hotel Name*</label>
                <input type="text" class="form-control" placeholder="E.g., Shangri-La Kuala Lumpur" required>
            </div>
            <div class="form-group">
                <label>Pickup Details &amp; Address*</label>
                <input type="text" class="form-control" placeholder="Hotel Lobby" required>
            </div>
            <div class="form-group">
                <label>Special Requests</label>
                <input type="text" class="form-control" placeholder="Dietary restrictions, wheelchair access, child seats...">
            </div>
            <div style="background:#f3f4f6;padding:12px;border-radius:8px;display:flex;justify-content:space-between;align-items:center;margin-bottom:14px;">
                <span>Estimated Total</span>
                <strong id="bTotal" style="font-size:18px;color:#1e5641;">RM700.00</strong>
            </div>
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('bookModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Confirm &amp; Book</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>
