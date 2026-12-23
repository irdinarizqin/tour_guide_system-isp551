/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.BookingDA;
import dao.RescheduleDA;
import dao.ScheduleDA;
import dao.TourPackageDA;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.Reschedule;
import model.Schedule;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.ArrayList;
import java.util.List;


@WebServlet(name = "ScheduleController", urlPatterns = {"/ScheduleForm", "/ManageSchedules", "/Reschedule"})
public class ScheduleController extends HttpServlet {

    private final ScheduleDA scheduleDA = new ScheduleDA();
    private final TourPackageDA packageDA = new TourPackageDA();
    private final BookingDA bookingDA = new BookingDA();
    private final RescheduleDA rescheduleDA = new RescheduleDA();

    // ScheduleForm + FilterScheduleForm
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!LoginController.checkLogin(req, resp)) {
            return;
        }
        if ("/Reschedule".equals(req.getServletPath())) {
            resp.sendRedirect(req.getContextPath() + "/MyBookings");
            return;
        }
        // FilterScheduleForm: show one package's dates (GET only, so a POST's packageId isn't used as a filter)
        boolean isGet = "GET".equalsIgnoreCase(req.getMethod());
        String filterPackage = isGet ? req.getParameter("packageId") : null;
        String filterStatus = isGet ? req.getParameter("status") : null;
        req.setAttribute("filterPackage", filterPackage);
        req.setAttribute("filterStatus", filterStatus);
        try {
            req.setAttribute("packages", packageDA.findPackages(null, null, null, false));
            List<Schedule> shown = new ArrayList<>();
            for (Schedule s : scheduleDA.findSchedulesWithDetails()) {
                boolean pkgOk = filterPackage == null || filterPackage.isEmpty() || filterPackage.equals(s.getPackageId());
                boolean statusOk = filterStatus == null || filterStatus.isEmpty() || filterStatus.equalsIgnoreCase(s.getStatus());
                if (pkgOk && statusOk) {
                    shown.add(s);
                }
            }
            req.setAttribute("schedules", shown);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to load schedules: " + e.getMessage());
        }
        req.getRequestDispatcher("/Schedule/ScheduleForm.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if (!LoginController.checkLogin(req, resp)) {
            return;
        }
        if ("/Reschedule".equals(req.getServletPath())) {
            try {
                reschedule(req);
            } catch (Exception e) {
                req.getSession(true).setAttribute("errorMsg", "Reschedule failed: " + e.getMessage());
            }
            resp.sendRedirect(req.getContextPath() + "/MyBookings");
            return;
        }

        String action = req.getParameter("action");
        try {
            if ("edit".equals(action)) {
                updateSchedule(req);
            } else if ("cancel".equals(action)) {
                cancelSchedule(req);
            } else if ("add".equals(action)) {
                addSchedule(req);
            }
        } catch (DateTimeParseException e) {
            req.setAttribute("errorMsg", "Please choose a valid tour date.");
        } catch (NumberFormatException e) {
            req.setAttribute("errorMsg", "Capacity must be a whole number.");
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Schedule action failed: " + e.getMessage());
        }
        doGet(req, resp);
    }

    // AddScheduleForm (only one active tour per date)
    private void addSchedule(HttpServletRequest req) throws SQLException {
        String pkgId = req.getParameter("packageId");
        // Keep what Kamini entered so the form reopens filled in if the date is unavailable
        req.setAttribute("formPackageId", pkgId);
        req.setAttribute("formTourDate", req.getParameter("tourDate"));
        req.setAttribute("openForm", "add");
        LocalDate date = LocalDate.parse(req.getParameter("tourDate"));
        String cap = req.getParameter("capacity");
        int capacity = (cap == null || cap.trim().isEmpty()) ? 12 : Integer.parseInt(cap.trim());
        String startTime = req.getParameter("startTime");

        if (pkgId == null || pkgId.isEmpty()) {
            req.setAttribute("errorMsg", "Please select a tour package.");
        } else if (date.isBefore(LocalDate.now())) {
            req.setAttribute("errorMsg", "Tour date can't be in the past.");
        } else if (capacity < 1) {
            req.setAttribute("errorMsg", "Capacity must be at least 1.");
        } else if (scheduleDA.isDateTaken(date, null)) {
            // Frame 4: Kamini already has a tour on this date
            req.setAttribute("errorMsg", "The Selected Schedule is Unavailable");
        } else {
            Schedule sc = new Schedule();
            sc.setPackageId(pkgId);
            sc.setAdminId(currentAdminId(req));
            sc.setTourDate(date);
            sc.setStartTime((startTime == null || startTime.trim().isEmpty()) ? "08:00 AM" : startTime.trim());
            sc.setCapacity(capacity);
            sc.setType("GROUP");
            sc.setStatus("ACTIVE");
            scheduleDA.insertSchedule(sc);
            req.removeAttribute("openForm");
            req.setAttribute("statusMsg", "Schedule added.");
        }
    }

    // UpdateScheduleForm
    private void updateSchedule(HttpServletRequest req) throws SQLException {
        Schedule s = scheduleDA.findById(req.getParameter("scheduleId"));
        // Reopen the edit form with Kamini's values if the update fails
        req.setAttribute("formScheduleId", req.getParameter("scheduleId"));
        req.setAttribute("formPackageId", s != null ? s.getPackageId() : null);
        req.setAttribute("formTourDate", req.getParameter("tourDate"));
        req.setAttribute("openForm", "edit");
        LocalDate date = LocalDate.parse(req.getParameter("tourDate"));
        if (s == null) {
            req.setAttribute("errorMsg", "Schedule not found.");
        } else if (!"ACTIVE".equalsIgnoreCase(s.getStatus())) {
            req.setAttribute("errorMsg", "Cancelled schedules can't be edited.");
        } else if (date.isBefore(LocalDate.now())) {
            req.setAttribute("errorMsg", "Tour date can't be in the past.");
        } else if (scheduleDA.isDateTaken(date, s.getScheduleId())) {
            req.setAttribute("errorMsg", "The Selected Schedule is Unavailable");
        } else {
            scheduleDA.updateScheduleDate(s.getScheduleId(), date);
            req.removeAttribute("openForm");
            // Frame 6
            req.setAttribute("statusMsg", "Schedule updated.");
        }
    }

    // CancelScheduleForm: cancels the date, its bookings, and creates refunds for paid bookings
    private void cancelSchedule(HttpServletRequest req) throws SQLException {
        String scheduleId = req.getParameter("scheduleId");
        String reason = req.getParameter("reason");
        String note = req.getParameter("note");
        if (reason == null || reason.trim().isEmpty()) {
            req.setAttribute("errorMsg", "Please select a reason.");
            return;
        }

        scheduleDA.cancelSchedule(scheduleId, reason, note);
        int affected = 0;
        for (Booking b : bookingDA.findActiveBySchedule(scheduleId)) {
            bookingDA.cancelBooking(b.getBookingId(), "ADMIN", reason, note);
            RefundController.refundIfPaid(b.getBookingId(), reason, currentAdminId(req));
            affected++;
        }
        req.setAttribute("statusMsg", affected == 0 ? "Schedule cancelled."
                : "Schedule cancelled. " + affected + " booking(s) cancelled; customers who paid will be refunded.");
    }

    // RescheduleRefundForm (new date) - customer
    private void reschedule(HttpServletRequest req) throws SQLException {
        HttpSession session = req.getSession(true);
        String customerId = session.getAttribute("userId") != null ? session.getAttribute("userId").toString() : "CUS001";

        Booking b = bookingDA.findById(req.getParameter("bookingId"));
        if (b == null || !customerId.equals(b.getCustomerId())) {
            session.setAttribute("errorMsg", "Booking not found.");
            return;
        }
        String status = b.getStatus() != null ? b.getStatus().toUpperCase() : "";
        if (!"PENDING".equals(status) && !"CONFIRMED".equals(status)) {
            session.setAttribute("errorMsg", "Only upcoming bookings can be moved to a new date.");
            return;
        }

        Schedule oldSched = scheduleDA.findById(b.getScheduleId());
        Schedule newSched = scheduleDA.findById(req.getParameter("newScheduleId"));
        if (newSched == null || newSched.getScheduleId().equals(b.getScheduleId())) {
            session.setAttribute("errorMsg", "Please choose a different date.");
        } else if (oldSched != null && !oldSched.getPackageId().equals(newSched.getPackageId())) {
            session.setAttribute("errorMsg", "You can only move to a date of the same tour.");
        } else if (!ScheduleDA.isAvailable(newSched, b.getNumberOfParticipants())) {
            session.setAttribute("errorMsg", "That date doesn't have enough seats for your group.");
        } else {
            Reschedule r = new Reschedule();
            r.setBookingId(b.getBookingId());
            r.setNewScheduleId(newSched.getScheduleId());
            r.setStartDate(b.getTourDate() != null ? b.getTourDate() : LocalDate.now());
            r.setEndDate(newSched.getTourDate());
            rescheduleDA.insertReschedule(r);
            bookingDA.updateSchedule(b.getBookingId(), newSched.getScheduleId());
            session.setAttribute("statusMsg", "Booking " + b.getBookingId() + " moved to " + newSched.getTourDate() + ".");
        }
    }

    private String currentAdminId(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        return (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "ADM001";
    }
}