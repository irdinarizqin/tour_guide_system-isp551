/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Random;
import java.util.Set;
import model.Booking;

public class BookingDA {

    private static final String DETAIL_SQL =
            "SELECT b.*, c.NAME AS CUST_NAME, p.TOUR_NAME, s.TOUR_DATE "
          + "FROM BOOKING b "
          + "JOIN CUSTOMER c ON b.CUSTOMER_ID = c.ACCOUNT_ID "
          + "JOIN SCHEDULE s ON b.SCHEDULE_ID = s.SCHEDULE_ID "
          + "JOIN TOUR_PACKAGE p ON s.PACKAGE_ID = p.PACKAGE_ID ";

    public String insertBooking(Booking b) throws SQLException {
        if (b.getBookingId() == null || b.getBookingId().isEmpty()) {
            b.setBookingId("BK" + String.format("%05d", new Random().nextInt(99999)));
        }
        if (b.getBookingDate() == null) {
            b.setBookingDate(LocalDate.now());
        }
        if (b.getPaymentDeadline() == null) {
            b.setPaymentDeadline(LocalDateTime.now().plusHours(24));
        }

        String sql = "INSERT INTO BOOKING (BOOKING_ID, CUSTOMER_ID, SCHEDULE_ID, STATUS, NUMBER_OF_PARTICIPANTS, "
                   + "PICKUP_DETAILS, HOTEL_NAME, SPECIAL_REQUESTS, TOTAL_PRICE, BOOKING_DATE, PAYMENT_DEADLINE) "
                   + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, b.getBookingId());
            ps.setString(2, b.getCustomerId());
            ps.setString(3, b.getScheduleId());
            ps.setString(4, b.getStatus());
            ps.setInt(5, b.getNumberOfParticipants());
            ps.setString(6, b.getPickupDetails());
            ps.setString(7, b.getHotelName());
            ps.setString(8, b.getSpecialRequests());
            ps.setBigDecimal(9, b.getTotalPrice());
            ps.setDate(10, java.sql.Date.valueOf(b.getBookingDate()));
            ps.setTimestamp(11, Timestamp.valueOf(b.getPaymentDeadline()));
            ps.executeUpdate();
            return b.getBookingId();
        }
    }

    /** All bookings (customerId = null) or one customer's bookings, newest first. */
    public List<Booking> findBookingsWithDetails(String customerId) throws SQLException {
        boolean filter = (customerId != null && !customerId.isEmpty());
        String sql = DETAIL_SQL + (filter ? "WHERE b.CUSTOMER_ID = ? " : "") + "ORDER BY b.BOOKING_DATE DESC";

        List<Booking> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            if (filter) {
                ps.setString(1, customerId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                Set<String> cols = getColumnNames(rs);
                while (rs.next()) {
                    list.add(mapRow(rs, cols));
                }
            }
        }
        return list;
    }

    /** One booking with customer name, package name and tour date. Returns null if not found. */
    public Booking findById(String bookingId) throws SQLException {
        String sql = DETAIL_SQL + "WHERE b.BOOKING_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, bookingId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) {
                    return null;
                }
                return mapRow(rs, getColumnNames(rs));
            }
        }
    }

    /** Bookings on one schedule that are not cancelled (used when a tour date is cancelled). */
    public List<Booking> findActiveBySchedule(String scheduleId) throws SQLException {
        String sql = DETAIL_SQL + "WHERE b.SCHEDULE_ID = ? AND UPPER(b.STATUS) IN ('PENDING', 'CONFIRMED')";
        List<Booking> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, scheduleId);
            try (ResultSet rs = ps.executeQuery()) {
                Set<String> cols = getColumnNames(rs);
                while (rs.next()) {
                    list.add(mapRow(rs, cols));
                }
            }
        }
        return list;
    }

    public boolean updateStatus(String bookingId, String status) throws SQLException {
        String sql = "UPDATE BOOKING SET STATUS = ? WHERE BOOKING_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, bookingId);
            return ps.executeUpdate() > 0;
        }
    }

    /** UpdateBookingForm: participants, hotel, pickup and requests, with the recalculated total. */
    public boolean updateDetails(String bookingId, int pax, String hotelName, String pickupDetails,
                                 String specialRequests, BigDecimal totalPrice) throws SQLException {
        String sql = "UPDATE BOOKING SET NUMBER_OF_PARTICIPANTS = ?, HOTEL_NAME = ?, PICKUP_DETAILS = ?, "
                   + "SPECIAL_REQUESTS = ?, TOTAL_PRICE = ? WHERE BOOKING_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, pax);
            ps.setString(2, hotelName);
            ps.setString(3, pickupDetails);
            ps.setString(4, specialRequests);
            ps.setBigDecimal(5, totalPrice);
            ps.setString(6, bookingId);
            return ps.executeUpdate() > 0;
        }
    }

    /** Moves a booking to another schedule (reschedule). */
    public boolean updateSchedule(String bookingId, String newScheduleId) throws SQLException {
        String sql = "UPDATE BOOKING SET SCHEDULE_ID = ? WHERE BOOKING_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, newScheduleId);
            ps.setString(2, bookingId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean cancelBooking(String bookingId, String by, String reason, String note) throws SQLException {
        String sql = "UPDATE BOOKING SET STATUS = 'CANCELLED', CANCELLED_BY = ?, CANCELLATION_REASON = ?, CANCELLATION_NOTE = ?, CANCELLED_DATE = CURRENT_DATE WHERE BOOKING_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, by);
            ps.setString(2, reason);
            ps.setString(3, note);
            ps.setString(4, bookingId);
            return ps.executeUpdate() > 0;
        }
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

    private Booking mapRow(ResultSet rs, Set<String> cols) throws SQLException {
        Booking b = new Booking();
        b.setBookingId(rs.getString("BOOKING_ID"));
        b.setCustomerId(rs.getString("CUSTOMER_ID"));
        b.setCustomerName(rs.getString("CUST_NAME"));
        b.setPackageName(rs.getString("TOUR_NAME"));
        java.sql.Date td = rs.getDate("TOUR_DATE");
        if (td != null) {
            b.setTourDate(td.toLocalDate());
        }
        b.setScheduleId(rs.getString("SCHEDULE_ID"));
        b.setStatus(rs.getString("STATUS"));
        b.setNumberOfParticipants(rs.getInt("NUMBER_OF_PARTICIPANTS"));
        b.setPickupDetails(rs.getString("PICKUP_DETAILS"));
        b.setHotelName(rs.getString("HOTEL_NAME"));
        b.setSpecialRequests(rs.getString("SPECIAL_REQUESTS"));
        b.setTotalPrice(rs.getBigDecimal("TOTAL_PRICE"));
        java.sql.Date bd = rs.getDate("BOOKING_DATE");
        if (bd != null) {
            b.setBookingDate(bd.toLocalDate());
        }
        if (cols.contains("CANCELLED_BY")) {
            b.setCancelledBy(rs.getString("CANCELLED_BY"));
        }
        return b;
    }
}
