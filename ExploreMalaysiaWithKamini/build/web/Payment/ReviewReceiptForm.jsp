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
        document.getElementById('rvMeta').innerText = 'Booking ' + rrPayment.booking + ' - ' + rrPayment.cust + ', ' + rrPayment.pkg;
        document.getElementById('rvAmount').innerText = 'RM' + rrPayment.amount;
        const link = document.getElementById('rvFile');
        link.innerText = rrPayment.file || 'No file';
        link.href = rrPayment.file ? '<%= request.getContextPath() %>/' + rrPayment.file : '#';
        toggleModal('reviewReceiptModal', true);
    }
    function decideReceipt(approve) {
        toggleModal('reviewReceiptModal', false);
        if (approve) {
            openApprovePayment(rrPayment);
        } else {
            openRejectPayment(rrPayment);
        }
    }
</script>
<div id="reviewReceiptModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Review Receipt</h3>
        <p id="rvMeta" class="muted"></p>
        <dl class="detail-list">
            <dt>Amount due</dt><dd id="rvAmount"></dd>
            <dt>Receipt file</dt><dd><a id="rvFile" href="#" target="_blank"></a></dd>
        </dl>
        <p class="muted">Open the receipt and check that the amount and booking reference match.</p>
        <div class="modal-actions">
            <button type="button" class="btn btn-secondary" onclick="toggleModal('reviewReceiptModal', false)">Close</button>
            <button type="button" class="btn btn-danger" onclick="decideReceipt(false)">Reject</button>
            <button type="button" class="btn btn-primary" onclick="decideReceipt(true)">Approve</button>
        </div>
    </div>
</div>

