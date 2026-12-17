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

@WebServlet(name = "BrowseTourController", urlPatterns = {"/BrowseToursForm"})
public class BrowseTourController extends HttpServlet {

    private static final String BROWSE_TOURS_JSP = "/BrowseTours/BrowseToursForm.jsp";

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
            req.getRequestDispatcher(BROWSE_TOURS_JSP).forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to browse tours: " + e.getMessage());
            req.getRequestDispatcher(BROWSE_TOURS_JSP).forward(req, resp);
        }
    }
}