/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.AdminDA;
import dao.CustomerDA;
import java.io.IOException;
import java.sql.SQLException;
import java.util.logging.Level;
import java.util.logging.Logger;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.Admin;
import model.Customer;

@WebServlet(name = "ProfileController", urlPatterns = {"/ProfileForm"})
public class ProfileController extends HttpServlet {

    private static final Logger LOG = Logger.getLogger(ProfileController.class.getName());
    private static final String PROFILE_JSP = "/Profile/ProfileForm.jsp";
    private static final String LOGIN_PAGE = "/Login/LoginForm.jsp";

    private final AdminDA adminDA = new AdminDA();
    private final CustomerDA customerDA = new CustomerDA();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        loadProfileIntoSession(request);
        request.getRequestDispatcher(PROFILE_JSP).forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(true);

        String action = request.getParameter("action");
        String role = resolveRole(request, session);
        String userId = resolveUserId(request, session, role);

        try {
            if ("update".equalsIgnoreCase(action)) {
                String name = request.getParameter("name");
                String email = request.getParameter("email");
                String phone = request.getParameter("phone");
                String password = request.getParameter("password");

                if (name == null || name.trim().isEmpty() || email == null || email.trim().isEmpty()) {
                    request.setAttribute("errorMsg", "Full name and email address are required.");
                    loadProfileIntoSession(request);
                    request.getRequestDispatcher(PROFILE_JSP).forward(request, response);
                    return;
                }

                String cleanName = name.trim();
                String cleanEmail = email.trim().toLowerCase();
                String cleanPhone = phone != null ? phone.trim() : "";
                boolean updatePassword = password != null && !password.trim().isEmpty();

                boolean updated;
                if ("ADMIN".equalsIgnoreCase(role)) {
                    Admin existing = findAdminSafely(userId, session);
                    String targetId = existing != null ? existing.getAccountId() : userId;
                    Admin admin = new Admin(
                        targetId,
                        cleanName,
                        cleanEmail,
                        cleanPhone,
                        updatePassword ? password : (existing != null ? existing.getPassword() : "")
                    );
                    updated = adminDA.updateAdmin(admin, updatePassword);
                    userId = targetId;
                } else {
                    Customer existing = findCustomerSafely(userId, session);
                    String targetId = existing != null ? existing.getAccountId() : userId;
                    Customer cust = new Customer(
                        targetId,
                        cleanName,
                        cleanEmail,
                        cleanPhone,
                        updatePassword ? password : (existing != null ? existing.getPassword() : ""),
                        existing != null ? existing.getRegistrationDate() : null
                    );
                    updated = customerDA.updateCustomer(cust, updatePassword);
                    userId = targetId;
                }

                if (updated) {
                    session.setAttribute("userRole", "ADMIN".equalsIgnoreCase(role) ? "ADMIN" : "CUSTOMER");
                    session.setAttribute("userId", userId);
                    session.setAttribute("userName", cleanName);
                    session.setAttribute("userEmail", cleanEmail);
                    session.setAttribute("userPhone", cleanPhone);
                    request.setAttribute("statusMsg", "Account details updated successfully.");
                } else {
                    request.setAttribute("errorMsg", "Unable to update account in database.");
                }

                loadProfileIntoSession(request);
                request.getRequestDispatcher(PROFILE_JSP).forward(request, response);
                return;
            }

            if ("delete".equalsIgnoreCase(action)) {
                boolean deleted;
                if ("ADMIN".equalsIgnoreCase(role)) {
                    deleted = adminDA.deleteAdmin(userId);
                } else {
                    deleted = customerDA.deleteCustomer(userId);
                }

                if (!deleted) {
                    request.setAttribute("errorMsg", "Unable to delete account from database.");
                    loadProfileIntoSession(request);
                    request.getRequestDispatcher(PROFILE_JSP).forward(request, response);
                    return;
                }

                session.invalidate();
                response.sendRedirect(request.getContextPath() + LOGIN_PAGE + "?deleted=true");
                return;
            }
        } catch (UnsupportedOperationException e) {
            LOG.log(Level.WARNING, "DAO method not implemented for action " + action, e);
            request.setAttribute("errorMsg", "Profile action is not yet implemented in the database layer.");
        } catch (Exception e) {
            LOG.log(Level.SEVERE, "Database operation failed for action " + action, e);
            request.setAttribute("errorMsg", "Database operation failed: " + e.getMessage());
        }

        loadProfileIntoSession(request);
        request.getRequestDispatcher(PROFILE_JSP).forward(request, response);
    }

    private Admin findAdminSafely(String userId, HttpSession session) throws SQLException {
        try {
            Admin admin = adminDA.findById(userId);
            if (admin == null && session.getAttribute("userEmail") != null) {
                admin = adminDA.findByEmail(session.getAttribute("userEmail").toString());
            }
            return admin;
        } catch (UnsupportedOperationException e) {
            LOG.log(Level.FINE, "AdminDA lookup not supported yet", e);
            return null;
        }
    }

    private Customer findCustomerSafely(String userId, HttpSession session) throws SQLException {
        try {
            Customer cust = customerDA.findById(userId);
            if (cust == null && session.getAttribute("userEmail") != null) {
                cust = customerDA.findByEmail(session.getAttribute("userEmail").toString());
            }
            return cust;
        } catch (UnsupportedOperationException e) {
            LOG.log(Level.FINE, "CustomerDA lookup not supported yet", e);
            return null;
        }
    }

    private void loadProfileIntoSession(HttpServletRequest request) {
        HttpSession session = request.getSession(true);
        String role = resolveRole(request, session);
        String userId = resolveUserId(request, session, role);

        try {
            if ("ADMIN".equalsIgnoreCase(role)) {
                Admin admin = findAdminSafely(userId, session);
                if (admin != null) {
                    session.setAttribute("userRole", "ADMIN");
                    session.setAttribute("userId", admin.getAccountId());
                    session.setAttribute("userName", admin.getName());
                    session.setAttribute("userEmail", admin.getEmail());
                    session.setAttribute("userPhone", admin.getPhone() != null ? admin.getPhone() : "");
                }
            } else {
                Customer cust = findCustomerSafely(userId, session);
                if (cust != null) {
                    session.setAttribute("userRole", "CUSTOMER");
                    session.setAttribute("userId", cust.getAccountId());
                    session.setAttribute("userName", cust.getName());
                    session.setAttribute("userEmail", cust.getEmail());
                    session.setAttribute("userPhone", cust.getPhone() != null ? cust.getPhone() : "");
                }
            }
        } catch (Exception e) {
            LOG.log(Level.WARNING, "Error loading profile from database", e);
            request.setAttribute("errorMsg", "Error loading profile from database: " + e.getMessage());
        }
    }

    private String resolveRole(HttpServletRequest request, HttpSession session) {
        String paramRole = request.getParameter("role");
        if (paramRole != null && !paramRole.trim().isEmpty()) {
            return paramRole.trim().toUpperCase();
        }
        Object sessionRole = session.getAttribute("userRole");
        if (sessionRole != null && !sessionRole.toString().trim().isEmpty()) {
            return sessionRole.toString().trim().toUpperCase();
        }
        return "CUSTOMER";
    }

    private String resolveUserId(HttpServletRequest request, HttpSession session, String role) {
        String paramId = request.getParameter("userId");
        if (paramId != null && !paramId.trim().isEmpty()) {
            return paramId.trim();
        }
        Object sessionId = session.getAttribute("userId");
        if (sessionId != null && !sessionId.toString().trim().isEmpty()) {
            return sessionId.toString().trim();
        }
        return "ADMIN".equalsIgnoreCase(role) ? "ADM001" : "CUS001";
    }
}