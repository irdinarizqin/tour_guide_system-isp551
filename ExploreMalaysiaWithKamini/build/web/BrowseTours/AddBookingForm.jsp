<%-- 
    Document   : AddBookingForm
    Created on : Dec 23, 2026, 11:57:52 AM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<div id="addBookingModal" class="modal-overlay">
    <div class="modal-box booking-modal-card">
        <div style="display:flex;justify-content:space-between;align-items:flex-start;">
            <div>
                <h3 style="margin:0;">Confirm Your Booking</h3>
                <p class="booking-subtitle">Tour: <strong id="abTourName"></strong></p>
            </div>
            <button type="button" onclick="closeAddBookingModal()" style="background:none;border:none;font-size:20px;cursor:pointer;color:#6b7280;">×</button>
        </div>

        <form id="addBookingForm" action="<%= request.getContextPath() %>/BookTour" method="post" onsubmit="return validateBookingSubmit();">
            <input type="hidden" name="action" value="create">
            <input type="hidden" name="scheduleId" id="abScheduleId" required>

            <div class="form-group date-picker-wrap">
                <label>Select Tour Date <span class="req">*</span></label>
                <button type="button" id="abDateTrigger" class="date-picker-trigger placeholder" onclick="toggleCalendarPopover()"
                        style="display:flex;align-items:center;justify-content:space-between;gap:10px;">
                    <span id="abDateLabel">Click to pick an available date...</span>
                </button>
                <small id="abSeatsHint" class="field-hint"></small>

                <div id="abCalendarPopover" class="calendar-popover">
                    <div class="cal-header">
                        <button type="button" class="btn btn-secondary btn-sm" onclick="shiftCalendarMonth(-1)">‹</button>
                        <strong id="abCalMonthLabel"></strong>
                        <button type="button" class="btn btn-secondary btn-sm" onclick="shiftCalendarMonth(1)">›</button>
                    </div>
                    <div class="cal-grid" id="abCalGrid"></div>
                    <div class="cal-legend">
                        <span><i style="background:#ecfdf5;border:1px solid #10b981;"></i>Available</span>
                        <span><i style="background:#f8fafc;border:1px solid #e2e8f0;"></i>Unavailable</span>
                    </div>
                </div>
            </div>

            <div class="form-group">
                <label for="abPax">Number of Pax <span class="req">*</span> <span class="muted small">(Max 12 pax)</span></label>
                <input type="number" name="pax" id="abPax" class="form-control" value="1" min="1" max="12" onchange="onPaxChanged()" oninput="onPaxChanged()" required>
                <small id="abPaxError" class="field-error" style="display:none;"></small>
            </div>

            <div class="form-group">
                <label for="abHotel">Hotel Name <span class="req">*</span></label>
                <input type="text" id="abHotel" name="hotelName" class="form-control" placeholder="E.g., Shangri-La Kuala Lumpur" required>
            </div>

            <div class="form-group">
                <label for="abPickup">Pickup Details & Address <span class="req">*</span></label>
                <input type="text" id="abPickup" name="pickupDetails" class="form-control" placeholder="Hotel lobby, suite number, or custom pickup point..." required>
            </div>

            <div class="form-group">
                <label for="abReq">Special Requests <span class="muted small">(Optional)</span></label>
                <textarea id="abReq" name="specialRequests" class="form-control" rows="2" placeholder="Dietary restrictions, wheelchair access, child seats..."></textarea>
            </div>

            <div class="total-summary-box">
                <div>
                    <div style="font-size:13px;font-weight:600;color:#065f46;">Estimated Total</div>
                    <div id="abTotalBreakdown" class="muted small">RM0.00 × 1 pax</div>
                </div>
                <div style="text-align:right;">
                    <div style="font-size:10px;font-weight:700;color:#059669;letter-spacing:0.05em;">TOTAL</div>
                    <strong id="abTotal">RM0.00</strong>
                </div>
            </div>

            <div class="modal-actions">
                <button type="button" class="btn btn-secondary btn-sm" onclick="closeAddBookingModal()">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Confirm & Book</button>
            </div>
        </form>
    </div>
</div>

<script>
    const AB_MAX_PAX = 12;
    let abUnitPrice = 0;
    let abPackageSchedules = [];
    let abCalYear = 2026;
    let abCalMonth = 11; // 0-indexed (December 2026)
    let abSelectedDate = null;

    function setPaxError(msg) {
        const errEl = document.getElementById('abPaxError');
        const inputEl = document.getElementById('abPax');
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

    function updateSlotsSummaryHint() {
        const hintEl = document.getElementById('abSeatsHint');
        const rawPax = parseInt(document.getElementById('abPax').value || '1', 10);
        const pax = Number.isNaN(rawPax) || rawPax < 1 ? 1 : rawPax;

        const today = new Date();
        today.setHours(0, 0, 0, 0);

        const upcoming = abPackageSchedules
            .filter(s => new Date(s.date + 'T00:00:00') >= today && s.seatsLeft > 0)
            .sort((a, b) => a.date.localeCompare(b.date));

        if (abSelectedDate) {
            const sched = abPackageSchedules.find(s => s.date === abSelectedDate);
            if (sched) {
                hintEl.innerText = sched.seatsLeft + ' slots still available on ' + sched.date + '.';
                return;
            }
        }

        if (upcoming.length === 0) {
            hintEl.innerText = 'No upcoming dates with available slots.';
            return;
        }

        const preview = upcoming.slice(0, 3).map(s => s.date + ' (' + s.seatsLeft + ' left)').join(' · ');
        const fitting = upcoming.filter(s => s.seatsLeft >= pax).length;
        hintEl.innerText = 'Available slots: ' + preview + (fitting === 0 ? ' — none fit ' + pax + ' pax.' : '');
    }

    function openAddBookingForTour(btn) {
        if (!btn) return;
        const d = btn.dataset;
        abUnitPrice = Number(d.price) || 0;
        abSelectedDate = null;

        document.getElementById('abTourName').innerText = d.name || '';
        document.getElementById('abScheduleId').value = '';
        document.getElementById('abDateLabel').innerText = 'Click to pick an available date...';
        document.getElementById('abDateTrigger').classList.add('placeholder');
        document.getElementById('abPax').value = 1;
        document.getElementById('abPax').max = AB_MAX_PAX;
        setPaxError('');
        document.getElementById('abCalendarPopover').classList.remove('open');

        const allScheds = window.SPORTIFY_SCHEDULES || [];
        abPackageSchedules = allScheds.filter(s => s.packageId === d.id && s.status === 'ACTIVE');

        const firstAvail = abPackageSchedules.find(s => s.seatsLeft > 0);
        const baseDate = firstAvail ? new Date(firstAvail.date + 'T00:00:00') : new Date();
        abCalYear = baseDate.getFullYear();
        abCalMonth = baseDate.getMonth();

        updateSlotsSummaryHint();
        renderBookingCalendar();
        updateBookingTotal();
        toggleModal('addBookingModal', true);
    }

    function closeAddBookingModal() {
        document.getElementById('abCalendarPopover').classList.remove('open');
        setPaxError('');
        toggleModal('addBookingModal', false);
    }

    function toggleCalendarPopover() {
        const pop = document.getElementById('abCalendarPopover');
        pop.classList.toggle('open');
        if (pop.classList.contains('open')) {
            renderBookingCalendar();
        }
    }

    function shiftCalendarMonth(delta) {
        abCalMonth += delta;
        if (abCalMonth < 0) { abCalMonth = 11; abCalYear--; }
        if (abCalMonth > 11) { abCalMonth = 0; abCalYear++; }
        renderBookingCalendar();
    }

    function formatIsoDate(y, m, day) {
        return y + '-' + String(m + 1).padStart(2, '0') + '-' + String(day).padStart(2, '0');
    }

    function renderBookingCalendar() {
        const grid = document.getElementById('abCalGrid');
        const label = document.getElementById('abCalMonthLabel');
        const rawPax = parseInt(document.getElementById('abPax').value || '1', 10);
        const pax = Math.min(AB_MAX_PAX, Math.max(1, rawPax));

        const monthNames = ['January','February','March','April','May','June','July','August','September','October','November','December'];
        label.innerText = monthNames[abCalMonth] + ' ' + abCalYear;

        const scheduleByDate = {};
        abPackageSchedules.forEach(s => { scheduleByDate[s.date] = s; });

        const today = new Date();
        today.setHours(0, 0, 0, 0);

        const firstDay = new Date(abCalYear, abCalMonth, 1).getDay();
        const daysInMonth = new Date(abCalYear, abCalMonth + 1, 0).getDate();

        const dows = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];
        let html = dows.map(d => '<div class="cal-dow">' + d + '</div>').join('');

        for (let i = 0; i < firstDay; i++) {
            html += '<div></div>';
        }

        for (let day = 1; day <= daysInMonth; day++) {
            const iso = formatIsoDate(abCalYear, abCalMonth, day);
            const cellDate = new Date(abCalYear, abCalMonth, day);
            const sched = scheduleByDate[iso];
            const isAvailable = sched && cellDate >= today && sched.seatsLeft >= pax;

            if (isAvailable) {
                const selectedClass = (abSelectedDate === iso) ? ' selected' : '';
                html += '<button type="button" class="cal-day available' + selectedClass + '" ' +
                        'title="' + sched.startTime + ' (' + sched.seatsLeft + ' slots left)" ' +
                        'onclick="selectCalendarDate(\'' + iso + '\')">' + day + '</button>';
            } else {
                const reason = sched && sched.seatsLeft > 0 && sched.seatsLeft < pax
                    ? 'Only ' + sched.seatsLeft + ' slots left'
                    : 'Unavailable';
                html += '<button type="button" class="cal-day disabled" disabled title="' + reason + '">' + day + '</button>';
            }
        }
        grid.innerHTML = html;
    }

    function selectCalendarDate(iso) {
        const sched = abPackageSchedules.find(s => s.date === iso);
        if (!sched) return;
        abSelectedDate = iso;
        document.getElementById('abScheduleId').value = sched.scheduleId;
        document.getElementById('abDateLabel').innerText = iso + ' (' + sched.startTime + ' · ' + sched.seatsLeft + ' slots left)';
        document.getElementById('abDateTrigger').classList.remove('placeholder');
        document.getElementById('abPax').max = Math.min(AB_MAX_PAX, sched.seatsLeft);
        document.getElementById('abCalendarPopover').classList.remove('open');
        updateSlotsSummaryHint();
        renderBookingCalendar();
    }

    function onPaxChanged() {
        const paxInput = document.getElementById('abPax');
        const raw = paxInput.value.trim();
        const pax = raw === '' ? NaN : parseInt(raw, 10);

        if (!Number.isNaN(pax) && pax > AB_MAX_PAX) {
            setPaxError('Number of pax has exceeded the maximum limit of ' + AB_MAX_PAX + '.');
        } else if (!Number.isNaN(pax) && pax < 1) {
            setPaxError('Number of pax must be at least 1.');
        } else {
            setPaxError('');
        }

        if (abSelectedDate && !Number.isNaN(pax) && pax >= 1 && pax <= AB_MAX_PAX) {
            const sched = abPackageSchedules.find(s => s.date === abSelectedDate);
            if (!sched || sched.seatsLeft < pax) {
                abSelectedDate = null;
                document.getElementById('abScheduleId').value = '';
                document.getElementById('abDateLabel').innerText = 'Click to pick an available date...';
                document.getElementById('abDateTrigger').classList.add('placeholder');
            }
        }
        updateSlotsSummaryHint();
        renderBookingCalendar();
        updateBookingTotal();
    }

    function updateBookingTotal() {
        const rawPax = parseInt(document.getElementById('abPax').value || '0', 10);
        const pax = Number.isNaN(rawPax) || rawPax < 1 ? 1 : rawPax;
        const total = abUnitPrice * pax;
        document.getElementById('abTotalBreakdown').innerText = 'RM' + abUnitPrice.toFixed(2) + ' × ' + pax + ' pax';
        document.getElementById('abTotal').innerText = 'RM' + total.toFixed(2);
    }

    function validateBookingSubmit() {
        if (!document.getElementById('abScheduleId').value) {
            alert('Please select an available tour date from the calendar.');
            document.getElementById('abCalendarPopover').classList.add('open');
            return false;
        }
        const pax = parseInt(document.getElementById('abPax').value || '0', 10);
        if (Number.isNaN(pax) || pax < 1) {
            setPaxError('Number of pax must be at least 1.');
            document.getElementById('abPax').focus();
            return false;
        }
        if (pax > AB_MAX_PAX) {
            setPaxError('Number of pax has exceeded the maximum limit of ' + AB_MAX_PAX + '.');
            document.getElementById('abPax').focus();
            return false;
        }
        setPaxError('');
        return true;
    }

    document.addEventListener('click', function (e) {
        const wrap = document.querySelector('#addBookingModal .date-picker-wrap');
        const pop = document.getElementById('abCalendarPopover');
        if (wrap && pop && pop.classList.contains('open') && !wrap.contains(e.target)) {
            pop.classList.remove('open');
        }
    });
</script>