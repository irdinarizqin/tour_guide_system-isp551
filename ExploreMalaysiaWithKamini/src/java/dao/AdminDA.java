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
        String sql = "SELECT * FROM ADMIN WHERE LOWER(EMAIL) = LOWER(?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapAdmin(rs);
                }
            }
        }
        return null;
    }

    /** ResetPasswordForm: saves a new password for the admin with this email. */
    public boolean updatePassword(String email, String newPassword) throws SQLException {
        String sql = "UPDATE ADMIN SET PASSWORD = ? WHERE LOWER(EMAIL) = LOWER(?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, newPassword);
            ps.setString(2, email.trim().toLowerCase());
            return ps.executeUpdate() > 0;
        }
    }

    public Admin findById(String userId) throws SQLException {
        if (userId == null || userId.trim().isEmpty()) {
            return null;
        }
        String sql = "SELECT * FROM ADMIN WHERE ACCOUNT_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, userId.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapAdmin(rs);
                }
            }
        }
        return null;
    }

    public boolean updateAdmin(Admin admin, boolean updatePassword) throws SQLException {
        if (admin == null || admin.getAccountId() == null || admin.getAccountId().trim().isEmpty()) {
            return false;
        }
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
                ps.setString(5, admin.getAccountId().trim());
            } else {
                ps.setString(4, admin.getAccountId().trim());
            }
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteAdmin(String userId) throws SQLException {
        if (userId == null || userId.trim().isEmpty()) {
            return false;
        }
        String sql = "DELETE FROM ADMIN WHERE ACCOUNT_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, userId.trim());
            return ps.executeUpdate() > 0;
        }
    }

    private Admin mapAdmin(ResultSet rs) throws SQLException {
        return new Admin(
            rs.getString("ACCOUNT_ID"),
            rs.getString("NAME"),
            rs.getString("EMAIL"),
            rs.getString("PHONE"),
            rs.getString("PASSWORD")
        );
    }
}