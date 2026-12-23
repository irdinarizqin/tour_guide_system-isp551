<%-- 
    Document   : AddScheduleForm
    Created on : Dec 23, 2026, 12:20:47 PM
    Author     : irdin
--%>

<%@page import="model.TourPackage"%>
<%@page import="java.util.List"%>
<%@ page pageEncoding="UTF-8" %>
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
%>
<%
    List<TourPackage> pkgs = (List<TourPackage>) request.getAttribute("packages");
    // Values Kamini entered before the "unavailable" error, so she only has to change the date
    String formPkg = request.getAttribute("formPackageId") != null ? request.getAttribute("formPackageId").toString() : "";
    String formDate = request.getAttribute("formTourDate") != null ? request.getAttribute("formTourDate").toString() : "";
%>
<div id="addSchedulePanel" class="panel-card form-panel" style="display:none;">
    <h3>Add New Schedule</h3>
    <form action="<%= request.getContextPath() %>/ScheduleForm" method="post">
        <input type="hidden" name="action" value="add">
        <div class="form-row-2">
            <div class="form-group">
                <label for="asPackage">Tour Package</label>
                <select name="packageId" id="asPackage" class="form-control" required>
                    <option value="" <%= formPkg.isEmpty() ? "selected" : "" %> disabled>Select a package</option>
                    <% if (pkgs != null) { for (TourPackage p : pkgs) { %>
                        <option value="<%= h(p.getPackageId()) %>" <%= p.getPackageId() != null && p.getPackageId().equals(formPkg) ? "selected" : "" %>><%= h(p.getTourName()) %></option>
                    <% } } %>
                </select>
            </div>
            <div class="form-group">
                <label for="asDate">Tour Date</label>
                <input type="date" name="tourDate" id="asDate" class="form-control" min="<%= java.time.LocalDate.now() %>" value="<%= h(formDate) %>" required>
            </div>
        </div>
        <button type="submit" class="btn btn-primary btn-pill btn-sm">save schedule</button>
        <button type="button" class="btn btn-danger-solid btn-pill btn-sm" onclick="showSchedulePanel(null)">cancel</button>
    </form>
</div>
