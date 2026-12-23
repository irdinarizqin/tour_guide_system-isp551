<%-- 
    Document   : TourPackageForm
    Created on : Dec 3, 2026, 3:28:40 PM
    Author     : irdin
--%>

<%@page import="model.TourPackage"%>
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
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tour Packages - Explore Malaysia with Kamini</title>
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
                <li><a href="<%= request.getContextPath() %>/TourPackageForm" class="active">Packages</a></li>
                <li><a href="<%= request.getContextPath() %>/ScheduleForm">Schedules</a></li>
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
            <h1>Tour Packages</h1>
            <p>Add, update and remove the tours customers can book</p>
        </header>
        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= h(request.getAttribute("statusMsg")) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= h(request.getAttribute("errorMsg")) %></div>
            <% } %>

            <div class="page-actions">
                <jsp:include page="/Packages/SearchPackageForm.jsp" />
                <button type="button" class="btn btn-primary" onclick="toggleModal('addModal', true)">+ Add New Package</button>
            </div>

            <div class="panel-card">
                <table>
                    <thead>
                        <tr><th>Package</th><th>Destination</th><th>Price (RM)</th><th>Duration</th><th>Category</th><th>Status</th><th>Actions</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<TourPackage> pkgs = (List<TourPackage>) request.getAttribute("packages");
                        if (pkgs != null && !pkgs.isEmpty()) {
                            for (TourPackage p : pkgs) {
                    %>
                        <tr>
                            <td><strong><%= h(p.getTourName()) %></strong></td>
                            <td><%= h(p.getDestination()) %></td>
                            <td><%= money(p.getPrice()) %></td>
                            <td><%= h(p.getDuration()) %></td>
                            <td><span class="badge badge-neutral"><%= h(p.getCategory()) %></span></td>
                            <td><span class="badge <%= badge(p.getStatus()) %>"><%= label(p.getStatus()) %></span></td>
                            <td class="actions-cell">
                                <button type="button" class="btn btn-sm btn-info"
                                        data-id="<%= h(p.getPackageId()) %>"
                                        data-name="<%= h(p.getTourName()) %>" data-dest="<%= h(p.getDestination()) %>"
                                        data-price="<%= p.getPrice() != null ? p.getPrice().toPlainString() : "" %>" data-dur="<%= h(p.getDuration()) %>"
                                        data-cat="<%= h(p.getCategory()) %>" data-status="<%= h(p.getStatus()) %>"
                                        data-desc="<%= h(p.getDescription()) %>" data-itin="<%= h(p.getItinerary()) %>"
                                        onclick="openViewPackage(this)">View</button>
                                <button type="button" class="btn btn-sm btn-secondary"
                                        data-id="<%= h(p.getPackageId()) %>"
                                        data-name="<%= h(p.getTourName()) %>" data-dest="<%= h(p.getDestination()) %>"
                                        data-price="<%= p.getPrice() != null ? p.getPrice().toPlainString() : "" %>" data-dur="<%= h(p.getDuration()) %>"
                                        data-cat="<%= h(p.getCategory()) %>" data-status="<%= h(p.getStatus()) %>"
                                        data-desc="<%= h(p.getDescription()) %>" data-itin="<%= h(p.getItinerary()) %>"
                                        onclick="openUpdatePackage(this)">Update</button>
                                <button type="button" class="btn btn-sm btn-danger"
                                        data-id="<%= h(p.getPackageId()) %>" data-name="<%= h(p.getTourName()) %>"
                                        onclick="openDeletePackage(this)">Delete</button>
                            </td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr><td colspan="7" class="empty-cell">No packages found. Add your first tour package to get started.</td></tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<jsp:include page="/Packages/AddPackageForm.jsp" />
<jsp:include page="/Packages/ViewPackageForm.jsp" />
<jsp:include page="/Packages/UpdatePackageForm.jsp" />
<jsp:include page="/Packages/DeletePackageForm.jsp" />
</body>
</html>
