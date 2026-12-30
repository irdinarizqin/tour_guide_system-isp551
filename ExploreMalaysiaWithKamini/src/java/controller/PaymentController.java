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
import java.util.UUID;
import dao.BookingDA;
import dao.FeedbackDA;
import dao.PaymentDA;
import dao.ReceiptDA;
import dao.RefundDA;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.nio.file.Paths;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Set;
import java.util.TreeMap;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.Feedback;
import model.Payment;
import model.Receipt;
import model.Refund;

/**
 * PaymentController - handles the payment forms:
 * Admin (/manage-payments, /PaymentForm): PaymentForm, FilterPaymentForm, ReviewReceiptForm,
 *   ApprovePaymentForm, RejectPaymentForm.
 * Admin (/reports, /ReportForm): ReportForm.
 * Customer (/upload-receipt): PayNowForm.
 */
@WebServlet(name = "PaymentController", urlPatterns = {"/PaymentForm", "/ReportForm", "/ManagePayments", "/UploadReceipt", "/Reports", "/uploads/*"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,      // 1 MB
    maxFileSize = 1024 * 1024 * 5,        // 5 MB
    maxRequestSize = 1024 * 1024 * 6      // 6 MB
)
public class PaymentController extends HttpServlet {

    private final PaymentDA paymentDA = new PaymentDA();
    private final ReceiptDA receiptDA = new ReceiptDA();
    private final BookingDA bookingDA = new BookingDA();
    private final RefundDA refundDA = new RefundDA();
    private final FeedbackDA feedbackDA = new FeedbackDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        if ("/uploads".equals(path)) {
            showUpload(req, resp);
            return;
        }
        if ("/UploadReceipt".equals(path)) {
            resp.sendRedirect(req.getContextPath() + "/MyBookings");
            return;
        }
        if ("/Reports".equals(path) || "/ReportForm".equals(path)) {
            showReport(req, resp);
            return;
        }

        // PaymentForm + FilterPaymentForm
        String filterStatus = req.getParameter("status") == null ? "" : req.getParameter("status");
        req.setAttribute("filterStatus", filterStatus);
        try {
            List<Payment> all = paymentDA.findAll();
            Set<String> submitted = new HashSet<>();            // bookings with a receipt to check or approved
            Map<String, Integer> counts = new HashMap<>();
            Map<String, Integer> attempts = new HashMap<>();    // payment ID -> 1st or 2nd receipt
            Map<String, Integer> perBooking = new HashMap<>();
            List<Payment> shown = new ArrayList<>();
            for (Payment p : all) {
                String st = p.getStatus() == null ? "" : p.getStatus().toUpperCase();
                counts.merge(st, 1, Integer::sum);
                if ("TO CHECK".equals(st) || "APPROVED".equals(st)) submitted.add(p.getBookingId());
                if ("NOT ACCEPTED".equals(st)) perBooking.merge(p.getBookingId(), 1, Integer::sum);
                if (filterStatus.isEmpty() || filterStatus.equalsIgnoreCase(st)) shown.add(p);
            }
            for (Payment p : all) {
                int rejected = perBooking.getOrDefault(p.getBookingId(), 0);
                attempts.put(p.getPaymentId(), "TO CHECK".equalsIgnoreCase(p.getStatus()) ? rejected + 1 : rejected);
            }
            Map<String, Booking> bookings = bookingMap();
            List<Booking> notPaid = new ArrayList<>();
            for (Booking b : bookings.values()) {
                if ("PENDING".equalsIgnoreCase(b.getStatus()) && !submitted.contains(b.getBookingId())) notPaid.add(b);
            }
            req.setAttribute("payments", shown);
            req.setAttribute("allCount", all.size());
            req.setAttribute("counts", counts);
            req.setAttribute("attempts", attempts);
            req.setAttribute("notPaid", notPaid);
            req.setAttribute("refundCount", refundDA.findAll().size());
            req.setAttribute("receiptMap", receiptDA.findAllByPayment());
            req.setAttribute("bookingMap", bookings);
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
                Booking b = bookingDA.findById(p.getBookingId());
                paymentDA.verifyPayment(p.getPaymentId(), currentAdminId(req), "APPROVED", null);
                if (b != null && "CANCELLED".equalsIgnoreCase(b.getStatus())) {
                    // Money arrived for a cancelled booking: keep it cancelled and refund it
                    RefundController.refundIfPaid(b.getBookingId(), "Booking was cancelled", currentAdminId(req));
                    req.setAttribute("statusMsg", "Payment approved. Booking " + p.getBookingId()
                            + " is cancelled, so a refund was created (see the Refunds tab).");
                } else {
                    bookingDA.updateStatus(p.getBookingId(), "CONFIRMED");
                    req.setAttribute("statusMsg", "Payment approved. Booking " + p.getBookingId() + " is now confirmed.");
                }
            } else if ("reject".equals(action)) {
                // RejectPaymentForm: a reason is required so the customer knows what to fix
                if (note == null || note.trim().isEmpty()) {
                    req.setAttribute("errorMsg", "Please select a reason for rejecting the payment.");
                } else {
                    String remarks = req.getParameter("remarks");
                    String full = remarks == null || remarks.trim().isEmpty() ? note.trim() : note.trim() + " - " + remarks.trim();
                    if (full.length() > 200) full = full.substring(0, 200);
                    paymentDA.verifyPayment(p.getPaymentId(), currentAdminId(req), "NOT ACCEPTED", full);
                    Booking b = bookingDA.findById(p.getBookingId());
                    if (b != null && "PENDING".equalsIgnoreCase(b.getStatus()) && rejectedCount(b.getBookingId()) >= 2) {
                        bookingDA.cancelBooking(b.getBookingId(), "SYSTEM", "Second receipt was not accepted", null);
                        req.setAttribute("statusMsg", "Second receipt not accepted. Booking " + b.getBookingId() + " is now closed.");
                    } else {
                        req.setAttribute("statusMsg", "Payment not accepted. The customer can upload one more receipt.");
                    }
                }
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Payment action failed: " + e.getMessage());
        }
        doGet(req, resp);
    }

    // PayNowForm (customer)
    private void payNow(HttpServletRequest req) throws SQLException, IOException, ServletException {
        HttpSession session = req.getSession(true);
        String customerId = session.getAttribute("userId") != null ? session.getAttribute("userId").toString() : "CUS001";

        String bookingId = readMultipartOrParam(req, "bookingId");
        Booking b = bookingDA.findById(bookingId);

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

        if (rejectedCount(b.getBookingId()) >= 2) {
            session.setAttribute("errorMsg", "Both receipts for this booking were not accepted.");
            return;
        }

        Part filePart = req.getPart("receiptFile");
        if (filePart == null || filePart.getSize() == 0) {
            session.setAttribute("errorMsg", "Please choose a receipt image or PDF from your device.");
            return;
        }

        String storedPath = saveUpload(filePart, "receipts");
        if (storedPath == null) {
            session.setAttribute("errorMsg", "Only JPG, PNG, WEBP or PDF receipts are accepted.");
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
        r.setFilePath(storedPath);
        r.setUploadedDate(LocalDate.now());
        receiptDA.insertReceipt(r);
        session.setAttribute("statusMsg", "Receipt uploaded for " + b.getBookingId() + ". Kamini will check it soon.");
    }

    private int rejectedCount(String bookingId) throws SQLException {
        int n = 0;
        for (Payment p : paymentDA.findByBooking(bookingId)) {
            if ("NOT ACCEPTED".equalsIgnoreCase(p.getStatus())) n++;
        }
        return n;
    }

    private String readMultipartOrParam(HttpServletRequest req, String name) throws IOException, ServletException {
        String contentType = req.getContentType();
        if (contentType != null && contentType.toLowerCase().startsWith("multipart/")) {
            Part part = req.getPart(name);
            if (part != null) {
                StringBuilder sb = new StringBuilder();
                try (BufferedReader reader = new BufferedReader(new InputStreamReader(part.getInputStream(), StandardCharsets.UTF_8))) {
                    String line;
                    while ((line = reader.readLine()) != null) {
                        sb.append(line);
                    }
                }
                return sb.toString().trim();
            }
        }
        return req.getParameter(name);
    }

    // ReportForm: figures for bookings made within the chosen dates (all dates if left empty)
    private void showReport(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            LocalDate from = parseDate(req.getParameter("from"));
            LocalDate to = parseDate(req.getParameter("to"));

            List<Booking> bookings = new ArrayList<>();
            Set<String> ids = new HashSet<>();
            for (Booking b : bookingDA.findBookingsWithDetails(null)) {
                if (inRange(b.getBookingDate(), from, to)) {
                    bookings.add(b);
                    ids.add(b.getBookingId());
                }
            }

            // Per tour package: {number of bookings, money received minus money returned}
            Map<String, BigDecimal[]> byPackage = new TreeMap<>();
            Map<String, String> packageOf = new HashMap<>();
            for (Booking b : bookings) {
                packageOf.put(b.getBookingId(), b.getPackageName());
                BigDecimal[] row = byPackage.computeIfAbsent(b.getPackageName(),
                        k -> new BigDecimal[]{BigDecimal.ZERO, BigDecimal.ZERO});
                row[0] = row[0].add(BigDecimal.ONE);
            }

            BigDecimal gross = BigDecimal.ZERO;
            for (Payment p : paymentDA.findAll()) {
                if (ids.contains(p.getBookingId()) && "APPROVED".equalsIgnoreCase(p.getStatus())
                        && p.getAmountReceived() != null) {
                    gross = gross.add(p.getAmountReceived());
                    BigDecimal[] row = byPackage.get(packageOf.get(p.getBookingId()));
                    row[1] = row[1].add(p.getAmountReceived());
                }
            }

            List<Refund> refunds = new ArrayList<>();
            BigDecimal refunded = BigDecimal.ZERO;
            BigDecimal owed = BigDecimal.ZERO;
            for (Refund r : refundDA.findAll()) {
                if (!ids.contains(r.getBookingId()) || r.getAmount() == null) {
                    continue;
                }
                refunds.add(r);
                if (RefundDA.APPROVED.equalsIgnoreCase(r.getStatus())) {
                    refunded = refunded.add(r.getAmount());
                    BigDecimal[] row = byPackage.get(packageOf.get(r.getBookingId()));
                    row[1] = row[1].subtract(r.getAmount());
                } else {
                    owed = owed.add(r.getAmount());
                }
            }

            List<Feedback> feedbacks = new ArrayList<>();
            double sum = 0;
            for (Feedback f : feedbackDA.findAllWithDetails()) {
                LocalDate date = parseDate(String.valueOf(f.getSubmittedDate()));
                if (inRange(date, from, to)) {
                    feedbacks.add(f);
                    sum += f.getRating();
                }
            }

            req.setAttribute("from", from);
            req.setAttribute("to", to);
            req.setAttribute("bookings", bookings);
            req.setAttribute("byPackage", byPackage);
            req.setAttribute("refunds", refunds);
            req.setAttribute("feedbacks", feedbacks);
            req.setAttribute("grossRevenue", gross);
            req.setAttribute("totalRefunds", refunded);
            req.setAttribute("refundsOwed", owed);
            req.setAttribute("netRevenue", gross.subtract(refunded));
            req.setAttribute("avgRating", feedbacks.isEmpty() ? "-" : String.format("%.1f", sum / feedbacks.size()));
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error generating report: " + e.getMessage());
        }
        req.getRequestDispatcher("/Report/ReportForm.jsp").forward(req, resp);
    }

    private LocalDate parseDate(String s) {
        try {
            return LocalDate.parse(s);
        } catch (Exception e) {
            return null;
        }
    }

    private boolean inRange(LocalDate d, LocalDate from, LocalDate to) {
        if (from == null && to == null) return true;
        return d != null && (from == null || !d.isBefore(from)) && (to == null || !d.isAfter(to));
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

    // Sends a saved receipt / refund proof to the browser (/uploads/receipts/..., /uploads/refunds/...)
    private void showUpload(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String info = req.getPathInfo();
        String[] parts = info == null ? new String[0] : info.split("/");
        if (parts.length != 3 || !(parts[1].equals("receipts") || parts[1].equals("refunds"))
                || parts[2].contains("..") || parts[2].contains("\\")) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }
        Path file = Paths.get(System.getProperty("user.home"), "ExploreMalaysiaUploads", parts[1], parts[2]);
        if (!Files.isRegularFile(file)) {
            // Files uploaded before this change are still inside the application folder
            String old = getServletContext().getRealPath("/uploads/" + parts[1] + "/" + parts[2]);
            if (old == null || !Files.isRegularFile(Paths.get(old))) {
                resp.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            file = Paths.get(old);
        }
        resp.setContentType(getServletContext().getMimeType(parts[2].toLowerCase()));
        Files.copy(file, resp.getOutputStream());
    }
}
