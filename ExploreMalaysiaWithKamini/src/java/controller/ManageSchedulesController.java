/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.ScheduleDA;
import dao.TourPackageDA;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Schedule;
import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "ManageSchedulesController", urlPatterns = {"/manage-schedules"})
public class ManageSchedulesController extends HttpServlet {

    private final ScheduleDA scheduleDA = new ScheduleDA();
    private final TourPackageDA packageDA = new TourPackageDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("packages", packageDA.findPackages(null, null, null, false));
            req.setAttribute("schedules", scheduleDA.findSchedulesWithDetails());
            req.getRequestDispatcher("/manage-schedules.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to load schedules: " + e.getMessage());
            req.getRequestDispatcher("/manage-schedules.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            if ("edit".equals(action)) {
                scheduleDA.updateScheduleDate(req.getParameter("scheduleId"), LocalDate.parse(req.getParameter("tourDate")));
                req.setAttribute("statusMsg", "Schedule updated.");
            } else if ("cancel".equals(action)) {
                scheduleDA.cancelSchedule(req.getParameter("scheduleId"), req.getParameter("reason"), req.getParameter("note"));
                req.setAttribute("statusMsg", "Schedule cancelled.");
            } else {
                String pkgId = req.getParameter("packageId");
                LocalDate date = LocalDate.parse(req.getParameter("tourDate"));
                if (scheduleDA.hasConflict(pkgId, date)) {
                    req.setAttribute("errorMsg", "Schedule already exists for this package on that date.");
                } else {
                    HttpSession s = req.getSession(false);
                    String adminId = (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "ADM001";
                    Schedule sc = new Schedule();
                    sc.setPackageId(pkgId);
                    sc.setAdminId(adminId);
                    sc.setTourDate(date);
                    sc.setStartTime("08:00 AM");
                    sc.setCapacity(12);
                    sc.setType("GROUP");
                    sc.setStatus("ACTIVE");
                    scheduleDA.insertSchedule(sc);
                    req.setAttribute("statusMsg", "Schedule added.");
                }
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Schedule action failed: " + e.getMessage());
        }
        doGet(req, resp);
    }
}
