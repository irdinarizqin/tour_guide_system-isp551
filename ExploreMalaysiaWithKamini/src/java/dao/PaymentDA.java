/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Payment;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

public class PaymentDA {

    public String insertPayment(Payment p) throws SQLException {
        if (p.getPaymentId() == null || p.getPaymentId().isEmpty()) {
            p.setPaymentId("PAY" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        }
        String sql = "INSERT INTO PAYMENT (PAYMENT_ID, BOOKING_ID, ADMIN_ID, AMOUNT, AMOUNT_RECEIVED, STATUS, VERIFIED_DATE, REJECTION_REASON) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, p.getPaymentId());
            ps.setString(2, p.getBookingId());
            ps.setString(3, p.getAdminId());
            ps.setBigDecimal(4, p.getAmount());
            ps.setBigDecimal(5, p.getAmountReceived());
            ps.setString(6, p.getStatus());
            ps.setDate(7, p.getVerifiedDate() != null ? java.sql.Date.valueOf(p.getVerifiedDate()) : null);
            ps.setString(8, p.getRejectionReason());
            ps.executeUpdate();
            return p.getPaymentId();
        }
    }

    public List<Payment> findAll() throws SQLException {
        String sql = "SELECT * FROM PAYMENT ORDER BY PAYMENT_ID DESC";
        List<Payment> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    /** Returns null if not found. */
    public Payment findById(String paymentId) throws SQLException {
        String sql = "SELECT * FROM PAYMENT WHERE PAYMENT_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, paymentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    /** All payments made for one booking. */
    public List<Payment> findByBooking(String bookingId) throws SQLException {
        String sql = "SELECT * FROM PAYMENT WHERE BOOKING_ID = ?";
        List<Payment> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    /** The approved payment for a booking, or null if it was never paid. */
    public Payment findApprovedByBooking(String bookingId) throws SQLException {
        for (Payment p : findByBooking(bookingId)) {
            if ("APPROVED".equalsIgnoreCase(p.getStatus())) {
                return p;
            }
        }
        return null;
    }

    public boolean verifyPayment(String paymentId, String adminId, String status, String reason) throws SQLException {
        String sql = "UPDATE PAYMENT SET STATUS=?, ADMIN_ID=?, VERIFIED_DATE=?, REJECTION_REASON=? WHERE PAYMENT_ID=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, adminId);
            ps.setDate(3, java.sql.Date.valueOf(LocalDate.now()));
            ps.setString(4, reason);
            ps.setString(5, paymentId);
            return ps.executeUpdate() > 0;
        }
    }

    private Payment mapRow(ResultSet rs) throws SQLException {
        Payment p = new Payment();
        p.setPaymentId(rs.getString("PAYMENT_ID"));
        p.setBookingId(rs.getString("BOOKING_ID"));
        p.setAdminId(rs.getString("ADMIN_ID"));
        p.setAmount(rs.getBigDecimal("AMOUNT"));
        p.setAmountReceived(rs.getBigDecimal("AMOUNT_RECEIVED"));
        p.setStatus(rs.getString("STATUS"));
        p.setRejectionReason(rs.getString("REJECTION_REASON"));
        java.sql.Date vd = rs.getDate("VERIFIED_DATE");
        if (vd != null) p.setVerifiedDate(vd.toLocalDate());
        return p;
    }
}
