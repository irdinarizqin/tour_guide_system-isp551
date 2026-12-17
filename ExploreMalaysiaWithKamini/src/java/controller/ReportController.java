/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.BookingDA;
import dao.CustomerDA;
import dao.FeedbackDA;
import dao.PaymentDA;
import dao.RefundDA;
import dao.TourPackageDA;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Booking;
import model.Feedback;
import model.Payment;
import model.Refund;

@WebServlet(name = "ReportController", urlPatterns = {"/ReportForm"})
public class ReportController extends HttpServlet {

    private static final String REPORT_JSP = "/Report/ReportForm.jsp";

    private final CustomerDA customerDA = new CustomerDA();
    private final TourPackageDA packageDA = new TourPackageDA();
    private final BookingDA bookingDA = new BookingDA();
    private final PaymentDA paymentDA = new PaymentDA();
    private final RefundDA refundDA = new RefundDA();
    private final FeedbackDA feedbackDA = new FeedbackDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            List<Booking> bookings = bookingDA.findBookingsWithDetails(null);
            List<Payment> payments = paymentDA.findAll();
            List<Refund> refunds = refundDA.findAll();
            List<Feedback> feedbacks = feedbackDA.findAllWithDetails();

            BigDecimal grossRevenue = BigDecimal.ZERO;
            if (payments != null) {
                for (Payment p : payments) {
                    if ("APPROVED".equalsIgnoreCase(p.getStatus()) && p.getAmountReceived() != null) {
                        grossRevenue = grossRevenue.add(p.getAmountReceived());
                    }
                }
            }

            BigDecimal totalRefunds = BigDecimal.ZERO;
            if (refunds != null) {
                for (Refund r : refunds) {
                    if (r.getAmount() != null) {
                        totalRefunds = totalRefunds.add(r.getAmount());
                    }
                }
            }

            double avgRating = 0.0;
            if (feedbacks != null && !feedbacks.isEmpty()) {
                int sum = 0;
                for (Feedback f : feedbacks) {
                    sum += f.getRating();
                }
                avgRating = (double) sum / feedbacks.size();
            }

            req.setAttribute("totalCustomers", customerDA.countCustomers());
            req.setAttribute("totalPackages", packageDA.findPackages(null, null, null, false).size());
            req.setAttribute("bookings", bookings);
            req.setAttribute("payments", payments);
            req.setAttribute("refunds", refunds);
            req.setAttribute("feedbacks", feedbacks);
            req.setAttribute("grossRevenue", grossRevenue);
            req.setAttribute("totalRefunds", totalRefunds);
            req.setAttribute("avgRating", String.format("%.1f", avgRating));
            req.getRequestDispatcher(REPORT_JSP).forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error generating reports: " + e.getMessage());
            req.getRequestDispatcher(REPORT_JSP).forward(req, resp);
        }
    }
}