<%-- 
    Document   : WriteReviewForm
    Created on : Dec 23, 2026, 12:18:44 PM
    Author     : irdin
--%>

<%@page import="model.Booking"%>
<%@page import="java.util.List"%>
<%@ page pageEncoding="UTF-8" %>
<%!
    // Escapes text before it is written into the page, so names with < > & ' " display safely
    private String h(Object o) {
        if (o == null) return "";
        String s = o.toString();
        StringBuilder sb = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char ch = s.charAt(i);
            switch (ch) {
                case '<': sb.append("&lt;"); break;
                case '>': sb.append("&gt;"); break;
                case '&': sb.append("&amp;"); break;
                case '"': sb.append("&quot;"); break;
                case '\'': sb.append("&#39;"); break;
                default: sb.append(ch);
            }
        }
        return sb.toString();
    }

    private String money(java.math.BigDecimal amount) {
        return amount == null ? "0.00" : String.format("%,.2f", amount);
    }

    private String badge(String status) {
        String s = status == null ? "" : status.toUpperCase();
        if (s.equals("CONFIRMED") || s.equals("COMPLETED") || s.equals("ACTIVE") || s.equals("APPROVED")) return "badge-confirmed";
        if (s.equals("CANCELLED") || s.equals("REJECTED") || s.equals("NOT ACCEPTED") || s.equals("INACTIVE")) return "badge-cancelled";
        return "badge-pending";
    }

    private String label(String status) {
        if (status == null || status.isEmpty()) return "";
        String s = status.toUpperCase();
        if (s.equals("TO CHECK")) return "Waiting for check";
        if (s.equals("NOT ACCEPTED")) return "Rejected";
        if (s.equals("NEED BANK")) return "Needs bank details";
        String lower = s.toLowerCase();
        return Character.toUpperCase(lower.charAt(0)) + lower.substring(1);
    }
%>
<%
    List<Booking> eligible = (List<Booking>) request.getAttribute("eligibleBookings");
%>
<script>
    function goToSubmitReview() {
        const form = document.getElementById('writeReviewFormEl');
        if (!form.reportValidity()) return;
        const tour = document.getElementById('wrBooking');
        const rating = document.getElementById('wrRating');
        openSubmitReview({
            bookingId: tour.value,
            tourLabel: tour.options[tour.selectedIndex].text,
            rating: rating.value,
            ratingLabel: rating.options[rating.selectedIndex].text,
            comments: document.getElementById('wrComments').value
        });
        toggleModal('writeReviewModal', false);
    }
</script>
<div id="writeReviewModal" class="modal-overlay">
    <div class="modal-box">
        <h3>Write a Review</h3>
        <p class="muted" style="margin-bottom:12px;">Tell other travellers how your tour went.</p>
        <form id="writeReviewFormEl" onsubmit="goToSubmitReview(); return false;">
            <div class="form-group">
                <label>Tour <span class="req">*</span></label>
                <select id="wrBooking" class="form-control" required>
                <% if (eligible != null) { for (Booking b : eligible) { %>
                    <option value="<%= h(b.getBookingId()) %>"><%= h(b.getPackageName()) %> (<%= h(b.getTourDate()) %>)</option>
                <% } } %>
                </select>
            </div>
            <div class="form-group">
                <label>Your rating <span class="req">*</span></label>
                <select id="wrRating" class="form-control">
                    <option value="5">5 - Excellent</option>
                    <option value="4" selected>4 - Very good</option>
                    <option value="3">3 - Good</option>
                    <option value="2">2 - Fair</option>
                    <option value="1">1 - Poor</option>
                </select>
            </div>
            <div class="form-group">
                <label>Your review <span class="req">*</span></label>
                <textarea id="wrComments" class="form-control" rows="4" placeholder="What did you enjoy? How was your guide?" required></textarea>
            </div>
            <div class="modal-actions">
                <button type="button" class="btn btn-secondary" onclick="toggleModal('writeReviewModal', false)">Cancel</button>
                <button type="submit" class="btn btn-primary">Next</button>
            </div>
        </form>
    </div>
</div>
