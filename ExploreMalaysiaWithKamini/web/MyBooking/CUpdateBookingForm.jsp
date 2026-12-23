<%-- 
    Document   : CUpdateBookingForm
    Created on : Dec 23, 2026, 12:03:21 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    const CU_MAX_PAX = 12;

    function setCuPaxError(msg) {
        const errEl = document.getElementById('cuPaxError');
        const inputEl = document.getElementById('cuPax');
        if (msg) {
            errEl.innerText = msg;
            errEl.style.display = 'block';
            inputEl.setAttribute('aria-invalid', 'true');
        } else {
            errEl.innerText = '';
            errEl.style.display = 'none';
            inputEl.removeAttribute('aria-invalid');
        }
    }

    function openCUpdateBooking(btn) {
        const d = btn.dataset;
        const rawStatus = (d.rawStatus || d.status || '').toUpperCase();
        const paid = rawStatus !== 'PENDING';

        document.getElementById('cuId').value = d.id;
        document.getElementById('cuTitle').innerText = d.pkg + ' - ' + d.id;
        document.getElementById('cuPax').value = d.pax;
        document.getElementById('cuPax').readOnly = paid;
        document.getElementById('cuPaxNote').style.display = paid ? 'block' : 'none';
        setCuPaxError('');
        document.getElementById('cuHotel').value = d.hotel;
        document.getElementById('cuPickup').value = d.pickup;
        document.getElementById('cuReq').value = d.req;
        toggleModal('cUpdateBookingModal', true);
    }

    function onCuPaxChanged() {
        const inputEl = document.getElementById('cuPax');
        if (inputEl.readOnly) return;
        const raw = inputEl.value.trim();
        const pax = raw === '' ? NaN : parseInt(raw, 10);
        if (!Number.isNaN(pax) && pax > CU_MAX_PAX) {
            setCuPaxError('Number of pax has exceeded the maximum limit of ' + CU_MAX_PAX + '.');
        } else if (!Number.isNaN(pax) && pax < 1) {
            setCuPaxError('Number of pax must be at least 1.');
        } else {
            setCuPaxError('');
        }
    }

    function validateCuBookingSubmit() {
        const inputEl = document.getElementById('cuPax');
        if (inputEl.readOnly) return true;
        const pax = parseInt(inputEl.value || '0', 10);
        if (Number.isNaN(pax) || pax < 1) {
            setCuPaxError('Number of pax must be at least 1.');
            inputEl.focus();
            return false;
        }
        if (pax > CU_MAX_PAX) {
            setCuPaxError('Number of pax has exceeded the maximum limit of ' + CU_MAX_PAX + '.');
            inputEl.focus();
            return false;
        }
        setCuPaxError('');
        return true;
    }
</script>
<div id="cUpdateBookingModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Update Booking</h3>
        <p id="cuTitle" class="muted" style="margin-bottom:12px;"></p>
        <form action="<%= request.getContextPath() %>/CBookingForm" method="post" onsubmit="return validateCuBookingSubmit();">
            <input type="hidden" name="action" value="updateDetails">
            <input type="hidden" name="bookingId" id="cuId">
            <div class="form-group">
                <label>Number of people <span class="req">*</span> <span class="muted small">(Max 12 pax)</span></label>
                <input type="number" name="pax" id="cuPax" class="form-control" min="1" max="12" oninput="onCuPaxChanged()" onchange="onCuPaxChanged()" required>
                <small id="cuPaxError" class="field-error" style="display:none;"></small>
                <small id="cuPaxNote" class="field-hint" style="display:none;">The number of people can't be changed after payment. Contact Kamini to change it.</small>
            </div>
            <div class="form-group"><label>Hotel name <span class="req">*</span></label><input type="text" name="hotelName" id="cuHotel" class="form-control" required></div>
            <div class="form-group"><label>Pickup details and address <span class="req">*</span></label><input type="text" name="pickupDetails" id="cuPickup" class="form-control" required></div>
            <div class="form-group"><label>Special requests</label><input type="text" name="specialRequests" id="cuReq" class="form-control"></div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary btn-sm" onclick="toggleModal('cUpdateBookingModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Save Changes</button>
            </div>
        </form>
    </div>
</div>