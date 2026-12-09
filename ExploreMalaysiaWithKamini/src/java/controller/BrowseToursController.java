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
import java.io.IOException;

@WebServlet(name = "BrowseToursController", urlPatterns = {"/browse-tours"})
public class BrowseToursController extends HttpServlet {

    private final TourPackageDA packageDA = new TourPackageDA();
    private final ScheduleDA scheduleDA = new ScheduleDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String search = req.getParameter("search");
        String category = req.getParameter("category");
        String sort = req.getParameter("sort");

        try {
            req.setAttribute("packages", packageDA.findPackages(search, category, sort, true));
            req.setAttribute("schedules", scheduleDA.findSchedulesWithDetails());
            req.getRequestDispatcher("/browse-tours.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to browse tours: " + e.getMessage());
            req.getRequestDispatcher("/browse-tours.jsp").forward(req, resp);
        }
    }
}
