<%-- 
    Document   : BrowseToursForm
    Created on : Dec 3, 2026, 3:36:02 PM
    Author     : irdin
--%>

<%@page import="model.TourPackage"%>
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
    <title>Browse Tours - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        let unitPrice = 350;
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        function openDetails(title, loc, price, dur, desc, itin) {
            document.getElementById('dTitle').innerText = title;
            document.getElementById('dLoc').innerText = loc;
            document.getElementById('dPrice').innerText = 'RM' + Number(price).toFixed(2);
            document.getElementById('dDur').innerText = dur;
            document.getElementById('dDesc').innerText = desc;
            document.getElementById('dItin').innerText = itin;
            toggleModal('tourDetailsModal', true);
        }
        function openBook(title, price) {
            unitPrice = Number(price);
            document.getElementById('bUnitPrice').value = unitPrice;
            document.getElementById('bTourName').innerText = 'Tour: ' + title;
            document.getElementById('bPax').value = 2;
            updateTotal();
            toggleModal('bookModal', true);
        }
        function updateTotal() {
            const pax = parseInt(document.getElementById('bPax').value || 1, 10);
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
                <li><a href="<%= request.getContextPath() %>/CustomerDashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/BrowseToursForm" class="active">Browse Tours</a></li>
                <li><a href="<%= request.getContextPath() %>/CBookingForm">My Bookings</a></li>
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
            <h1>Browse Tours</h1>
            <p>Find the perfect tour for your next adventure</p>
        </header>

        <div class="content-area">
            <form class="panel-card" style="display:flex;gap:12px;align-items:center;flex-wrap:wrap;" action="<%= request.getContextPath() %>/BrowseToursForm" method="get">
                <input type="text" name="search" value="<%= escHtml(request.getParameter("search")) %>" class="form-control" style="flex:1;min-width:220px;" placeholder="Search destinations or tour name...">
                <select name="sort" class="form-control" style="max-width:180px;">
                    <option value="NEWEST" <%= "NEWEST".equals(request.getParameter("sort")) ? "selected" : "" %>>Latest Added</option>
                    <option value="PRICE_ASC" <%= "PRICE_ASC".equals(request.getParameter("sort")) ? "selected" : "" %>>Price: Low to High</option>
                    <option value="PRICE_DESC" <%= "PRICE_DESC".equals(request.getParameter("sort")) ? "selected" : "" %>>Price: High to Low</option>
                </select>
                <button type="submit" class="btn btn-primary">Search</button>
                <a href="<%= request.getContextPath() %>/BrowseToursForm" class="btn btn-secondary">Clear Filters</a>
            </form>

            <div class="tours-grid">
            <%
                List<TourPackage> pkgs = (List<TourPackage>) request.getAttribute("packages");
                if (pkgs != null && !pkgs.isEmpty()) {
                    for (TourPackage p : pkgs) {
            %>
                <div class="tour-card">
                    <div>
                        <div class="tour-img-box"><%= escHtml(p.getCategory()) %></div>
                        <div class="tour-body">
                            <h3><%= escHtml(p.getTourName()) %></h3>
                            <p style="font-size:12px;color:#6b7280;margin-bottom:8px;"><%= escHtml(p.getDestination()) %></p>
                            <p style="font-size:13px;"><%= escHtml(p.getDescription()) %></p>
                        </div>
                    </div>
                    <div class="tour-footer">
                        <div><span style="font-size:11px;color:#6b7280;">FROM</span><br><strong>RM<%= escHtml(String.valueOf(p.getPrice())) %>/pax</strong></div>
                        <div>
                            <button type="button" class="btn btn-secondary btn-sm"
                                    onclick="openDetails('<%= escJs(p.getTourName()) %>','<%= escJs(p.getDestination()) %>','<%= escJs(String.valueOf(p.getPrice())) %>','<%= escJs(p.getDuration()) %>','<%= escJs(p.getDescription()) %>','<%= escJs(p.getItinerary()) %>')">Details</button>
                            <button type="button" class="btn btn-primary btn-sm"
                                    onclick="openBook('<%= escJs(p.getTourName()) %>','<%= escJs(String.valueOf(p.getPrice())) %>')">Book Now</button>
                        </div>
                    </div>
                </div>
            <%
                    }
                } else {
            %>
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
                            <button type="button" class="btn btn-secondary btn-sm" onclick="openDetails('Port Dickson Beach Escape','Port Dickson, Negeri Sembilan',320,'1 Day','Relax by the beach, enjoy swimming and seaside activities.','8:00 AM - Hotel Pickup\n9:00 AM - Blue Lagoon Beach\n2:00 PM - Seafood Lunch')">Details</button>
                            <button type="button" class="btn btn-primary btn-sm" onclick="openBook('Port Dickson Beach Escape',320)">Book Now</button>
                        </div>
                    </div>
                </div>
            <%
                }
            %>
            </div>
        </div>
    </main>
</div>

<div id="tourDetailsModal" class="modal-overlay">
    <div class="modal-box">
        <div class="tour-img-box" style="margin-bottom:12px;">Tour Photo</div>
        <h3 id="dTitle"></h3>
        <p id="dLoc" style="font-size:12px;color:#6b7280;margin-bottom:10px;"></p>
        <div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px;margin-bottom:12px;">
            <div class="stat-card" style="padding:10px;margin:0;"><small>PRICE</small><br><strong id="dPrice"></strong></div>
            <div class="stat-card" style="padding:10px;margin:0;"><small>DURATION</small><br><strong id="dDur"></strong></div>
            <div class="stat-card" style="padding:10px;margin:0;"><small>RATING</small><br><strong>4.0 / 5</strong></div>
        </div>
        <p><strong>Overview</strong></p>
        <p id="dDesc" style="font-size:13px;margin-bottom:10px;"></p>
        <p><strong>Itinerary</strong></p>
        <div id="dItin" class="panel-card" style="padding:10px;background:#f9fafb;white-space:pre-line;font-size:13px;"></div>
        <div style="text-align:right;">
            <button type="button" class="btn btn-secondary" onclick="toggleModal('tourDetailsModal', false)">Close</button>
            <button type="button" class="btn btn-primary" onclick="toggleModal('tourDetailsModal', false); openBook(document.getElementById('dTitle').innerText, unitPrice);">Book Now</button>
        </div>
    </div>
</div>

<div id="bookModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Confirm Your Booking</h3>
        <p id="bTourName" style="font-size:13px;color:#1e5641;font-weight:600;margin-bottom:12px;"></p>
        <form action="<%= request.getContextPath() %>/CBookingForm" method="post">
            <input type="hidden" name="action" value="create">
            <input type="hidden" name="unitPrice" id="bUnitPrice" value="350">
            <div class="form-group">
                <label>Select Schedule*</label>
                <select name="scheduleId" class="form-control">
                <%
                    List<Schedule> scheds = (List<Schedule>) request.getAttribute("schedules");
                    if (scheds != null && !scheds.isEmpty()) {
                        for (Schedule sc : scheds) {
                %>
                    <option value="<%= escHtml(sc.getScheduleId()) %>"><%= escHtml(sc.getScheduleId()) %> — <%= escHtml(sc.getPackageName()) %> (<%= escHtml(String.valueOf(sc.getTourDate())) %>)</option>
                <%
                        }
                    } else {
                %>
                    <option value="SCH001">SCH001 — 21 July 2026</option>
                <%
                    }
                %>
                </select>
            </div>
            <div class="form-group">
                <label>Num of Pax*</label>
                <input type="number" name="pax" id="bPax" class="form-control" value="2" min="1" max="15" oninput="updateTotal()" required>
            </div>
            <div class="form-group">
                <label>Hotel Name*</label>
                <input type="text" name="hotelName" class="form-control" placeholder="E.g., Shangri-La Kuala Lumpur" required>
            </div>
            <div class="form-group">
                <label>Pickup Details &amp; Address*</label>
                <input type="text" name="pickupDetails" class="form-control" placeholder="Hotel Lobby" required>
            </div>
            <div class="form-group">
                <label>Special Requests</label>
                <input type="text" name="specialRequests" class="form-control" placeholder="Dietary restrictions, wheelchair access, child seats...">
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