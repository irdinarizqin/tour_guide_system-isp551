<%-- 
    Document   : CBookingForm
    Created on : Dec 3, 2026, 3:36:52 PM
    Author     : irdin
--%>

<%@page import="java.math.BigDecimal"%>
<%@page import="model.Booking"%>
<%@page import="model.Refund"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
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
        if (s.equals("CONFIRMED") || s.equals("COMPLETED") || s.equals("ACTIVE") || s.equals("APPROVED") || s.equals("REFUNDED")) return "badge-confirmed";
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
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Bookings - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        function toggleActionMenu(e, btn) {
            e.stopPropagation();
            const menu = btn.nextElementSibling;
            const isOpen = menu.classList.contains('open');
            closeAllActionMenus();
            if (!isOpen) {
                menu.classList.add('open');
            }
        }
        function closeAllActionMenus() {
            document.querySelectorAll('.action-menu-dropdown.open').forEach(function (m) {
                m.classList.remove('open');
            });
        }
        // Close a modal by clicking the dark background or pressing Esc
        document.addEventListener('click', function (e) {
            if (!e.target.closest('.action-menu-wrap')) {
                closeAllActionMenus();
            }
            if (e.target.classList && e.target.classList.contains('modal-overlay')) {
                e.target.style.display = 'none';
            }
        });
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                closeAllActionMenus();
                document.querySelectorAll('.modal-overlay').forEach(function (m) { m.style.display = 'none'; });
            }
        });
        function showTab(tab, el) {
            document.querySelectorAll('.tab-item').forEach(function (t) { t.classList.remove('active'); });
            el.classList.add('active');
            document.querySelectorAll('.booking-card').forEach(function (card) {
                card.style.display = (tab === 'all' || card.dataset.tab === tab) ? '' : 'none';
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
                <li><a href="<%= request.getContextPath() %>/CustomerDashboard">Dashboard</a></li>
                <li><a href="<%= request.getContextPath() %>/BrowseToursForm">Browse Tours</a></li>
                <li><a href="<%= request.getContextPath() %>/CBookingForm" class="active">My Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/ReviewForm">Reviews and Feedback</a></li>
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
            <p>Pay, change or cancel your tours</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <%
                List<Booking> bookings = (List<Booking>) request.getAttribute("bookings");
                Map<String, String> paymentState = (Map<String, String>) request.getAttribute("paymentState");
                Map<String, Refund> refundMap = (Map<String, Refund>) request.getAttribute("refundMap");
                int upcoming = 0, completed = 0, closed = 0;
                if (bookings != null) {
                    for (Booking b : bookings) {
                        Refund r = refundMap != null ? refundMap.get(b.getBookingId()) : null;
                        String rawSt = b.getStatus() != null ? b.getStatus().toUpperCase() : "";
                        String st = ("REFUNDED".equals(rawSt) || (r != null && "APPROVED".equalsIgnoreCase(r.getStatus())))
                                ? "REFUNDED" : rawSt;
                        if ("PENDING".equals(st) || "CONFIRMED".equals(st)) upcoming++;
                        else if ("COMPLETED".equals(st)) completed++;
                        else closed++;
                    }
                }
            %>

            <div class="tabs">
                <span class="tab-item active" onclick="showTab('all', this)">All (<%= bookings != null ? bookings.size() : 0 %>)</span>
                <span class="tab-item" onclick="showTab('upcoming', this)">Confirmed (<%= upcoming %>)</span>
                <span class="tab-item" onclick="showTab('closed', this)">Cancelled (<%= closed %>)</span>
            </div>

            <%
                if (bookings != null && !bookings.isEmpty()) {
                    for (Booking b : bookings) {
                        String rawSt = b.getStatus() != null ? b.getStatus().toUpperCase() : "PENDING";
                        Refund refund = refundMap != null ? refundMap.get(b.getBookingId()) : null;
                        boolean isRefunded = "REFUNDED".equals(rawSt)
                                || (refund != null && "APPROVED".equalsIgnoreCase(refund.getStatus()));
                        String st = isRefunded ? "REFUNDED" : rawSt;
                        String tab = ("PENDING".equals(st) || "CONFIRMED".equals(st)) ? "upcoming" : ("COMPLETED".equals(st) ? "completed" : "closed");
                        String pay = paymentState != null ? paymentState.get(b.getBookingId()) : null;
                        BigDecimal amt = b.getTotalPrice() != null ? b.getTotalPrice() : BigDecimal.ZERO;
                        boolean upcomingTrip = "PENDING".equals(st) || "CONFIRMED".equals(st);
                        boolean cancelledByAdmin = "CANCELLED".equals(rawSt) && "ADMIN".equalsIgnoreCase(b.getCancelledBy());
                        boolean canCancelPending = "PENDING".equals(st) && !"TO CHECK".equals(pay);
                        boolean isPaid = "CONFIRMED".equalsIgnoreCase(pay) || "APPROVED".equalsIgnoreCase(pay);
                        boolean hasNeedBankRefund = refund != null && "NEED BANK".equalsIgnoreCase(refund.getStatus());
                        boolean showChooseDateOrRefund = cancelledByAdmin && !isRefunded && (refund == null || hasNeedBankRefund);
            %>
                <div class="panel-card booking-card" data-tab="<%= tab %>">
                    <div class="booking-main">
                        <% if (b.getImageURL() != null && b.getImageURL().startsWith("Pic/")) { %>
                        <img class="tour-img-box booking-thumb" style="object-fit:cover;"
                             src="<%= request.getContextPath() %>/<%= h(b.getImageURL()) %>" alt="Tour">
                        <% } else { %>
                            <div class="tour-img-box booking-thumb">Tour</div>
                        <% } %>
                        <div>
                            <span class="badge <%= badge(st) %>"><%= label(st) %></span>
                            <% if (showChooseDateOrRefund) { %>
                                <span class="badge badge-pending">Action required</span>
                            <% } %>
                            <% if ("PENDING".equals(st) && "TO CHECK".equals(pay)) { %>
                                <span class="badge badge-neutral">Receipt being checked</span>
                            <% } else if ("PENDING".equals(st) && "NOT ACCEPTED".equals(pay)) { %>
                                <span class="badge badge-cancelled">Receipt rejected, please upload again</span>
                            <% } %>
                            <% if (hasNeedBankRefund) { %>
                                <span class="badge badge-pending">Refund needs your bank details</span>
                            <% } %>
                            <h3 style="margin:6px 0 4px;"><%= h(b.getPackageName()) %></h3>
                            <p class="booking-meta">
                                <span><strong>Tour date:</strong> <%= h(b.getTourDate()) %></span>
                                <span><strong>Ref:</strong> <%= h(b.getBookingId()) %></span>
                                <span><strong>People:</strong> <%= b.getNumberOfParticipants() %></span>
                                <span><strong>Total:</strong> RM<%= money(amt) %></span>
                            </p>
                        </div>
                    </div>
                    <div class="booking-actions">
                        <button type="button" class="btn btn-secondary btn-sm"
                                data-id="<%= h(b.getBookingId()) %>" data-pkg="<%= h(b.getPackageName()) %>"
                                data-schedule="<%= h(b.getScheduleId()) %>"
                                data-date="<%= h(b.getTourDate()) %>" data-pax="<%= b.getNumberOfParticipants() %>"
                                data-amount="<%= money(amt) %>" data-status="<%= label(st) %>" data-raw-status="<%= h(st) %>"
                                data-hotel="<%= h(b.getHotelName()) %>" data-pickup="<%= h(b.getPickupDetails()) %>"
                                data-req="<%= h(b.getSpecialRequests()) %>" data-booked="<%= h(b.getBookingDate()) %>"
                                data-editable="<%= upcomingTrip ? "true" : "false" %>"
                                onclick="openCViewBooking(this)">View Details</button>

                        <% if (showChooseDateOrRefund) { %>
                            <button type="button" class="btn btn-primary btn-sm"
                                    data-id="<%= h(b.getBookingId()) %>" data-pkg="<%= h(b.getPackageName()) %>"
                                    data-schedule="<%= h(b.getScheduleId()) %>" data-pax="<%= b.getNumberOfParticipants() %>"
                                    data-amount="<%= money(amt) %>" data-paid="<%= isPaid ? "true" : "false" %>"
                                    data-reason=""
                                    onclick="openRescheduleRefund(this)">Choose Date or Refund</button>
                        <% } %>

                        <% if (canCancelPending) { %>
                            <button type="button" class="btn btn-primary btn-sm"
                                    data-id="<%= h(b.getBookingId()) %>" data-pkg="<%= h(b.getPackageName()) %>" data-amount="<%= money(amt) %>"
                                    onclick="openPayNow(this)">Pay Now</button>
                        <% } %>

                        <% if ("COMPLETED".equals(st)) {
                       java.util.Set<?> reviewed = (java.util.Set<?>) request.getAttribute("reviewed");
                       boolean done = reviewed != null && reviewed.contains(b.getBookingId()); %>
                        <a href="<%= request.getContextPath() %>/ReviewForm"
                       class="btn btn-sm <%= done ? "btn-secondary" : "btn-primary" %>"><%= done ? "View My Review" : "Write a Review" %></a>
                        <% } %>

                        <% if (canCancelPending || refund != null) { %>
                            <div class="action-menu-wrap">
                                <button type="button" class="btn btn-secondary btn-sm action-menu-btn"
                                        aria-label="More booking actions" onclick="toggleActionMenu(event, this)">&#8942;</button>
                                <div class="action-menu-dropdown">
                                    <% if (canCancelPending) { %>
                                        <button type="button" class="action-menu-item"
                                                data-id="<%= h(b.getBookingId()) %>" data-pkg="<%= h(b.getPackageName()) %>"
                                                onclick="closeAllActionMenus(); openCancelBooking(this);">Cancel Booking</button>
                                    <% } %>
                                    <% if (refund != null) { %>
                                        <button type="button" class="action-menu-item"
                                                data-id="<%= h(b.getBookingId()) %>" data-pkg="<%= h(b.getPackageName()) %>"
                                                data-refund="<%= h(refund.getRefundId()) %>" data-amount="<%= money(refund.getAmount()) %>"
                                                data-status="<%= h(refund.getStatus() != null ? refund.getStatus().toUpperCase() : "") %>"
                                                data-reason="<%= h(refund.getReason()) %>" data-requested="<%= h(refund.getRequestedDate()) %>"
                                                data-bank="<%= h(refund.getBankName()) %>" data-holder="<%= h(refund.getAccountHolder()) %>"
                                                data-acct="<%= h(refund.getAccountNumber()) %>"
                                                data-transfer-ref="<%= h(refund.getTransferReference()) %>"
                                                data-transferred-date="<%= h(refund.getTransferredDate()) %>"
                                                data-proof="<%= h(refund.getProofPath()) %>"
                                                onclick="closeAllActionMenus(); openRefundReceipt(this);">View Refund Receipt</button>
                                    <% } %>
                                </div>
                            </div>
                        <% } %>
                    </div>
                </div>
            <%
                    }
                } else {
            %>
                <div class="panel-card empty-state">
                    <h3>No bookings yet</h3>
                    <p class="muted">When you book a tour, it will show up here.</p>
                    <a href="<%= request.getContextPath() %>/BrowseToursForm" class="btn btn-primary" style="margin-top:12px;">Browse Tours</a>
                </div>
            <%
                }
            %>
        </div>
    </main>
</div>

<jsp:include page="/MyBooking/CViewBookingForm.jsp" />
<jsp:include page="/MyBooking/CUpdateBookingForm.jsp" />
<jsp:include page="/MyBooking/CancelBookingForm.jsp" />
<jsp:include page="/MyBooking/PayNowForm.jsp" />
<jsp:include page="/MyBooking/RescheduleRefundForm.jsp" />
<jsp:include page="/MyBooking/ViewRefundReceipt.jsp" />
</body>
</html>
