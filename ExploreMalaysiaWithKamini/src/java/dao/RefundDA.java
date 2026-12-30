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

    /** Refund statuses used by the system. */
    public static final String NEED_BANK = "NEED BANK";   // created by admin cancellation, customer must add bank details
    public static final String PENDING = "PENDING";       // bank details received, waiting for Kamini to transfer
    public static final String APPROVED = "APPROVED";     // transferred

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
            ps.setString(9, r.getBankName() == null ? "" : r.getBankName());   // column is NOT NULL
            ps.setString(10, r.getAccountHolder() == null ? "" : r.getAccountHolder());
            ps.setString(11, r.getAccountNumber() == null ? "" : r.getAccountNumber());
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
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    /** Returns null if not found. */
    public Refund findById(String refundId) throws SQLException {
        String sql = "SELECT * FROM REFUND WHERE REFUND_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, refundId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    /** Refunds for one customer's bookings, keyed by booking ID. */
    public Map<String, Refund> findByCustomer(String customerId) throws SQLException {
        String sql = "SELECT r.* FROM REFUND r JOIN BOOKING b ON r.BOOKING_ID = b.BOOKING_ID WHERE b.CUSTOMER_ID = ?";
        Map<String, Refund> map = new HashMap<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Refund r = mapRow(rs);
                    map.put(r.getBookingId(), r);
                }
            }
        }
        return map;
    }

    public boolean existsForBooking(String bookingId) throws SQLException {
        String sql = "SELECT 1 FROM REFUND WHERE BOOKING_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** UpdateBankDetails: saves the customer's bank details and marks the refund ready to transfer. */
    public boolean updateBankDetails(String refundId, String bankName, String accountHolder, String accountNumber) throws SQLException {
        String sql = "UPDATE REFUND SET BANK_NAME=?, ACCOUNT_HOLDER=?, ACCOUNT_NUMBER=?, STATUS='" + PENDING + "' WHERE REFUND_ID=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, bankName);
            ps.setString(2, accountHolder);
            ps.setString(3, accountNumber);
            ps.setString(4, refundId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean completeRefund(String refundId, String transferRef, LocalDate transferDate, String adminId, String proofPath) throws SQLException {
        String sql = "UPDATE REFUND SET STATUS='" + APPROVED + "', TRANSFER_REFERENCE=?, TRANSFERRED_DATE=?, ADMIN_ID=?, PROOF_PATH=? WHERE REFUND_ID=?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, transferRef);
            ps.setDate(2, java.sql.Date.valueOf(transferDate));
            ps.setString(3, adminId);
            ps.setString(4, proofPath);
            ps.setString(5, refundId);
            return ps.executeUpdate() > 0;
        }
    }

    private Refund mapRow(ResultSet rs) throws SQLException {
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
        java.sql.Date rd = rs.getDate("REQUESTED_DATE");
        if (rd != null) r.setRequestedDate(rd.toLocalDate());
        java.sql.Date due = rs.getDate("DUE_DATE");
        if (due != null) r.setDueDate(due.toLocalDate());
        r.setProofPath(rs.getString("PROOF_PATH"));
        Set<String> cols = getColumnNames(rs);
        if (cols.contains("TRANSFER_REFERENCE")) {
            try {
                r.setTransferReference(rs.getString("TRANSFER_REFERENCE"));
            } catch (Exception ignored) {
                // Keep compatibility if model.Refund doesn't have setTransferReference yet
            }
        }
        if (cols.contains("TRANSFERRED_DATE")) {
            java.sql.Date td = rs.getDate("TRANSFERRED_DATE");
            if (td != null) {
                try {
                    r.setTransferredDate(td.toLocalDate());
                } catch (Exception ignored) {
                    // Keep compatibility if model.Refund doesn't have setTransferredDate yet
                }
            }
        }
        return r;
    }

    private Set<String> getColumnNames(ResultSet rs) throws SQLException {
        ResultSetMetaData meta = rs.getMetaData();
        Set<String> cols = new HashSet<>();
        int count = meta.getColumnCount();
        for (int i = 1; i <= count; i++) {
            cols.add(meta.getColumnLabel(i).toUpperCase());
        }
        return cols;
    }
}