/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.PaymentDA;
import dao.ReceiptDA;
import dao.RefundDA;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Payment;
import model.Receipt;
import model.Refund;
import java.io.IOException;
import java.math.BigDecimal;
import java.time.LocalDate;

@WebServlet(name = "PaymentController", urlPatterns = {"/PaymentForm"})
public class PaymentController extends HttpServlet {

    private static final String PAYMENT_JSP = "/Payment/PaymentForm.jsp";

    private final PaymentDA paymentDA = new PaymentDA();
    private final ReceiptDA receiptDA = new ReceiptDA();
    private final RefundDA refundDA = new RefundDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        try {
            req.setAttribute("payments", paymentDA.findAll());
            req.setAttribute("refunds", refundDA.findAll());
            req.getRequestDispatcher(PAYMENT_JSP).forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Error loading payments: " + e.getMessage());
            req.getRequestDispatcher(PAYMENT_JSP).forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        HttpSession s = req.getSession(false);
        String adminId = (s != null && s.getAttribute("userId") != null) ? s.getAttribute("userId").toString() : "ADM001";

        try {
            if ("verify".equals(action)) {
                paymentDA.verifyPayment(req.getParameter("paymentId"), adminId, req.getParameter("decision"), req.getParameter("reason"));
                req.setAttribute("statusMsg", "Receipt verification saved.");
            } else if ("refund".equals(action)) {
                refundDA.completeRefund(req.getParameter("refundId"), req.getParameter("transferRef"));
                req.setAttribute("statusMsg", "Refund completed.");
            } else if ("uploadReceipt".equals(action)) {
                String amountParam = req.getParameter("amount");
                if (amountParam == null || amountParam.trim().isEmpty()) {
                    throw new IllegalArgumentException("Payment amount is required.");
                }
                Payment p = new Payment();
                p.setBookingId(req.getParameter("bookingId"));
                BigDecimal amt = new BigDecimal(amountParam.trim());
                p.setAmount(amt);
                p.setAmountReceived(amt);
                p.setStatus("TO CHECK");
                String payId = paymentDA.insertPayment(p);

                Receipt r = new Receipt();
                r.setPaymentId(payId);
                r.setFilePath(req.getParameter("filePath"));
                r.setUploadedDate(LocalDate.now());
                receiptDA.insertReceipt(r);
                req.setAttribute("statusMsg", "Payment receipt uploaded.");
            }
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Payment action failed: " + e.getMessage());
        }
        doGet(req, resp);
    }
}