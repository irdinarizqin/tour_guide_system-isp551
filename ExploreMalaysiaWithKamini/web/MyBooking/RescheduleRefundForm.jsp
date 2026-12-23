<%-- 
    Document   : RescheduleRefundForm
    Created on : Dec 23, 2026, 12:05:54 PM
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
    function openRescheduleRefund(btn) {
        const d = btn.dataset;
        const paid = d.status === 'CONFIRMED';
        document.getElementById('rrTitle').innerText = paid ? 'New Date or Refund' : 'Choose a New Date';
        document.getElementById('rrMeta').innerText = d.pkg + ' - ' + d.id + ' (' + d.pax + ' people)';
        document.getElementById('rrBookingId').value = d.id;
        document.getElementById('rrRefundBookingId').value = d.id;

        // Same tour, a different date, with enough seats for this group
        const select = document.getElementById('rrNewSchedule');
        let first = null;
        Array.from(select.options).forEach(function (opt) {
            const ok = opt.dataset.pkg === d.pkg && opt.value !== d.schedule && Number(opt.dataset.seats) >= Number(d.pax);
            opt.hidden = !ok;
            opt.disabled = !ok;
            if (ok && !first) first = opt;
        });
        select.value = first ? first.value : '';
        document.getElementById('rrNoDates').style.display = first ? 'none' : 'block';
        document.getElementById('rrDateSubmit').disabled = !first;

        // Refunds are only for paid bookings
        document.getElementById('rrRefundPart').style.display = paid ? 'block' : 'none';
        document.getElementById('rrAmount').innerText = 'RM' + d.amount;
        document.querySelectorAll('#rrRefundPart input[type=text]').forEach(function (i) { i.required = paid; });
        toggleModal('rescheduleRefundModal', true);
    }
</script>
<div id="rescheduleRefundModal" class="modal-overlay">
    <div class="modal-box">
        <h3 id="rrTitle"></h3>
        <p id="rrMeta" class="muted"></p>

        <form action="<%= request.getContextPath() %>/reschedule" method="post" class="decision-form">
            <input type="hidden" name="bookingId" id="rrBookingId">
            <p><strong>Move to a new date</strong></p>
            <div class="form-group">
                <select name="newScheduleId" id="rrNewSchedule" class="form-control">
                <%
                    List<Schedule> scheds = (List<Schedule>) request.getAttribute("schedules");
                    if (scheds != null) {
                        for (Schedule sc : scheds) {
                            int seats = sc.getCapacity() - sc.getBookedCount();
                %>
                    <option value="<%= h(sc.getScheduleId()) %>" data-pkg="<%= h(sc.getPackageName()) %>" data-seats="<%= seats %>">
                        <%= h(sc.getTourDate()) %>, <%= h(sc.getStartTime()) %> (<%= seats %> seats left)
                    </option>
                <%
                        }
                    }
                %>
                </select>
                <small id="rrNoDates" class="field-hint" style="display:none;">No other dates with enough seats are open for this tour right now.</small>
            </div>
            <button type="submit" id="rrDateSubmit" class="btn btn-primary btn-sm">Confirm New Date</button>
        </form>

        <form action="<%= request.getContextPath() %>/refund" method="post" class="decision-form" id="rrRefundPart">
            <input type="hidden" name="action" value="request">
            <input type="hidden" name="bookingId" id="rrRefundBookingId">
            <p><strong>Cancel and get a refund</strong></p>
            <p class="muted" style="margin-bottom:10px;">You will get a full refund of <span id="rrAmount"></span> to the account below. Your booking will be cancelled.</p>
            <div class="form-group">
                <label>Reason</label>
                <select name="reason" class="form-control">
                    <option>Change of plans</option>
                    <option>Health reasons</option>
                    <option>Found another tour</option>
                    <option>Other</option>
                </select>
            </div>
            <div class="form-group"><label>Bank name <span class="req">*</span></label><input type="text" name="bankName" class="form-control" placeholder="e.g. Maybank"></div>
            <div class="form-group"><label>Account holder name <span class="req">*</span></label><input type="text" name="accountHolder" class="form-control"></div>
            <div class="form-group"><label>Account number <span class="req">*</span></label><input type="text" name="accountNumber" class="form-control" inputmode="numeric"></div>
            <button type="submit" class="btn btn-danger btn-sm">Request Refund</button>
        </form>

        <div class="modal-actions">
            <button type="button" class="btn btn-secondary" onclick="toggleModal('rescheduleRefundModal', false)">Close</button>
        </div>
    </div>
</div>
