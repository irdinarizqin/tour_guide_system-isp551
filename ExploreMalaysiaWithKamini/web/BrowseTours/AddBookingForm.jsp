<%-- 
    Document   : AddBookingForm
    Created on : Dec 23, 2026, 11:57:52 AM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    let abUnitPrice = 0;
    function openAddBooking(tour, date) {
        abUnitPrice = Number(tour.price);
        document.getElementById('abTour').innerText = tour.name;
        document.getElementById('abDate').innerText = date.date + ', ' + date.time;
        document.getElementById('abSeats').innerText = date.seats + ' seats left on this date';
        document.getElementById('abScheduleId').value = date.schedule;
        const pax = document.getElementById('abPax');
        pax.max = date.seats;
        pax.value = Math.min(2, Number(date.seats));
        updateBookingTotal();
        toggleModal('addBookingModal', true);
    }
    function updateBookingTotal() {
        const pax = parseInt(document.getElementById('abPax').value || 0);
        document.getElementById('abTotal').innerText = 'RM' + (abUnitPrice * Math.max(pax, 0)).toFixed(2);
    }
</script>
<div id="addBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Book Your Tour</h3>
        <dl class="detail-list">
            <dt>Tour</dt><dd id="abTour"></dd>
            <dt>Date</dt><dd id="abDate"></dd>
        </dl>
        <form action="<%= request.getContextPath() %>/BrowseToursForm" method="post">
            <input type="hidden" name="action" value="create">
            <input type="hidden" name="scheduleId" id="abScheduleId">
            <div class="form-group">
                <label>Number of people <span class="req">*</span></label>
                <input type="number" name="pax" id="abPax" class="form-control" value="2" min="1" oninput="updateBookingTotal()" required>
                <small id="abSeats" class="field-hint"></small>
            </div>
            <div class="form-group">
                <label>Hotel name <span class="req">*</span></label>
                <input type="text" name="hotelName" class="form-control" placeholder="e.g. Shangri-La Kuala Lumpur" required>
            </div>
            <div class="form-group">
                <label>Pickup details and address <span class="req">*</span></label>
                <input type="text" name="pickupDetails" class="form-control" placeholder="e.g. Hotel lobby" required>
            </div>
            <div class="form-group">
                <label>Special requests</label>
                <input type="text" name="specialRequests" class="form-control" placeholder="Dietary needs, wheelchair access, child seats">
            </div>
            <div class="total-box">
                <span>Estimated total</span>
                <strong id="abTotal">RM0.00</strong>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('addBookingModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Confirm &amp; Book</button>
            </div>
        </form>
    </div>
</div>
