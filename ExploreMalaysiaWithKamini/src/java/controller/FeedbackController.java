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

@WebServlet(name = "FeedbackController", urlPatterns = {"/ReviewForm"})
public class FeedbackController extends HttpServlet {

    private static final String REVIEW_JSP = "/Review/ReviewForm.jsp";

    private final FeedbackDA feedbackDA = new FeedbackDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("reviews", feedbackDA.findAllWithDetails());
            req.getRequestDispatcher(REVIEW_JSP).forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Failed to load reviews: " + e.getMessage());
            req.getRequestDispatcher(REVIEW_JSP).forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession s = req.getSession(false);
        String custId = (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "CUS001";

        try {
            String ratingParam = req.getParameter("rating");
            if (ratingParam == null || ratingParam.trim().isEmpty()) {
                throw new IllegalArgumentException("Rating is required.");
            }
            String pkgId = req.getParameter("packageId");
            Feedback f = new Feedback();
            f.setCustomerId(custId);
            f.setBookingId("BK00001");
            f.setPackageId((pkgId != null && !pkgId.trim().isEmpty()) ? pkgId.trim() : "PKG001");
            f.setRating(Integer.parseInt(ratingParam.trim()));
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