<%-- 
    Document   : SearchPackageForm
    Created on : Dec 14, 2026, 4:43:51 PM
    Author     : irdin
--%>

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
    String[] CATEGORIES = {"Nature & Adventure", "Beach & Island", "City & Sightseeing", "Cultural & Heritage"};
    String selCategory = request.getAttribute("category") != null ? request.getAttribute("category").toString() : "";
%>
<form action="<%= request.getContextPath() %>/TourPackageForm" method="get" class="filter-bar">
    <input type="text" name="search" class="form-control" style="width: 260px;" placeholder="Search by name or destination" value="<%= h(request.getAttribute("search")) %>">
    <select name="category" class="form-control" style="width: 200px;">
        <option value="">All categories</option>
        <% for (String c : CATEGORIES) { %>
            <option value="<%= h(c) %>" <%= c.equalsIgnoreCase(selCategory) ? "selected" : "" %>><%= h(c) %></option>
        <% } %>
    </select>
    <button type="submit" class="btn btn-secondary">Search</button>
    <% if (request.getAttribute("search") != null || !selCategory.isEmpty()) { %>
        <a href="<%= request.getContextPath() %>/TourPackageForm" class="btn btn-secondary">Clear</a>
    <% } %>
</form>
