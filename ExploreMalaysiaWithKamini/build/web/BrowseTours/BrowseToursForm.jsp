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
    // Escapes text before it is written into the page, so names with < > & ' " display safely
    private String h(Object o) {
        if (o == null) return "";
        String s = o.toString();
        StringBuilder sb = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '<': sb.append("&lt;"); break;
                case '>': sb.append("&gt;"); break;
                case '&': sb.append("&amp;"); break;
                case '"': sb.append("&quot;"); break;
                case '\'': sb.append("&#39;"); break;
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
<%
    String[] CATEGORIES = {"Nature & Adventure", "Beach & Island", "City & Sightseeing", "Cultural & Heritage"};
    String selCategory = request.getAttribute("category") != null ? request.getAttribute("category").toString() : "";
    String selSort = request.getAttribute("sort") != null ? request.getAttribute("sort").toString() : "NEWEST";
    List<Schedule> scheds = (List<Schedule>) request.getAttribute("schedules");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Browse Tours - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <style>
        .slots-pill {
            display: inline-block;
            margin-top: 8px;
            padding: 3px 9px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            background: #ecfdf5;
            color: #065f46;
            border: 1px solid #a7f3d0;
        }
        .slots-pill.sold-out {
            background: #fef2f2;
            color: #991b1b;
            border-color: #fecaca;
        }
    </style>
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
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
        let currentTour = null;
        function openTourDetails(btn) {
            const d = btn.dataset;
            currentTour = btn;
            document.getElementById('tdTitle').innerText = d.name;
            document.getElementById('tdLoc').innerText = d.dest;
            document.getElementById('tdPrice').innerText = 'RM' + Number(d.price).toFixed(2) + ' per person';
            document.getElementById('tdDur').innerText = d.dur;
            document.getElementById('tdCat').innerText = d.cat;
            document.getElementById('tdSlots').innerText = d.slotsLabel || 'Check dates';
            document.getElementById('tdDesc').innerText = d.desc;
            document.getElementById('tdItin').innerText = d.itin;
            toggleModal('tourDetailsModal', true);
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
                <li><a href="<%= request.getContextPath() %>/ReviewForm">Reviews and Feedback</a></li>
            </ul>
        </div>
        <div class="sidebar-footer">
            <a href="<%= request.getContextPath() %>/ProfileForm"
               class="nav-link"
               style="display:block;padding:10px 12px;margin-bottom:8px;border-radius:8px;text-decoration:none;font-weight:600;">
                <div>Profile</div>
                <small style="display:block;font-weight:400;opacity:0.8;">
                    <%= session.getAttribute("userName") != null ? escHtml(session.getAttribute("userName").toString()) : "Customer" %> · Traveller Account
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
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <form class="panel-card filter-bar" action="<%= request.getContextPath() %>/BrowseToursForm" method="get">
                <input type="text" name="search" class="form-control" style="flex:1;min-width:220px;" placeholder="Search destinations or tour name" value="<%= h(request.getAttribute("search")) %>">
                <select name="category" class="form-control" style="max-width:200px;">
                    <option value="">All categories</option>
                    <% for (String c : CATEGORIES) { %>
                        <option value="<%= h(c) %>" <%= c.equalsIgnoreCase(selCategory) ? "selected" : "" %>><%= h(c) %></option>
                    <% } %>
                </select>
                <select name="sort" class="form-control" style="max-width:180px;">
                    <option value="NEWEST" <%= "NEWEST".equals(selSort) ? "selected" : "" %>>Latest added</option>
                    <option value="PRICE_ASC" <%= "PRICE_ASC".equals(selSort) ? "selected" : "" %>>Price: low to high</option>
                    <option value="PRICE_DESC" <%= "PRICE_DESC".equals(selSort) ? "selected" : "" %>>Price: high to low</option>
                </select>
                <button type="submit" class="btn btn-primary">Search</button>
                <a href="<%= request.getContextPath() %>/BrowseToursForm" class="btn btn-secondary">Clear</a>
            </form>

            <div class="tours-grid">
            <%
                List<TourPackage> pkgs = (List<TourPackage>) request.getAttribute("packages");
                if (pkgs != null && !pkgs.isEmpty()) {
                    for (TourPackage p : pkgs) {
                        String price = p.getPrice() != null ? p.getPrice().toPlainString() : "0";
                        int totalSlotsLeft = 0;
                        int activeDates = 0;
                        if (scheds != null) {
                            for (Schedule sc : scheds) {
                                if (p.getPackageId() != null && p.getPackageId().equals(sc.getPackageId())
                                        && "ACTIVE".equalsIgnoreCase(sc.getStatus())) {
                                    int left = Math.max(0, sc.getCapacity() - sc.getBookedCount());
                                    totalSlotsLeft += left;
                                    if (left > 0) activeDates++;
                                }
                            }
                        }
                        String slotsLabel = totalSlotsLeft > 0
                            ? (totalSlotsLeft + " slots left across " + activeDates + (activeDates == 1 ? " date" : " dates"))
                            : "Sold out";
            %>
                <div class="tour-card">
                    <div>
                       <% if (p.getImageURL() != null && p.getImageURL().startsWith("Pic/")) { %>
                        <img class="tour-img-box" style="width:100%; object-fit:cover; display:block;"
                             src="<%= request.getContextPath() %>/<%= h(p.getImageURL()) %>" alt="<%= h(p.getCategory()) %>">
                    <% } else { %>
                        <div class="tour-img-box"><%= h(p.getCategory()) %></div>
                    <% } %>
                        <div class="tour-body">
                            <h3><%= h(p.getTourName()) %></h3>
                            <p class="muted small" style="margin-bottom:8px;"><%= h(p.getDestination()) %> · <%= h(p.getDuration()) %></p>
                            <p style="font-size:13px;"><%= h(p.getDescription()) %></p>
                            <span class="slots-pill <%= totalSlotsLeft == 0 ? "sold-out" : "" %>"><%= h(slotsLabel) %></span>
                        </div>
                    </div>
                    <div class="tour-footer">
                        <div><span class="muted small">From</span><br><strong>RM<%= money(p.getPrice()) %>/pax</strong></div>
                        <div>
                            <button type="button" class="btn btn-secondary btn-sm"
                                    data-id="<%= h(p.getPackageId()) %>" data-name="<%= h(p.getTourName()) %>"
                                    data-dest="<%= h(p.getDestination()) %>" data-price="<%= price %>"
                                    data-dur="<%= h(p.getDuration()) %>" data-cat="<%= h(p.getCategory()) %>"
                                    data-slots-label="<%= h(slotsLabel) %>"
                                    data-desc="<%= h(p.getDescription()) %>" data-itin="<%= h(p.getItinerary()) %>"
                                    onclick="openTourDetails(this)">Details</button>
                            <button type="button" class="btn btn-primary btn-sm"
                                    data-id="<%= h(p.getPackageId()) %>" data-name="<%= h(p.getTourName()) %>" data-price="<%= price %>"
                                    onclick="openAddBookingForTour(this)" <%= totalSlotsLeft == 0 ? "disabled" : "" %>><%= totalSlotsLeft == 0 ? "Sold Out" : "Book Now" %></button>
                        </div>
                    </div>
                </div>
            <%
                    }
                } else {
            %>
                <div class="panel-card empty-state">
                    <h3>No tours match your search</h3>
                    <p class="muted">Try another destination or clear the filters.</p>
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
        <h3 id="tdTitle"></h3>
        <p id="tdLoc" class="muted"></p>
        <dl class="detail-list">
            <dt>Price</dt><dd id="tdPrice"></dd>
            <dt>Duration</dt><dd id="tdDur"></dd>
            <dt>Category</dt><dd id="tdCat"></dd>
            <dt>Availability</dt><dd id="tdSlots"></dd>
        </dl>
        <p><strong>Overview</strong></p>
        <p id="tdDesc" style="font-size:13px;margin-bottom:10px;"></p>
        <p><strong>Itinerary</strong></p>
        <div id="tdItin" class="text-box"></div>
        <div class="modal-actions">
            <button type="button" class="btn btn-secondary" onclick="toggleModal('tourDetailsModal', false)">Close</button>
            <button type="button" class="btn btn-primary" onclick="toggleModal('tourDetailsModal', false); openAddBookingForTour(currentTour);">Book Now</button>
        </div>
    </div>
</div>

<script>
    window.SPORTIFY_SCHEDULES = [
    <%
        if (scheds != null) {
            for (int i = 0; i < scheds.size(); i++) {
                Schedule sc = scheds.get(i);
                int seats = Math.max(0, sc.getCapacity() - sc.getBookedCount());
                String status = sc.getStatus() != null ? sc.getStatus().toUpperCase() : "ACTIVE";
                String dateStr = sc.getTourDate() != null ? sc.getTourDate().toString() : "";
                String timeStr = sc.getStartTime() != null ? sc.getStartTime() : "";
                if (i > 0) out.print(",");
    %>
        {
            scheduleId: "<%= h(sc.getScheduleId()) %>",
            packageId: "<%= h(sc.getPackageId()) %>",
            date: "<%= h(dateStr) %>",
            startTime: "<%= h(timeStr) %>",
            seatsLeft: <%= seats %>,
            status: "<%= h(status) %>"
        }
    <%
            }
        }
    %>
    ];
</script>

<jsp:include page="/BrowseTours/AddBookingForm.jsp" />
</body>
</html>