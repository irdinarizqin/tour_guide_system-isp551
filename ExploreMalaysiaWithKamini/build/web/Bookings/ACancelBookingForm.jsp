<%-- 
    Document   : ACancelBookingForm
    Created on : Dec 23, 2026, 11:55:20 AM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openACancelBooking(btn) {
        document.getElementById('acId').value = btn.dataset.ref;
        document.getElementById('acLabel').innerText = btn.dataset.ref + ' - ' + btn.dataset.cust + ', ' + btn.dataset.pkg;
        document.getElementById('acRefundNote').style.display = btn.dataset.status === 'CONFIRMED' ? 'block' : 'none';
        toggleModal('aCancelBookingModal', true);
    }
</script>
<div id="aCancelBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Cancel Booking</h3>
        <p id="acLabel" class="muted"></p>
        <p id="acRefundNote" class="note-box" style="margin-top:10px;">This booking is paid. A full refund will be created and the customer will be asked for their bank details.</p>
        <form action="<%= request.getContextPath() %>/ABookingForm" method="post">
            <input type="hidden" name="action" value="cancel">
            <input type="hidden" name="bookingId" id="acId">
            <div class="form-group">
                <label>Reason <span class="req">*</span></label>
                <select name="reason" class="form-control">
                    <option>Weather or safety concerns</option>
                    <option>Guide unavailable</option>
                    <option>Payment not received</option>
                    <option>Customer request</option>
                </select>
            </div>
            <div class="form-group">
                <label>Message to the customer (optional)</label>
                <textarea name="note" class="form-control" rows="2"></textarea>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('aCancelBookingModal', false)">Back</button>
                <button type="submit" class="btn btn-danger">Cancel Booking</button>
            </div>
        </form>
    </div>
</div>
