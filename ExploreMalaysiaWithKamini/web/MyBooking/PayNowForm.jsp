<%-- 
    Document   : PayNowForm
    Created on : Dec 23, 2026, 12:05:14 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openPayNow(btn) {
        const d = btn.dataset;
        document.getElementById('pnId').value = d.id;
        document.getElementById('pnRef').innerText = 'Booking ' + d.id;
        document.getElementById('pnPkg').innerText = d.pkg;
        document.getElementById('pnAmount').innerText = 'RM' + d.amount;
        toggleModal('payNowModal', true);
    }
</script>
<div id="payNowModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Pay Now</h3>
        <p id="pnRef" class="muted"></p>
        <div class="total-box">
            <span id="pnPkg"></span>
            <strong id="pnAmount"></strong>
        </div>
        <p class="muted" style="margin-bottom:12px;">Transfer the amount to Kamini's bank account, then enter your receipt file name or transfer reference below. Kamini will confirm your booking once she checks it.</p>
        <form action="<%= request.getContextPath() %>/upload-receipt" method="post">
            <input type="hidden" name="bookingId" id="pnId">
            <div class="form-group">
                <label>Receipt file name or reference <span class="req">*</span></label>
                <input type="text" name="filePath" class="form-control" placeholder="e.g. receipts/transfer.jpg" required>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('payNowModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Submit Receipt</button>
            </div>
        </form>
    </div>
</div>
