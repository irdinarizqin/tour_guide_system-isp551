/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.TourPackageDA;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.TourPackage;
import java.io.IOException;
import java.math.BigDecimal;

@WebServlet(name = "ManagePackagesController", urlPatterns = {"/manage-packages"})
public class ManagePackagesController extends HttpServlet {

    private final TourPackageDA packageDA = new TourPackageDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("packages", packageDA.findPackages(req.getParameter("search"), null, null, false));
            req.getRequestDispatcher("/manage-packages.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Failed to load packages: " + e.getMessage());
            req.getRequestDispatcher("/manage-packages.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        try {
            if ("delete".equals(action)) {
                String id = req.getParameter("packageId");
                if (packageDA.hasSchedules(id)) {
                    req.setAttribute("errorMsg", "Cannot delete package linked to schedules.");
                } else {
                    packageDA.softDelete(id);
                    req.setAttribute("statusMsg", "Package deleted.");
                }
            } else if ("update".equals(action)) {
                TourPackage p = new TourPackage();
                p.setPackageId(req.getParameter("packageId"));
                p.setTourName(req.getParameter("tourName"));
                p.setDestination(req.getParameter("destination"));
                p.setPrice(new BigDecimal(req.getParameter("price")));
                p.setDuration(req.getParameter("duration"));
                p.setCategory(req.getParameter("category"));
                p.setDescription(req.getParameter("description"));
                p.setItinerary(req.getParameter("itinerary"));
                p.setStatus(req.getParameter("status").toUpperCase());
                packageDA.updatePackage(p);
                req.setAttribute("statusMsg", "Package updated.");
            } else {
                TourPackage p = new TourPackage();
                p.setTourName(req.getParameter("tourName"));
                p.setDestination(req.getParameter("destination"));
                p.setPrice(new BigDecimal(req.getParameter("price")));
                p.setDuration(req.getParameter("duration"));
                p.setCategory(req.getParameter("category"));
                p.setDescription(req.getParameter("description"));
                p.setItinerary(req.getParameter("itinerary"));
                p.setStatus(req.getParameter("status").toUpperCase());
                p.setImageURL("images/default-tour.jpg");
                packageDA.insertPackage(p);
                req.setAttribute("statusMsg", "Package created.");
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Package operation error: " + e.getMessage());
        }
        doGet(req, resp);
    }
}
