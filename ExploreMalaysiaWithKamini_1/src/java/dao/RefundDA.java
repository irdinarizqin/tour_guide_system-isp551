/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Refund;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

public class RefundDA {

    public String insertRefund(Refund r) throws SQLException {
        if (r.getRefundId() == null || r.getRefundId().isEmpty()) {
            r.setRefundId("RFD" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        }
        if (r.getRequestedDate() == null) r.setRequestedDate(LocalDate.now());
        if (r.getDueDate() == null) r.setDueDate(LocalDate.now().plusDays(7));
        String sql = "INSERT INTO REFUND (REFUND_ID, BOOKING_ID, PAYMENT_ID, ADMIN_ID, AMOUNT, PERCENTAGE, "
                   + "REASON, STATUS, BANK_NAME, ACCOUNT_HOLDER, ACCOUNT_NUMBER, REQUESTED_DATE, DUE_DATE) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, r.getRefundId());
            ps.setString(2, r.getBookingId());
            ps.setString(3, r.getPaymentId());
            ps.setString(4, r.getAdminId());
            ps.setBigDecimal(5, r.getAmount());
            ps.setInt(6, r.getPercentage());
            ps.setString(7, r.getReason());
            ps.setString(8, r.getStatus());
            ps.setString(9, r.getBankName());
            ps.setString(10, r.getAccountHolder());
            ps.setString(11, r.getAccountNumber());
            ps.setDate(12, java.sql.Date.valueOf(r.getRequestedDate()));
            ps.setDate(13, java.sql.Date.valueOf(r.getDueDate()));
            ps.executeUpdate();
            return r.getRefundId();
        }
    }

    public List<Refund> findAll() throws SQLException {
        String sql = "SELECT * FROM REFUND ORDER BY REQUESTED_DATE DESC";
        List<Refund> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Refund r = new Refund();
                r.setRefundId(rs.getString("REFUND_ID"));
                r.setBookingId(rs.getString("BOOKING_ID"));
                r.setPaymentId(rs.getString("PAYMENT_ID"));
                r.setAmount(rs.getBigDecimal("AMOUNT"));
                r.setPercentage(rs.getInt("PERCENTAGE"));
                r.setReason(rs.getString("REASON"));
                r.setStatus(rs.getString("STATUS"));
                r.setBankName(rs.getString("BANK_NAME"));
                r.setAccountHolder(rs.getString("ACCOUNT_HOLDER"));
                r.setAccountNumber(rs.getString("ACCOUNT_NUMBER"));
                list.add(r);
            }
        }
        return list;
    }

    public boolean completeRefund(String refundId, String transferRef) throws SQLException {
        String sql = "UPDATE REFUND SET STATUS='APPROVED', TRANSFER_REFERENCE=?, TRANSFERRED_DATE=CURRENT_DATE WHERE REFUND_ID=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, transferRef);
            ps.setString(2, refundId);
            return ps.executeUpdate() > 0;
        }
    }
}

