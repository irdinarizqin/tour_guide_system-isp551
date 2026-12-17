/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.BookingDA;
import dao.TourPackageDA;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.TourPackage;

@WebServlet(name = "CustomerDashboardController", urlPatterns = {"/CustomerDashboard"})
public class CustomerDashboardController extends HttpServlet {

    private static final String CUSTOMER_DASHBOARD_JSP = "/Dashboard/CustomerDashboard.jsp";

    private final BookingDA bookingDA = new BookingDA();
    private final TourPackageDA tourPackageDA = new TourPackageDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        String userId = (session != null && session.getAttribute("userId") != null)
                ? session.getAttribute("userId").toString() : "CUS001";
        String userName = (session != null && session.getAttribute("userName") != null)
                ? session.getAttribute("userName").toString() : "Customer";

        int upcomingCount = 0;
        int completedCount = 0;
        int pendingPaymentCount = 0;
        BigDecimal totalSpent = BigDecimal.ZERO;

        try {
            List<Booking> myBookings = bookingDA.findBookingsWithDetails(userId);
            List<TourPackage> featuredPackages = tourPackageDA.findPackages(null, null, "NEWEST", true);

            if (myBookings != null) {
                for (Booking b : myBookings) {
                    String status = (b.getStatus() != null) ? b.getStatus().toUpperCase() : "";
                    if ("PENDING".equals(status)) {
                        upcomingCount++;
                        pendingPaymentCount++;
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
            }

            req.setAttribute("customerName", userName);
            req.setAttribute("myBookings", myBookings);
            req.setAttribute("featuredPackages", featuredPackages);
            req.setAttribute("upcomingCount", upcomingCount);
            req.setAttribute("completedCount", completedCount);
            req.setAttribute("pendingPaymentCount", pendingPaymentCount);
            req.setAttribute("totalSpent", totalSpent);
            req.getRequestDispatcher(CUSTOMER_DASHBOARD_JSP).forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("customerName", userName);
            req.setAttribute("errorMsg", "Unable to load customer dashboard: " + e.getMessage());
            req.getRequestDispatcher(CUSTOMER_DASHBOARD_JSP).forward(req, resp);
        }
    }
}