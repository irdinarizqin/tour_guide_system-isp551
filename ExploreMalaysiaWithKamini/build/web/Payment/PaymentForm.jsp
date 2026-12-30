<%-- 
    Document   : PaymentForm
    Created on : Dec 3, 2026, 3:34:18 PM
    Author     : irdin
--%>

<%@page import="model.Booking"%>
<%@page import="model.Payment"%>
<%@page import="model.Receipt"%>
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
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Payments - Explore Malaysia with Kamini</title>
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
                <li><a href="<%= request.getContextPath() %>/PaymentForm" class="active">Payments</a></li>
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
            <h1>Payments</h1>
            <p>Check payment receipts and transfer refunds</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <%
                List<Payment> payments = (List<Payment>) request.getAttribute("payments");
                List<Booking> notPaid = (List<Booking>) request.getAttribute("notPaid");
                Map<String, Receipt> receiptMap = (Map<String, Receipt>) request.getAttribute("receiptMap");
                Map<String, Booking> bookingMap = (Map<String, Booking>) request.getAttribute("bookingMap");
                Map<String, Integer> counts = (Map<String, Integer>) request.getAttribute("counts");
                Map<String, Integer> attempts = (Map<String, Integer>) request.getAttribute("attempts");
                boolean showNotPaid = "NOT PAID".equalsIgnoreCase(String.valueOf(request.getAttribute("filterStatus")));
                int waiting = notPaid == null ? 0 : notPaid.size();
                int toCheck = counts == null ? 0 : counts.getOrDefault("TO CHECK", 0);
            %>
            <% if (waiting > 0) { %><div class="alert-banner alert-red"><%= waiting %> booking(s) still waiting for the customer to submit a payment receipt.</div><% } %>
            <% if (toCheck > 0) { %><div class="alert-banner alert-yellow"><%= toCheck %> payment(s) awaiting verification.</div><% } %>

            <div class="tabs">
                <a href="<%= request.getContextPath() %>/PaymentForm" class="tab-item active">Receipts</a>
                <a href="<%= request.getContextPath() %>/RefundForm" class="tab-item">Refunds (<%= request.getAttribute("refundCount") %>)</a>
            </div>

            <div class="page-actions">
                <jsp:include page="/Payment/FilterPaymentForm.jsp" />
            </div>

            <div class="panel-card">
                <table>
                    <thead>
                        <tr><th>Payment ID</th><th>Booking</th><th>Customer</th><th>Tour</th><th>Amount</th><th>Receipt</th><th>Status</th><th>Action</th></tr>
                    </thead>
                    <tbody>
            <% if (showNotPaid && notPaid != null) {
                   for (Booking b : notPaid) { %>
                <tr class="pay-card">
                    <td>-</td>
                    <td><%= h(b.getBookingId()) %></td>
                    <td><%= h(b.getCustomerName()) %></td>
                    <td><%= h(b.getPackageName()) %></td>
                    <td>RM<%= money(b.getTotalPrice()) %></td>
                    <td>-</td>
                    <td><span class="badge badge-pending">Not paid yet</span></td>
                    <td><span class="muted small">Waiting for receipt</span></td>
                </tr>
            <%     }
               } else if (payments != null) {
                   for (Payment p : payments) {
                       Booking b = bookingMap != null ? bookingMap.get(p.getBookingId()) : null;
                       Receipt r = receiptMap != null ? receiptMap.get(p.getPaymentId()) : null;
                       String st = p.getStatus() == null ? "" : p.getStatus().toUpperCase();
                       boolean check = "TO CHECK".equals(st);
                       String stText = check ? "To Check" : ("NOT ACCEPTED".equals(st) ? "Not accepted" : label(st));
                       String file = r != null && r.getFilePath() != null ? r.getFilePath() : "";
            %>
                <tr class="pay-card">
                    <td><%= h(p.getPaymentId()) %></td>
                    <td><%= h(p.getBookingId()) %></td>
                    <td><%= h(b != null ? b.getCustomerName() : "") %></td>
                    <td><%= h(b != null ? b.getPackageName() : "") %></td>
                    <td>RM<%= money(p.getAmount()) %></td>
                    <td><% if (!file.isEmpty()) { %><a href="<%= request.getContextPath() %>/<%= h(file) %>" target="_blank">Open receipt</a><% } else { %>-<% } %></td>
                    <td>
                        <span class="badge <%= badge(st) %>"><%= stText %></span>
                        <% if ("NOT ACCEPTED".equals(st) && p.getRejectionReason() != null) { %><div class="muted small"><%= h(p.getRejectionReason()) %></div><% } %>
                    </td>
                    <td>
                    <button type="button" class="btn <%= check ? "btn-primary" : "btn-secondary" %> btn-sm"
                            data-id="<%= h(p.getPaymentId()) %>" data-booking="<%= h(p.getBookingId()) %>"
                            data-cust="<%= h(b != null ? b.getCustomerName() : "") %>" data-pkg="<%= h(b != null ? b.getPackageName() : "") %>"
                            data-amount="<%= money(p.getAmount()) %>" data-file="<%= h(r != null ? r.getFilePath() : "") %>"
                            data-check="<%= check %>" data-status="<%= stText %>" data-attempt="<%= attempts.get(p.getPaymentId()) %>"
                            data-by="<%= h(p.getAdminId()) %>" data-at="<%= h(p.getVerifiedDate()) %>"
                            data-reason="<%= h(p.getRejectionReason()) %>"
                            onclick="openReviewReceipt(this)"><%= check ? "Review" : "View" %></button>
                    </td>
                </tr>
            <%     }
               } %>
            <% if (showNotPaid ? waiting == 0 : (payments == null || payments.isEmpty())) { %>
                <tr><td colspan="8" class="empty-cell">No payment records found.</td></tr>
            <% } %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/Payment/ReviewReceiptForm.jsp" />
<jsp:include page="/Payment/ApprovePaymentForm.jsp" />
<jsp:include page="/Payment/RejectPaymentForm.jsp" />
</body>
</html>
