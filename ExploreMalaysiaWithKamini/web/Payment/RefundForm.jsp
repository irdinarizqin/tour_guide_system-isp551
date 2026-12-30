<%-- 
    Document   : RefundForm
    Created on : Dec 23, 2026, 12:12:59 PM
    Author     : irdin
--%>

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
    <title>Refunds - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function filterRefunds(group) {
            let shown = 0;
            document.querySelectorAll('.pay-card').forEach(function (c) {
                const g = c.dataset.group;
                const ok = group === 'ALL' || g === group;
                c.style.display = ok ? '' : 'none';
                if (ok) shown++;
            });
            document.getElementById('noRefunds').style.display = shown ? 'none' : '';
        }
        document.addEventListener('DOMContentLoaded', function () { filterRefunds('ALL'); });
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
            <p>Transfer refunds for cancelled bookings that were already paid</p>
        </header>

        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <div class="tabs">
                <a href="<%= request.getContextPath() %>/PaymentForm" class="tab-item">Receipts</a>
                <a href="<%= request.getContextPath() %>/RefundForm" class="tab-item active">Refunds</a>
            </div>

            <div class="filter-bar">
                <select class="form-control" style="width:240px;" onchange="filterRefunds(this.value)">
                    <option value="ALL">All Refunds</option>
                    <option value="NEED BANK">Waiting for Bank Details</option>
                    <option value="PENDING">Ready to Transfer</option>
                    <option value="APPROVED">Transferred</option>
                </select>
            </div>
            <div class="panel-card">
                <table>
                    <thead>
                        <tr><th>Refund ID</th><th>Booking</th><th>Customer</th><th>Amount</th><th>Reason</th><th>Bank Details</th><th>Status</th><th>Action</th></tr>
                    </thead>
                    <tbody>
            <%
                List<Refund> refunds = (List<Refund>) request.getAttribute("refunds");
                Map<String, Booking> bookingMap = (Map<String, Booking>) request.getAttribute("bookingMap");
                if (refunds != null) {
                    for (Refund r : refunds) {
                        Booking b = bookingMap != null ? bookingMap.get(r.getBookingId()) : null;
                        String st = r.getStatus() != null ? r.getStatus().toUpperCase() : "";
                        String statusText = "APPROVED".equals(st) ? "Transferred" : ("PENDING".equals(st) ? "Ready to transfer" : "Waiting for bank details");
                        String due = "";
                        if (!"APPROVED".equals(st) && r.getDueDate() != null) {
                            long days = java.time.temporal.ChronoUnit.DAYS.between(java.time.LocalDate.now(), r.getDueDate());
                            due = "Transfer by " + r.getDueDate() + (days < 0 ? " (" + (-days) + " day(s) overdue)" : " (in " + days + " day(s))");
                        }
            %>
                <tr class="pay-card" data-group="<%= h(st) %>">
                    <td><%= h(r.getRefundId()) %></td>
                    <td><%= h(r.getBookingId()) %><div class="muted small"><%= h(b != null ? b.getPackageName() : "") %></div></td>
                    <td><%= h(b != null ? b.getCustomerName() : "") %></td>
                    <td>RM<%= money(r.getAmount()) %></td>
                    <td><%= h(r.getReason()) %></td>
                    <td>
                        <% if (r.getAccountNumber() != null && !r.getAccountNumber().isEmpty()) { %>
                            <%= h(r.getBankName()) %><div class="muted small"><%= h(r.getAccountHolder()) %> - <%= h(r.getAccountNumber()) %></div>
                        <% } else { %><span class="muted small">Waiting for customer</span><% } %>
                    </td>
                    <td>
                        <span class="badge <%= "APPROVED".equals(st) ? "badge-confirmed" : "badge-pending" %>"><%= statusText %></span>
                        <div class="muted small"><%= "APPROVED".equals(st) ? "Ref " + h(r.getTransferReference()) + " on " + h(r.getTransferredDate()) : h(due) %></div>
                    </td>
                    <td>
                    <% if ("PENDING".equals(st)) { %>
                        <button type="button" class="btn btn-primary btn-sm"
                                data-id="<%= h(r.getRefundId()) %>" data-booking="<%= h(r.getBookingId()) %>"
                                data-cust="<%= h(b != null ? b.getCustomerName() : "") %>"
                                data-reason="<%= h(r.getReason()) %>" data-due="<%= h(due) %>"
                                data-amount="<%= money(r.getAmount()) %>" data-bank="<%= h(r.getBankName()) %>"
                                data-holder="<%= h(r.getAccountHolder()) %>" data-acct="<%= h(r.getAccountNumber()) %>"
                                onclick="openCompleteRefund(this)">Process</button>
                    <% } else if ("APPROVED".equals(st) && r.getProofPath() != null) { %>
                        <a class="btn btn-secondary btn-sm" href="<%= request.getContextPath() %>/<%= h(r.getProofPath()) %>" target="_blank">View receipt</a>
                    <% } %>
                    </td>
                </tr>
            <%
                    }
                }
            %>
                <tr id="noRefunds" style="display:none;"><td colspan="8" class="empty-cell">No refunds here.</td></tr>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/Payment/CompleteRefundForm.jsp" />
</body>
</html>