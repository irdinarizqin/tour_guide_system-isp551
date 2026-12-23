/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Receipt;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

public class ReceiptDA {

    public String insertReceipt(Receipt r) throws SQLException {
        if (r.getReceiptId() == null || r.getReceiptId().isEmpty()) {
            r.setReceiptId("RCP" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        }
        if (r.getUploadedDate() == null) r.setUploadedDate(LocalDate.now());
        String sql = "INSERT INTO RECEIPT (RECEIPT_ID, PAYMENT_ID, FILE_PATH, UPLOADED_DATE) VALUES (?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, r.getReceiptId());
            ps.setString(2, r.getPaymentId());
            ps.setString(3, r.getFilePath());
            ps.setDate(4, java.sql.Date.valueOf(r.getUploadedDate()));
            ps.executeUpdate();
            return r.getReceiptId();
        }
    }

    /** Receipts keyed by payment ID, so the payments page can show each uploaded file. */
    public Map<String, Receipt> findAllByPayment() throws SQLException {
        String sql = "SELECT * FROM RECEIPT";
        Map<String, Receipt> map = new HashMap<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Receipt r = new Receipt();
                r.setReceiptId(rs.getString("RECEIPT_ID"));
                r.setPaymentId(rs.getString("PAYMENT_ID"));
                r.setFilePath(rs.getString("FILE_PATH"));
                java.sql.Date d = rs.getDate("UPLOADED_DATE");
                if (d != null) r.setUploadedDate(d.toLocalDate());
                map.put(r.getPaymentId(), r);
            }
        }
        return map;
    }
}
