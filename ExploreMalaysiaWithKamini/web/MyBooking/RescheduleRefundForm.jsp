<%-- 
    Document   : RescheduleRefundForm
    Created on : Dec 23, 2026, 12:05:54 PM
    Author     : irdin
--%>

<%@page import="model.Schedule"%>
<%@page import="java.util.List"%>
<%@ page pageEncoding="UTF-8" %>
<%!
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
%>
<%
    List<Schedule> rrScheds = (List<Schedule>) request.getAttribute("schedules");
%>
<script>
    const RR_SCHEDULES = [
    <%
        if (rrScheds != null) {
            for (int i = 0; i < rrScheds.size(); i++) {
                Schedule sc = rrScheds.get(i);
                int seats = Math.max(0, sc.getCapacity() - sc.getBookedCount());
                String status = sc.getStatus() != null ? sc.getStatus().toUpperCase() : "ACTIVE";
                String dateStr = sc.getTourDate() != null ? sc.getTourDate().toString() : "";
                String timeStr = sc.getStartTime() != null ? sc.getStartTime() : "";
                if (i > 0) out.print(",");
    %>
        {
            scheduleId: "<%= h(sc.getScheduleId()) %>",
            packageName: "<%= h(sc.getPackageName()) %>",
            date: "<%= h(dateStr) %>",
            startTime: "<%= h(timeStr) %>",
            seatsLeft: <%= seats %>,
            status: "<%= h(status) %>"
        }
    <%
            }
        }
    %>
    ];

    let rrPkgName = '';
    let rrCurrentScheduleId = '';
    let rrPax = 1;
    let rrSelectedScheduleId = '';
    let rrCalYear = 2026;
    let rrCalMonth = 11;
    let rrSubmitting = false;

    function openRescheduleRefund(btn) {
        const d = btn.dataset;
        const paid = d.paid === 'true';

        rrPkgName = d.pkg || '';
        rrCurrentScheduleId = d.schedule || '';
        rrPax = Math.max(1, parseInt(d.pax || '1', 10));
        rrSelectedScheduleId = '';
        rrSubmitting = false;

        document.getElementById('rrTitle').innerText = 'Choose a New Date or Refund';
        document.getElementById('rrMeta').innerText = d.pkg + ' - ' + d.id + ' (' + rrPax + ' people)';
        document.getElementById('rrNotice').innerText = d.reason
            ? 'Kamini cancelled your tour date (' + d.reason + '). Move to another available date or request a full refund below.'
            : 'Kamini cancelled your tour date. Move to another available date or request a full refund below.';

        document.getElementById('rrBookingId').value = d.id;
        document.getElementById('rrRestoreStatus').value = paid ? 'CONFIRMED' : 'PENDING';
        document.getElementById('rrRefundBookingId').value = d.id;
        document.getElementById('rrNewScheduleId').value = '';
        document.getElementById('rrDateLabel').innerText = 'Click to pick an available date...';

        const dateSubmit = document.getElementById('rrDateSubmit');
        dateSubmit.disabled = true;
        dateSubmit.innerText = 'Confirm New Date';
        document.getElementById('rrCalPopover').classList.remove('open');

        document.getElementById('rrAmount').innerText = 'RM' + d.amount;
        document.getElementById('rrUnpaidRefundNote').style.display = paid ? 'none' : 'block';
        document.getElementById('rrRefundSubmit').disabled = !paid;
        document.querySelectorAll('#rrRefundForm .form-group, #rrRefundForm p:not(#rrUnpaidRefundNote), #rrRefundSubmit')
        .forEach(function (el) { el.style.display = paid ? '' : 'none'; });

        // Default to "Move to a new date"
        document.getElementById('rrChoiceDate').checked = true;
        switchRescheduleRefundMode('date');

        const matching = getRrMatchingSchedules();
        const first = matching.find(s => s.seatsLeft >= rrPax);
        const base = first ? new Date(first.date + 'T00:00:00') : new Date();
        rrCalYear = base.getFullYear();
        rrCalMonth = base.getMonth();

        document.getElementById('rrNoDates').style.display = matching.some(s => s.seatsLeft >= rrPax) ? 'none' : 'block';
        renderRrCalendar();
        toggleModal('rescheduleRefundModal', true);
    }

    function switchRescheduleRefundMode(mode) {
        const isDate = mode === 'date';
        document.getElementById('rrDateForm').style.display = isDate ? 'block' : 'none';
        document.getElementById('rrRefundForm').style.display = isDate ? 'none' : 'block';
        const refundActive = !isDate && !document.getElementById('rrRefundSubmit').disabled;
        document.querySelectorAll('#rrRefundForm input[type=text]').forEach(function (i) {
            i.required = refundActive;
        });
    }

    function getRrMatchingSchedules() {
        const today = new Date();
        today.setHours(0, 0, 0, 0);
        return RR_SCHEDULES.filter(function (s) {
            return s.packageName === rrPkgName
                && s.scheduleId !== rrCurrentScheduleId
                && s.status === 'ACTIVE'
                && new Date(s.date + 'T00:00:00') >= today;
        });
    }

    function toggleRrCalendar() {
        document.getElementById('rrCalPopover').classList.toggle('open');
        renderRrCalendar();
    }

    function shiftRrMonth(delta) {
        rrCalMonth += delta;
        if (rrCalMonth < 0) { rrCalMonth = 11; rrCalYear--; }
        if (rrCalMonth > 11) { rrCalMonth = 0; rrCalYear++; }
        renderRrCalendar();
    }

    function renderRrCalendar() {
        const grid = document.getElementById('rrCalGrid');
        const label = document.getElementById('rrCalMonthLabel');
        const months = ['January','February','March','April','May','June','July','August','September','October','November','December'];
        label.innerText = months[rrCalMonth] + ' ' + rrCalYear;

        const byDate = {};
        getRrMatchingSchedules().forEach(function (s) { byDate[s.date] = s; });

        const today = new Date();
        today.setHours(0, 0, 0, 0);

        const firstDay = new Date(rrCalYear, rrCalMonth, 1).getDay();
        const daysInMonth = new Date(rrCalYear, rrCalMonth + 1, 0).getDate();
        const dows = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];

        let html = dows.map(d => '<div class="cal-dow">' + d + '</div>').join('');
        for (let i = 0; i < firstDay; i++) html += '<div></div>';

        for (let day = 1; day <= daysInMonth; day++) {
            const iso = rrCalYear + '-' + String(rrCalMonth + 1).padStart(2, '0') + '-' + String(day).padStart(2, '0');
            const cellDate = new Date(rrCalYear, rrCalMonth, day);
            const sched = byDate[iso];
            const ok = sched && cellDate >= today && sched.seatsLeft >= rrPax;

            if (ok) {
                const selected = (rrSelectedScheduleId === sched.scheduleId) ? ' selected' : '';
                html += '<button type="button" class="cal-day available' + selected + '" ' +
                        'title="' + sched.startTime + ' (' + sched.seatsLeft + ' slots left)" ' +
                        'onclick="selectRrDate(\'' + sched.scheduleId + '\', \'' + iso + '\', \'' + sched.startTime + '\', ' + sched.seatsLeft + ')">' + day + '</button>';
            } else {
                const title = sched && sched.seatsLeft > 0 && sched.seatsLeft < rrPax
                    ? 'Only ' + sched.seatsLeft + ' slots left'
                    : 'Unavailable';
                html += '<button type="button" class="cal-day disabled" disabled title="' + title + '">' + day + '</button>';
            }
        }
        grid.innerHTML = html;
    }

    function selectRrDate(scheduleId, iso, startTime, seatsLeft) {
        rrSelectedScheduleId = scheduleId;
        document.getElementById('rrNewScheduleId').value = scheduleId;
        document.getElementById('rrDateLabel').innerText = iso + ' (' + startTime + ' · ' + seatsLeft + ' slots left)';
        document.getElementById('rrDateSubmit').disabled = false;
        document.getElementById('rrCalPopover').classList.remove('open');
        renderRrCalendar();
    }

    function validateRrDateSubmit() {
        if (rrSubmitting) {
            return false;
        }
        if (!document.getElementById('rrBookingId').value) {
            alert('Missing booking reference. Please close and reopen the modal.');
            return false;
        }
        if (!document.getElementById('rrNewScheduleId').value) {
            alert('Please pick an available date from the calendar.');
            document.getElementById('rrCalPopover').classList.add('open');
            return false;
        }
        rrSubmitting = true;
        const btn = document.getElementById('rrDateSubmit');
        btn.disabled = true;
        btn.innerText = 'Updating Date...';
        return true;
    }
</script>

<div id="rescheduleRefundModal" class="modal-overlay">
    <div class="modal-box">
        <h3 id="rrTitle"></h3>
        <p id="rrMeta" class="muted"></p>
        <div id="rrNotice" class="rr-notice"></div>

        <label class="rr-choice">
            <input type="radio" name="rrMode" id="rrChoiceDate" value="date" checked onchange="switchRescheduleRefundMode('date')">
            Move to a new date (no extra payment needed)
        </label>

        <form action="<%= request.getContextPath() %>/CBookingForm" method="post" id="rrDateForm" class="rr-panel" onsubmit="return validateRrDateSubmit();">
            <input type="hidden" name="action" value="reschedule">
            <input type="hidden" name="bookingId" id="rrBookingId">
            <input type="hidden" name="newScheduleId" id="rrNewScheduleId">
            <input type="hidden" name="restoreStatus" id="rrRestoreStatus" value="PENDING">

            <div class="form-group" style="margin-bottom:8px;">
                <button type="button" class="date-picker-trigger" onclick="toggleRrCalendar()"
                        style="display:flex;align-items:center;justify-content:space-between;gap:10px;">
                    <span id="rrDateLabel">Click to pick an available date...</span>
                </button>
                <small id="rrNoDates" class="field-hint" style="display:none;">No other dates with enough slots are open for this tour right now.</small>

                <div id="rrCalPopover" class="rr-cal-popover">
                    <div class="cal-header">
                        <button type="button" class="btn btn-secondary btn-sm" onclick="shiftRrMonth(-1)">‹</button>
                        <strong id="rrCalMonthLabel"></strong>
                        <button type="button" class="btn btn-secondary btn-sm" onclick="shiftRrMonth(1)">›</button>
                    </div>
                    <div class="cal-grid" id="rrCalGrid"></div>
                    <div class="cal-legend">
                        <span><i style="background:#ecfdf5;border:1px solid #10b981;"></i>Available</span>
                        <span><i style="background:#f8fafc;border:1px solid #e2e8f0;"></i>Unavailable</span>
                    </div>
                </div>
            </div>
            <button type="submit" id="rrDateSubmit" class="btn btn-primary btn-sm" disabled>Confirm New Date</button>
        </form>

        <div id="rrRefundChoiceWrap">
            <label class="rr-choice">
                <input type="radio" name="rrMode" id="rrChoiceRefund" value="refund" onchange="switchRescheduleRefundMode('refund')">
                Full refund of <span id="rrAmount"></span>
            </label>

            <form action="<%= request.getContextPath() %>/Refund" method="post" id="rrRefundForm" class="rr-panel" style="display:none;">
                <input type="hidden" name="action" value="request">
                <input type="hidden" name="bookingId" id="rrRefundBookingId">
                <p id="rrUnpaidRefundNote" class="muted" style="display:none;margin-bottom:10px;">No approved payment was recorded for this booking, so a refund cannot be requested.</p>
                <p class="muted" style="margin-bottom:10px;">Enter your bank account details so Kamini can transfer your full refund.</p>
                <div class="form-group"><label>Bank name <span class="req">*</span></label><input type="text" name="bankName" class="form-control" placeholder="e.g. Maybank"></div>
                <div class="form-group"><label>Account holder name <span class="req">*</span></label><input type="text" name="accountHolder" class="form-control"></div>
                <div class="form-group"><label>Account number <span class="req">*</span></label><input type="text" name="accountNumber" class="form-control" inputmode="numeric"></div>
                <button type="submit" id="rrRefundSubmit" class="btn btn-danger btn-sm">Request Refund</button>
            </form>
        </div>

        <div class="modal-actions">
            <button type="button" class="btn btn-secondary btn-sm" onclick="toggleModal('rescheduleRefundModal', false)">Close</button>
        </div>
    </div>
</div>