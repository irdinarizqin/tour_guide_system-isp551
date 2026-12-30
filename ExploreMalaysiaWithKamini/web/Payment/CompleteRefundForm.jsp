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
        document.getElementById('crMeta').innerText = 'Booking Ref: ' + d.booking;
        document.getElementById('crCust').innerText = d.cust;
        document.getElementById('crReason').innerText = d.reason;
        document.getElementById('crDue').innerText = d.due;
        document.getElementById('crAmount').innerText = 'RM' + d.amount;
        document.getElementById('crBank').innerText = d.bank;
        document.getElementById('crHolder').innerText = d.holder;
        document.getElementById('crAcct').innerText = d.acct;
        toggleModal('completeRefundModal', true);
    }
</script>
<div id="completeRefundModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Refund</h3>
        <p id="crMeta" class="muted"></p>
        <dl class="detail-list">
            <dt>Customer</dt><dd id="crCust"></dd>
            <dt>Why this refund exists</dt><dd id="crReason"></dd>
            <dt>Deadline</dt><dd id="crDue"></dd>
            <dt>Amount</dt><dd id="crAmount"></dd>
            <dt>Bank</dt><dd id="crBank"></dd>
            <dt>Account holder</dt><dd id="crHolder"></dd>
            <dt>Account number</dt><dd id="crAcct"></dd>
        </dl>
        <p class="muted" style="margin-bottom:12px;">Transfer the money to this account, then record it below. The customer will see the receipt.</p>
        <form action="<%= request.getContextPath() %>/RefundForm" method="post" enctype="multipart/form-data" onsubmit="return confirm('Mark this refund as completed?')">
            <input type="hidden" name="action" value="process">
            <input type="hidden" name="refundId" id="crId">
            <div class="form-group"><label>Transaction reference <span class="req">*</span></label><input type="text" name="transferRef" class="form-control" maxlength="50" required></div>
            <div class="form-group"><label>Transfer date <span class="req">*</span></label><input type="date" name="transferDate" class="form-control" value="<%= java.time.LocalDate.now() %>" max="<%= java.time.LocalDate.now() %>" required></div>
            <div class="form-group"><label>Bank transfer receipt (JPG, PNG or PDF, max 2 MB) <span class="req">*</span></label><input type="file" name="proofFile" class="form-control" accept="image/jpeg,image/png,application/pdf" required></div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('completeRefundModal', false)">Close</button>
                <button type="submit" class="btn btn-primary">Complete Refund</button>
            </div>
        </form>
    </div>
</div>

