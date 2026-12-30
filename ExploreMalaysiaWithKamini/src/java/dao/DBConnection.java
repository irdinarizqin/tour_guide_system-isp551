/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    
    private static final String HOST     = "ep-withered-snow-bi5gd7bv-pooler.c-5.ap-southeast-1.aws.neon.tech";
    private static final String DATABASE = "neondb";
    private static final String USER     = "neondb_owner";
    private static final String PASSWORD = "npg_IpqfRNo7tJ9y";
    private static final String URL = "jdbc:postgresql://" + HOST + "/" + DATABASE + "?sslmode=require";

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("PostgreSQL driver missing. Add postgresql-42.7.x.jar to Libraries.", e);
        }
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
} 