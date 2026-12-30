/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import java.io.File;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;
import dao.BookingDA;
import dao.PaymentDA;
import dao.RefundDA;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.Payment;
import model.Refund;

/**
 * RefundController - handles the refund forms:
 * Admin (/manage-refunds): RefundForm, CompleteRefundForm.
 * Customer (/refund): refund request from RescheduleRefundForm, bank details from ViewRefundReceipt.
 */
@WebServlet(name = "RefundController", urlPatterns = {"/RefundForm", "/ManageRefunds", "/Refund"})
@MultipartConfig(maxFileSize = 1024 * 1024 * 5, maxRequestSize = 1024 * 1024 * 6)
public class RefundController extends HttpServlet {

    private final RefundDA refundDA = new RefundDA();
    private final BookingDA bookingDA = new BookingDA();
    private final PaymentDA paymentDA = new PaymentDA();

    // RefundForm (admin)
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("/Refund".equals(req.getServletPath())) {
            resp.sendRedirect(req.getContextPath() + "/MyBookings");
            return;
        }
        try {
            req.setAttribute("refunds", refundDA.findAll());
            Map<String, Booking> bookingMap = new HashMap<>();
            for (Booking b : bookingDA.findBookingsWithDetails(null)) {
                bookingMap.put(b.getBookingId(), b);
            }
            req.setAttribute("bookingMap", bookingMap);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to load refunds: " + e.getMessage());
        }
        req.getRequestDispatcher("/Payment/RefundForm.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");

        if ("/Refund".equals(req.getServletPath())) {
            try {
                if ("updateBank".equals(action)) {
                    updateBankDetails(req);
                } else {
                    requestRefund(req);
                }
            } catch (Exception e) {
                flash(req, "errorMsg", "Refund request failed: " + e.getMessage());
            }
            resp.sendRedirect(req.getContextPath() + "/MyBookings");
            return;
        }

        // CompleteRefundForm (admin)
        try {
            if ("process".equals(action)) {
                String refundId = req.getParameter("refundId");
                String transferRef = req.getParameter("transferRef");
                Refund r = refundDA.findById(refundId);
                if (r == null) {
                    req.setAttribute("errorMsg", "Refund not found.");
                } else if (!RefundDA.PENDING.equalsIgnoreCase(r.getStatus())) {
                    req.setAttribute("errorMsg", "This refund can't be processed yet. The customer must add bank details first.");
                } else if (transferRef == null || transferRef.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "Enter the bank transaction reference.");
                } else {
                    LocalDate date = null;
                    try {
                        date = LocalDate.parse(req.getParameter("transferDate"));
                    } catch (Exception ignored) {
                        // handled below
                    }
                    Part file = req.getPart("proofFile");
                    if (date == null || date.isAfter(LocalDate.now())) {
                        req.setAttribute("errorMsg", "Enter a transfer date that is not in the future.");
                        doGet(req, resp);
                        return;
                    }
                    if (file == null || file.getSize() == 0 || file.getSize() > 2 * 1024 * 1024
                            || String.valueOf(file.getSubmittedFileName()).toLowerCase().endsWith(".webp")) {
                        req.setAttribute("errorMsg", "Upload the bank transfer receipt (JPG, PNG or PDF, max 2 MB).");
                        doGet(req, resp);
                        return;
                    }
                    String proof = saveUpload(file, "refunds");
                    if (proof == null) {
                        req.setAttribute("errorMsg", "The receipt must be a JPG, PNG or PDF file.");
                        doGet(req, resp);
                        return;
                    }
                    refundDA.completeRefund(refundId, transferRef.trim(), date, currentUserId(req), proof);
                    try {
                        bookingDA.updateStatus(r.getBookingId(), "REFUNDED");
                    } catch (SQLException ignored) {
                        // Keep refund marked as transferred if BOOKING.STATUS has a strict CHECK constraint
                    }
                    req.setAttribute("statusMsg", "Refund " + refundId + " marked as transferred.");
                }
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Refund action failed: " + e.getMessage());
        }
        doGet(req, resp);
    }

    // Customer cancels from RescheduleRefundForm, or requests a refund after an admin cancellation.
    private void requestRefund(HttpServletRequest req) throws SQLException {
        String customerId = currentUserId(req);
        Booking b = bookingDA.findById(req.getParameter("bookingId"));
        if (b == null || !customerId.equals(b.getCustomerId())) {
            flash(req, "errorMsg", "Booking not found.");
            return;
        }
        String status = b.getStatus() != null ? b.getStatus().toUpperCase() : "";
        boolean cancelledByAdmin = "CANCELLED".equals(status) && "ADMIN".equalsIgnoreCase(b.getCancelledBy());
        String reason = normalizeReason(req.getParameter("reason"),
                cancelledByAdmin ? "Tour cancelled by admin" : "Customer requested refund");

        if ("PENDING".equals(status)) {
            for (Payment p : paymentDA.findByBooking(b.getBookingId())) {
                if ("TO CHECK".equalsIgnoreCase(p.getStatus())) {
                    flash(req, "errorMsg", "Your receipt is still being checked. Please try again after Kamini reviews it.");
                    return;
                }
            }
            bookingDA.cancelBooking(b.getBookingId(), "CUSTOMER", reason, null);
            flash(req, "statusMsg", "Booking " + b.getBookingId() + " cancelled. No payment was made, so there is nothing to refund.");
            return;
        }

        if (!"CONFIRMED".equals(status) && !cancelledByAdmin) {
            flash(req, "errorMsg", "Only upcoming bookings or tours cancelled by admin can request a refund.");
            return;
        }

        String bankName = req.getParameter("bankName");
        String holder = req.getParameter("accountHolder");
        String accountNo = req.getParameter("accountNumber");
        if (isBlank(bankName) || isBlank(holder) || isBlank(accountNo)) {
            flash(req, "errorMsg", "Please fill in your bank name, account holder and account number.");
            return;
        }

        Refund existing = refundDA.findByCustomer(customerId).get(b.getBookingId());
        if (existing != null) {
            if (RefundDA.NEED_BANK.equalsIgnoreCase(existing.getStatus())) {
                refundDA.updateBankDetails(existing.getRefundId(), bankName.trim(), holder.trim(), accountNo.trim());
                flash(req, "statusMsg", "Bank details saved for " + b.getBookingId() + ". Kamini will transfer your refund within 7 days.");
            } else {
                flash(req, "errorMsg", "A refund has already been requested for this booking.");
            }
            return;
        }

        Payment paid = paymentDA.findApprovedByBooking(b.getBookingId());
        if (paid == null) {
            flash(req, "errorMsg", "No approved payment was found for this booking.");
            return;
        }

        Refund r = newRefund(b.getBookingId(), paid, reason);
        r.setStatus(RefundDA.PENDING);
        r.setBankName(bankName.trim());
        r.setAccountHolder(holder.trim());
        r.setAccountNumber(accountNo.trim());
        refundDA.insertRefund(r);

        if (!"CANCELLED".equals(status)) {
            bookingDA.cancelBooking(b.getBookingId(), "CUSTOMER", reason, null);
        }
        flash(req, "statusMsg", "Refund requested for " + b.getBookingId() + ". Kamini will transfer it within 7 days.");
    }

    // Bank details form on ViewRefundReceipt
    private void updateBankDetails(HttpServletRequest req) throws SQLException {
        String customerId = currentUserId(req);
        String refundId = req.getParameter("refundId");
        Refund mine = null;
        for (Refund r : refundDA.findByCustomer(customerId).values()) {
            if (r.getRefundId().equals(refundId)) {
                mine = r;
            }
        }
        if (mine == null) {
            flash(req, "errorMsg", "Refund not found.");
        } else if (RefundDA.APPROVED.equalsIgnoreCase(mine.getStatus())) {
            flash(req, "errorMsg", "This refund has already been transferred.");
        } else if (isBlank(req.getParameter("bankName")) || isBlank(req.getParameter("accountHolder"))
                || isBlank(req.getParameter("accountNumber"))) {
            flash(req, "errorMsg", "Please fill in all bank details.");
        } else {
            refundDA.updateBankDetails(refundId, req.getParameter("bankName").trim(),
                    req.getParameter("accountHolder").trim(), req.getParameter("accountNumber").trim());
            flash(req, "statusMsg", "Bank details saved. Kamini will transfer your refund within 7 days.");
        }
    }

    /**
     * Used by BookingController and ScheduleController when Kamini cancels a paid booking.
     * Creates a full refund that waits for the customer's bank details. Does nothing if unpaid.
     */
    public static void refundIfPaid(String bookingId, String reason, String adminId) throws SQLException {
        RefundDA refundDA = new RefundDA();
        Payment paid = new PaymentDA().findApprovedByBooking(bookingId);
        if (paid == null || refundDA.existsForBooking(bookingId)) {
            return;
        }
        Refund r = newRefund(bookingId, paid, normalizeReason(reason, "Tour cancelled by admin"));
        r.setAdminId(adminId);
        r.setStatus(RefundDA.NEED_BANK);
        refundDA.insertRefund(r);
    }

    private static Refund newRefund(String bookingId, Payment paid, String reason) {
        BigDecimal amount = paid.getAmountReceived() != null ? paid.getAmountReceived() : paid.getAmount();
        Refund r = new Refund();
        r.setBookingId(bookingId);
        r.setPaymentId(paid.getPaymentId());
        r.setAmount(amount);
        r.setPercentage(100);
        r.setReason(normalizeReason(reason, "Tour cancelled by admin"));
        return r;
    }

    private static String normalizeReason(String reason, String fallback) {
        return (reason == null || reason.trim().isEmpty()) ? fallback : reason.trim();
    }

    private String currentUserId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "CUS001";
    }

    private void flash(HttpServletRequest req, String key, String msg) {
        req.getSession(true).setAttribute(key, msg);
    }

    private boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }

    /** Returns the relative path to store in the database, or null if the file type is not allowed. */
    private String saveUpload(Part part, String folder) throws IOException {
        String name = part.getSubmittedFileName() == null ? "" : part.getSubmittedFileName().toLowerCase();
        int dot = name.lastIndexOf('.');
        String ext = dot >= 0 ? name.substring(dot) : "";
        if (!ext.matches("\\.(jpg|jpeg|png|webp|pdf)")) {
            return null;
        }
        // Generated name: short (fits FILE_PATH) and never taken from the user
        String fileName = System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;
        // Kept in the user's home folder, so Clean and Build / redeploy does not delete it
        Path dir = Paths.get(System.getProperty("user.home"), "ExploreMalaysiaUploads", folder);
        Files.createDirectories(dir);
        try (InputStream in = part.getInputStream()) {
            Files.copy(in, dir.resolve(fileName));
        }
        return "uploads/" + folder + "/" + fileName;
    }
}
