<%-- 
    Document   : DeletePackageForm
    Created on : Dec 14, 2026, 4:45:39 PM
    Author     : irdin
--%>

<%@page import="java.util.List"%>
<%@page import="model.TourPackage"%>
<%@page import="dao.TourPackageDA"%>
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

    private String escJs(String val) {
        if (val == null) return "";
        return val
            .replace("\\", "\\\\")
            .replace("'", "\\'")
            .replace("\r\n", "\\n")
            .replace("\n", "\\n")
            .replace("\r", "\\n");
    }
%>
<%
    TourPackage pkg = (TourPackage) request.getAttribute("pkg");
    String rawId = request.getParameter("packageId");
    if (pkg == null && rawId != null && !rawId.trim().isEmpty()) {
        try {
            String targetId = rawId.trim();
            TourPackageDA dao = new TourPackageDA();
            List<TourPackage> allPkgs = dao.findPackages(null, null, null, false);
            if (allPkgs != null) {
                for (TourPackage item : allPkgs) {
                    if (targetId.equalsIgnoreCase(item.getPackageId())) {
                        pkg = item;
                        break;
                    }
                }
            }
        } catch (Exception ignored) {
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Delete Package - Explore Malaysia with Kamini</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <script>
        function confirmDeleteSubmit(pkgName) {
            return confirm('Delete "' + pkgName + '"? This action cannot be undone.');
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
        <header class="topbar"><h1>Delete Tour Package</h1></header>
        <div class="content-area">
            <% if (request.getAttribute("errorMsg") != null) { %>
                <div class="alert-banner alert-red"><%= esc(String.valueOf(request.getAttribute("errorMsg"))) %></div>
            <% } %>

            <div style="margin-bottom: 14px;">
                <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">&larr; Back to Packages</a>
            </div>

            <% if (pkg != null) { %>
                <div class="panel-card" style="max-width: 640px;">
                    <div class="alert-banner alert-red" style="margin-bottom: 14px;">
                        Delete "<%= esc(pkg.getTourName()) %>"? This action cannot be undone.
                    </div>

                    <div style="display:flex;gap:14px;align-items:center;margin-bottom:14px;padding:12px;background:#f9fafb;border-radius:8px;">
                        <div class="tour-img-box" style="width:90px;height:68px;flex-shrink:0;">IMG</div>
                        <div>
                            <h3 style="margin:0 0 4px 0;"><%= esc(pkg.getTourName()) %></h3>
                            <p style="margin:0;font-size:13px;color:#6b7280;"><%= esc(pkg.getDestination()) %></p>
                        </div>
                    </div>

                    <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px 16px;font-size:13px;">
                        <p style="margin:4px 0;"><strong>Package ID:</strong> <%= esc(pkg.getPackageId()) %></p>
                        <p style="margin:4px 0;"><strong>Price:</strong> RM <%= esc(String.valueOf(pkg.getPrice())) %></p>
                        <p style="margin:4px 0;"><strong>Duration:</strong> <%= esc(pkg.getDuration()) %></p>
                        <p style="margin:4px 0;"><strong>Category:</strong> <span class="badge badge-active"><%= esc(pkg.getCategory()) %></span></p>
                        <p style="margin:4px 0;"><strong>Status:</strong> <span class="badge <%= "ACTIVE".equalsIgnoreCase(pkg.getStatus()) ? "badge-active" : "badge-cancelled" %>"><%= esc(pkg.getStatus()) %></span></p>
                    </div>

                    <form action="<%= request.getContextPath() %>/TourPackageForm" method="post" onsubmit="return confirmDeleteSubmit('<%= escJs(pkg.getTourName()) %>');" style="display:flex;justify-content:flex-end;gap:8px;margin-top:18px;">
                        <input type="hidden" name="action" value="delete">
                        <input type="hidden" name="packageId" value="<%= esc(pkg.getPackageId()) %>">
                        <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">Cancel</a>
                        <button type="submit" class="btn btn-danger">Confirm Delete</button>
                    </form>
                </div>
            <% } else { %>
                <div class="panel-card" style="max-width: 640px;">
                    <p style="margin-bottom:12px;">Enter a Package ID to review before deleting.</p>
                    <form action="<%= request.getContextPath() %>/Packages/DeletePackageForm.jsp" method="get" style="display:flex;gap:8px;align-items:center;">
                        <input type="text" name="packageId" class="form-control" style="max-width:220px;" placeholder="e.g. PKG001" required>
                        <button type="submit" class="btn btn-secondary">Load Package</button>
                    </form>
                </div>
            <% } %>
        </div>
    </main>
</div>
</body>
</html>