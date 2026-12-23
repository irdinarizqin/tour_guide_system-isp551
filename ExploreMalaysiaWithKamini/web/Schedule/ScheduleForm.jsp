<%-- 
    Document   : ScheduleForm
    Created on : Dec 3, 2026, 3:29:56 PM
    Author     : irdin
--%>

<%@page import="model.Schedule"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Locale"%>
<%@page import="java.time.format.DateTimeFormatter"%>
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
    DateTimeFormatter longDate = DateTimeFormatter.ofPattern("d MMMM yyyy", Locale.ENGLISH);
    // After a failed save, the controller tells the page which form to reopen
    String openForm = request.getAttribute("openForm") != null ? request.getAttribute("openForm").toString() : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Manage Schedule - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        // Only one schedule form is shown at a time, above the table
        function showSchedulePanel(id) {
            ['addSchedulePanel', 'updateSchedulePanel', 'cancelSchedulePanel'].forEach(function (p) {
                document.getElementById(p).style.display = 'none';
            });
            if (id) {
                const panel = document.getElementById(id);
                panel.style.display = 'block';
                panel.scrollIntoView({behavior: 'smooth', block: 'nearest'});
            }
        }
        window.addEventListener('DOMContentLoaded', function () {
            const open = '<%= h(openForm) %>';
            if (open === 'add') showSchedulePanel('addSchedulePanel');
            if (open === 'edit') showSchedulePanel('updateSchedulePanel');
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
                <li><a href="<%= request.getContextPath() %>/ScheduleForm" class="active">Schedules</a></li>
                <li><a href="<%= request.getContextPath() %>/ABookingForm">Bookings</a></li>
                <li><a href="<%= request.getContextPath() %>/PaymentForm">Payments</a></li>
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
            <h1>Manage Schedule</h1>
            <p>Filter by package</p>
        </header>

        <div class="content-area">
            <div class="panel-card toolbar">
                <jsp:include page="/Schedule/FilterScheduleForm.jsp" />
                <button type="button" class="btn btn-primary btn-pill" onclick="showSchedulePanel('addSchedulePanel')">+ Add Schedule</button>
            </div>

            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <jsp:include page="/Schedule/AddScheduleForm.jsp" />
            <jsp:include page="/Schedule/UpdateScheduleForm.jsp" />
            <jsp:include page="/Schedule/CancelScheduleForm.jsp" />

            <div class="panel-card">
                <table>
                    <thead><tr><th>Package</th><th>Date</th><th>Booked</th><th>Status</th><th style="text-align:right;">Action</th></tr></thead>
                    <tbody>
                    <%
                        List<Schedule> scheds = (List<Schedule>) request.getAttribute("schedules");
                        if (scheds != null && !scheds.isEmpty()) {
                            for (Schedule s : scheds) {
                                String pkgTitle = s.getPackageName() != null ? s.getPackageName() : s.getPackageId();
                                String niceDate = s.getTourDate() != null ? s.getTourDate().format(longDate) : "";
                                boolean active = "ACTIVE".equalsIgnoreCase(s.getStatus());
                    %>
                        <tr>
                            <td><%= h(pkgTitle) %></td>
                            <td><%= niceDate %></td>
                            <td><%= s.getBookedCount() %></td>
                            <td><span class="badge <%= badge(s.getStatus()) %>"><%= label(s.getStatus()) %></span></td>
                            <td class="actions-cell" style="text-align:right;">
                                <% if (active) { %>
                                    <button type="button" class="btn btn-sm btn-primary"
                                            data-id="<%= h(s.getScheduleId()) %>" data-pkgid="<%= h(s.getPackageId()) %>"
                                            data-date="<%= h(s.getTourDate()) %>"
                                            onclick="openUpdateSchedule(this)">Edit</button>
                                    <button type="button" class="btn btn-sm btn-warning"
                                            data-id="<%= h(s.getScheduleId()) %>" data-pkg="<%= h(pkgTitle) %>"
                                            data-date="<%= niceDate %>" data-booked="<%= s.getBookedCount() %>"
                                            onclick="openCancelSchedule(this)">cancel</button>
                                <% } else { %>
                                    <span class="muted small">-</span>
                                <% } %>
                            </td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="5" class="empty-cell">No schedules found for this package.</td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>
</body>
</html>
