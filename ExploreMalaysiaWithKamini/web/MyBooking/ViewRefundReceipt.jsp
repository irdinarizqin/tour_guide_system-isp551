<%-- 
    Document   : ViewRefundReceipt
    Created on : Dec 23, 2026, 12:06:54 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openRefundReceipt(btn) {
        const d = btn.dataset;
        const needBank = d.status === 'NEED BANK';
        const isApproved = d.status === 'APPROVED';
        const statusText = isApproved ? 'Transferred'
                : (d.status === 'PENDING' ? 'Being processed (within 7 days)' : 'Waiting for your bank details');
        document.getElementById('vrTitle').innerText = d.pkg + ' - ' + d.id;
        document.getElementById('vrRefundId').innerText = d.refund;
        document.getElementById('vrAmount').innerText = 'RM' + d.amount;
        document.getElementById('vrStatus').innerText = statusText;
        document.getElementById('vrReason').innerText = d.reason || '-';
        document.getElementById('vrRequested').innerText = d.requested || '-';
        document.getElementById('vrBank').innerText = d.bank ? d.bank + ', ' + d.holder + ', ' + d.acct : '-';
        document.getElementById('vrTransferRef').innerText = d.transferRef || (isApproved ? 'Recorded by admin' : '-');
        document.getElementById('vrTransferredDate').innerText = d.transferredDate || '-';
        const proof = document.getElementById('vrProof');
        proof.style.display = d.proof ? '' : 'none';
        proof.href = d.proof ? '<%= request.getContextPath() %>/' + d.proof : '#';
        document.getElementById('vrTransferWrap').style.display = isApproved ? '' : 'none';
        document.getElementById('vrBankForm').style.display = needBank ? 'block' : 'none';
        document.getElementById('vrBankRefundId').value = d.refund;
        toggleModal('viewRefundModal', true);
    }
</script>
<div id="viewRefundModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Refund Receipt</h3>
        <p id="vrTitle" class="muted"></p>
        <dl class="detail-list">
            <dt>Refund ID</dt><dd id="vrRefundId"></dd>
            <dt>Amount</dt><dd id="vrAmount"></dd>
            <dt>Status</dt><dd id="vrStatus"></dd>
            <dt>Reason</dt><dd id="vrReason"></dd>
            <dt>Requested on</dt><dd id="vrRequested"></dd>
            <dt>Paid to</dt><dd id="vrBank"></dd>
            <span id="vrTransferWrap" style="display:none;">
                <dt>Transfer ref</dt><dd id="vrTransferRef"></dd>
                <dt>Transferred on</dt><dd id="vrTransferredDate"></dd>
                <dt>Proof</dt><dd><a id="vrProof" href="#" target="_blank">View transfer proof</a></dd>
            </span>
        </dl>

        <form action="<%= request.getContextPath() %>/Refund" method="post" id="vrBankForm" class="decision-form">
            <input type="hidden" name="action" value="updateBank">
            <input type="hidden" name="refundId" id="vrBankRefundId">
            <p><strong>Kamini cancelled this tour.</strong> Add your bank details so she can send your refund.</p>
            <div class="form-group"><label>Bank name <span class="req">*</span></label><input type="text" name="bankName" class="form-control" placeholder="e.g. Maybank" required></div>
            <div class="form-group"><label>Account holder name <span class="req">*</span></label><input type="text" name="accountHolder" class="form-control" required></div>
            <div class="form-group"><label>Account number <span class="req">*</span></label><input type="text" name="accountNumber" class="form-control" inputmode="numeric" required></div>
            <button type="submit" class="btn btn-primary btn-sm">Save Bank Details</button>
        </form>

        <div class="modal-actions">
            <button type="button" class="btn btn-secondary" onclick="toggleModal('viewRefundModal', false)">Close</button>
        </div>
    </div>
</div>