<%-- 
    Document   : SearchPackageForm
    Created on : Dec 14, 2026, 4:43:51 PM
    Author     : irdin
--%>

<%@page import="model.TourPackage"%>
<%@page import="java.util.List"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%!
    private String esc(String val) {
        if (val == null) return "";
        return val
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }
    private String escHtml(String val) {
        return esc(val);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Search Packages - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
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
        <header class="topbar"><h1>Search Tour Packages</h1></header>
        <div class="content-area">
            <div style="margin-bottom: 14px; display:flex; justify-content:space-between;">
                <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">&larr; Back to Packages</a>
                <a href="<%= request.getContextPath() %>/Packages/AddPackageForm.jsp" class="btn btn-primary">+ Add New Package</a>
            </div>

            <%
                String keyword = request.getParameter("search") != null ? request.getParameter("search").trim() : "";
                String category = request.getParameter("category") != null ? request.getParameter("category").trim() : "";
                String status = request.getParameter("status") != null ? request.getParameter("status").trim() : "";
                boolean hasFilter = !keyword.isEmpty() || !category.isEmpty() || !status.isEmpty();
            %>

            <div class="panel-card" style="margin-bottom: 16px;">
                <h3 style="margin-bottom: 12px;">Filter Criteria</h3>
                <form action="<%= request.getContextPath() %>/TourPackageForm" method="get" style="display:grid;grid-template-columns:2fr 1fr 1fr auto;gap:10px;align-items:end;">
                    <div class="form-group" style="margin-bottom:0;">
                        <label>Package Name or Destination</label>
                        <input type="text" name="search" value="<%= esc(keyword) %>" class="form-control" placeholder="Search by package name or destination...">
                    </div>
                    <div class="form-group" style="margin-bottom:0;">
                        <label>Category</label>
                        <select name="category" class="form-control">
                            <option value="">All Categories</option>
                            <option value="Nature & Adventure" <%= "Nature & Adventure".equals(category) ? "selected" : "" %>>Nature &amp; Adventure</option>
                            <option value="Beach & Island" <%= "Beach & Island".equals(category) ? "selected" : "" %>>Beach &amp; Island</option>
                            <option value="City & Sightseeing" <%= "City & Sightseeing".equals(category) ? "selected" : "" %>>City &amp; Sightseeing</option>
                            <option value="Cultural & Heritage" <%= "Cultural & Heritage".equals(category) ? "selected" : "" %>>Cultural &amp; Heritage</option>
                        </select>
                    </div>
                    <div class="form-group" style="margin-bottom:0;">
                        <label>Status</label>
                        <select name="status" class="form-control">
                            <option value="">All Statuses</option>
                            <option value="ACTIVE" <%= "ACTIVE".equalsIgnoreCase(status) ? "selected" : "" %>>Active</option>
                            <option value="INACTIVE" <%= "INACTIVE".equalsIgnoreCase(status) ? "selected" : "" %>>Inactive</option>
                        </select>
                    </div>
                    <div style="display:flex;gap:8px;">
                        <button type="submit" class="btn btn-primary">Search</button>
                        <a href="<%= request.getContextPath() %>/Packages/SearchPackageForm.jsp" class="btn btn-secondary">Reset</a>
                    </div>
                </form>
            </div>

            <%
                List<TourPackage> results = (List<TourPackage>) request.getAttribute("packages");
                if (results != null) {
            %>
            <div class="panel-card">
                <h3 style="margin-bottom: 12px;">Search Results (<%= results.size() %>)</h3>
                <table>
                    <thead>
                        <tr><th>IMAGE</th><th>PACKAGE</th><th>PRICE (RM)</th><th>DURATION</th><th>CATEGORY</th><th>STATUS</th><th>ACTIONS</th></tr>
                    </thead>
                    <tbody>
                    <%
                        if (!results.isEmpty()) {
                            for (TourPackage p : results) {
                                String statusBadge = "ACTIVE".equalsIgnoreCase(p.getStatus()) ? "badge-active" : "badge-cancelled";
                    %>
                        <tr>
                            <td><div class="tour-img-box" style="width:60px;height:45px;">IMG</div></td>
                            <td>
                                <strong><%= esc(p.getTourName()) %></strong><br>
                                <small style="color:#6b7280;"><%= esc(p.getDestination()) %></small>
                            </td>
                            <td><%= esc(String.valueOf(p.getPrice())) %></td>
                            <td><%= esc(p.getDuration()) %></td>
                            <td><span class="badge badge-active"><%= esc(p.getCategory()) %></span></td>
                            <td><span class="badge <%= statusBadge %>"><%= esc(p.getStatus()) %></span></td>
                            <td style="white-space:nowrap;">
                                <a href="<%= request.getContextPath() %>/Packages/ViewPackageForm.jsp?packageId=<%= esc(p.getPackageId()) %>" class="btn btn-sm btn-info">View</a>
                                <a href="<%= request.getContextPath() %>/Packages/UpdatePackageForm.jsp?packageId=<%= esc(p.getPackageId()) %>" class="btn btn-sm btn-secondary">Edit</a>
                                <a href="<%= request.getContextPath() %>/Packages/DeletePackageForm.jsp?packageId=<%= esc(p.getPackageId()) %>" class="btn btn-sm btn-danger">Delete</a>
                            </td>
                        </tr>
                    <%
                            }
                        } else {
                    %>
                        <tr>
                            <td colspan="7" style="text-align:center;padding:36px 16px;">
                                <p style="font-weight:600;margin-bottom:6px;">No packages found</p>
                                <% if (hasFilter) { %>
                                    <p style="font-size:13px;color:#6b7280;margin-bottom:12px;">No matching tour packages found for your filter criteria.</p>
                                <% } else { %>
                                    <p style="font-size:13px;color:#6b7280;margin-bottom:12px;">No matching tour packages found.</p>
                                <% } %>
                                <a href="<%= request.getContextPath() %>/Packages/SearchPackageForm.jsp" class="btn btn-sm btn-secondary">Clear search</a>
                            </td>
                        </tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
            <%
                }
            %>
        </div>
    </main>
</div>
</body>
</html>