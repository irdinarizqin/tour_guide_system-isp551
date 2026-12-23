<%-- 
    Document   : FilterScheduleForm
    Created on : Dec 23, 2026, 12:22:27 PM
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
    String selPkg = request.getAttribute("filterPackage") != null ? request.getAttribute("filterPackage").toString() : "";
%>
<form action="<%= request.getContextPath() %>/ScheduleForm" method="get">
    <%-- Picking a package reloads the list straight away --%>
    <select name="packageId" class="form-control" style="width:280px;" onchange="this.form.submit()" aria-label="Filter by package">
        <option value="">All Packages</option>
        <% if (pkgs != null) { for (TourPackage p : pkgs) { %>
            <option value="<%= h(p.getPackageId()) %>" <%= p.getPackageId() != null && p.getPackageId().equals(selPkg) ? "selected" : "" %>><%= h(p.getTourName()) %></option>
        <% } } %>
    </select>
    <noscript><button type="submit" class="btn btn-secondary">Filter</button></noscript>
</form>
