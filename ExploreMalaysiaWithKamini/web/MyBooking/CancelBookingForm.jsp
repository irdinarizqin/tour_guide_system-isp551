<%-- 
    Document   : CancelBookingForm
    Created on : Dec 23, 2026, 12:02:37 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openCancelBooking(btn) {
        document.getElementById('cbId').value = btn.dataset.id;
        document.getElementById('cbLabel').innerText = btn.dataset.pkg + ' - ' + btn.dataset.id;
        toggleModal('cancelBookingModal', true);
    }
</script>
<div id="cancelBookingModal" class="modal-overlay">
    <div class="modal-box" style="max-width:440px;">
        <h3>Cancel Booking?</h3>
        <p id="cbLabel" class="muted"></p>
        <p style="margin:10px 0 14px;">You haven't paid for this booking yet, so there is nothing to refund.</p>
        <form action="<%= request.getContextPath() %>/CBookingForm" method="post">
            <input type="hidden" name="action" value="cancel">
            <input type="hidden" name="bookingId" id="cbId">
            <div class="form-group">
                <label>Reason</label>
                <select name="reason" class="form-control">
                    <option>Change of plans</option>
                    <option>Booked the wrong date</option>
                    <option>Found another tour</option>
                    <option>Other</option>
                </select>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary btn-sm" onclick="toggleModal('cancelBookingModal', false)">Keep Booking</button>
                <button type="submit" class="btn btn-danger btn-sm">Cancel Booking</button>
            </div>
        </form>
    </div>
</div>
