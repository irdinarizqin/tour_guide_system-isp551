/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Customer;
import java.sql.*;
import java.time.LocalDate;
import java.util.UUID;

public class CustomerDA {

    public int countCustomers() throws SQLException {
        String sql = "SELECT COUNT(*) FROM CUSTOMER";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            return rs.next() ? rs.getInt(1) : 0;
        }
    }

    public boolean emailExists(String email) throws SQLException {
        String sql = "SELECT 1 FROM CUSTOMER WHERE LOWER(EMAIL) = LOWER(?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public Customer insertCustomer(Customer cust) throws SQLException {
        if (cust.getAccountId() == null || cust.getAccountId().isEmpty()) {
            cust.setAccountId("CUS" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        }
        if (cust.getRegistrationDate() == null) {
            cust.setRegistrationDate(LocalDate.now());
        }
        String sql = "INSERT INTO CUSTOMER (ACCOUNT_ID, NAME, EMAIL, PHONE, PASSWORD, REGISTRATION_DATE) VALUES (?, ?, ?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, cust.getAccountId());
            ps.setString(2, cust.getName());
            ps.setString(3, cust.getEmail().trim().toLowerCase());
            ps.setString(4, cust.getPhone());
            ps.setString(5, cust.getPassword());
            ps.setDate(6, Date.valueOf(cust.getRegistrationDate()));
            ps.executeUpdate();
            return cust;
        }
    }

    public Customer findByEmail(String email) throws SQLException {
        String sql = "SELECT * FROM CUSTOMER WHERE LOWER(EMAIL) = LOWER(?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapCustomer(rs);
                }
            }
        }
        return null;
    }

    /** ResetPasswordForm: saves a new password for the customer with this email. */
    public boolean updatePassword(String email, String newPassword) throws SQLException {
        String sql = "UPDATE CUSTOMER SET PASSWORD = ? WHERE LOWER(EMAIL) = LOWER(?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, newPassword);
            ps.setString(2, email.trim().toLowerCase());
            return ps.executeUpdate() > 0;
        }
    }

    public Customer findById(String userId) throws SQLException {
        if (userId == null || userId.trim().isEmpty()) {
            return null;
        }
        String sql = "SELECT * FROM CUSTOMER WHERE ACCOUNT_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, userId.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapCustomer(rs);
                }
            }
        }
        return null;
    }

    public boolean updateCustomer(Customer cust, boolean updatePassword) throws SQLException {
        if (cust == null || cust.getAccountId() == null || cust.getAccountId().trim().isEmpty()) {
            return false;
        }
        String sql = updatePassword
            ? "UPDATE CUSTOMER SET NAME = ?, EMAIL = ?, PHONE = ?, PASSWORD = ? WHERE ACCOUNT_ID = ?"
            : "UPDATE CUSTOMER SET NAME = ?, EMAIL = ?, PHONE = ? WHERE ACCOUNT_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, cust.getName());
            ps.setString(2, cust.getEmail().trim().toLowerCase());
            ps.setString(3, cust.getPhone());
            if (updatePassword) {
                ps.setString(4, cust.getPassword());
                ps.setString(5, cust.getAccountId().trim());
            } else {
                ps.setString(4, cust.getAccountId().trim());
            }
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteCustomer(String userId) throws SQLException {
        if (userId == null || userId.trim().isEmpty()) {
            return false;
        }
        String sql = "DELETE FROM CUSTOMER WHERE ACCOUNT_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, userId.trim());
            return ps.executeUpdate() > 0;
        }
    }

    private Customer mapCustomer(ResultSet rs) throws SQLException {
        Customer cust = new Customer();
        cust.setAccountId(rs.getString("ACCOUNT_ID"));
        cust.setName(rs.getString("NAME"));
        cust.setEmail(rs.getString("EMAIL"));
        cust.setPhone(rs.getString("PHONE"));
        cust.setPassword(rs.getString("PASSWORD"));
        Date d = rs.getDate("REGISTRATION_DATE");
        if (d != null) {
            cust.setRegistrationDate(d.toLocalDate());
        }
        return cust;
    }
}