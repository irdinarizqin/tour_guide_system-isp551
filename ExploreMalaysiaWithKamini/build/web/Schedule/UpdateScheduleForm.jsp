<%-- 
    Document   : UpdateScheduleForm
    Created on : Dec 23, 2026, 12:23:46 PM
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
    String formId = request.getAttribute("formScheduleId") != null ? request.getAttribute("formScheduleId").toString() : "";
    String formPkg = request.getAttribute("formPackageId") != null ? request.getAttribute("formPackageId").toString() : "";
    String formDate = request.getAttribute("formTourDate") != null ? request.getAttribute("formTourDate").toString() : "";
%>
<script>
    // Clicking Edit on a row opens this form pre-filled with that row's package and date
    function openUpdateSchedule(btn) {
        document.getElementById('usId').value = btn.dataset.id;
        document.getElementById('usPackage').value = btn.dataset.pkgid;
        document.getElementById('usDate').value = btn.dataset.date;
        showSchedulePanel('updateSchedulePanel');
    }
</script>
<div id="updateSchedulePanel" class="panel-card form-panel" style="display:none;">
    <h3>Edit Schedule</h3>
    <form action="<%= request.getContextPath() %>/ScheduleForm" method="post">
        <input type="hidden" name="action" value="edit">
        <input type="hidden" name="scheduleId" id="usId" value="<%= h(formId) %>">
        <div class="form-row-2">
            <div class="form-group">
                <label for="usPackage">Tour Package</label>
                <%-- The package of an existing tour date can't change; only the date can --%>
                <select id="usPackage" class="form-control" disabled>
                    <% if (pkgs != null) { for (TourPackage p : pkgs) { %>
                        <option value="<%= h(p.getPackageId()) %>" <%= p.getPackageId() != null && p.getPackageId().equals(formPkg) ? "selected" : "" %>><%= h(p.getTourName()) %></option>
                    <% } } %>
                </select>
            </div>
            <div class="form-group">
                <label for="usDate">Tour Date</label>
                <input type="date" name="tourDate" id="usDate" class="form-control" min="<%= java.time.LocalDate.now() %>" value="<%= h(formDate) %>" required>
            </div>
        </div>
        <button type="submit" class="btn btn-primary btn-pill btn-sm">update schedule</button>
        <button type="button" class="btn btn-danger-solid btn-pill btn-sm" onclick="showSchedulePanel(null)">cancel</button>
    </form>
</div>

