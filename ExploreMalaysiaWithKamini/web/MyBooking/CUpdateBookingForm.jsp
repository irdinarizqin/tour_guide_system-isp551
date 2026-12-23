<%-- 
    Document   : CUpdateBookingForm
    Created on : Dec 23, 2026, 12:03:21 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openCUpdateBooking(btn) {
        const d = btn.dataset;
        const paid = d.status !== 'PENDING';
        document.getElementById('cuId').value = d.id;
        document.getElementById('cuTitle').innerText = d.pkg + ' - ' + d.id;
        document.getElementById('cuPax').value = d.pax;
        document.getElementById('cuPax').readOnly = paid;
        document.getElementById('cuPaxNote').style.display = paid ? 'block' : 'none';
        document.getElementById('cuHotel').value = d.hotel;
        document.getElementById('cuPickup').value = d.pickup;
        document.getElementById('cuReq').value = d.req;
        toggleModal('cUpdateBookingModal', true);
    }
</script>
<div id="cUpdateBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Update Booking</h3>
        <p id="cuTitle" class="muted" style="margin-bottom:12px;"></p>
        <form action="<%= request.getContextPath() %>/CBookingForm" method="post">
            <input type="hidden" name="action" value="updateDetails">
            <input type="hidden" name="bookingId" id="cuId">
            <div class="form-group">
                <label>Number of people <span class="req">*</span></label>
                <input type="number" name="pax" id="cuPax" class="form-control" min="1" max="15" required>
                <small id="cuPaxNote" class="field-hint" style="display:none;">The number of people can't be changed after payment. Contact Kamini to change it.</small>
            </div>
            <div class="form-group"><label>Hotel name <span class="req">*</span></label><input type="text" name="hotelName" id="cuHotel" class="form-control" required></div>
            <div class="form-group"><label>Pickup details and address <span class="req">*</span></label><input type="text" name="pickupDetails" id="cuPickup" class="form-control" required></div>
            <div class="form-group"><label>Special requests</label><input type="text" name="specialRequests" id="cuReq" class="form-control"></div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('cUpdateBookingModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Changes</button>
            </div>
        </form>
    </div>
</div>

