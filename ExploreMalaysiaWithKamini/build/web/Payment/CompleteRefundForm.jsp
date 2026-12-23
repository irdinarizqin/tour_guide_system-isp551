<%-- 
    Document   : CompleteRefundForm
    Created on : Dec 23, 2026, 12:11:26 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openCompleteRefund(btn) {
        const d = btn.dataset;
        document.getElementById('crId').value = d.id;
        document.getElementById('crMeta').innerText = 'Refund ' + d.id + ' for booking ' + d.booking;
        document.getElementById('crAmount').innerText = 'RM' + d.amount;
        document.getElementById('crBank').innerText = d.bank;
        document.getElementById('crHolder').innerText = d.holder;
        document.getElementById('crAcct').innerText = d.acct;
        toggleModal('completeRefundModal', true);
    }
</script>
<div id="completeRefundModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Complete Refund</h3>
        <p id="crMeta" class="muted"></p>
        <dl class="detail-list">
            <dt>Amount</dt><dd id="crAmount"></dd>
            <dt>Bank</dt><dd id="crBank"></dd>
            <dt>Account holder</dt><dd id="crHolder"></dd>
            <dt>Account number</dt><dd id="crAcct"></dd>
        </dl>
        <p class="muted" style="margin-bottom:12px;">Transfer the amount from your bank, then enter the transaction reference here.</p>
        <form action="<%= request.getContextPath() %>/PaymentForm" method="post">
            <input type="hidden" name="action" value="process">
            <input type="hidden" name="refundId" id="crId">
            <div class="form-group"><label>Transaction reference <span class="req">*</span></label><input type="text" name="transferRef" class="form-control" required></div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('completeRefundModal', false)">Back</button>
                <button type="submit" class="btn btn-primary">Mark as Transferred</button>
            </div>
        </form>
    </div>
</div>

