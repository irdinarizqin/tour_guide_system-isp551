/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Reschedule;
import java.sql.*;
import java.time.LocalDate;
import java.util.UUID;

public class RescheduleDA {

    public String insertReschedule(Reschedule r) throws SQLException {
        if (r.getRescheduleId() == null || r.getRescheduleId().isEmpty()) {
            r.setRescheduleId("RSC" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        }
        if (r.getCreatedDate() == null) r.setCreatedDate(LocalDate.now());
        String sql = "INSERT INTO RESCHEDULE (RESCHEDULE_ID, BOOKING_ID, NEW_SCHEDULE_ID, ADMIN_ID, START_DATE, END_DATE, CREATED_DATE) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, r.getRescheduleId());
            ps.setString(2, r.getBookingId());
            ps.setString(3, r.getNewScheduleId());
            ps.setString(4, r.getAdminId());
            ps.setDate(5, Date.valueOf(r.getStartDate()));
            ps.setDate(6, Date.valueOf(r.getEndDate()));
            ps.setDate(7, Date.valueOf(r.getCreatedDate()));
            ps.executeUpdate();
            return r.getRescheduleId();
        }
    }
}
