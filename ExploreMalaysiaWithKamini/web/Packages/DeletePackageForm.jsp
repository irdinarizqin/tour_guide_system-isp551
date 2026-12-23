<%-- 
    Document   : DeletePackageForm
    Created on : Dec 14, 2026, 4:45:39 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openDeletePackage(btn) {
        document.getElementById('delId').value = btn.dataset.id;
        document.getElementById('delName').innerText = btn.dataset.name;
        toggleModal('deletePackageModal', true);
    }
</script>
<div id="deletePackageModal" class="modal-overlay">
    <div class="modal-box" style="max-width:420px;">
        <h3>Delete Package?</h3>
        <p><strong id="delName"></strong> will be removed from the tour list.</p>
        <p class="muted" style="margin-top:6px;">Packages that already have schedules can't be deleted. Set them to Inactive instead.</p>
        <form action="<%= request.getContextPath() %>/TourPackageForm" method="post">
            <input type="hidden" name="action" value="delete">
            <input type="hidden" name="packageId" id="delId">
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('deletePackageModal', false)">Keep Package</button>
                <button type="submit" class="btn btn-danger">Delete Package</button>
            </div>
        </form>
    </div>
</div>