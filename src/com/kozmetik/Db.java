package com.kozmetik;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class Db {
    private static final String DB_URL =
            "jdbc:mysql://localhost:3306/kozmetik_db?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Europe/Istanbul&allowPublicKeyRetrieval=true&useSSL=false";
    private static final String DB_USER = "root";
    private static final String DB_PASS = "122612"; 
    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("MySQL JDBC surucusu bulunamadi! lib/ klasorunu kontrol edin.", e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(DB_URL, DB_USER, DB_PASS);
    }

    public static void ensureAdminsExist() {
        String checkSql = "SELECT COUNT(*) FROM yoneticiler";
        String insertSql = "INSERT IGNORE INTO yoneticiler (ad_soyad, kullanici_kodu, sifre_hash) VALUES (?, ?, ?)";
        try (Connection conn = getConnection();
             PreparedStatement checkPs = conn.prepareStatement(checkSql);
             ResultSet rs = checkPs.executeQuery()) {
            if (rs.next() && rs.getInt(1) == 0) {
                try (PreparedStatement ps = conn.prepareStatement(insertSql)) {
                    ps.setString(1, "Sıla Kılıçaslan (Yönetici 1)");
                    ps.setString(2, "yonetici1");
                    ps.setString(3, SecurityUtil.sha256("123456"));
                    ps.executeUpdate();

                    ps.setString(1, "Zeynep Alişan (Yönetici 2)");
                    ps.setString(2, "yonetici2");
                    ps.setString(3, SecurityUtil.sha256("654321"));
                    ps.executeUpdate();
                }
            }
        } catch (Exception e) {
            System.err.println("Yonetici baslatma hatasi: " + e.getMessage());
        }
    }
}