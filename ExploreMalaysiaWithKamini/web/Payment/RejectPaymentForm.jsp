<%-- 
    Document   : RejectPaymentForm
    Created on : Dec 23, 2026, 12:13:43 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openRejectPayment(p, reason, remarks) {
        document.getElementById('rjReason').value = reason;
        document.getElementById('rjRemarks').value = remarks;
        document.getElementById('rjShown').innerText = 'Reason: ' + reason + (remarks ? ' - ' + remarks : '');
        document.getElementById('rjId').value = p.id;
        document.getElementById('rjLabel').innerText = 'RM' + p.amount + ' for booking ' + p.booking + ' (' + p.cust + ')';
        toggleModal('rejectPaymentModal', true);
    }
</script>
<div id="rejectPaymentModal" class="modal-overlay">
    <div class="modal-box" style="max-width:440px;">
        <h3>Reject Payment</h3>
        <p id="rjLabel" class="muted"></p>
        <p style="margin:10px 0 12px;">Do you want to reject this receipt? The customer will see your reason.</p>
        <form action="<%= request.getContextPath() %>/PaymentForm" method="post">
            <input type="hidden" name="action" value="reject">
            <input type="hidden" name="paymentId" id="rjId">
            <p id="rjShown" style="margin-bottom:12px;"></p>
            <input type="hidden" name="reason" id="rjReason">
            <input type="hidden" name="remarks" id="rjRemarks">
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('rejectPaymentModal', false)">Cancel</button>
                <button type="submit" class="btn btn-danger">OK</button>
            </div>
        </form>
    </div>
</div>
