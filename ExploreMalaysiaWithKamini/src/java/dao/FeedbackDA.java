/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Feedback;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

public class FeedbackDA {

    private static final String DETAIL_SQL =
            "SELECT f.*, p.TOUR_NAME FROM FEEDBACK f LEFT JOIN TOUR_PACKAGE p ON f.PACKAGE_ID = p.PACKAGE_ID ";

    public String insertFeedback(Feedback f) throws SQLException {
        if (f.getFeedbackId() == null || f.getFeedbackId().isEmpty()) {
            f.setFeedbackId("FBK" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        }
        if (f.getSubmittedDate() == null) f.setSubmittedDate(LocalDate.now());
        String sql = "INSERT INTO FEEDBACK (FEEDBACK_ID, BOOKING_ID, CUSTOMER_ID, PACKAGE_ID, RATING, COMMENTS, SUBMITTED_DATE) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, f.getFeedbackId());
            ps.setString(2, f.getBookingId());
            ps.setString(3, f.getCustomerId());
            ps.setString(4, f.getPackageId());
            ps.setInt(5, f.getRating());
            ps.setString(6, f.getComments());
            ps.setDate(7, java.sql.Date.valueOf(f.getSubmittedDate()));
            ps.executeUpdate();
            return f.getFeedbackId();
        }
    }

    public List<Feedback> findAllWithDetails() throws SQLException {
        String sql = DETAIL_SQL + "ORDER BY f.SUBMITTED_DATE DESC";
        List<Feedback> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    /** ReviewListForm: one customer's own reviews. */
    public List<Feedback> findByCustomer(String customerId) throws SQLException {
        String sql = DETAIL_SQL + "WHERE f.CUSTOMER_ID = ? ORDER BY f.SUBMITTED_DATE DESC";
        List<Feedback> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, customerId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    /** CheckReviewEligibility: a booking can only be reviewed once. */
    public boolean hasFeedback(String bookingId) throws SQLException {
        String sql = "SELECT 1 FROM FEEDBACK WHERE BOOKING_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    private Feedback mapRow(ResultSet rs) throws SQLException {
        Feedback f = new Feedback();
        f.setFeedbackId(rs.getString("FEEDBACK_ID"));
        f.setBookingId(rs.getString("BOOKING_ID"));
        f.setCustomerId(rs.getString("CUSTOMER_ID"));
        f.setPackageId(rs.getString("PACKAGE_ID"));
        f.setPackageName(rs.getString("TOUR_NAME") != null ? rs.getString("TOUR_NAME") : rs.getString("PACKAGE_ID"));
        f.setRating(rs.getInt("RATING"));
        f.setComments(rs.getString("COMMENTS"));
        java.sql.Date d = rs.getDate("SUBMITTED_DATE");
        if (d != null) f.setSubmittedDate(d.toLocalDate());
        return f;
    }
}
