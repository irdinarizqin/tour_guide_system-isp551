/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Schedule;
import java.sql.*;
import java.time.LocalDate;
import java.util.*;

public class ScheduleDA {

    private static final String DETAIL_SQL =
            "SELECT s.*, p.TOUR_NAME, "
          + "COALESCE((SELECT SUM(b.NUMBER_OF_PARTICIPANTS) FROM BOOKING b WHERE b.SCHEDULE_ID = s.SCHEDULE_ID AND UPPER(b.STATUS) <> 'CANCELLED'), 0) AS BOOKED_PAX "
          + "FROM SCHEDULE s JOIN TOUR_PACKAGE p ON s.PACKAGE_ID = p.PACKAGE_ID ";

    public boolean hasConflict(String packageId, LocalDate tourDate) throws SQLException {
        String sql = "SELECT 1 FROM SCHEDULE WHERE PACKAGE_ID = ? AND TOUR_DATE = ? AND UPPER(STATUS) = 'ACTIVE'";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, packageId);
            ps.setDate(2, java.sql.Date.valueOf(tourDate));
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

 
    public boolean isDateTaken(LocalDate tourDate, String excludeScheduleId) throws SQLException {
        String sql = "SELECT 1 FROM SCHEDULE WHERE TOUR_DATE = ? AND UPPER(STATUS) = 'ACTIVE'"
                   + (excludeScheduleId != null ? " AND SCHEDULE_ID <> ?" : "");
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setDate(1, java.sql.Date.valueOf(tourDate));
            if (excludeScheduleId != null) {
                ps.setString(2, excludeScheduleId);
            }
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public String insertSchedule(Schedule s) throws SQLException {
        if (s.getScheduleId() == null || s.getScheduleId().isEmpty()) {
            s.setScheduleId("SCH" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        }
        String sql = "INSERT INTO SCHEDULE (SCHEDULE_ID, PACKAGE_ID, ADMIN_ID, TOUR_DATE, START_TIME, CAPACITY, TYPE, STATUS) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, s.getScheduleId());
            ps.setString(2, s.getPackageId());
            ps.setString(3, s.getAdminId());
            ps.setDate(4, java.sql.Date.valueOf(s.getTourDate()));
            ps.setString(5, s.getStartTime() != null ? s.getStartTime() : "08:00 AM");
            ps.setInt(6, s.getCapacity() > 0 ? s.getCapacity() : 12);
            ps.setString(7, s.getType() != null ? s.getType() : "GROUP");
            ps.setString(8, s.getStatus() != null ? s.getStatus() : "ACTIVE");
            ps.executeUpdate();
            return s.getScheduleId();
        }
    }

    public List<Schedule> findSchedulesWithDetails() throws SQLException {
        String sql = DETAIL_SQL + "ORDER BY s.TOUR_DATE ASC";
        List<Schedule> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        }
        return list;
    }

    /** One schedule with its package name and booked pax. Returns null if not found. */
    public Schedule findById(String scheduleId) throws SQLException {
        String sql = DETAIL_SQL + "WHERE s.SCHEDULE_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, scheduleId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    /** CheckScheduleAvailable: active, today or later, and not full. */
    public List<Schedule> findAvailableSchedules() throws SQLException {
        List<Schedule> available = new ArrayList<>();
        for (Schedule s : findSchedulesWithDetails()) {
            if (isAvailable(s, 1)) {
                available.add(s);
            }
        }
        return available;
    }

    /** True if the schedule is active, not in the past, and has room for the given number of people. */
    public static boolean isAvailable(Schedule s, int pax) {
        if (s == null || s.getTourDate() == null) {
            return false;
        }
        boolean active = "ACTIVE".equalsIgnoreCase(s.getStatus());
        boolean notPast = !s.getTourDate().isBefore(LocalDate.now());
        boolean hasRoom = s.getBookedCount() + pax <= s.getCapacity();
        return active && notPast && hasRoom;
    }

    public boolean updateScheduleDate(String scheduleId, LocalDate newDate) throws SQLException {
        String sql = "UPDATE SCHEDULE SET TOUR_DATE = ? WHERE SCHEDULE_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setDate(1, java.sql.Date.valueOf(newDate));
            ps.setString(2, scheduleId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean cancelSchedule(String scheduleId, String reason, String note) throws SQLException {
        String sql = "UPDATE SCHEDULE SET STATUS = 'CANCELLED', CANCELLED_DATE = CURRENT_DATE, CANCELLATION_REASON = ?, CANCELLATION_NOTE = ? WHERE SCHEDULE_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, reason);
            ps.setString(2, note);
            ps.setString(3, scheduleId);
            return ps.executeUpdate() > 0;
        }
    }

    private Schedule mapRow(ResultSet rs) throws SQLException {
        Schedule s = new Schedule();
        s.setScheduleId(rs.getString("SCHEDULE_ID"));
        s.setPackageId(rs.getString("PACKAGE_ID"));
        s.setPackageName(rs.getString("TOUR_NAME"));
        s.setAdminId(rs.getString("ADMIN_ID"));
        java.sql.Date td = rs.getDate("TOUR_DATE");
        if (td != null) s.setTourDate(td.toLocalDate());
        s.setStartTime(rs.getString("START_TIME"));
        s.setCapacity(rs.getInt("CAPACITY"));
        s.setBookedCount(rs.getInt("BOOKED_PAX"));
        s.setType(rs.getString("TYPE"));
        s.setStatus(rs.getString("STATUS"));
        return s;
    }
}