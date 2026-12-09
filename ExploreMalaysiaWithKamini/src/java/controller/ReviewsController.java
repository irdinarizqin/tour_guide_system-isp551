/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.FeedbackDA;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Feedback;
import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "ReviewsController", urlPatterns = {"/reviews"})
public class ReviewsController extends HttpServlet {

    private final FeedbackDA feedbackDA = new FeedbackDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("reviews", feedbackDA.findAllWithDetails());
            req.getRequestDispatcher("/reviews.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Failed to load reviews: " + e.getMessage());
            req.getRequestDispatcher("/reviews.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession s = req.getSession(false);
        String custId = (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "CUS001";

        try {
            Feedback f = new Feedback();
            f.setCustomerId(custId);
            f.setBookingId("BK00001");
            f.setPackageId(req.getParameter("packageId") != null ? req.getParameter("packageId") : "PKG001");
            f.setRating(Integer.parseInt(req.getParameter("rating")));
            f.setComments(req.getParameter("comments"));
            f.setSubmittedDate(LocalDate.now());
            feedbackDA.insertFeedback(f);
            req.setAttribute("statusMsg", "Review submitted!");
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Could not submit review: " + e.getMessage());
        }
        doGet(req, resp);
    }
}
