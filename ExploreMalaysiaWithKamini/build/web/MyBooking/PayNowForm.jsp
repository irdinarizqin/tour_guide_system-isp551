<%-- 
    Document   : PayNowForm
    Created on : Dec 23, 2026, 12:05:14 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    const PN_MAX_FILE_BYTES = 5 * 1024 * 1024; // 5 MB

    function setPayNowError(msg) {
        const errEl = document.getElementById('pnError');
        if (!errEl) return;
        errEl.innerText = msg || '';
        errEl.style.display = msg ? 'block' : 'none';
    }

    function openPayNow(btn) {
        const d = btn.dataset;
        document.getElementById('pnId').value = d.id;
        document.getElementById('pnRef').innerText = 'Booking ' + d.id;
        document.getElementById('pnPkg').innerText = d.pkg;
        document.getElementById('pnAmount').innerText = 'RM' + d.amount;
        document.getElementById('pnReceiptFile').value = '';
        document.getElementById('pnFileName').innerText = 'No file selected';
        setPayNowError('');
        toggleModal('payNowModal', true);
    }

    function onReceiptFileChanged(input) {
        const file = input.files && input.files[0];
        const labelEl = document.getElementById('pnFileName');
        if (!file) {
            labelEl.innerText = 'No file selected';
            setPayNowError('');
            return;
        }
        if (file.size > PN_MAX_FILE_BYTES) {
            setPayNowError('Receipt file must be 5 MB or smaller.');
            input.value = '';
            labelEl.innerText = 'No file selected';
            return;
        }
        setPayNowError('');
        labelEl.innerText = file.name;
    }

    function validatePayNowSubmit() {
        const input = document.getElementById('pnReceiptFile');
        const file = input.files && input.files[0];
        if (!file) {
            setPayNowError('Please choose a receipt image or PDF from your device.');
            input.focus();
            return false;
        }
        if (file.size > PN_MAX_FILE_BYTES) {
            setPayNowError('Receipt file must be 5 MB or smaller.');
            input.focus();
            return false;
        }
        setPayNowError('');
        return true;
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
        <p class="muted" style="margin-bottom:12px;">Transfer the amount to the bank account below, then attach your payment receipt from your device. Kamini will confirm your booking once she checks it.</p>

        <div class="bank-transfer-box">
            <div class="bank-transfer-title">Bank Transfer Details</div>
            <div class="bank-transfer-row">
                <span class="bank-transfer-label">Bank Name</span>
                <span class="bank-transfer-value">Maybank (Malayan Banking Berhad)</span>
            </div>
            <div class="bank-transfer-row">
                <span class="bank-transfer-label">Account Number</span>
                <span class="bank-transfer-value">1234 5678 9012</span>
            </div>
            <div class="bank-transfer-row">
                <span class="bank-transfer-label">Account Holder</span>
                <span class="bank-transfer-value">Tour Guide System Sdn Bhd</span>
            </div>
        </div>

        <form action="<%= request.getContextPath() %>/UploadReceipt" method="post" enctype="multipart/form-data" onsubmit="return validatePayNowSubmit();">
            <input type="hidden" name="bookingId" id="pnId">
            <div class="form-group">
                <label for="pnReceiptFile">Upload Transfer Receipt <span class="req">*</span> <span class="muted small">(JPG, PNG, WEBP, or PDF · Max 5 MB)</span></label>
                <input type="file" id="pnReceiptFile" name="receiptFile" class="form-control"
                       accept="image/jpeg,image/png,image/webp,application/pdf"
                       onchange="onReceiptFileChanged(this)" required>
                <small id="pnFileName" class="field-hint">No file selected</small>
                <small id="pnError" class="field-error" style="display:none;"></small>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary btn-sm" onclick="toggleModal('payNowModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary btn-sm">Submit Receipt</button>
            </div>
        </form>
    </div>
</div>