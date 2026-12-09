/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package model;

import java.time.LocalDate;

public class Reschedule {
    private String rescheduleId;
    private String bookingId;
    private String newScheduleId;
    private String adminId;
    private LocalDate startDate;
    private LocalDate endDate;
    private LocalDate createdDate;

    public Reschedule() {}

    public String getRescheduleId() { return rescheduleId; }
    public void setRescheduleId(String rescheduleId) { this.rescheduleId = rescheduleId; }
    
    public String getBookingId() { return bookingId; }
    public void setBookingId(String bookingId) { this.bookingId = bookingId; }
    
    public String getNewScheduleId() { return newScheduleId; }
    public void setNewScheduleId(String newScheduleId) { this.newScheduleId = newScheduleId; }
    
    public String getAdminId() { return adminId; }
    public void setAdminId(String adminId) { this.adminId = adminId; }
    
    public LocalDate getStartDate() { return startDate; }
    public void setStartDate(LocalDate startDate) { this.startDate = startDate; }
    
    public LocalDate getEndDate() { return endDate; }
    public void setEndDate(LocalDate endDate) { this.endDate = endDate; }
    
    public LocalDate getCreatedDate() { return createdDate; }
    public void setCreatedDate(LocalDate createdDate) { this.createdDate = createdDate; }
}
