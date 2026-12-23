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

@WebServlet(name = "LoginController", urlPatterns = {"/auth"})
public class LoginController extends HttpServlet {

    private static final String LOGIN_PAGE = "/Login/LoginForm.jsp";
    private static final String REGISTER_PAGE = "/Login/RegistrationForm.jsp";
    private static final String RESET_PAGE = "/Login/ResetPasswordForm.jsp";

    /** Pages only the admin (Kamini) can open. Every other protected page is for customers. */
    private static final String[] ADMIN_PAGES = {
        "/AdminDashboard", "/TourPackageForm", "/ScheduleForm", "/ABookingForm",
        "/PaymentForm", "/ReportForm"
    };

    private final CustomerDA customerDA = new CustomerDA();
    private final AdminDA adminDA = new AdminDA();

    /**
     * Called at the start of every other controller.
     * Returns true if the user is logged in with the right role for this page.
     * Otherwise it redirects them and returns false, and the controller should stop.
     */
    public static boolean checkLogin(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        Object role = (session != null) ? session.getAttribute("userRole") : null;

        if (role == null) {
            req.getSession(true).setAttribute("errorMsg", "Please log in to continue.");
            resp.sendRedirect(req.getContextPath() + "/auth");
            return false;
        }

        String neededRole = isAdminPage(req.getServletPath()) ? "ADMIN" : "CUSTOMER";
        if (!neededRole.equals(role)) {
            resp.sendRedirect(req.getContextPath() + ("ADMIN".equals(role) ? "/AdminDashboard" : "/CustomerDashboard"));
            return false;
        }
        return true;
    }

    private static boolean isAdminPage(String path) {
        for (String p : ADMIN_PAGES) {
            if (p.equals(path)) {
                return true;
            }
        }
        return false;
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession(false);

        if ("logout".equals(req.getParameter("action"))) {
            if (session != null) {
                session.invalidate();
            }
            req.getSession(true).setAttribute("statusMsg", "You have been logged out.");
            resp.sendRedirect(req.getContextPath() + "/auth");
            return;
        }

        // Messages saved before a redirect (e.g. "Please log in to continue.")
        if (session != null) {
            for (String key : new String[]{"statusMsg", "errorMsg"}) {
                if (session.getAttribute(key) != null) {
                    req.setAttribute(key, session.getAttribute(key));
                    session.removeAttribute(key);
                }
            }
        }

        String view = req.getParameter("view");
        String page = "register".equals(view) ? REGISTER_PAGE : ("reset".equals(view) ? RESET_PAGE : LOGIN_PAGE);
        req.getRequestDispatcher(page).forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        if ("register".equals(action)) {
            handleRegister(req, resp);
        } else if ("reset".equals(action)) {
            handleReset(req, resp);
        } else {
            handleLogin(req, resp);
        }
    }

    // registrationForm: checks every field, then saves a new CUSTOMER row
    private void handleRegister(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String name = trim(req.getParameter("name"));
        String email = trim(req.getParameter("email")).toLowerCase();
        String phone = trim(req.getParameter("phone"));
        String password = req.getParameter("password") != null ? req.getParameter("password") : "";
        String confirm = req.getParameter("confirmPassword") != null ? req.getParameter("confirmPassword") : "";
        String phoneDigits = phone.replaceAll("[\\s-]", "");

        String error = null;
        try {
            if (name.isEmpty() || email.isEmpty() || phone.isEmpty() || password.isEmpty()) {
                error = "Please fill in all required fields.";
            } else if (name.length() < 2) {
                error = "Please enter your full name.";
            } else if (!email.matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {
                error = "Please enter a valid email address, e.g. you@example.com.";
            } else if (!phoneDigits.matches("^01\\d{8,9}$")) {
                error = "Please enter a valid Malaysian phone number, e.g. 012-3456789.";
            } else if (password.length() < 8) {
                error = "Password must be at least 8 characters.";
            } else if (!password.equals(confirm)) {
                error = "Passwords don't match.";
            } else if (customerDA.emailExists(email) || adminDA.findByEmail(email) != null) {
                error = "This email is already registered. Please log in instead.";
            }

            if (error == null) {
                Customer c = new Customer(null, name, email, phone, password, LocalDate.now());
                customerDA.insertCustomer(c);
                req.setAttribute("statusMsg", "Account created. Please log in.");
                req.getRequestDispatcher(LOGIN_PAGE).forward(req, resp);
                return;
            }
        } catch (Exception e) {
            error = "Registration failed: " + e.getMessage();
        }
        req.setAttribute("errorMsg", error);
        req.getRequestDispatcher(REGISTER_PAGE).forward(req, resp);
    }

    // resetPasswordForm: finds the account by email and saves the new password
    private void handleReset(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = trim(req.getParameter("email")).toLowerCase();
        String password = req.getParameter("password") != null ? req.getParameter("password") : "";
        String confirm = req.getParameter("confirmPassword") != null ? req.getParameter("confirmPassword") : "";

        String error = null;
        try {
            if (email.isEmpty() || password.isEmpty() || confirm.isEmpty()) {
                error = "Please fill in all required fields.";
            } else if (password.length() < 6) {
                error = "New password must be at least 6 characters.";
            } else if (!password.equals(confirm)) {
                error = "Passwords don't match.";
            } else if (customerDA.findByEmail(email) != null) {
                customerDA.updatePassword(email, password);
            } else if (adminDA.findByEmail(email) != null) {
                adminDA.updatePassword(email, password);
            } else {
                error = "No account found with that email.";
            }

            if (error == null) {
                req.setAttribute("statusMsg", "Password reset. Please log in with your new password.");
                req.getRequestDispatcher(LOGIN_PAGE).forward(req, resp);
                return;
            }
        } catch (Exception e) {
            error = "Password reset failed: " + e.getMessage();
        }
        req.setAttribute("errorMsg", error);
        req.getRequestDispatcher(RESET_PAGE).forward(req, resp);
    }

    // loginForm: checks the ADMIN table first, then CUSTOMER
    private void handleLogin(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = trim(req.getParameter("email"));
        String password = req.getParameter("password") != null ? req.getParameter("password") : "";

        try {
            if (email.isEmpty() || password.isEmpty()) {
                req.setAttribute("errorMsg", "Please enter your email and password.");
                req.getRequestDispatcher(LOGIN_PAGE).forward(req, resp);
                return;
            }

            Admin admin = adminDA.findByEmail(email);
            if (admin != null && password.equals(admin.getPassword())) {
                startSession(req, "ADMIN", admin.getAccountId(), admin.getName(), admin.getEmail());
                resp.sendRedirect(req.getContextPath() + dashboardFor("ADMIN"));
                return;
            }

            Customer cust = customerDA.findByEmail(email);
            if (cust != null && password.equals(cust.getPassword())) {
                startSession(req, "CUSTOMER", cust.getAccountId(), cust.getName(), cust.getEmail());
                resp.sendRedirect(req.getContextPath() + dashboardFor("CUSTOMER"));
                return;
            }

            req.setAttribute("errorMsg", "Incorrect email or password.");
        } catch (Exception e) {
            req.setAttribute("errorMsg", "Can't connect to the database right now. Please make sure Java DB is running. (" + e.getMessage() + ")");
        }
        req.getRequestDispatcher(LOGIN_PAGE).forward(req, resp);
    }

    private void startSession(HttpServletRequest req, String role, String id, String name, String email) {
        // Start a fresh session on login
        HttpSession old = req.getSession(false);
        if (old != null) {
            old.invalidate();
        }
        HttpSession session = req.getSession(true);
        session.setAttribute("userRole", role);
        session.setAttribute("userId", id);
        session.setAttribute("userName", name);
        session.setAttribute("userEmail", email);
        session.setMaxInactiveInterval(30 * 60); // logged out after 30 minutes of no activity
    }

    private String dashboardFor(String role) {
        return "ADMIN".equals(role) ? "/AdminDashboard" : "/CustomerDashboard";
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }
}
