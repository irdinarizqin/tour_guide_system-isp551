/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.TourPackage;
import java.sql.*;
import java.util.*;

public class TourPackageDA {

    private static final String SELECT_SQL =
            "SELECT PACKAGE_ID, TOUR_NAME, DESTINATION, DESCRIPTION, PRICE, DURATION, CATEGORY, ITINERARY, STATUS, IMAGE_URL "
          + "FROM TOUR_PACKAGE WHERE DELETED_AT IS NULL ";

    public String insertPackage(TourPackage pkg) throws SQLException {
        if (pkg.getPackageId() == null || pkg.getPackageId().isEmpty()) {
            pkg.setPackageId("PKG" + UUID.randomUUID().toString().substring(0, 6).toUpperCase());
        }
        String sql = "INSERT INTO TOUR_PACKAGE (PACKAGE_ID, TOUR_NAME, DESTINATION, DESCRIPTION, PRICE, "
                   + "DURATION, CATEGORY, ITINERARY, STATUS, IMAGE_URL) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, pkg.getPackageId());
            ps.setString(2, pkg.getTourName());
            ps.setString(3, pkg.getDestination());
            ps.setString(4, pkg.getDescription());
            ps.setBigDecimal(5, pkg.getPrice());
            ps.setString(6, pkg.getDuration());
            ps.setString(7, pkg.getCategory());
            ps.setString(8, pkg.getItinerary());
            ps.setString(9, pkg.getStatus());
            ps.setString(10, pkg.getImageURL());
            ps.executeUpdate();
            return pkg.getPackageId();
        }
    }

    public List<TourPackage> findPackages(String search, String category, String sort, boolean activeOnly) throws SQLException {
        StringBuilder sql = new StringBuilder(SELECT_SQL);
        List<Object> params = new ArrayList<>();
        if (activeOnly) {
            sql.append("AND UPPER(STATUS) = 'ACTIVE' ");
        }
        if (search != null && !search.trim().isEmpty()) {
            sql.append("AND (LOWER(TOUR_NAME) LIKE ? OR LOWER(DESTINATION) LIKE ? OR LOWER(DESCRIPTION) LIKE ?) ");
            String p = "%" + search.trim().toLowerCase() + "%";
            params.add(p);
            params.add(p);
            params.add(p);
        }
        if (category != null && !category.isEmpty() && !"ALL".equalsIgnoreCase(category)) {
            sql.append("AND LOWER(CATEGORY) = LOWER(?) ");
            params.add(category.trim());
        }
        if ("PRICE_ASC".equalsIgnoreCase(sort)) {
            sql.append("ORDER BY PRICE ASC");
        } else if ("PRICE_DESC".equalsIgnoreCase(sort)) {
            sql.append("ORDER BY PRICE DESC");
        } else {
            sql.append("ORDER BY CREATED_AT DESC");
        }

        List<TourPackage> list = new ArrayList<>();
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        }
        return list;
    }

    /** Returns null if not found or deleted. */
    public TourPackage findById(String packageId) throws SQLException {
        String sql = SELECT_SQL + "AND PACKAGE_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, packageId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapRow(rs) : null;
            }
        }
    }

    public boolean updatePackage(TourPackage pkg) throws SQLException {
        String sql = "UPDATE TOUR_PACKAGE SET TOUR_NAME=?, DESTINATION=?, DESCRIPTION=?, PRICE=?, "
                   + "DURATION=?, CATEGORY=?, ITINERARY=?, STATUS=? WHERE PACKAGE_ID=? AND DELETED_AT IS NULL";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, pkg.getTourName());
            ps.setString(2, pkg.getDestination());
            ps.setString(3, pkg.getDescription());
            ps.setBigDecimal(4, pkg.getPrice());
            ps.setString(5, pkg.getDuration());
            ps.setString(6, pkg.getCategory());
            ps.setString(7, pkg.getItinerary());
            ps.setString(8, pkg.getStatus());
            ps.setString(9, pkg.getPackageId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean hasSchedules(String packageId) throws SQLException {
        String sql = "SELECT 1 FROM SCHEDULE WHERE PACKAGE_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, packageId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    public boolean softDelete(String packageId) throws SQLException {
        String sql = "UPDATE TOUR_PACKAGE SET DELETED_AT = CURRENT_TIMESTAMP, STATUS = 'INACTIVE' WHERE PACKAGE_ID = ?";
        try (Connection c = DBConnection.getConnection();
             PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, packageId);
            return ps.executeUpdate() > 0;
        }
    }

    private TourPackage mapRow(ResultSet rs) throws SQLException {
        TourPackage p = new TourPackage();
        p.setPackageId(rs.getString("PACKAGE_ID"));
        p.setTourName(rs.getString("TOUR_NAME"));
        p.setDestination(rs.getString("DESTINATION"));
        p.setDescription(rs.getString("DESCRIPTION"));
        p.setPrice(rs.getBigDecimal("PRICE"));
        p.setDuration(rs.getString("DURATION"));
        p.setCategory(rs.getString("CATEGORY"));
        p.setItinerary(rs.getString("ITINERARY"));
        p.setStatus(rs.getString("STATUS"));
        p.setImageURL(rs.getString("IMAGE_URL"));
        return p;
    }
}
