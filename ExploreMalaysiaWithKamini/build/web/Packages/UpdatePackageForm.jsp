<%-- 
    Document   : UpdatePackageForm
    Created on : Dec 14, 2026, 4:45:23 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openUpdatePackage(btn) {
        const d = btn.dataset;
        document.getElementById('upId').value = d.id;
        document.getElementById('upName').value = d.name;
        document.getElementById('upDest').value = d.dest;
        document.getElementById('upPrice').value = d.price;
        document.getElementById('upDur').value = d.dur;
        document.getElementById('upCat').value = d.cat;
        document.getElementById('upStatus').value = d.status.toUpperCase();
        document.getElementById('upDesc').value = d.desc;
        document.getElementById('upItin').value = d.itin;
        toggleModal('updatePackageModal', true);
    }
</script>
<div id="updatePackageModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Update Tour Package</h3>
        <form action="<%= request.getContextPath() %>/TourPackageForm" method="post">
            <input type="hidden" name="action" value="update">
            <input type="hidden" name="packageId" id="upId">
            <div class="form-group"><label>Package name <span class="req">*</span></label><input type="text" name="tourName" id="upName" class="form-control" required></div>
            <div class="form-group"><label>Destination <span class="req">*</span></label><input type="text" name="destination" id="upDest" class="form-control" required></div>
            <div class="form-row-3">
                <div class="form-group"><label>Price per person (RM) <span class="req">*</span></label><input type="number" step="0.01" min="0" name="price" id="upPrice" class="form-control" required></div>
                <div class="form-group"><label>Duration <span class="req">*</span></label><input type="text" name="duration" id="upDur" class="form-control" required></div>
                <div class="form-group"><label>Status <span class="req">*</span></label>
                    <select name="status" id="upStatus" class="form-control"><option value="ACTIVE">Active</option><option value="INACTIVE">Inactive</option></select>
                </div>
            </div>
            <div class="form-group"><label>Category <span class="req">*</span></label>
                <select name="category" id="upCat" class="form-control">
                    <option>Nature &amp; Adventure</option>
                    <option>Beach &amp; Island</option>
                    <option>City &amp; Sightseeing</option>
                    <option>Cultural &amp; Heritage</option>
                </select>
            </div>
            <div class="form-group"><label>Description <span class="req">*</span></label><textarea name="description" id="upDesc" class="form-control" rows="2" required></textarea></div>
            <div class="form-group"><label>Itinerary <span class="req">*</span></label><textarea name="itinerary" id="upItin" class="form-control" rows="4" required></textarea></div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('updatePackageModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Save Changes</button>
            </div>
        </form>
    </div>
</div>
