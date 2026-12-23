revie<%-- 
    Document   : SubmitReviewForm
    Created on : Dec 23, 2026, 12:16:59 PM
    Author     : irdin
--%>

<%@ page pageEncoding="UTF-8" %>
<script>
    function openSubmitReview(r) {
        document.getElementById('srBookingId').value = r.bookingId;
        document.getElementById('srRating').value = r.rating;
        document.getElementById('srComments').value = r.comments;
        document.getElementById('srTour').innerText = r.tourLabel;
        document.getElementById('srStars').innerText = String.fromCharCode(9733).repeat(Number(r.rating)) + String.fromCharCode(9734).repeat(5 - Number(r.rating));
        document.getElementById('srRatingLabel').innerText = r.ratingLabel;
        document.getElementById('srText').innerText = r.comments;
        toggleModal('submitReviewModal', true);
    }
    function backToWriteReview() {
        toggleModal('submitReviewModal', false);
        toggleModal('writeReviewModal', true);
    }
</script>
<div id="submitReviewModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Check Your Review</h3>
        <p class="muted" style="margin-bottom:12px;">This is how your review will appear. You can't edit it after submitting.</p>
        <div class="review-item" style="border:1px solid #dfe8e4;border-radius:10px;padding:14px 16px;">
            <div class="review-head">
                <strong id="srTour"></strong>
                <span class="stars" id="srStars"></span>
            </div>
            <p class="muted small" id="srRatingLabel"></p>
            <p id="srText" style="margin-top:6px;white-space:pre-line;"></p>
        </div>
        <form action="<%= request.getContextPath() %>/ReviewForm" method="post">
            <input type="hidden" name="action" value="submit">
            <input type="hidden" name="bookingId" id="srBookingId">
            <input type="hidden" name="rating" id="srRating">
            <input type="hidden" name="comments" id="srComments">
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="backToWriteReview()">Back</button>
                <button type="submit" class="btn btn-primary">Submit Review</button>
            </div>
        </form>
    </div>
</div>
