<%-- 
    Document   : ReviewReceiptForm
    Created on : Dec 23, 2026, 12:14:24 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    let rrPayment = null;
    function openReviewReceipt(btn) {
        rrPayment = btn.dataset;
        const d = rrPayment, check = d.check === 'true';
        const set = function (id, v) { document.getElementById(id).innerText = v; };
        set('rvTitle', check ? 'Check Payment Receipt' : 'Payment Verification');
        set('rvMeta', 'Booking Ref: ' + d.booking);
        set('rvCust', d.cust);
        set('rvAmount', 'RM' + d.amount);
        set('rvPkg', d.pkg);
        const link = document.getElementById('rvFile');
        link.innerText = d.file ? (d.file.toLowerCase().endsWith('.pdf') ? 'Open PDF receipt' : 'Open receipt image') : 'No file';
        link.href = d.file ? '<%= request.getContextPath() %>/' + d.file : '#';
        document.getElementById('rvCheck').style.display = check ? '' : 'none';
        document.getElementById('rvResult').style.display = check ? 'none' : '';
        document.getElementById('rvReject').style.display = check ? '' : 'none';
        document.getElementById('rvApprove').style.display = check ? '' : 'none';
        set('rvClose', check ? 'Cancel' : 'Close');
        if (check) {
            const first = d.attempt === '1';
            set('rvNote', "This is the customer's " + (first ? '1st' : '2nd') + ' receipt. Check your bank account. If the full amount of RM'
                + d.amount + ' arrived, click Approve. If something is wrong, choose a reason and click Reject. '
                + (first ? 'The customer can upload one more.' : 'If you reject it, the booking closes.'));
            document.getElementById('rvReason').value = '';
            document.getElementById('rvRemarks').value = '';
            document.getElementById('rvError').style.display = 'none';
        } else {
            set('rvStatus', d.status);
            set('rvBy', d.by ? 'Kamini (' + d.by + ')' : '-');
            set('rvAt', d.at || '-');
            set('rvWhy', d.reason || '-');
        }
        toggleModal('reviewReceiptModal', true);
    }
    function decideReceipt(approve) {
        const reason = document.getElementById('rvReason').value;
        if (!approve && !reason) {
            document.getElementById('rvError').style.display = '';
            return;
        }
        toggleModal('reviewReceiptModal', false);
        if (approve) {
            openApprovePayment(rrPayment);
        } else {
            openRejectPayment(rrPayment, reason, document.getElementById('rvRemarks').value);
        }
    }
</script>
<div id="reviewReceiptModal" class="modal-overlay">
    <div class="modal-box">
        <h3 id="rvTitle"></h3>
        <p id="rvMeta" class="muted"></p>
        <dl class="detail-list">
            <dt>Customer</dt><dd id="rvCust"></dd>
            <dt>Amount</dt><dd id="rvAmount"></dd>
            <dt>Tour package</dt><dd id="rvPkg"></dd>
            <dt>Payment receipt</dt><dd><a id="rvFile" href="#" target="_blank"></a></dd>
        </dl>
        <div id="rvCheck">
            <p id="rvNote" class="muted" style="margin-bottom:12px;"></p>
            <div class="form-group"><label>Reason for rejecting (only needed if you reject, the customer will see it)</label>
                <select id="rvReason" class="form-control">
                    <option value="">Select a reason</option>
                    <option>Amount does not match</option>
                    <option>Money not received in bank account</option>
                    <option>Receipt is unclear or unreadable</option>
                    <option>Duplicate or previously used receipt</option>
                    <option>Other</option>
                </select>
                <div id="rvError" class="small" style="color:#b42318;display:none;">Please select a reason.</div>
            </div>
            <div class="form-group"><label>Rejection remarks (optional)</label><input type="text" id="rvRemarks" class="form-control" maxlength="150"></div>
        </div>
        <dl id="rvResult" class="detail-list">
            <dt>Status</dt><dd id="rvStatus"></dd>
            <dt>Verified by</dt><dd id="rvBy"></dd>
            <dt>Verified at</dt><dd id="rvAt"></dd>
            <dt>Reason</dt><dd id="rvWhy"></dd>
        </dl>
        <div class="modal-actions">
            <button type="button" id="rvClose" class="btn btn-secondary" onclick="toggleModal('reviewReceiptModal', false)">Close</button>
            <button type="button" id="rvReject" class="btn btn-danger" onclick="decideReceipt(false)">Reject</button>
            <button type="button" id="rvApprove" class="btn btn-primary" onclick="decideReceipt(true)">Approve</button>
        </div>
    </div>
</div>