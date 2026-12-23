<%-- 
    Document   : ApprovePaymentForm
    Created on : Dec 23, 2026, 12:10:36 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openApprovePayment(p) {
        document.getElementById('apId').value = p.id;
        document.getElementById('apLabel').innerText = 'RM' + p.amount + ' for booking ' + p.booking + ' (' + p.cust + ')';
        toggleModal('approvePaymentModal', true);
    }
</script>
<div id="approvePaymentModal" class="modal-overlay">
    <div class="modal-box" style="max-width:440px;">
        <h3>Approve Payment</h3>
        <p id="apLabel" class="muted"></p>
        <p style="margin:10px 0 12px;">The booking will be confirmed and the customer will see it as paid.</p>
        <form action="<%= request.getContextPath() %>/PaymentForm" method="post">
            <input type="hidden" name="action" value="approve">
            <input type="hidden" name="paymentId" id="apId">
            <div class="form-group"><label>Note (optional)</label><input type="text" name="reason" class="form-control"></div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('approvePaymentModal', false)">Back</button>
                <button type="submit" class="btn btn-primary">Approve Payment</button>
            </div>
        </form>
    </div>
</div>
