<%-- 
    Document   : RejectPaymentForm
    Created on : Dec 23, 2026, 12:13:43 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openRejectPayment(p) {
        document.getElementById('rjId').value = p.id;
        document.getElementById('rjLabel').innerText = 'RM' + p.amount + ' for booking ' + p.booking + ' (' + p.cust + ')';
        toggleModal('rejectPaymentModal', true);
    }
</script>
<div id="rejectPaymentModal" class="modal-overlay">
    <div class="modal-box" style="max-width:440px;">
        <h3>Reject Payment</h3>
        <p id="rjLabel" class="muted"></p>
        <p style="margin:10px 0 12px;">The customer will see your reason and can upload a new receipt.</p>
        <form action="<%= request.getContextPath() %>/PaymentForm" method="post">
            <input type="hidden" name="action" value="reject">
            <input type="hidden" name="paymentId" id="rjId">
            <div class="form-group"><label>Reason <span class="req">*</span></label><input type="text" name="reason" class="form-control" placeholder="e.g. Amount does not match" required></div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('rejectPaymentModal', false)">Back</button>
                <button type="submit" class="btn btn-danger">Reject Payment</button>
            </div>
        </form>
    </div>
</div>
