/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.BookingDA;
import dao.PaymentDA;
import dao.RefundDA;
import dao.ScheduleDA;
import dao.TourPackageDA;
import java.io.IOException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.Payment;
import model.Refund;
import model.Schedule;
import model.TourPackage;

/**
 * BookingController - handles the booking forms:
 * Customer (/book-tour, /my-bookings): AddBookingForm, CheckDateAvailabilityForm, CBookingForm,
 *   CViewBookingForm, CUpdateBookingForm, CancelBookingForm.
 * Admin (/ManageBookings, /ABookingForm): ABookingForm, AViewBookingForm, ACancelBookingForm.
 */
@WebServlet(name = "BookingController", urlPatterns = {"/ABookingForm", "/BookTour", "/MyBookings", "/CBookingForm", "/ManageBookings"})
public class BookingController extends HttpServlet {

    private final BookingDA bookingDA = new BookingDA();
    private final ScheduleDA scheduleDA = new ScheduleDA();
    private final TourPackageDA packageDA = new TourPackageDA();
    private final PaymentDA paymentDA = new PaymentDA();
    private final RefundDA refundDA = new RefundDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/BookTour".equals(path)) {
            resp.sendRedirect(req.getContextPath() + "/BrowseToursForm");
            return;
        }
        if (isAdminBookingPath(path)) {
            // ABookingForm (admin)
            try {
                req.setAttribute("bookings", bookingDA.findBookingsWithDetails(null));
            } catch (Exception e) {
                req.setAttribute("errorMsg", "Unable to load bookings: " + e.getMessage());
            }
            req.getRequestDispatcher("/Bookings/ABookingForm.jsp").forward(req, resp);
            return;
        }

        // CBookingForm (customer)
        moveFlashToRequest(req);
        String customerId = currentUserId(req);
        try {
            List<Booking> bookings = bookingDA.findBookingsWithDetails(customerId);
            req.setAttribute("bookings", bookings);
            req.setAttribute("schedules", scheduleDA.findAvailableSchedules());
            req.setAttribute("refundMap", refundDA.findByCustomer(customerId));

            // Payment state per booking: APPROVED, TO CHECK, NOT ACCEPTED or none
            Map<String, String> paymentState = new HashMap<>();
            for (Booking b : bookings) {
                String state = null;
                for (Payment p : paymentDA.findByBooking(b.getBookingId())) {
                    String st = p.getStatus() != null ? p.getStatus().toUpperCase() : "";
                    if ("APPROVED".equals(st)) {
                        state = "APPROVED";
                        break;
                    } else if ("TO CHECK".equals(st)) {
                        state = "TO CHECK";
                    } else if (state == null) {
                        state = st;
                    }
                }
                if (state != null) {
                    paymentState.put(b.getBookingId(), state);
                }
            }
            req.setAttribute("paymentState", paymentState);
            // Bookings that already have a review
            java.util.Set<String> reviewed = new java.util.HashSet<>();
            dao.FeedbackDA feedbackDA = new dao.FeedbackDA();
            for (Booking b : bookings) {
                if (feedbackDA.hasFeedback(b.getBookingId())) {
                    reviewed.add(b.getBookingId());
                }
            }
        req.setAttribute("reviewed", reviewed);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to load your bookings: " + e.getMessage());
        }
        req.getRequestDispatcher("/MyBooking/CBookingForm.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        String action = req.getParameter("action");

        if (isAdminBookingPath(path)) {
            try {
                if ("complete".equals(action)) {
                    completeBooking(req);
                } else if ("cancel".equals(action)) {
                    cancelBooking(req);
                }
            } catch (Exception e) {
                req.setAttribute("errorMsg", "Booking action error: " + e.getMessage());
            }
            doGet(req, resp);
            return;
        }

        try {
            if ("/BookTour".equals(path)) {
                createBooking(req);
            } else if ("reschedule".equals(action)) {
                rescheduleBooking(req);
            } else if ("updateDetails".equals(action)) {
                updateDetails(req);
            } else if ("cancel".equals(action)) {
                customerCancel(req);
            }
        } catch (NumberFormatException e) {
            flash(req, "errorMsg", "Number of people must be a whole number.");
        } catch (Exception e) {
            flash(req, "errorMsg", "Booking failed: " + e.getMessage());
        }
        resp.sendRedirect(req.getContextPath() + "/MyBookings");
    }

    // RescheduleRefundForm: move a cancelled booking to a new schedule and restore its status
    private void rescheduleBooking(HttpServletRequest req) throws SQLException {
        String customerId = currentUserId(req);
        Booking b = bookingDA.findById(req.getParameter("bookingId"));
        if (b == null || !customerId.equals(b.getCustomerId())) {
            flash(req, "errorMsg", "Booking not found.");
            return;
        }

        Refund existingRefund = refundDA.findByCustomer(customerId).get(b.getBookingId());
        if (existingRefund != null && !RefundDA.NEED_BANK.equalsIgnoreCase(existingRefund.getStatus())) {
            flash(req, "errorMsg", "This booking already has an active or completed refund and cannot be rescheduled.");
            return;
        }

        String newScheduleId = req.getParameter("newScheduleId");
        Schedule target = scheduleDA.findById(newScheduleId);
        if (target == null || !"ACTIVE".equalsIgnoreCase(target.getStatus())) {
            flash(req, "errorMsg", "Selected tour date is no longer available.");
            return;
        }
        if (target.getPackageName() != null && b.getPackageName() != null
                && !target.getPackageName().equals(b.getPackageName())) {
            flash(req, "errorMsg", "Selected schedule does not match this tour package.");
            return;
        }
        if (!ScheduleDA.isAvailable(target, b.getNumberOfParticipants())) {
            flash(req, "errorMsg", "Not enough seats left on " + target.getTourDate() + " for " + b.getNumberOfParticipants() + " people.");
            return;
        }

        boolean hasApprovedPayment = false;
        for (Payment p : paymentDA.findByBooking(b.getBookingId())) {
            if ("APPROVED".equalsIgnoreCase(p.getStatus())) {
                hasApprovedPayment = true;
                break;
            }
        }

        bookingDA.updateSchedule(b.getBookingId(), newScheduleId);
        String restoredStatus = hasApprovedPayment ? "CONFIRMED" : "PENDING";
        bookingDA.updateStatus(b.getBookingId(), restoredStatus);

        if (hasApprovedPayment) {
            flash(req, "statusMsg", "Booking " + b.getBookingId() + " moved to " + target.getTourDate() + " and confirmed.");
        } else {
            flash(req, "statusMsg", "Booking " + b.getBookingId() + " moved to " + target.getTourDate() + ". Please upload your payment receipt to complete payment.");
        }
    }

    // AddBookingForm + CheckDateAvailabilityForm
    private void createBooking(HttpServletRequest req) throws SQLException {
        int pax = Integer.parseInt(req.getParameter("pax"));
        Schedule s = scheduleDA.findById(req.getParameter("scheduleId"));

        if (pax < 1) {
            flash(req, "errorMsg", "Number of people must be at least 1.");
            return;
        }
        if (!ScheduleDA.isAvailable(s, pax)) {
            flash(req, "errorMsg", "That date is no longer available for " + pax + " people. Please pick another date.");
            return;
        }
        TourPackage pkg = packageDA.findById(s.getPackageId());
        if (pkg == null) {
            flash(req, "errorMsg", "This tour is no longer available.");
            return;
        }

        Booking b = new Booking();
        b.setCustomerId(currentUserId(req));
        b.setScheduleId(s.getScheduleId());
        b.setStatus("PENDING");
        b.setNumberOfParticipants(pax);
        b.setHotelName(req.getParameter("hotelName"));
        b.setPickupDetails(req.getParameter("pickupDetails"));
        b.setSpecialRequests(req.getParameter("specialRequests"));
        b.setTotalPrice(pkg.getPrice().multiply(BigDecimal.valueOf(pax)));
        b.setBookingDate(LocalDate.now());
        b.setPaymentDeadline(LocalDateTime.now().plusHours(24));
        String id = bookingDA.insertBooking(b);
        flash(req, "statusMsg", "Booking " + id + " created. Please upload your payment receipt within 24 hours.");
    }

    // CUpdateBookingForm
    private void updateDetails(HttpServletRequest req) throws SQLException {
        Booking b = bookingDA.findById(req.getParameter("bookingId"));
        if (b == null || !currentUserId(req).equals(b.getCustomerId())) {
            flash(req, "errorMsg", "Booking not found.");
            return;
        }
        String status = b.getStatus() != null ? b.getStatus().toUpperCase() : "";
        if (!"PENDING".equals(status) && !"CONFIRMED".equals(status)) {
            flash(req, "errorMsg", "This booking can no longer be changed.");
            return;
        }

        int newPax = Integer.parseInt(req.getParameter("pax"));
        int oldPax = b.getNumberOfParticipants();
        BigDecimal total = b.getTotalPrice();

        if (newPax != oldPax) {
            if ("CONFIRMED".equals(status)) {
                flash(req, "errorMsg", "The number of people can't be changed after payment. Contact Kamini to change it.");
                return;
            }
            for (Payment p : paymentDA.findByBooking(b.getBookingId())) {
                if ("TO CHECK".equalsIgnoreCase(p.getStatus())) {
                    flash(req, "errorMsg", "Your receipt is being checked, so the number of people can't be changed now.");
                    return;
                }
            }
            Schedule s = scheduleDA.findById(b.getScheduleId());
            if (newPax < 1 || !ScheduleDA.isAvailable(s, newPax - oldPax)) {
                flash(req, "errorMsg", "There aren't enough seats left for " + newPax + " people on this date.");
                return;
            }
            BigDecimal unitPrice = total.divide(BigDecimal.valueOf(oldPax), 2, RoundingMode.HALF_UP);
            total = unitPrice.multiply(BigDecimal.valueOf(newPax));
        }

        bookingDA.updateDetails(b.getBookingId(), newPax, req.getParameter("hotelName"),
                req.getParameter("pickupDetails"), req.getParameter("specialRequests"), total);
        flash(req, "statusMsg", "Booking " + b.getBookingId() + " updated.");
    }

    // Complete button on ABookingForm (admin) - lets the customer review the tour
    private void completeBooking(HttpServletRequest req) throws SQLException {
        Booking b = bookingDA.findById(req.getParameter("bookingId"));
        if (b == null) {
            req.setAttribute("errorMsg", "Booking not found.");
        } else if (!"CONFIRMED".equalsIgnoreCase(b.getStatus())) {
            req.setAttribute("errorMsg", "Only confirmed (paid) bookings can be marked as completed.");
        } else {
            bookingDA.updateStatus(b.getBookingId(), "COMPLETED");
            req.setAttribute("statusMsg", "Booking " + b.getBookingId() + " marked as completed.");
        }
    }

    // ACancelBookingForm (admin). Paid bookings get a refund waiting for the customer's bank details.
    private void cancelBooking(HttpServletRequest req) throws SQLException {
        Booking b = bookingDA.findById(req.getParameter("bookingId"));
        String reason = req.getParameter("reason");
        if (b == null) {
            req.setAttribute("errorMsg", "Booking not found.");
        } else if (!"PENDING".equalsIgnoreCase(b.getStatus()) && !"CONFIRMED".equalsIgnoreCase(b.getStatus())) {
            req.setAttribute("errorMsg", "This booking is already closed.");
        } else {
            bookingDA.cancelBooking(b.getBookingId(), "ADMIN", reason, req.getParameter("note"));
            RefundController.refundIfPaid(b.getBookingId(), reason, currentUserId(req));
            req.setAttribute("statusMsg", "Booking " + b.getBookingId() + " cancelled.");
        }
    }

    // CancelBookingForm (customer): only for bookings that haven't been paid.
    // Paid bookings are cancelled through RescheduleRefundForm so a refund is created.
    private void customerCancel(HttpServletRequest req) throws SQLException {
        Booking b = bookingDA.findById(req.getParameter("bookingId"));
        if (b == null || !currentUserId(req).equals(b.getCustomerId())) {
            flash(req, "errorMsg", "Booking not found.");
            return;
        }
        if (!"PENDING".equalsIgnoreCase(b.getStatus())) {
            flash(req, "errorMsg", "Paid bookings can be cancelled with New Date / Refund.");
            return;
        }
        for (Payment p : paymentDA.findByBooking(b.getBookingId())) {
            if ("TO CHECK".equalsIgnoreCase(p.getStatus())) {
                flash(req, "errorMsg", "Your receipt is still being checked. Please try again after Kamini reviews it.");
                return;
            }
        }
        bookingDA.cancelBooking(b.getBookingId(), "CUSTOMER", req.getParameter("reason"), null);
        flash(req, "statusMsg", "Booking " + b.getBookingId() + " cancelled.");
    }

    private boolean isAdminBookingPath(String path) {
        return "/ManageBookings".equals(path) || "/ABookingForm".equals(path);
    }

    private String currentUserId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s != null && s.getAttribute("userId") != null) {
            return s.getAttribute("userId").toString();
        }
        return isAdminBookingPath(req.getServletPath()) ? "ADM001" : "CUS001";
    }

    private void flash(HttpServletRequest req, String key, String msg) {
        req.getSession(true).setAttribute(key, msg);
    }

    /** Messages set before a redirect are stored in the session; show them once. */
    private void moveFlashToRequest(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) return;
        for (String key : new String[]{"statusMsg", "errorMsg"}) {
            Object msg = s.getAttribute(key);
            if (msg != null) {
                req.setAttribute(key, msg);
                s.removeAttribute(key);
            }
        }
    }
}
