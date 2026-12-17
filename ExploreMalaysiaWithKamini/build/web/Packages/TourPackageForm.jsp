<%-- 
    Document   : TourPackageForm
    Created on : Dec 3, 2026, 3:28:40 PM
    Author     : irdin
--%>

<%@page import="java.util.Locale"%>
<%@page import="model.TourPackage"%>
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

    private String resolvePackageImageUrl(TourPackage p, String contextPath) {
        String ctx = (contextPath != null) ? contextPath : "";
        String imgUrl = (p != null && p.getImageURL() != null) ? p.getImageURL().trim() : "";

        if (!imgUrl.isEmpty()) {
            String lower = imgUrl.toLowerCase(Locale.ROOT);
            if (lower.startsWith("http://") || lower.startsWith("https://") || lower.startsWith("data:image/")) {
                return imgUrl;
            }
            if (imgUrl.startsWith("/")) {
                return imgUrl.startsWith(ctx + "/") ? imgUrl : ctx + imgUrl;
            }
            if (imgUrl.contains("/")) {
                return ctx + "/" + imgUrl;
            }
            return ctx + "/images/" + imgUrl;
        }

        String name = (p != null && p.getTourName() != null)
            ? p.getTourName().toLowerCase(Locale.ROOT)
            : "";

        if (name.contains("port dickson")) {
            return ctx + "/images/port-dickson.jpg";
        }
        if (name.contains("kuala lumpur") || name.contains("kl ")) {
            return ctx + "/images/kl-city.jpg";
        }
        if (name.contains("batu caves")) {
            return ctx + "/images/batu-caves.jpg";
        }
        if (name.contains("malacca") || name.contains("melaka")) {
            return ctx + "/images/malacca.jpg";
        }
        return ctx + "/images/default-tour.jpg";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Manage Packages - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function toggleModal(id, show) {
            document.getElementById(id).style.display = show ? 'flex' : 'none';
        }
        function openDeleteModal(id, name) {
            document.getElementById('delPkgId').value = id;
            document.getElementById('delPkgName').innerText = name;
            toggleModal('deleteModal', true);
        }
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
        <header class="topbar"><h1>Manage Packages</h1></header>
        <div class="content-area">
            <% if (request.getAttribute("statusMsg") != null) { %>
                <div class="alert-banner alert-green"><%= escHtml(String.valueOf(request.getAttribute("statusMsg"))) %></div>
            <% } %>
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= escHtml(String.valueOf(request.getAttribute("errorMsg"))) %></div>
            <% } %>

            <%
                String searchParam = request.getParameter("search");
                boolean hasSearch = searchParam != null && !searchParam.trim().isEmpty();
            %>
            <div style="display: flex; justify-content: space-between; align-items: center; gap: 12px; flex-wrap: wrap; margin-bottom: 16px;">
                <form action="<%= request.getContextPath() %>/TourPackageForm" method="get" style="display:flex;gap:8px;flex:1;max-width:460px;">
                    <input type="text" name="search" value="<%= escHtml(searchParam) %>" class="form-control" placeholder="Search by package name or destination...">
                    <button type="submit" class="btn btn-secondary">Search</button>
                    <% if (hasSearch) { %>
                        <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">Clear search</a>
                    <% } %>
                </form>
                <a href="<%= request.getContextPath() %>/Packages/AddPackageForm.jsp" class="btn btn-primary">+ Add New Package</a>
            </div>

            <div class="panel-card">
                <table>
                    <thead>
                        <tr><th>Image</th><th>Package</th><th>Price</th><th>Duration</th><th>Category</th><th>Status</th><th>Actions</th></tr>
                    </thead>
                    <tbody>
                    <%
                        List<TourPackage> pkgs = (List<TourPackage>) request.getAttribute("packages");
                        if (pkgs != null && !pkgs.isEmpty()) {
                            for (TourPackage p : pkgs) {
                                String statusBadge = "ACTIVE".equalsIgnoreCase(p.getStatus()) ? "badge-active" : "badge-cancelled";
                                String imgSrc = resolvePackageImageUrl(p, request.getContextPath());
                    %>
                        <tr>
                            <td>
                                <img src="<%= escHtml(imgSrc) %>"
                                     alt="<%= escHtml(p.getTourName()) %>"
                                     style="width:64px;height:48px;object-fit:cover;border-radius:6px;display:block;"
                                     onerror="this.style.display='none';">
                            </td>
                            <td><strong><%= escHtml(p.getTourName()) %></strong></td>
                            <td><%= escHtml(String.valueOf(p.getPrice())) %></td>
                            <td><%= escHtml(p.getDuration()) %></td>
                            <td><span class="badge badge-active"><%= escHtml(p.getCategory()) %></span></td>
                            <td><span class="badge <%= statusBadge %>"><%= escHtml(p.getStatus()) %></span></td>
                            <td style="white-space: nowrap;">
                                <a href="<%= request.getContextPath() %>/Packages/ViewPackageForm.jsp?packageId=<%= escHtml(p.getPackageId()) %>" class="btn btn-sm btn-secondary">View</a>
                                <a href="<%= request.getContextPath() %>/Packages/UpdatePackageForm.jsp?packageId=<%= escHtml(p.getPackageId()) %>" class="btn btn-sm btn-secondary">Edit</a>
                                <button type="button" class="btn btn-sm btn-danger"
                                    onclick="openDeleteModal('<%= escJs(p.getPackageId()) %>','<%= escJs(p.getTourName()) %>')">
                                    Delete
                                </button>
                            </td>
                        </tr>
                    <%
                            }
                        } else if (hasSearch) {
                    %>
                        <tr>
                            <td colspan="7" style="text-align:center; padding:32px 16px;">
                                <p style="font-weight:600; margin-bottom:6px;">No packages found</p>
                                <p style="font-size:13px; color:#6b7280; margin-bottom:12px;">No matching packages for "<%= escHtml(searchParam.trim()) %>".</p>
                                <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-sm btn-secondary">Clear search</a>
                            </td>
                        </tr>
                    <%
                        } else {
                    %>
                        <tr>
                            <td colspan="7" style="text-align:center; padding:32px 16px;">
                                <p style="font-weight:600; margin-bottom:6px;">No tour packages available</p>
                                <p style="font-size:13px; color:#6b7280; margin-bottom:12px;">Click "+ Add New Package" to create your first tour package.</p>
                            </td>
                        </tr>
                    <%
                        }
                    %>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<div id="deleteModal" class="modal-overlay">
    <div class="modal-box" style="max-width:440px;">
        <h3 style="margin-bottom:10px;">Delete Tour Package</h3>
        <p style="font-size:13px;margin-bottom:16px;">
            Delete <strong id="delPkgName"></strong>? This action cannot be undone.
        </p>
        <form action="<%= request.getContextPath() %>/TourPackageForm" method="post">
            <input type="hidden" name="action" value="delete">
            <input type="hidden" name="packageId" id="delPkgId">
            <div style="text-align:right;">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('deleteModal', false)">Cancel</button>
                <button type="submit" class="btn btn-danger">Confirm Delete</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>