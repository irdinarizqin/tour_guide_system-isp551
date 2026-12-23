/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.BookingDA;
import dao.FeedbackDA;
import dao.PaymentDA;
import dao.ReceiptDA;
import dao.RefundDA;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.Feedback;
import model.Payment;
import model.Receipt;
import model.Refund;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * PaymentController - handles the payment forms:
 * Admin (/manage-payments, /PaymentForm): PaymentForm, FilterPaymentForm, ReviewReceiptForm,
 *   ApprovePaymentForm, RejectPaymentForm.
 * Admin (/reports, /ReportForm): ReportForm.
 * Customer (/upload-receipt): PayNowForm.
 */
@WebServlet(name = "PaymentController", urlPatterns = {"/PaymentForm", "/ReportForm", "/ManagePayments", "/UploadReceipt", "/Reports"})
public class PaymentController extends HttpServlet {

    private final PaymentDA paymentDA = new PaymentDA();
    private final ReceiptDA receiptDA = new ReceiptDA();
    private final BookingDA bookingDA = new BookingDA();
    private final RefundDA refundDA = new RefundDA();
    private final FeedbackDA feedbackDA = new FeedbackDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/UploadReceipt".equals(path)) {
            resp.sendRedirect(req.getContextPath() + "/MyBookings");
            return;
        }
        if ("/Reports".equals(path) || "/ReportForm".equals(path)) {
            showReport(req, resp);
            return;
        }

        // PaymentForm + FilterPaymentForm
        String filterStatus = req.getParameter("status");
        req.setAttribute("filterStatus", filterStatus);
        try {
            List<Payment> shown = new ArrayList<>();
            for (Payment p : paymentDA.findAll()) {
                if (filterStatus == null || filterStatus.isEmpty() || filterStatus.equalsIgnoreCase(p.getStatus())) {
                    shown.add(p);
                }
            }
            req.setAttribute("payments", shown);
            req.setAttribute("receiptMap", receiptDA.findAllByPayment());
            req.setAttribute("bookingMap", bookingMap());
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error loading payments: " + e.getMessage());
        }
        req.getRequestDispatcher("/Payment/PaymentForm.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("/UploadReceipt".equals(req.getServletPath())) {
            try {
                payNow(req);
            } catch (Exception e) {
                req.getSession(true).setAttribute("errorMsg", "Receipt upload failed: " + e.getMessage());
            }
            resp.sendRedirect(req.getContextPath() + "/MyBookings");
            return;
        }

        String action = req.getParameter("action");
        try {
            Payment p = paymentDA.findById(req.getParameter("paymentId"));
            String note = req.getParameter("reason");
            if (p == null) {
                req.setAttribute("errorMsg", "Payment not found.");
            } else if (!"TO CHECK".equalsIgnoreCase(p.getStatus())) {
                req.setAttribute("errorMsg", "This receipt has already been checked.");
            } else if ("approve".equals(action)) {
                // ApprovePaymentForm: receipt accepted, booking confirmed
                paymentDA.verifyPayment(p.getPaymentId(), currentAdminId(req), "APPROVED", note);
                bookingDA.updateStatus(p.getBookingId(), "CONFIRMED");
                req.setAttribute("statusMsg", "Payment approved. Booking " + p.getBookingId() + " is now confirmed.");
            } else if ("reject".equals(action)) {
                // RejectPaymentForm: a reason is required so the customer knows what to fix
                if (note == null || note.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "Please give a reason for rejecting the payment.");
                } else {
                    paymentDA.verifyPayment(p.getPaymentId(), currentAdminId(req), "NOT ACCEPTED", note.trim());
                    req.setAttribute("statusMsg", "Payment rejected. The customer can upload a new receipt.");
                }
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Payment action failed: " + e.getMessage());
        }
        doGet(req, resp);
    }

    // PayNowForm (customer)
    private void payNow(HttpServletRequest req) throws SQLException {
        HttpSession session = req.getSession(true);
        String customerId = session.getAttribute("userId") != null ? session.getAttribute("userId").toString() : "CUS001";
        Booking b = bookingDA.findById(req.getParameter("bookingId"));
        String filePath = req.getParameter("filePath");

        if (b == null || !customerId.equals(b.getCustomerId())) {
            session.setAttribute("errorMsg", "Booking not found.");
            return;
        }
        if (!"PENDING".equalsIgnoreCase(b.getStatus())) {
            session.setAttribute("errorMsg", "This booking doesn't need a payment.");
            return;
        }
        for (Payment existing : paymentDA.findByBooking(b.getBookingId())) {
            if ("TO CHECK".equalsIgnoreCase(existing.getStatus()) || "APPROVED".equalsIgnoreCase(existing.getStatus())) {
                session.setAttribute("errorMsg", "A receipt for this booking is already being checked.");
                return;
            }
        }
        if (filePath == null || filePath.trim().isEmpty()) {
            session.setAttribute("errorMsg", "Please enter your receipt file name or reference.");
            return;
        }

        Payment p = new Payment();
        p.setBookingId(b.getBookingId());
        p.setAmount(b.getTotalPrice());
        p.setAmountReceived(b.getTotalPrice());
        p.setStatus("TO CHECK");
        String payId = paymentDA.insertPayment(p);

        Receipt r = new Receipt();
        r.setPaymentId(payId);
        r.setFilePath(filePath.trim());
        r.setUploadedDate(LocalDate.now());
        receiptDA.insertReceipt(r);
        session.setAttribute("statusMsg", "Receipt uploaded for " + b.getBookingId() + ". Kamini will check it soon.");
    }

    // ReportForm: bookings, approved payments, refunds and feedback
    private void showReport(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            List<Payment> payments = paymentDA.findAll();
            List<Refund> refunds = refundDA.findAll();
            List<Feedback> feedbacks = feedbackDA.findAllWithDetails();

            BigDecimal grossRevenue = BigDecimal.ZERO;
            for (Payment p : payments) {
                if ("APPROVED".equalsIgnoreCase(p.getStatus()) && p.getAmountReceived() != null) {
                    grossRevenue = grossRevenue.add(p.getAmountReceived());
                }
            }
            BigDecimal totalRefunds = BigDecimal.ZERO;
            for (Refund r : refunds) {
                if (r.getAmount() != null) {
                    totalRefunds = totalRefunds.add(r.getAmount());
                }
            }
            double sum = 0;
            for (Feedback f : feedbacks) {
                sum += f.getRating();
            }

            req.setAttribute("bookings", bookingDA.findBookingsWithDetails(null));
            req.setAttribute("refunds", refunds);
            req.setAttribute("feedbacks", feedbacks);
            req.setAttribute("grossRevenue", grossRevenue);
            req.setAttribute("totalRefunds", totalRefunds);
            req.setAttribute("avgRating", feedbacks.isEmpty() ? "-" : String.format("%.1f", sum / feedbacks.size()));
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error generating report: " + e.getMessage());
        }
        req.getRequestDispatcher("/Report/ReportForm.jsp").forward(req, resp);
    }

    private Map<String, Booking> bookingMap() throws SQLException {
        Map<String, Booking> map = new HashMap<>();
        for (Booking b : bookingDA.findBookingsWithDetails(null)) {
            map.put(b.getBookingId(), b);
        }
        return map;
    }

    private String currentAdminId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "ADM001";
    }
}