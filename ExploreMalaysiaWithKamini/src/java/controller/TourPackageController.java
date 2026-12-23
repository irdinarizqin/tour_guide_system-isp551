/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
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
import model.TourPackage;
import java.io.IOException;
import java.math.BigDecimal;

@WebServlet(name = "TourPackageController", urlPatterns = {
    "/TourPackageForm",
    "/ManagePackages",
    "/BrowseTours",
    "/BrowseToursForm"
})
public class TourPackageController extends HttpServlet {

    private final TourPackageDA packageDA = new TourPackageDA();
    private final ScheduleDA scheduleDA = new ScheduleDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String search = req.getParameter("search");
        String category = req.getParameter("category");
        String sort = req.getParameter("sort");
        req.setAttribute("search", search);
        req.setAttribute("category", category);
        req.setAttribute("sort", sort);

        String path = req.getServletPath();
        boolean browse = "/BrowseTours".equals(path)
                || "/BrowseToursForm".equals(path);
        String page = browse ? "/BrowseTours/BrowseToursForm.jsp" : "/Packages/TourPackageForm.jsp";
        try {
            if (browse) {
                // BrowseToursForm: active packages only, plus dates customers can still book
                req.setAttribute("packages", packageDA.findPackages(search, category, sort, true));
                req.setAttribute("schedules", scheduleDA.findAvailableSchedules());
            } else {
                // TourPackageForm: every package that is not deleted
                req.setAttribute("packages", packageDA.findPackages(search, category, null, false));
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Unable to load tour packages: " + e.getMessage());
        }
        req.getRequestDispatcher(page).forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            if ("delete".equals(action)) {
                // DeletePackageForm
                String id = req.getParameter("packageId");
                if (packageDA.hasSchedules(id)) {
                    req.setAttribute("errorMsg", "This package has schedules, so it can't be deleted. Set it to Inactive instead.");
                } else {
                    packageDA.softDelete(id);
                    req.setAttribute("statusMsg", "Package deleted.");
                }
            } else if ("update".equals(action)) {
                // UpdatePackageForm
                TourPackage p = readForm(req);
                p.setPackageId(req.getParameter("packageId"));
                packageDA.updatePackage(p);
                req.setAttribute("statusMsg", "Package updated.");
            } else if ("create".equals(action)) {
                // AddPackageForm
                TourPackage p = readForm(req);
                p.setImageURL("images/default-tour.jpg");
                packageDA.insertPackage(p);
                req.setAttribute("statusMsg", "Package created.");
            }
        } catch (NumberFormatException e) {
            req.setAttribute("errorMsg", "Price must be a number, for example 320.00.");
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Package operation error: " + e.getMessage());
        }
        doGet(req, resp);
    }

    private TourPackage readForm(HttpServletRequest req) {
        TourPackage p = new TourPackage();
        p.setTourName(req.getParameter("tourName"));
        p.setDestination(req.getParameter("destination"));
        p.setPrice(new BigDecimal(req.getParameter("price")));
        p.setDuration(req.getParameter("duration"));
        p.setCategory(req.getParameter("category"));
        p.setDescription(req.getParameter("description"));
        p.setItinerary(req.getParameter("itinerary"));
        String status = req.getParameter("status");
        p.setStatus(status != null ? status.toUpperCase() : "ACTIVE");
        return p;
    }
}