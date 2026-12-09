/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.AdminDA;
import dao.CustomerDA;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import model.Admin;
import model.Customer;
import java.io.IOException;
import java.time.LocalDate;

@WebServlet(name = "AuthController", urlPatterns = {"/auth"})
public class AuthController extends HttpServlet {

    private final CustomerDA customerDA = new CustomerDA();
    private final AdminDA adminDA = new AdminDA();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        if ("logout".equals(req.getParameter("action"))) {
            HttpSession s = req.getSession(false);
            if (s != null) s.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
        } else {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("register".equals(action)) {
            handleRegister(req, resp);
        } else if ("reset".equals(action)) {
            req.setAttribute("statusMsg", "If an account matches that email, a reset link has been queued.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        } else {
            handleLogin(req, resp);
        }
    }

    private void handleRegister(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String phone = req.getParameter("phone");
        String password = req.getParameter("password");

        try {
            if (customerDA.emailExists(email)) {
                req.setAttribute("errorMsg", "Email is already registered.");
                req.getRequestDispatcher("/login.jsp").forward(req, resp);
                return;
            }
            Customer c = new Customer(null, name.trim(), email.trim().toLowerCase(), phone.trim(), password, LocalDate.now());
            customerDA.insertCustomer(c);
            req.setAttribute("statusMsg", "Account created! Please log in.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Registration failed: " + e.getMessage());
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }

    private void handleLogin(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        try {
            Admin admin = adminDA.findByEmail(email);
            if (admin != null && password.equals(admin.getPassword())) {
                HttpSession session = req.getSession(true);
                session.setAttribute("userRole", "ADMIN");
                session.setAttribute("userId", admin.getAccountId());
                session.setAttribute("userName", admin.getName());
                session.setAttribute("userEmail", admin.getEmail());
                resp.sendRedirect(req.getContextPath() + "/admin-dashboard");
                return;
            }

            Customer cust = customerDA.findByEmail(email);
            if (cust != null && password.equals(cust.getPassword())) {
                HttpSession session = req.getSession(true);
                session.setAttribute("userRole", "CUSTOMER");
                session.setAttribute("userId", cust.getAccountId());
                session.setAttribute("userName", cust.getName());
                session.setAttribute("userEmail", cust.getEmail());
                resp.sendRedirect(req.getContextPath() + "/browse-tours");
                return;
            }

            req.setAttribute("errorMsg", "Invalid email or password.");
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Login error: " + e.getMessage());
            req.getRequestDispatcher("/login.jsp").forward(req, resp);
        }
    }
}

