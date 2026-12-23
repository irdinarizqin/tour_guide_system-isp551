/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.BookingDA;
import dao.PaymentDA;
import dao.TourPackageDA;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.Payment;
import model.TourPackage;

@WebServlet(name = "CustomerDashboardController", urlPatterns = {"/CustomerDashboard"})
public class CustomerDashboardController extends HttpServlet {

    private final BookingDA bookingDA = new BookingDA();
    private final TourPackageDA tourPackageDA = new TourPackageDA();
    private final PaymentDA paymentDA = new PaymentDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        String userId = (session != null && session.getAttribute("userId") != null)
                ? session.getAttribute("userId").toString() : "CUS001";
        String userName = (session != null && session.getAttribute("userName") != null)
                ? session.getAttribute("userName").toString() : "Traveller";

        int upcomingCount = 0;
        int completedCount = 0;
        int pendingPaymentCount = 0;
        BigDecimal totalSpent = BigDecimal.ZERO;

        req.setAttribute("customerName", userName);
        try {
            List<Booking> myBookings = bookingDA.findBookingsWithDetails(userId);
            List<TourPackage> featuredPackages = tourPackageDA.findPackages(null, null, "NEWEST", true);

            for (Booking b : myBookings) {
                String status = (b.getStatus() != null) ? b.getStatus().toUpperCase() : "";
                if ("PENDING".equals(status)) {
                    upcomingCount++;
                    if (!hasReceipt(b.getBookingId())) {
                        pendingPaymentCount++;
                    }
                } else if ("CONFIRMED".equals(status)) {
                    upcomingCount++;
                    if (b.getTotalPrice() != null) {
                        totalSpent = totalSpent.add(b.getTotalPrice());
                    }
                } else if ("COMPLETED".equals(status)) {
                    completedCount++;
                    if (b.getTotalPrice() != null) {
                        totalSpent = totalSpent.add(b.getTotalPrice());
                    }
                }
            }

            req.setAttribute("myBookings", myBookings);
            req.setAttribute("featuredPackages", featuredPackages);
            req.setAttribute("upcomingCount", upcomingCount);
            req.setAttribute("completedCount", completedCount);
            req.setAttribute("pendingPaymentCount", pendingPaymentCount);
            req.setAttribute("totalSpent", totalSpent);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to load customer dashboard: " + e.getMessage());
        }
        req.getRequestDispatcher("/Dashboard/CustomerDashboard.jsp").forward(req, resp);
    }

    /** True if a receipt has been uploaded and is being checked or was approved. */
    private boolean hasReceipt(String bookingId) throws java.sql.SQLException {
        for (Payment p : paymentDA.findByBooking(bookingId)) {
            if ("TO CHECK".equalsIgnoreCase(p.getStatus()) || "APPROVED".equalsIgnoreCase(p.getStatus())) {
                return true;
            }
        }
        return false;
    }
}
