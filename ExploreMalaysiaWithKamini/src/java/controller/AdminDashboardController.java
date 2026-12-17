/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.*;
import java.io.IOException;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;

@WebServlet(name = "AdminDashboardController", urlPatterns = {"/AdminDashboard"})
public class AdminDashboardController extends HttpServlet {

    private static final String ADMIN_DASHBOARD_JSP = "/Dashboard/AdminDashboard.jsp";

    private final CustomerDA customerDA = new CustomerDA();
    private final TourPackageDA packageDA = new TourPackageDA();
    private final BookingDA bookingDA = new BookingDA();
    private final FeedbackDA feedbackDA = new FeedbackDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("totalCustomers", customerDA.countCustomers());
            req.setAttribute("activePackages", packageDA.findPackages(null, null, null, true).size());
            List<Booking> bookings = bookingDA.findBookingsWithDetails(null);
            req.setAttribute("bookings", bookings);
            req.setAttribute("totalBookings", bookings.size());
            req.setAttribute("feedbacks", feedbackDA.findAllWithDetails());
            req.getRequestDispatcher(ADMIN_DASHBOARD_JSP).forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Dashboard load error: " + e.getMessage());
            req.getRequestDispatcher(ADMIN_DASHBOARD_JSP).forward(req, resp);
        }
    }
}