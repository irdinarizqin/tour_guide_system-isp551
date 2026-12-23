<%-- 
    Document   : AddPackageForm
    Created on : Dec 14, 2026, 4:44:50 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<div id="addModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Add New Tour Package</h3>
        <form action="<%= request.getContextPath() %>/TourPackageForm" method="post">
            <input type="hidden" name="action" value="create">
            <div class="form-group"><label>Package name <span class="req">*</span></label><input type="text" name="tourName" class="form-control" required></div>
            <div class="form-group"><label>Destination <span class="req">*</span></label><input type="text" name="destination" class="form-control" placeholder="e.g. Port Dickson, Negeri Sembilan" required></div>
            <div class="form-row-3">
                <div class="form-group"><label>Price per person (RM) <span class="req">*</span></label><input type="number" step="0.01" min="0" name="price" class="form-control" required></div>
                <div class="form-group"><label>Duration <span class="req">*</span></label><input type="text" name="duration" class="form-control" placeholder="e.g. 1 Day" required></div>
                <div class="form-group"><label>Status <span class="req">*</span></label>
                    <select name="status" class="form-control"><option value="ACTIVE">Active</option><option value="INACTIVE">Inactive</option></select>
                </div>
            </div>
            <div class="form-group"><label>Category <span class="req">*</span></label>
                <select name="category" class="form-control">
                    <option>Nature &amp; Adventure</option>
                    <option>Beach &amp; Island</option>
                    <option>City &amp; Sightseeing</option>
                    <option>Cultural &amp; Heritage</option>
                </select>
            </div>
            <div class="form-group"><label>Description <span class="req">*</span></label><textarea name="description" class="form-control" rows="2" required></textarea></div>
            <div class="form-group"><label>Itinerary <span class="req">*</span></label><textarea name="itinerary" class="form-control" rows="4" placeholder="One stop per line, e.g. 8:00 AM - Hotel pickup" required></textarea></div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('addModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Add Package</button>
            </div>
        </form>
    </div>
</div>
