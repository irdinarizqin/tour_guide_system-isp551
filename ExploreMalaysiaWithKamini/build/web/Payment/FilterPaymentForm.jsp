<%@ page pageEncoding="UTF-8" %>
<%
    String sel = String.valueOf(request.getAttribute("filterStatus")).toUpperCase();
    java.util.Map<?, ?> counts = (java.util.Map<?, ?>) request.getAttribute("counts");
    java.util.List<?> notPaidList = (java.util.List<?>) request.getAttribute("notPaid");
    String[][] options = {
        {"", "All Payments", String.valueOf(request.getAttribute("allCount"))},
        {"NOT PAID", "Not Paid Yet", String.valueOf(notPaidList == null ? 0 : notPaidList.size())},
        {"TO CHECK", "To Check", String.valueOf(counts != null && counts.get("TO CHECK") != null ? counts.get("TO CHECK") : 0)},
        {"APPROVED", "Approved", String.valueOf(counts != null && counts.get("APPROVED") != null ? counts.get("APPROVED") : 0)},
        {"NOT ACCEPTED", "Not Accepted", String.valueOf(counts != null && counts.get("NOT ACCEPTED") != null ? counts.get("NOT ACCEPTED") : 0)}
    };
%>
<form action="<%= request.getContextPath() %>/PaymentForm" method="get" class="filter-bar">
    <select name="status" class="form-control" style="width:220px;" onchange="this.form.submit()">
        <% for (String[] o : options) { %>
            <option value="<%= o[0] %>" <%= o[0].equals(sel) ? "selected" : "" %>><%= o[1] %> (<%= o[2] %>)</option>
        <% } %>
    </select>
</form>
