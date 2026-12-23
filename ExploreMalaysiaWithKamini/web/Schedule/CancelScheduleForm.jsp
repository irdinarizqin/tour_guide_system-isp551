<%-- 
    Document   : CancelScheduleForm
    Created on : Dec 23, 2026, 12:21:29 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    // Clicking cancel on a row opens this form for that tour date
    function openCancelSchedule(btn) {
        const booked = Number(btn.dataset.booked);
        document.getElementById('csId').value = btn.dataset.id;
        document.getElementById('csLabel').innerText = btn.dataset.pkg + ' ' + String.fromCharCode(183) + ' ' + btn.dataset.date;
        document.getElementById('csAffected').innerText = booked + (booked === 1 ? ' booking is affected' : ' bookings are affected');
        document.getElementById('csRefundNote').style.display = booked > 0 ? 'inline' : 'none';
        document.getElementById('csReason').value = '';
        showSchedulePanel('cancelSchedulePanel');
    }
</script>
<div id="cancelSchedulePanel" class="panel-card form-panel panel-danger" style="display:none;">
    <h3>Cancel Schedule</h3>
    <p id="csLabel" class="muted small"></p>
    <div class="note-box warn-box">
        <strong>&#9650; <span id="csAffected"></span></strong>
        <span id="csRefundNote"> - these bookings will be cancelled and customers who paid will get a full refund.</span>
    </div>
    <form action="<%= request.getContextPath() %>/ScheduleForm" method="post">
        <input type="hidden" name="action" value="cancel">
        <input type="hidden" name="scheduleId" id="csId">
        <div class="form-row-2">
            <div class="form-group">
                <label for="csReason">Reason</label>
                <select name="reason" id="csReason" class="form-control" required>
                    <option value="" selected disabled>Select a reason</option>
                    <option>Weather or safety concerns</option>
                    <option>Guide unavailable</option>
                    <option>Not enough bookings</option>
                </select>
            </div>
            <div class="form-group">
                <label for="csNote">Message to the customers (optional)</label>
                <input type="text" name="note" id="csNote" class="form-control">
            </div>
        </div>
        <button type="submit" class="btn btn-danger-solid btn-pill btn-sm">Yes, cancel this tour date</button>
        <button type="button" class="btn btn-muted btn-pill btn-sm" onclick="showSchedulePanel(null)">back</button>
    </form>
</div>

