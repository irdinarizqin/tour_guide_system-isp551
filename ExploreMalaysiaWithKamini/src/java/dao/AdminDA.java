/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Admin;
import java.sql.*;

public class AdminDA {

    public Admin findByEmail(String email) throws SQLException {
        if (email == null || email.trim().isEmpty()) {
            return null;
        }
        String normalizedEmail = email.trim().toLowerCase();

        String sql = "SELECT * FROM ADMIN WHERE LOWER(EMAIL) = LOWER(?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, normalizedEmail);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Admin(
                        rs.getString("ACCOUNT_ID"),
                        rs.getString("NAME"),
                        rs.getString("EMAIL"),
                        rs.getString("PHONE"),
                        rs.getString("PASSWORD")
                    );
                }
            }
        }
        return null;
    }

    public Admin findById(String accountId) throws SQLException {
        if (accountId == null || accountId.trim().isEmpty()) {
            return null;
        }
        String sql = "SELECT * FROM ADMIN WHERE ACCOUNT_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, accountId.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new Admin(
                        rs.getString("ACCOUNT_ID"),
                        rs.getString("NAME"),
                        rs.getString("EMAIL"),
                        rs.getString("PHONE"),
                        rs.getString("PASSWORD")
                    );
                }
            }
        }
        return null;
    }

    public boolean updateAdmin(Admin admin, boolean updatePassword) throws SQLException {
        String sql = updatePassword
            ? "UPDATE ADMIN SET NAME = ?, EMAIL = ?, PHONE = ?, PASSWORD = ? WHERE ACCOUNT_ID = ?"
            : "UPDATE ADMIN SET NAME = ?, EMAIL = ?, PHONE = ? WHERE ACCOUNT_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, admin.getName());
            ps.setString(2, admin.getEmail().trim().toLowerCase());
            ps.setString(3, admin.getPhone());
            if (updatePassword) {
                ps.setString(4, admin.getPassword());
                ps.setString(5, admin.getAccountId());
            } else {
                ps.setString(4, admin.getAccountId());
            }
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteAdmin(String accountId) throws SQLException {
        String sql = "DELETE FROM ADMIN WHERE ACCOUNT_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, accountId);
            return ps.executeUpdate() > 0;
        }
    }

    public Admin authenticate(String email, String password) throws SQLException {
        if (email == null || password == null) {
            return null;
        }
        Admin admin = findByEmail(email);
        if (admin != null && password.equals(admin.getPassword())) {
            return admin;
        }
        return null;
    }
}