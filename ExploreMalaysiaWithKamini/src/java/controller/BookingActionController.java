/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.BookingDA;
import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;

@WebServlet(name = "BookingActionController", urlPatterns = {"/manage-bookings", "/book-tour"})
public class BookingActionController extends HttpServlet {

    private final BookingDA bookingDA = new BookingDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("bookings", bookingDA.findBookingsWithDetails(null));
            req.getRequestDispatcher("/manage-bookings.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to load bookings: " + e.getMessage());
            req.getRequestDispatcher("/manage-bookings.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        HttpSession s = req.getSession(false);
        String userId = (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "CUS001";

        try {
            if ("create".equals(action)) {
                int pax = Integer.parseInt(req.getParameter("pax"));
                BigDecimal unitPrice = new BigDecimal(req.getParameter("unitPrice"));
                String scheduleId = req.getParameter("scheduleId");

                Booking b = new Booking();
                b.setCustomerId(userId);
                b.setScheduleId((scheduleId != null && !scheduleId.trim().isEmpty())
                    ? scheduleId.trim() : "SCH001");
                b.setStatus("PENDING");
                b.setNumberOfParticipants(pax);
                b.setHotelName(req.getParameter("hotelName"));
                b.setPickupDetails(req.getParameter("pickupDetails"));
                b.setSpecialRequests(req.getParameter("specialRequests"));
                b.setTotalPrice(unitPrice.multiply(BigDecimal.valueOf(pax)));
                b.setBookingDate(LocalDate.now());
                b.setPaymentDeadline(LocalDateTime.now().plusHours(24));
                bookingDA.insertBooking(b);
                resp.sendRedirect(req.getContextPath() + "/manage-bookings");
                return;
            } else if ("complete".equals(action)) {
                bookingDA.updateStatus(req.getParameter("bookingId"), "COMPLETED");
                req.setAttribute("statusMsg", "Booking marked as Completed.");
            } else if ("cancel".equals(action)) {
                bookingDA.cancelBooking(req.getParameter("bookingId"), "ADMIN", req.getParameter("reason"), req.getParameter("note"));
                req.setAttribute("statusMsg", "Booking cancelled.");
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Booking action error: " + e.getMessage());
        }
        doGet(req, resp);
    }
}