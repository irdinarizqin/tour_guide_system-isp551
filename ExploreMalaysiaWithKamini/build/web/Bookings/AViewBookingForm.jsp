<%-- 
    Document   : AViewBookingForm
    Created on : Dec 23, 2026, 11:56:05 AM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openAViewBooking(btn) {
        const d = btn.dataset;
        document.getElementById('avRef').innerText = d.ref;
        document.getElementById('avStatus').innerText = d.status;
        document.getElementById('avCust').innerText = d.cust;
        document.getElementById('avPkg').innerText = d.pkg;
        document.getElementById('avDate').innerText = d.date;
        document.getElementById('avPax').innerText = d.pax;
        document.getElementById('avTotal').innerText = 'RM' + d.total;
        document.getElementById('avHotel').innerText = d.hotel || '-';
        document.getElementById('avPickup').innerText = d.pickup || '-';
        document.getElementById('avReq').innerText = d.req || 'None';
        document.getElementById('avBooked').innerText = d.booked;
        toggleModal('aViewBookingModal', true);
    }
</script>
<div id="aViewBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Booking <span id="avRef"></span></h3>
        <dl class="detail-list">
            <dt>Status</dt><dd id="avStatus"></dd>
            <dt>Customer</dt><dd id="avCust"></dd>
            <dt>Tour</dt><dd id="avPkg"></dd>
            <dt>Tour date</dt><dd id="avDate"></dd>
            <dt>People</dt><dd id="avPax"></dd>
            <dt>Total</dt><dd id="avTotal"></dd>
            <dt>Hotel</dt><dd id="avHotel"></dd>
            <dt>Pickup</dt><dd id="avPickup"></dd>
            <dt>Special requests</dt><dd id="avReq"></dd>
            <dt>Booked on</dt><dd id="avBooked"></dd>
        </dl>
        <div class="modal-actions"><button type="button" class="btn btn-secondary" onclick="toggleModal('aViewBookingModal', false)">Close</button></div>
    </div>
</div>
