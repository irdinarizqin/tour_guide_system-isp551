<%-- 
    Document   : ViewPackageForm
    Created on : Dec 14, 2026, 4:45:04 PM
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
%>
<%
    TourPackage pkg = (TourPackage) request.getAttribute("pkg");
    String rawId = request.getParameter("packageId");
    boolean searchedById = rawId != null && !rawId.trim().isEmpty();
    if (pkg == null && searchedById) {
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
    <title>View Package - Explore Malaysia with Kamini</title>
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
        <header class="topbar"><h1>Manage Packages</h1></header>
        <div class="content-area">
            <div style="margin-bottom: 14px; display:flex; justify-content:space-between; align-items:center;">
                <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">&larr; Back to Packages</a>
                <% if (pkg != null) { %>
                    <div style="display:flex;gap:8px;">
                        <a href="<%= request.getContextPath() %>/Packages/UpdatePackageForm.jsp?packageId=<%= esc(pkg.getPackageId()) %>" class="btn btn-primary">Edit Package</a>
                        <a href="<%= request.getContextPath() %>/Packages/DeletePackageForm.jsp?packageId=<%= esc(pkg.getPackageId()) %>" class="btn btn-danger">Delete Package</a>
                    </div>
                <% } %>
            </div>

            <% if (pkg != null) {
                String statusBadge = "ACTIVE".equalsIgnoreCase(pkg.getStatus()) ? "badge-active" : "badge-cancelled";
            %>
                <div class="panel-card" style="max-width: 780px;">
                    <div style="display:flex;justify-content:space-between;align-items:center;border-bottom:1px solid #e5e7eb;padding-bottom:12px;margin-bottom:16px;">
                        <h3 style="margin:0;">Package Details</h3>
                        <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-sm btn-secondary">Close</a>
                    </div>

                    <div style="display:flex;gap:18px;align-items:flex-start;margin-bottom:18px;flex-wrap:wrap;">
                        <div style="width:160px;flex-shrink:0;">
                            <div style="font-size:11px;font-weight:700;color:#6b7280;margin-bottom:6px;">IMAGE</div>
                            <div class="tour-img-box" style="width:160px;height:105px;border-radius:8px;">IMAGE</div>
                        </div>

                        <div style="flex:1;min-width:260px;">
                            <div style="display:grid;grid-template-columns:1fr 1fr;gap:12px 18px;margin-bottom:12px;">
                                <div>
                                    <div style="font-size:11px;font-weight:700;color:#6b7280;">PACKAGE ID</div>
                                    <div style="font-weight:600;font-size:13px;margin-top:2px;"><%= esc(pkg.getPackageId()) %></div>
                                </div>
                                <div>
                                    <div style="font-size:11px;font-weight:700;color:#6b7280;">PACKAGE NAME</div>
                                    <div style="font-weight:700;font-size:15px;margin-top:2px;"><%= esc(pkg.getTourName()) %></div>
                                </div>
                                <div>
                                    <div style="font-size:11px;font-weight:700;color:#6b7280;">DESTINATION</div>
                                    <div style="font-size:13px;margin-top:2px;"><%= esc(pkg.getDestination()) %></div>
                                </div>
                                <div>
                                    <div style="font-size:11px;font-weight:700;color:#6b7280;">PRICE</div>
                                    <div style="font-weight:600;font-size:13px;margin-top:2px;">RM <%= esc(String.valueOf(pkg.getPrice())) %></div>
                                </div>
                                <div>
                                    <div style="font-size:11px;font-weight:700;color:#6b7280;">DURATION</div>
                                    <div style="font-size:13px;margin-top:2px;"><%= esc(pkg.getDuration()) %></div>
                                </div>
                                <div>
                                    <div style="font-size:11px;font-weight:700;color:#6b7280;">STATUS</div>
                                    <div style="margin-top:4px;"><span class="badge <%= statusBadge %>"><%= esc(pkg.getStatus()) %></span></div>
                                </div>
                                <div>
                                    <div style="font-size:11px;font-weight:700;color:#6b7280;">CATEGORY</div>
                                    <div style="margin-top:4px;"><span class="badge badge-active"><%= esc(pkg.getCategory()) %></span></div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <div style="font-size:11px;font-weight:700;color:#6b7280;margin-bottom:6px;">DESCRIPTION</div>
                    <div class="panel-card" style="padding:12px;background:#f9fafb;margin-bottom:16px;white-space:pre-line;font-size:13px;"><%= esc(pkg.getDescription()) %></div>

                    <div style="font-size:11px;font-weight:700;color:#6b7280;margin-bottom:6px;">ITINERARY</div>
                    <div class="panel-card" style="padding:12px;background:#f9fafb;white-space:pre-line;font-size:13px;"><%= esc(pkg.getItinerary()) %></div>

                    <div style="text-align:right;margin-top:16px;">
                        <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">Close</a>
                    </div>
                </div>
            <% } else { %>
                <div class="panel-card" style="max-width: 780px;">
                    <% if (searchedById) { %>
                        <div class="alert-banner alert-red" style="margin-bottom:12px;">
                            No package found for ID "<%= esc(rawId.trim()) %>".
                        </div>
                    <% } else { %>
                        <p style="margin-bottom:12px;">No package selected. Enter a Package ID to view its details.</p>
                    <% } %>
                    <form action="<%= request.getContextPath() %>/Packages/ViewPackageForm.jsp" method="get" style="display:flex;gap:8px;align-items:center;">
                        <input type="text" name="packageId" value="<%= searchedById ? esc(rawId.trim()) : "" %>" class="form-control" style="max-width:220px;" placeholder="e.g. PKG001" required>
                        <button type="submit" class="btn btn-primary">Load Package</button>
                    </form>
                </div>
            <% } %>
        </div>
    </main>
</div>
</body>
</html>
