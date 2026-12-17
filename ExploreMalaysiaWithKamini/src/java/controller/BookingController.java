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

@WebServlet(name = "BookingController", urlPatterns = {"/ABookingForm", "/CBookingForm"})
public class BookingController extends HttpServlet {

    private static final String ADMIN_BOOKINGS_JSP = "/Bookings/ABookingForm.jsp";
    private static final String CUSTOMER_BOOKINGS_JSP = "/MyBooking/CBookingForm.jsp";

    private final BookingDA bookingDA = new BookingDA();

    private String resolveTargetJsp(HttpServletRequest req) {
        String servletPath = req.getServletPath();
        if ("/CBookingForm".equals(servletPath)) {
            return CUSTOMER_BOOKINGS_JSP;
        }
        return ADMIN_BOOKINGS_JSP;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String targetJsp = resolveTargetJsp(req);
        HttpSession s = req.getSession(false);
        String userRole = (s != null && s.getAttribute("userRole") != null) ? s.getAttribute("userRole").toString() : "";
        String userId = (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : null;

        try {
            String filterCustomerId = CUSTOMER_BOOKINGS_JSP.equals(targetJsp) && !"ADMIN".equalsIgnoreCase(userRole)
                    ? userId : null;
            req.setAttribute("bookings", bookingDA.findBookingsWithDetails(filterCustomerId));
            req.getRequestDispatcher(targetJsp).forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to load bookings: " + e.getMessage());
            req.getRequestDispatcher(targetJsp).forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        HttpSession s = req.getSession(false);
        String userId = (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "CUS001";

        try {
            if ("create".equals(action)) {
                String paxParam = req.getParameter("pax");
                String priceParam = req.getParameter("unitPrice");
                if (paxParam == null || paxParam.trim().isEmpty() || priceParam == null || priceParam.trim().isEmpty()) {
                    throw new IllegalArgumentException("Participants and unit price are required.");
                }
                int pax = Integer.parseInt(paxParam.trim());
                BigDecimal unitPrice = new BigDecimal(priceParam.trim());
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
                resp.sendRedirect(req.getContextPath() + CUSTOMER_BOOKINGS_JSP);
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