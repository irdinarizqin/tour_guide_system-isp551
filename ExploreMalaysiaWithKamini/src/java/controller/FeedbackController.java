/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.BookingDA;
import dao.FeedbackDA;
import dao.ScheduleDA;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.Feedback;
import model.Schedule;
import java.io.IOException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * FeedbackController - handles the review forms:
 * ReviewForm, WriteReviewForm, SubmitReviewForm.
 * Only completed tours that haven't been reviewed yet can be reviewed.
 */
@WebServlet(name = "FeedbackController", urlPatterns = {"/ReviewForm", "/Reviews"})
public class FeedbackController extends HttpServlet {

    private final FeedbackDA feedbackDA = new FeedbackDA();
    private final BookingDA bookingDA = new BookingDA();
    private final ScheduleDA scheduleDA = new ScheduleDA();

    // ReviewForm (list) + review eligibility for WriteReviewForm
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String customerId = currentUserId(req);
        try {
            List<Feedback> reviews = feedbackDA.findByCustomer(customerId);

            // Only completed tours that haven't been reviewed yet can be reviewed
            int completedCount = 0;
            List<Booking> eligible = new ArrayList<>();
            for (Booking b : bookingDA.findBookingsWithDetails(customerId)) {
                if ("COMPLETED".equalsIgnoreCase(b.getStatus())) {
                    completedCount++;
                    if (!feedbackDA.hasFeedback(b.getBookingId())) {
                        eligible.add(b);
                    }
                }
            }

            double avg = 0;
            for (Feedback f : reviews) {
                avg += f.getRating();
            }
            if (!reviews.isEmpty()) {
                avg = avg / reviews.size();
            }

            req.setAttribute("reviews", reviews);
            req.setAttribute("eligibleBookings", eligible);
            req.setAttribute("completedCount", completedCount);
            req.setAttribute("avgRating", reviews.isEmpty() ? "-" : String.format("%.1f", avg));
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Failed to load reviews: " + e.getMessage());
        }
        req.getRequestDispatcher("/Review/ReviewForm.jsp").forward(req, resp);
    }

    // SubmitReviewForm
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String customerId = currentUserId(req);
        try {
            Booking b = bookingDA.findById(req.getParameter("bookingId"));
            int rating = Integer.parseInt(req.getParameter("rating"));
            String comments = req.getParameter("comments");

            if (b == null || !customerId.equals(b.getCustomerId())) {
                req.setAttribute("errorMsg", "Please choose one of your tours.");
            } else if (!"COMPLETED".equalsIgnoreCase(b.getStatus())) {
                req.setAttribute("errorMsg", "You can review a tour after it is completed.");
            } else if (feedbackDA.hasFeedback(b.getBookingId())) {
                req.setAttribute("errorMsg", "You have already reviewed this tour.");
            } else if (rating < 1 || rating > 5) {
                req.setAttribute("errorMsg", "Rating must be between 1 and 5.");
            } else if (comments == null || comments.trim().isEmpty()) {
                req.setAttribute("errorMsg", "Please write a few words about your tour.");
            } else {
                Schedule s = scheduleDA.findById(b.getScheduleId());
                Feedback f = new Feedback();
                f.setCustomerId(customerId);
                f.setBookingId(b.getBookingId());
                f.setPackageId(s != null ? s.getPackageId() : null);
                f.setRating(rating);
                f.setComments(comments.trim());
                f.setSubmittedDate(LocalDate.now());
                feedbackDA.insertFeedback(f);
                req.setAttribute("statusMsg", "Thanks! Your review has been posted.");
            }
        } catch (NumberFormatException e) {
            req.setAttribute("errorMsg", "Please choose a rating.");
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Could not submit review: " + e.getMessage());
        }
        doGet(req, resp);
    }

    private String currentUserId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "CUS001";
    }
}
