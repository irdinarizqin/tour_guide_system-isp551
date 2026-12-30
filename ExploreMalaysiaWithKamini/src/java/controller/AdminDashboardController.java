/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.*;
import java.io.IOException;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.Feedback;
import model.Payment;
import model.Refund;

@WebServlet(name = "AdminDashboardController", urlPatterns = {"/AdminDashboard"})
public class AdminDashboardController extends HttpServlet {

    private final CustomerDA customerDA = new CustomerDA();
    private final TourPackageDA packageDA = new TourPackageDA();
    private final BookingDA bookingDA = new BookingDA();
    private final FeedbackDA feedbackDA = new FeedbackDA();
    private final PaymentDA paymentDA = new PaymentDA();
    private final RefundDA refundDA = new RefundDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            List<Booking> bookings = bookingDA.findBookingsWithDetails(null);
            List<Payment> payments = paymentDA.findAll();
            List<Feedback> feedbacks = feedbackDA.findAllWithDetails();

            // Receipts waiting for Kamini to check, and bookings that have a receipt in progress
            int receiptsToCheck = 0;
            Set<String> bookingsWithReceipt = new HashSet<>();
            for (Payment p : payments) {
                String st = p.getStatus() != null ? p.getStatus().toUpperCase() : "";
                if ("TO CHECK".equals(st)) {
                    receiptsToCheck++;
                }
                if ("TO CHECK".equals(st) || "APPROVED".equals(st)) {
                    bookingsWithReceipt.add(p.getBookingId());
                }
            }

            // Pending bookings where the customer hasn't uploaded a receipt yet
            int awaitingPayment = 0;
            for (Booking b : bookings) {
                if ("PENDING".equalsIgnoreCase(b.getStatus()) && !bookingsWithReceipt.contains(b.getBookingId())) {
                    awaitingPayment++;
                }
            }

            java.math.BigDecimal netRevenue = java.math.BigDecimal.ZERO;
            for (Payment p : payments) {
                if ("APPROVED".equalsIgnoreCase(p.getStatus()) && p.getAmountReceived() != null) {
                    netRevenue = netRevenue.add(p.getAmountReceived());
                }
            }

            int refundsNeedBank = 0;
            int refundsToTransfer = 0;
            for (Refund r : refundDA.findAll()) {
                if (RefundDA.APPROVED.equalsIgnoreCase(r.getStatus())) {
                    netRevenue = netRevenue.subtract(r.getAmount());
                } else if (RefundDA.NEED_BANK.equalsIgnoreCase(r.getStatus())) {
                    refundsNeedBank++;
                }
                if (RefundDA.PENDING.equalsIgnoreCase(r.getStatus())) {
                    refundsToTransfer++;
                }
            }

            double avg = 0;
            for (Feedback f : feedbacks) {
                avg += f.getRating();
            }

            req.setAttribute("totalCustomers", customerDA.countCustomers());
            req.setAttribute("activePackages", packageDA.findPackages(null, null, null, true).size());
            req.setAttribute("bookings", bookings);
            req.setAttribute("totalBookings", bookings.size());
            req.setAttribute("feedbacks", feedbacks);
            req.setAttribute("avgRating", feedbacks.isEmpty() ? "-" : String.format("%.1f", avg / feedbacks.size()));
            req.setAttribute("receiptsToCheck", receiptsToCheck);
            req.setAttribute("awaitingPayment", awaitingPayment);
            req.setAttribute("refundsToTransfer", refundsToTransfer);
            req.setAttribute("refundsNeedBank", refundsNeedBank);
            req.setAttribute("netRevenue", netRevenue);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Dashboard load error: " + e.getMessage());
        }
        req.getRequestDispatcher("/Dashboard/AdminDashboard.jsp").forward(req, resp);
    }
}
