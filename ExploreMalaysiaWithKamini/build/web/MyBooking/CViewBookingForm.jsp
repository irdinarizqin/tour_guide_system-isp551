<%-- 
    Document   : CViewBookingForm
    Created on : Dec 23, 2026, 12:04:34 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    let currentBookingDetails = null;

    function openCViewBooking(btn) {
        const d = btn.dataset;
        currentBookingDetails = d;

        document.getElementById('cvTitle').innerText = d.pkg;
        document.getElementById('cvRef').innerText = d.id;
        document.getElementById('cvStatus').innerText = d.status;
        document.getElementById('cvDate').innerText = d.date;
        document.getElementById('cvPax').innerText = d.pax;
        document.getElementById('cvTotal').innerText = 'RM' + d.amount;
        document.getElementById('cvHotel').innerText = d.hotel || '-';
        document.getElementById('cvPickup').innerText = d.pickup || '-';
        document.getElementById('cvReq').innerText = d.req || 'None';
        document.getElementById('cvBooked').innerText = d.booked;

        const editBtn = document.getElementById('cvEditBtn');
        editBtn.style.display = (d.editable === 'true') ? 'inline-block' : 'none';

        toggleModal('cViewBookingModal', true);
    }

    function editFromBookingDetails() {
        if (!currentBookingDetails) return;
        toggleModal('cViewBookingModal', false);
        openCUpdateBooking({ dataset: currentBookingDetails });
    }
</script>
<div id="cViewBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3 id="cvTitle"></h3>
        <dl class="detail-list">
            <dt>Booking ref</dt><dd id="cvRef"></dd>
            <dt>Status</dt><dd id="cvStatus"></dd>
            <dt>Tour date</dt><dd id="cvDate"></dd>
            <dt>People</dt><dd id="cvPax"></dd>
            <dt>Total</dt><dd id="cvTotal"></dd>
            <dt>Hotel</dt><dd id="cvHotel"></dd>
            <dt>Pickup</dt><dd id="cvPickup"></dd>
            <dt>Special requests</dt><dd id="cvReq"></dd>
            <dt>Booked on</dt><dd id="cvBooked"></dd>
        </dl>
        <div class="modal-actions">
            <button type="button" class="btn btn-secondary btn-sm" onclick="toggleModal('cViewBookingModal', false)">Close</button>
            <button type="button" id="cvEditBtn" class="btn btn-primary btn-sm" onclick="editFromBookingDetails()">Update Booking</button>
        </div>
    </div>
</div>