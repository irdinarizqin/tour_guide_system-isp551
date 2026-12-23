<%-- 
    Document   : ViewPackageForm
    Created on : Dec 14, 2026, 4:45:04 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openViewPackage(btn) {
        const d = btn.dataset;
        document.getElementById('vpName').innerText = d.name;
        document.getElementById('vpDest').innerText = d.dest;
        document.getElementById('vpPrice').innerText = 'RM' + Number(d.price).toFixed(2) + ' per person';
        document.getElementById('vpDur').innerText = d.dur;
        document.getElementById('vpCat').innerText = d.cat;
        document.getElementById('vpStatus').innerText = d.status.charAt(0) + d.status.slice(1).toLowerCase();
        document.getElementById('vpDesc').innerText = d.desc;
        document.getElementById('vpItin').innerText = d.itin;
        toggleModal('viewPackageModal', true);
    }
</script>
<div id="viewPackageModal" class="modal-overlay">
    <div class="modal-box">
        <h3 id="vpName"></h3>
        <p class="muted" id="vpDest"></p>
        <dl class="detail-list">
            <dt>Price</dt><dd id="vpPrice"></dd>
            <dt>Duration</dt><dd id="vpDur"></dd>
            <dt>Category</dt><dd id="vpCat"></dd>
            <dt>Status</dt><dd id="vpStatus"></dd>
        </dl>
        <p><strong>Description</strong></p>
        <div class="text-box" id="vpDesc"></div>
        <p><strong>Itinerary</strong></p>
        <div class="text-box" id="vpItin"></div>
        <div class="modal-actions"><button type="button" class="btn btn-secondary" onclick="toggleModal('viewPackageModal', false)">Close</button></div>
    </div>
</div>
