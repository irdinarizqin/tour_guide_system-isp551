<%-- 
    Document   : CheckDateAvailabilityForm
    Created on : Dec 23, 2026, 11:58:46 AM
    Author     : irdin
--%>

<%@page import="model.Schedule"%>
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
<script>
    // Shows only the dates of the chosen tour that are open and still have seats
    let cdTour = null;
    function openCheckDates(btn) {
        cdTour = btn.dataset;
        document.getElementById('cdTitle').innerText = cdTour.name;
        let count = 0;
        document.querySelectorAll('.date-row').forEach(function (row) {
            const match = row.dataset.package === cdTour.id;
            row.style.display = match ? '' : 'none';
            if (match) count++;
        });
        document.getElementById('cdEmpty').style.display = count === 0 ? 'block' : 'none';
        document.getElementById('cdTable').style.display = count === 0 ? 'none' : '';
        toggleModal('checkDateModal', true);
    }
    function chooseDate(btn) {
        toggleModal('checkDateModal', false);
        openAddBooking(cdTour, btn.dataset);
    }
</script>
<div id="checkDateModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Available Dates</h3>
        <p id="cdTitle" class="muted"></p>
        <table id="cdTable">
            <thead><tr><th>Date</th><th>Start</th><th>Seats left</th><th></th></tr></thead>
            <tbody>
            <%
                List<Schedule> scheds = (List<Schedule>) request.getAttribute("schedules");
                if (scheds != null) {
                    for (Schedule sc : scheds) {
                        int seats = sc.getCapacity() - sc.getBookedCount();
            %>
                <tr class="date-row" data-package="<%= h(sc.getPackageId()) %>">
                    <td><%= h(sc.getTourDate()) %></td>
                    <td><%= h(sc.getStartTime()) %></td>
                    <td><%= seats %></td>
                    <td style="text-align:right;">
                        <button type="button" class="btn btn-primary btn-sm"
                                data-schedule="<%= h(sc.getScheduleId()) %>" data-date="<%= h(sc.getTourDate()) %>"
                                data-time="<%= h(sc.getStartTime()) %>" data-seats="<%= seats %>"
                                onclick="chooseDate(this)">Book this date</button>
                    </td>
                </tr>
            <%
                    }
                }
            %>
            </tbody>
        </table>
        <p id="cdEmpty" class="muted" style="display:none;margin-top:10px;">No dates are open for this tour yet. Please check again later.</p>
        <div class="modal-actions"><button type="button" class="btn btn-secondary" onclick="toggleModal('checkDateModal', false)">Close</button></div>
    </div>
</div>

