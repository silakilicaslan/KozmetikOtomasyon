package com.kozmetik;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpHandler;

import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.sql.*;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.Duration;

public class ApiHandler implements HttpHandler {

    private static final Map<Integer, String> verificationCodes = new ConcurrentHashMap<>();
    private static final SecureRandom random = new SecureRandom();

    @Override
    public void handle(HttpExchange exchange) throws IOException {
        String method = exchange.getRequestMethod();
        String path = exchange.getRequestURI().getPath();
        Map<String, String> query = parseQuery(exchange.getRequestURI().getRawQuery());

        String response;
        int status = 200;

        try {
            if ("OPTIONS".equalsIgnoreCase(method)) {
                sendResponse(exchange, 204, "");
                return;
            }
            if ("/api/admin/urun/gorsel-yukle".equals(path) && "POST".equalsIgnoreCase(method)) {
                response = adminUploadProductImage(exchange, query);
                sendResponse(exchange, 200, response);
                return;
            }
            if ("/api/admin/urun/gorsel-url".equals(path) && "POST".equalsIgnoreCase(method)) {
                String urlBody = readBody(exchange).trim();
                response = adminSaveProductImageFromUrl(parseInt(query.get("urunId"), 0), urlBody);
                sendResponse(exchange, 200, response);
                return;
            }


            String body = readBody(exchange);
            Map<String, String> data = JsonUtil.parseObject(body);

            switch (path) {
                case "/api/login/musteri":
                    response = loginMusteri(data);
                    break;
                case "/api/register/musteri":
                    response = registerMusteri(data);
                    break;
                case "/api/login/yonetici":
                    response = loginYonetici(data);
                    break;
                case "/api/home":
                    response = getHome(parseInt(query.get("musteriId"), 0));
                    break;
                case "/api/meta":
                    response = getMeta();
                    break;
                case "/api/urunler":
                    response = getProducts(
                            parseInt(query.get("musteriId"), 0),
                            parseInt(query.get("kategoriId"), 0),
                            parseInt(query.get("markaId"), 0),
                            query.getOrDefault("q", "")
                    );
                    break;
                case "/api/favori/toggle":
                    response = toggleFavori(data);
                    break;
                case "/api/sepet":
                    response = getSepet(parseInt(query.get("musteriId"), 0));
                    break;
                case "/api/sepet/ekle":
                    response = addSepet(data);
                    break;
                case "/api/sepet/guncelle":
                    response = updateSepet(data);
                    break;
                case "/api/sepet/sil":
                    response = deleteSepet(data);
                    break;
                case "/api/sepet/temizle":
                    response = clearSepet(data);
                    break;
                case "/api/kupon/kontrol":
                    response = checkKupon(data);
                    break;
                case "/api/odeme/kod-gonder":
                    response = sendPaymentCode(data);
                    break;
                case "/api/siparis/olustur":
                    response = createOrder(data);
                    break;
                case "/api/profil":
                    response = getProfil(parseInt(query.get("musteriId"), 0));
                    break;
                case "/api/profil/guncelle":
                    response = updateProfil(data);
                    break;
                case "/api/siparis/iptal":
                    response = cancelOrderByCustomer(data);
                    break;

                // YÖNETİCİ ENDPOINT'LERİ
                case "/api/admin/ozet":
                    response = getAdminSummary();
                    break;
                case "/api/admin/urunler":
                    response = getProducts(0, 0, 0, "");
                    break;
                case "/api/admin/urun/ekle":
                    response = adminAddProduct(data);
                    break;
                case "/api/admin/urun/fiyat":
                    response = adminUpdatePrice(data);
                    break;
                case "/api/admin/urun/sil":
                    response = adminDeleteProduct(data);
                    break;
                case "/api/admin/ton/ekle":
                    response = adminAddTone(data);
                    break;
                case "/api/admin/ton/stok":
                    response = adminUpdateStock(data);
                    break;
                case "/api/admin/siparisler":
                    response = getAdminOrders();
                    break;
                case "/api/admin/siparis/durum":
                    response = adminUpdateOrderStatus(data);
                    break;
                case "/api/admin/kuponlar":
                    response = getAdminCoupons();
                    break;
                case "/api/admin/kupon/ekle":
                    response = adminAddCoupon(data);
                    break;
                case "/api/admin/kupon/durum":
                    response = adminToggleCoupon(data);
                    break;
                case "/api/admin/kupon/sil":
                    response = adminDeleteCoupon(data);
                    break;
                    case "/api/admin/musteriler":
                    response = getAdminCustomers();
                    break;
                case "/api/admin/musteri/sifre-sifirla":
                    response = adminResetCustomerPassword(data);
                    break;
                default:
                    status = 404;
                    response = JsonUtil.error("Bilinmeyen API yolu: " + path);
            }
        } catch (Exception e) {
            e.printStackTrace();
            status = 500;
            response = JsonUtil.error("Sunucu hatası: " + e.getMessage());
        }

        sendResponse(exchange, status, response);
    }

    // ------------------- MÜŞTERİ GİRİŞ / KAYIT -------------------

    private String loginMusteri(Map<String, String> data) throws SQLException {
        String kimlik = data.getOrDefault("kimlik", "").trim();
        String sifre = data.getOrDefault("sifre", "");
        if (kimlik.isEmpty() || sifre.isEmpty()) {
            return JsonUtil.error("Telefon/E-posta ve şifre zorunludur.");
        }
        String hash = SecurityUtil.sha256(sifre);
        String sql = "SELECT id, ad, soyad, telefon, email, adres, kart_sahibi, kart_numarasi, kart_skt FROM musteriler WHERE (email = ? OR telefon = ?) AND sifre_hash = ?";
        try (Connection conn = Db.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, kimlik);
            ps.setString(2, kimlik);
            ps.setString(3, hash);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String json = "{" +
                            "\"id\":" + rs.getInt("id") + "," +
                            "\"ad\":" + JsonUtil.str(rs.getString("ad")) + "," +
                            "\"soyad\":" + JsonUtil.str(rs.getString("soyad")) + "," +
                            "\"telefon\":" + JsonUtil.str(rs.getString("telefon")) + "," +
                            "\"email\":" + JsonUtil.str(rs.getString("email")) + "," +
                            "\"adres\":" + JsonUtil.str(rs.getString("adres")) + "," +
                            "\"kartSahibi\":" + JsonUtil.str(rs.getString("kart_sahibi")) + "," +
                            "\"kartMaskeli\":" + JsonUtil.str(maskCard(rs.getString("kart_numarasi"))) + "," +
                            "\"kartSkt\":" + JsonUtil.str(rs.getString("kart_skt")) +
                            "}";
                    return JsonUtil.ok(json);
                }
            }
        }
        return JsonUtil.error("Bilgileriniz hatalı. Lütfen kontrol edin.");
    }

    private String registerMusteri(Map<String, String> data) throws SQLException {
        String ad = data.getOrDefault("ad", "").trim();
        String soyad = data.getOrDefault("soyad", "").trim();
        String telefon = data.getOrDefault("telefon", "").trim();
        String email = data.getOrDefault("email", "").trim();
        String adres = data.getOrDefault("adres", "").trim();
        String kartSahibi = data.getOrDefault("kartSahibi", "").trim();
        String kartNo = data.getOrDefault("kartNo", "").replaceAll("[^0-9]", "");
        String kartSkt = data.getOrDefault("kartSkt", "").trim();
        String kartCvv = data.getOrDefault("kartCvv", "").replaceAll("[^0-9]", "");
        String sifre = data.getOrDefault("sifre", "");

        if (ad.isEmpty() || soyad.isEmpty() || telefon.isEmpty() || email.isEmpty() || adres.isEmpty() || sifre.isEmpty()) {
            return JsonUtil.error("Lütfen tüm kişisel bilgileri eksiksiz doldurun.");
        }
        if (kartSahibi.isEmpty() || kartNo.length() != 16 || kartSkt.isEmpty() || kartCvv.length() < 3) {
            return JsonUtil.error("Lütfen 16 haneli kart numarası ve tüm kart bilgilerini doğru giriniz.");
        }

        String hash = SecurityUtil.sha256(sifre);
        String sql = "INSERT INTO musteriler (ad, soyad, telefon, email, adres, kart_sahibi, kart_numarasi, kart_skt, kart_cvv, sifre_hash) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, ad);
            ps.setString(2, soyad);
            ps.setString(3, telefon);
            ps.setString(4, email);
            ps.setString(5, adres);
            ps.setString(6, kartSahibi);
            ps.setString(7, kartNo);
            ps.setString(8, kartSkt);
            ps.setString(9, kartCvv);
            ps.setString(10, hash);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                int id = keys.next() ? keys.getInt(1) : 0;
                String json = "{" +
                        "\"id\":" + id + "," +
                        "\"ad\":" + JsonUtil.str(ad) + "," +
                        "\"soyad\":" + JsonUtil.str(soyad) + "," +
                        "\"telefon\":" + JsonUtil.str(telefon) + "," +
                        "\"email\":" + JsonUtil.str(email) + "," +
                        "\"adres\":" + JsonUtil.str(adres) + "," +
                        "\"kartSahibi\":" + JsonUtil.str(kartSahibi) + "," +
                        "\"kartMaskeli\":" + JsonUtil.str(maskCard(kartNo)) + "," +
                        "\"kartSkt\":" + JsonUtil.str(kartSkt) +
                        "}";
                return JsonUtil.ok(json);
            }
        } catch (SQLIntegrityConstraintViolationException ex) {
            return JsonUtil.error("Bu telefon numarası veya e-posta zaten kayıtlı.");
        }
    }

    private String loginYonetici(Map<String, String> data) throws SQLException {
        String kod = data.getOrDefault("kod", "").trim();
        String sifre = data.getOrDefault("sifre", "");
        if (kod.isEmpty() || sifre.isEmpty()) {
            return JsonUtil.error("Yönetici kodu ve şifre giriniz.");
        }
        String hash = SecurityUtil.sha256(sifre);
        String sql = "SELECT id, ad_soyad, kullanici_kodu FROM yoneticiler WHERE kullanici_kodu = ? AND sifre_hash = ?";
        try (Connection conn = Db.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, kod);
            ps.setString(2, hash);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    String json = "{" +
                            "\"id\":" + rs.getInt("id") + "," +
                            "\"adSoyad\":" + JsonUtil.str(rs.getString("ad_soyad")) + "," +
                            "\"kod\":" + JsonUtil.str(rs.getString("kullanici_kodu")) +
                            "}";
                    return JsonUtil.ok(json);
                }
            }
        }
        return JsonUtil.error("Yönetici kodu veya şifre hatalı.");
    }

    // ------------------- ANASAYFA & ÜRÜNLER -------------------

    private String getHome(int musteriId) throws SQLException {
        StringBuilder kampanyalarJson = new StringBuilder("[");
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT * FROM kampanyalar ORDER BY sira ASC");
             ResultSet rs = ps.executeQuery()) {
            boolean first = true;
            while (rs.next()) {
                if (!first) kampanyalarJson.append(",");
                first = false;
                kampanyalarJson.append("{")
                        .append("\"id\":").append(rs.getInt("id")).append(",")
                        .append("\"baslik\":").append(JsonUtil.str(rs.getString("baslik"))).append(",")
                        .append("\"altBaslik\":").append(JsonUtil.str(rs.getString("alt_baslik"))).append(",")
                        .append("\"gorselYolu\":").append(JsonUtil.str(rs.getString("gorsel_yolu"))).append(",")
                        .append("\"arkaPlan\":").append(JsonUtil.str(rs.getString("arka_plan_renk")))
                        .append("}");
            }
        }
        kampanyalarJson.append("]");

        String urunlerJson = fetchProductsArray(musteriId, 0, 0, "", true);
        return JsonUtil.ok("{\"kampanyalar\":" + kampanyalarJson + ",\"urunler\":" + urunlerJson + "}");
    }

    private String getMeta() throws SQLException {
        StringBuilder katJson = new StringBuilder("[");
        StringBuilder marJson = new StringBuilder("[");
        try (Connection conn = Db.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement("SELECT id, ad FROM kategoriler ORDER BY id ASC");
                 ResultSet rs = ps.executeQuery()) {
                boolean first = true;
                while (rs.next()) {
                    if (!first) katJson.append(",");
                    first = false;
                    katJson.append("{\"id\":").append(rs.getInt("id")).append(",\"ad\":").append(JsonUtil.str(rs.getString("ad"))).append("}");
                }
            }
            try (PreparedStatement ps = conn.prepareStatement("SELECT id, ad FROM markalar ORDER BY ad ASC");
                 ResultSet rs = ps.executeQuery()) {
                boolean first = true;
                while (rs.next()) {
                    if (!first) marJson.append(",");
                    first = false;
                    marJson.append("{\"id\":").append(rs.getInt("id")).append(",\"ad\":").append(JsonUtil.str(rs.getString("ad"))).append("}");
                }
            }
        }
        katJson.append("]");
        marJson.append("]");
        return JsonUtil.ok("{\"kategoriler\":" + katJson + ",\"markalar\":" + marJson + "}");
    }

    private String getProducts(int musteriId, int kategoriId, int markaId, String q) throws SQLException {
        return JsonUtil.ok(fetchProductsArray(musteriId, kategoriId, markaId, q, false));
    }

    private String fetchProductsArray(int musteriId, int kategoriId, int markaId, String q, boolean onlyBestSeller) throws SQLException {
        StringBuilder sql = new StringBuilder(
                "SELECT u.id, u.ad, u.fiyat, u.puan, u.gorsel_yolu, u.cok_satan, " +
                "m.id AS marka_id, m.ad AS marka_ad, k.id AS kategori_id, k.ad AS kategori_ad " +
                "FROM urunler u " +
                "JOIN markalar m ON u.marka_id = m.id " +
                "JOIN kategoriler k ON u.kategori_id = k.id " +
                "WHERE u.aktif = 1 ");

        List<Object> params = new ArrayList<>();
        if (onlyBestSeller) {
            sql.append("AND u.cok_satan = 1 ");
        }
        if (kategoriId > 0) {
            sql.append("AND u.kategori_id = ? ");
            params.add(kategoriId);
        }
        if (markaId > 0) {
            sql.append("AND u.marka_id = ? ");
            params.add(markaId);
        }
        if (q != null && !q.trim().isEmpty()) {
            sql.append("AND (u.ad LIKE ? OR m.ad LIKE ? OR k.ad LIKE ?) ");
            String like = "%" + q.trim() + "%";
            params.add(like);
            params.add(like);
            params.add(like);
        }
        sql.append("ORDER BY u.id ASC");
        if (onlyBestSeller) {
            sql.append(" LIMIT 15");
        }

        Set<Integer> favSet = new HashSet<>();
        Map<Integer, StringBuilder> tonesMap = new HashMap<>();

        try (Connection conn = Db.getConnection()) {
            if (musteriId > 0) {
                try (PreparedStatement fps = conn.prepareStatement("SELECT urun_id FROM favoriler WHERE musteri_id = ?")) {
                    fps.setInt(1, musteriId);
                    try (ResultSet frs = fps.executeQuery()) {
                        while (frs.next()) favSet.add(frs.getInt("urun_id"));
                    }
                }
            }

            try (PreparedStatement tps = conn.prepareStatement("SELECT id, urun_id, ton_adi, renk_kodu, stok FROM urun_tonlari ORDER BY id ASC");
                 ResultSet trs = tps.executeQuery()) {
                while (trs.next()) {
                    int uid = trs.getInt("urun_id");
                    StringBuilder sb = tonesMap.computeIfAbsent(uid, k -> new StringBuilder("["));
                    if (sb.length() > 1) sb.append(",");
                    sb.append("{")
                            .append("\"id\":").append(trs.getInt("id")).append(",")
                            .append("\"tonAdi\":").append(JsonUtil.str(trs.getString("ton_adi"))).append(",")
                            .append("\"renkKodu\":").append(JsonUtil.str(trs.getString("renk_kodu"))).append(",")
                            .append("\"stok\":").append(trs.getInt("stok"))
                            .append("}");
                }
            }

            StringBuilder arr = new StringBuilder("[");
            try (PreparedStatement ps = conn.prepareStatement(sql.toString())) {
                for (int i = 0; i < params.size(); i++) {
                    ps.setObject(i + 1, params.get(i));
                }
                try (ResultSet rs = ps.executeQuery()) {
                    boolean first = true;
                    while (rs.next()) {
                        if (!first) arr.append(",");
                        first = false;
                        int id = rs.getInt("id");
                        String tonesJson = tonesMap.containsKey(id) ? tonesMap.get(id).toString() + "]" : "[]";
                        arr.append("{")
                                .append("\"id\":").append(id).append(",")
                                .append("\"ad\":").append(JsonUtil.str(rs.getString("ad"))).append(",")
                                .append("\"markaId\":").append(rs.getInt("marka_id")).append(",")
                                .append("\"markaAd\":").append(JsonUtil.str(rs.getString("marka_ad"))).append(",")
                                .append("\"kategoriId\":").append(rs.getInt("kategori_id")).append(",")
                                .append("\"kategoriAd\":").append(JsonUtil.str(rs.getString("kategori_ad"))).append(",")
                                .append("\"fiyat\":").append(rs.getDouble("fiyat")).append(",")
                                .append("\"puan\":").append(rs.getDouble("puan")).append(",")
                                .append("\"gorselYolu\":").append(JsonUtil.str(rs.getString("gorsel_yolu"))).append(",")
                                .append("\"cokSatan\":").append(rs.getInt("cok_satan") == 1).append(",")
                                .append("\"favori\":").append(favSet.contains(id)).append(",")
                                .append("\"tonlar\":").append(tonesJson)
                                .append("}");
                    }
                }
            }
            arr.append("]");
            return arr.toString();
        }
    }

    private String toggleFavori(Map<String, String> data) throws SQLException {
        int musteriId = parseInt(data.get("musteriId"), 0);
        int urunId = parseInt(data.get("urunId"), 0);
        if (musteriId <= 0 || urunId <= 0) return JsonUtil.error("Geçersiz işlem.");

        try (Connection conn = Db.getConnection()) {
            try (PreparedStatement check = conn.prepareStatement("SELECT id FROM favoriler WHERE musteri_id = ? AND urun_id = ?")) {
                check.setInt(1, musteriId);
                check.setInt(2, urunId);
                try (ResultSet rs = check.executeQuery()) {
                    if (rs.next()) {
                        try (PreparedStatement del = conn.prepareStatement("DELETE FROM favoriler WHERE id = ?")) {
                            del.setInt(1, rs.getInt("id"));
                            del.executeUpdate();
                        }
                        return JsonUtil.ok("{\"favori\":false}");
                    }
                }
            }
            try (PreparedStatement ins = conn.prepareStatement("INSERT INTO favoriler (musteri_id, urun_id) VALUES (?, ?)")) {
                ins.setInt(1, musteriId);
                ins.setInt(2, urunId);
                ins.executeUpdate();
            }
            return JsonUtil.ok("{\"favori\":true}");
        }
    }

    // ------------------- SEPET & ÖDEME DOĞRULAMA -------------------

    private String getSepet(int musteriId) throws SQLException {
        String sql = "SELECT s.id AS sepet_id, s.adet, s.secili, u.id AS urun_id, u.ad AS urun_ad, u.fiyat, u.gorsel_yolu, " +
                     "m.ad AS marka_ad, t.id AS ton_id, t.ton_adi, t.renk_kodu, t.stok " +
                     "FROM sepet s " +
                     "JOIN urunler u ON s.urun_id = u.id " +
                     "JOIN markalar m ON u.marka_id = m.id " +
                     "JOIN urun_tonlari t ON s.ton_id = t.id " +
                     "WHERE s.musteri_id = ? ORDER BY s.id DESC";
        StringBuilder arr = new StringBuilder("[");
        try (Connection conn = Db.getConnection(); PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, musteriId);
            try (ResultSet rs = ps.executeQuery()) {
                boolean first = true;
                while (rs.next()) {
                    if (!first) arr.append(",");
                    first = false;
                    arr.append("{")
                            .append("\"sepetId\":").append(rs.getInt("sepet_id")).append(",")
                            .append("\"urunId\":").append(rs.getInt("urun_id")).append(",")
                            .append("\"tonId\":").append(rs.getInt("ton_id")).append(",")
                            .append("\"urunAd\":").append(JsonUtil.str(rs.getString("urun_ad"))).append(",")
                            .append("\"markaAd\":").append(JsonUtil.str(rs.getString("marka_ad"))).append(",")
                            .append("\"tonAdi\":").append(JsonUtil.str(rs.getString("ton_adi"))).append(",")
                            .append("\"renkKodu\":").append(JsonUtil.str(rs.getString("renk_kodu"))).append(",")
                            .append("\"gorselYolu\":").append(JsonUtil.str(rs.getString("gorsel_yolu"))).append(",")
                            .append("\"fiyat\":").append(rs.getDouble("fiyat")).append(",")
                            .append("\"adet\":").append(rs.getInt("adet")).append(",")
                            .append("\"stok\":").append(rs.getInt("stok")).append(",")
                            .append("\"secili\":").append(rs.getInt("secili") == 1)
                            .append("}");
                }
            }
        }
        arr.append("]");
        return JsonUtil.ok(arr.toString());
    }

    private String addSepet(Map<String, String> data) throws SQLException {
        int musteriId = parseInt(data.get("musteriId"), 0);
        int urunId = parseInt(data.get("urunId"), 0);
        int tonId = parseInt(data.get("tonId"), 0);
        int adet = Math.max(1, parseInt(data.get("adet"), 1));

        try (Connection conn = Db.getConnection()) {
            int stok = 0;
            try (PreparedStatement sps = conn.prepareStatement("SELECT stok FROM urun_tonlari WHERE id = ? AND urun_id = ?")) {
                sps.setInt(1, tonId);
                sps.setInt(2, urunId);
                try (ResultSet rs = sps.executeQuery()) {
                    if (!rs.next()) return JsonUtil.error("Ton bulunamadı.");
                    stok = rs.getInt("stok");
                }
            }
            if (stok <= 0) return JsonUtil.error("Seçtiğiniz ton stokta tükenmiştir.");

            try (PreparedStatement check = conn.prepareStatement("SELECT id, adet FROM sepet WHERE musteri_id = ? AND urun_id = ? AND ton_id = ?")) {
                check.setInt(1, musteriId);
                check.setInt(2, urunId);
                check.setInt(3, tonId);
                try (ResultSet rs = check.executeQuery()) {
                    if (rs.next()) {
                        int yeniAdet = Math.min(stok, rs.getInt("adet") + adet);
                        try (PreparedStatement upd = conn.prepareStatement("UPDATE sepet SET adet = ?, secili = 1 WHERE id = ?")) {
                            upd.setInt(1, yeniAdet);
                            upd.setInt(2, rs.getInt("id"));
                            upd.executeUpdate();
                        }
                        return JsonUtil.ok("{\"mesaj\":\"Sepet güncellendi\"}");
                    }
                }
            }

            try (PreparedStatement ins = conn.prepareStatement("INSERT INTO sepet (musteri_id, urun_id, ton_id, adet, secili) VALUES (?, ?, ?, ?, 1)")) {
                ins.setInt(1, musteriId);
                ins.setInt(2, urunId);
                ins.setInt(3, tonId);
                ins.setInt(4, Math.min(stok, adet));
                ins.executeUpdate();
            }
        }
        return JsonUtil.ok("{\"mesaj\":\"Ürün sepete eklendi\"}");
    }

    private String updateSepet(Map<String, String> data) throws SQLException {
        int sepetId = parseInt(data.get("sepetId"), 0);
        int adet = parseInt(data.get("adet"), 1);
        boolean secili = !"false".equals(data.get("secili"));

        try (Connection conn = Db.getConnection()) {
            if (adet <= 0) {
                try (PreparedStatement del = conn.prepareStatement("DELETE FROM sepet WHERE id = ?")) {
                    del.setInt(1, sepetId);
                    del.executeUpdate();
                }
                return JsonUtil.ok("{\"silindi\":true}");
            }
            try (PreparedStatement check = conn.prepareStatement(
                    "SELECT t.stok FROM sepet s JOIN urun_tonlari t ON s.ton_id = t.id WHERE s.id = ?")) {
                check.setInt(1, sepetId);
                try (ResultSet rs = check.executeQuery()) {
                    if (rs.next()) {
                        int stok = rs.getInt("stok");
                        if (adet > stok) adet = Math.max(1, stok);
                    }
                }
            }
            try (PreparedStatement upd = conn.prepareStatement("UPDATE sepet SET adet = ?, secili = ? WHERE id = ?")) {
                upd.setInt(1, adet);
                upd.setInt(2, secili ? 1 : 0);
                upd.setInt(3, sepetId);
                upd.executeUpdate();
            }
        }
        return JsonUtil.ok("{\"guncellendi\":true}");
    }

    private String deleteSepet(Map<String, String> data) throws SQLException {
        int sepetId = parseInt(data.get("sepetId"), 0);
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM sepet WHERE id = ?")) {
            ps.setInt(1, sepetId);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"silindi\":true}");
    }

    private String clearSepet(Map<String, String> data) throws SQLException {
        int musteriId = parseInt(data.get("musteriId"), 0);
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM sepet WHERE musteri_id = ?")) {
            ps.setInt(1, musteriId);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"temizlendi\":true}");
    }

    private String checkKupon(Map<String, String> data) throws SQLException {
        String kod = data.getOrDefault("kod", "").trim().toUpperCase(Locale.ROOT);
        if (kod.isEmpty()) return JsonUtil.error("Lütfen bir kupon kodu giriniz.");
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT kod, indirim_orani FROM kuponlar WHERE kod = ? AND aktif = 1")) {
            ps.setString(1, kod);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return JsonUtil.ok("{\"kod\":" + JsonUtil.str(rs.getString("kod")) + ",\"indirimOrani\":" + rs.getInt("indirim_orani") + "}");
                }
            }
        }
        return JsonUtil.error("Geçersiz veya süresi dolmuş kupon kodu.");
    }

    private String sendPaymentCode(Map<String, String> data) throws SQLException {
        int musteriId = parseInt(data.get("musteriId"), 0);
        if (musteriId <= 0) return JsonUtil.error("Geçersiz müşteri oturumu.");

        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT telefon, kart_numarasi FROM musteriler WHERE id = ?")) {
            ps.setInt(1, musteriId);
            try (ResultSet rs = ps.executeQuery()) {
                if (!rs.next()) return JsonUtil.error("Müşteri bilgisi bulunamadı.");
                String kod = String.format("%06d", random.nextInt(1000000));
                verificationCodes.put(musteriId, kod);
                String maskeli = maskCard(rs.getString("kart_numarasi"));
                return JsonUtil.ok("{\"kod\":" + JsonUtil.str(kod) +
                        ",\"telefon\":" + JsonUtil.str(rs.getString("telefon")) +
                        ",\"kartMaskeli\":" + JsonUtil.str(maskeli) + "}");
            }
        }
    }

    private String createOrder(Map<String, String> data) throws SQLException {
        int musteriId = parseInt(data.get("musteriId"), 0);
        String kuponKod = data.getOrDefault("kuponKod", "").trim().toUpperCase(Locale.ROOT);
        String girilenKod = data.getOrDefault("dogrulamaKodu", "").trim();

        String beklenenKod = verificationCodes.get(musteriId);
        if (beklenenKod == null || !beklenenKod.equals(girilenKod)) {
            return JsonUtil.error("Doğrulama kodu hatalı veya süresi dolmuş. Lütfen tekrar kontrol edin.");
        }

        try (Connection conn = Db.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String kartOzeti = "";
                try (PreparedStatement mps = conn.prepareStatement("SELECT kart_numarasi FROM musteriler WHERE id = ?")) {
                    mps.setInt(1, musteriId);
                    try (ResultSet mrs = mps.executeQuery()) {
                        if (mrs.next()) kartOzeti = maskCard(mrs.getString("kart_numarasi"));
                    }
                }

                String selSql = "SELECT s.id AS sepet_id, s.urun_id, s.ton_id, s.adet, u.ad AS urun_ad, u.fiyat, t.ton_adi, t.stok " +
                                "FROM sepet s " +
                                "JOIN urunler u ON s.urun_id = u.id " +
                                "JOIN urun_tonlari t ON s.ton_id = t.id " +
                                "WHERE s.musteri_id = ? AND s.secili = 1 FOR UPDATE";
                List< Map<String, Object> > items = new ArrayList<>();
                double araToplam = 0;

                try (PreparedStatement ps = conn.prepareStatement(selSql)) {
                    ps.setInt(1, musteriId);
                    try (ResultSet rs = ps.executeQuery()) {
                        while (rs.next()) {
                            int adet = rs.getInt("adet");
                            int stok = rs.getInt("stok");
                            String urunAd = rs.getString("urun_ad");
                            String tonAdi = rs.getString("ton_adi");
                            if (adet > stok) {
                                conn.rollback();
                                return JsonUtil.error(urunAd + " (" + tonAdi + ") için yeterli stok yok. Kalan: " + stok);
                            }
                            double fiyat = rs.getDouble("fiyat");
                            araToplam += fiyat * adet;
                            Map<String, Object> item = new HashMap<>();
                            item.put("sepetId", rs.getInt("sepet_id"));
                            item.put("urunId", rs.getInt("urun_id"));
                            item.put("tonId", rs.getInt("ton_id"));
                            item.put("urunAd", urunAd);
                            item.put("tonAdi", tonAdi);
                            item.put("fiyat", fiyat);
                            item.put("adet", adet);
                            items.add(item);
                        }
                    }
                }

                if (items.isEmpty()) {
                    conn.rollback();
                    return JsonUtil.error("Sepetinizde seçili ürün bulunmuyor.");
                }

                int indirimOrani = 0;
                String gecerliKupon = null;
                if (!kuponKod.isEmpty()) {
                    try (PreparedStatement kps = conn.prepareStatement("SELECT kod, indirim_orani FROM kuponlar WHERE kod = ? AND aktif = 1")) {
                        kps.setString(1, kuponKod);
                        try (ResultSet krs = kps.executeQuery()) {
                            if (krs.next()) {
                                gecerliKupon = krs.getString("kod");
                                indirimOrani = krs.getInt("indirim_orani");
                            }
                        }
                    }
                }

                double indirimTutari = Math.round((araToplam * indirimOrani / 100.0) * 100.0) / 100.0;
                double toplamTutar = Math.max(0, Math.round((araToplam - indirimTutari) * 100.0) / 100.0);

                int siparisId;
                try (PreparedStatement ops = conn.prepareStatement(
                        "INSERT INTO siparisler (musteri_id, kupon_kodu, ara_toplam, indirim_tutari, toplam_tutar, kart_ozeti, durum) VALUES (?, ?, ?, ?, ?, ?, 'Onay Bekliyor')",
                        Statement.RETURN_GENERATED_KEYS)) {
                    ops.setInt(1, musteriId);
                    if (gecerliKupon == null) ops.setNull(2, Types.VARCHAR);
                    else ops.setString(2, gecerliKupon);
                    ops.setDouble(3, araToplam);
                    ops.setDouble(4, indirimTutari);
                    ops.setDouble(5, toplamTutar);
                    ops.setString(6, kartOzeti);
                    ops.executeUpdate();
                    try (ResultSet keys = ops.getGeneratedKeys()) {
                        keys.next();
                        siparisId = keys.getInt(1);
                    }
                }

                try (PreparedStatement ips = conn.prepareStatement(
                        "INSERT INTO siparis_kalemleri (siparis_id, urun_id, ton_id, urun_adi, ton_adi, birim_fiyat, adet) VALUES (?, ?, ?, ?, ?, ?, ?)");
                     PreparedStatement ups = conn.prepareStatement(
                        "UPDATE urun_tonlari SET stok = stok - ? WHERE id = ?");
                     PreparedStatement dps = conn.prepareStatement(
                        "DELETE FROM sepet WHERE id = ?")) {
                    for (Map<String, Object> item : items) {
                        ips.setInt(1, siparisId);
                        ips.setInt(2, (Integer) item.get("urunId"));
                        ips.setInt(3, (Integer) item.get("tonId"));
                        ips.setString(4, (String) item.get("urunAd"));
                        ips.setString(5, (String) item.get("tonAdi"));
                        ips.setDouble(6, (Double) item.get("fiyat"));
                        ips.setInt(7, (Integer) item.get("adet"));
                        ips.executeUpdate();

                        ups.setInt(1, (Integer) item.get("adet"));
                        ups.setInt(2, (Integer) item.get("tonId"));
                        ups.executeUpdate();

                        dps.setInt(1, (Integer) item.get("sepetId"));
                        dps.executeUpdate();
                    }
                }

                conn.commit();
                verificationCodes.remove(musteriId);
                return JsonUtil.ok("{\"siparisId\":" + siparisId + ",\"toplamTutar\":" + toplamTutar + "}");
            } catch (Exception ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    // ------------------- PROFİL & SİPARİŞ TAKİBİ -------------------

    private String getProfil(int musteriId) throws SQLException {
        String userJson = "null";
        StringBuilder aktifJson = new StringBuilder("[");
        StringBuilder gecmisJson = new StringBuilder("[");

        try (Connection conn = Db.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT id, ad, soyad, telefon, email, adres, kart_sahibi, kart_numarasi, kart_skt FROM musteriler WHERE id = ?")) {
                ps.setInt(1, musteriId);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        userJson = "{" +
                                "\"id\":" + rs.getInt("id") + "," +
                                "\"ad\":" + JsonUtil.str(rs.getString("ad")) + "," +
                                "\"soyad\":" + JsonUtil.str(rs.getString("soyad")) + "," +
                                "\"telefon\":" + JsonUtil.str(rs.getString("telefon")) + "," +
                                "\"email\":" + JsonUtil.str(rs.getString("email")) + "," +
                                "\"adres\":" + JsonUtil.str(rs.getString("adres")) + "," +
                                "\"kartSahibi\":" + JsonUtil.str(rs.getString("kart_sahibi")) + "," +
                                "\"kartMaskeli\":" + JsonUtil.str(maskCard(rs.getString("kart_numarasi"))) + "," +
                                "\"kartSkt\":" + JsonUtil.str(rs.getString("kart_skt")) +
                                "}";
                    }
                }
            }

         Map<Integer, StringBuilder> itemsByOrder = new HashMap<>();
            try (PreparedStatement ips = conn.prepareStatement(
                    "SELECT k.siparis_id, k.urun_adi, k.ton_adi, k.birim_fiyat, k.adet, u.gorsel_yolu " +
                    "FROM siparis_kalemleri k " +
                    "JOIN siparisler s ON k.siparis_id = s.id " +
                    "LEFT JOIN urunler u ON k.urun_id = u.id " +
                    "WHERE s.musteri_id = ?")) {
                ips.setInt(1, musteriId);
                try (ResultSet irs = ips.executeQuery()) {
                    while (irs.next()) {
                        int sid = irs.getInt("siparis_id");
                        String gorsel = irs.getString("gorsel_yolu");
                        StringBuilder sb = itemsByOrder.computeIfAbsent(sid, k -> new StringBuilder("["));
                        if (sb.length() > 1) sb.append(",");
                        sb.append("{")
                                .append("\"urunAdi\":").append(JsonUtil.str(irs.getString("urun_adi"))).append(",")
                                .append("\"tonAdi\":").append(JsonUtil.str(irs.getString("ton_adi"))).append(",")
                                .append("\"birimFiyat\":").append(irs.getDouble("birim_fiyat")).append(",")
                                .append("\"adet\":").append(irs.getInt("adet")).append(",")
                                .append("\"gorselYolu\":").append(JsonUtil.str(gorsel == null ? "" : gorsel))
                                .append("}");
                    }
                }
            }

            try (PreparedStatement ops = conn.prepareStatement(
                    "SELECT id, kupon_kodu, ara_toplam, indirim_tutari, toplam_tutar, kart_ozeti, durum, olusturma_tarihi " +
                    "FROM siparisler WHERE musteri_id = ? ORDER BY id DESC")) {
                ops.setInt(1, musteriId);
                try (ResultSet ors = ops.executeQuery()) {
                    boolean fAktif = true;
                    boolean fGecmis = true;
                    while (ors.next()) {
                        int sid = ors.getInt("id");
                        String durum = ors.getString("durum");
                        String kalemler = itemsByOrder.containsKey(sid) ? itemsByOrder.get(sid).toString() + "]" : "[]";
                        String orderObj = "{" +
                                "\"id\":" + sid + "," +
                                "\"kuponKodu\":" + JsonUtil.str(ors.getString("kupon_kodu") == null ? "" : ors.getString("kupon_kodu")) + "," +
                                "\"araToplam\":" + ors.getDouble("ara_toplam") + "," +
                                "\"indirimTutari\":" + ors.getDouble("indirim_tutari") + "," +
                                "\"toplamTutar\":" + ors.getDouble("toplam_tutar") + "," +
                                "\"kartOzeti\":" + JsonUtil.str(ors.getString("kart_ozeti") == null ? "" : ors.getString("kart_ozeti")) + "," +
                                "\"durum\":" + JsonUtil.str(durum) + "," +
                                "\"tarih\":" + JsonUtil.str(ors.getString("olusturma_tarihi")) + "," +
                                "\"kalemler\":" + kalemler +
                                "}";
                        if ("Tamamlandı".equals(durum) || "İptal Edildi".equals(durum)) {
                            if (!fGecmis) gecmisJson.append(",");
                            fGecmis = false;
                            gecmisJson.append(orderObj);
                        } else {
                            if (!fAktif) aktifJson.append(",");
                            fAktif = false;
                            aktifJson.append(orderObj);
                        }
                    }
                }
            }
        }
        aktifJson.append("]");
        gecmisJson.append("]");

        String favorilerJson = fetchFavoriteProducts(musteriId);
        return JsonUtil.ok("{\"kullanici\":" + userJson + ",\"aktifSiparisler\":" + aktifJson +
                ",\"gecmisSiparisler\":" + gecmisJson + ",\"favoriler\":" + favorilerJson + "}");
    }

    private String fetchFavoriteProducts(int musteriId) throws SQLException {
        String sql = "SELECT u.id, u.ad, u.fiyat, u.puan, u.gorsel_yolu, m.ad AS marka_ad " +
                     "FROM favoriler f JOIN urunler u ON f.urun_id = u.id JOIN markalar m ON u.marka_id = m.id " +
                     "WHERE f.musteri_id = ? AND u.aktif = 1 ORDER BY f.id DESC";
        StringBuilder arr = new StringBuilder("[");
        try (Connection conn = Db.getConnection()) {
            Map<Integer, StringBuilder> tonesMap = new HashMap<>();
            try (PreparedStatement tps = conn.prepareStatement("SELECT id, urun_id, ton_adi, renk_kodu, stok FROM urun_tonlari");
                 ResultSet trs = tps.executeQuery()) {
                while (trs.next()) {
                    int uid = trs.getInt("urun_id");
                    StringBuilder sb = tonesMap.computeIfAbsent(uid, k -> new StringBuilder("["));
                    if (sb.length() > 1) sb.append(",");
                    sb.append("{\"id\":").append(trs.getInt("id"))
                            .append(",\"tonAdi\":").append(JsonUtil.str(trs.getString("ton_adi")))
                            .append(",\"renkKodu\":").append(JsonUtil.str(trs.getString("renk_kodu")))
                            .append(",\"stok\":").append(trs.getInt("stok")).append("}");
                }
            }
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, musteriId);
                try (ResultSet rs = ps.executeQuery()) {
                    boolean first = true;
                    while (rs.next()) {
                        if (!first) arr.append(",");
                        first = false;
                        int id = rs.getInt("id");
                        String tonesJson = tonesMap.containsKey(id) ? tonesMap.get(id).toString() + "]" : "[]";
                        arr.append("{\"id\":").append(id)
                                .append(",\"ad\":").append(JsonUtil.str(rs.getString("ad")))
                                .append(",\"markaAd\":").append(JsonUtil.str(rs.getString("marka_ad")))
                                .append(",\"fiyat\":").append(rs.getDouble("fiyat"))
                                .append(",\"puan\":").append(rs.getDouble("puan"))
                                .append(",\"gorselYolu\":").append(JsonUtil.str(rs.getString("gorsel_yolu")))
                                .append(",\"favori\":true,\"tonlar\":").append(tonesJson).append("}");
                    }
                }
            }
        }
        arr.append("]");
        return arr.toString();
    }

    private String updateProfil(Map<String, String> data) throws SQLException {
        int id = parseInt(data.get("id"), 0);
        String ad = data.getOrDefault("ad", "").trim();
        String soyad = data.getOrDefault("soyad", "").trim();
        String telefon = data.getOrDefault("telefon", "").trim();
        String email = data.getOrDefault("email", "").trim();
        String adres = data.getOrDefault("adres", "").trim();
        String kartSahibi = data.getOrDefault("kartSahibi", "").trim();
        String kartNo = data.getOrDefault("kartNo", "").replaceAll("[^0-9]", "");
        String kartSkt = data.getOrDefault("kartSkt", "").trim();
        String kartCvv = data.getOrDefault("kartCvv", "").replaceAll("[^0-9]", "");

        if (id <= 0 || ad.isEmpty() || soyad.isEmpty() || telefon.isEmpty() || email.isEmpty() || adres.isEmpty()) {
            return JsonUtil.error("Tüm kişisel alanları eksiksiz doldurunuz.");
        }

        boolean updateCard = !kartNo.isEmpty();
        if (updateCard && (kartNo.length() != 16 || kartSahibi.isEmpty() || kartSkt.isEmpty() || kartCvv.length() < 3)) {
            return JsonUtil.error("Yeni kart bilgisini eksiksiz ve 16 haneli giriniz.");
        }

        try (Connection conn = Db.getConnection()) {
            if (updateCard) {
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE musteriler SET ad = ?, soyad = ?, telefon = ?, email = ?, adres = ?, kart_sahibi = ?, kart_numarasi = ?, kart_skt = ?, kart_cvv = ? WHERE id = ?")) {
                    ps.setString(1, ad);
                    ps.setString(2, soyad);
                    ps.setString(3, telefon);
                    ps.setString(4, email);
                    ps.setString(5, adres);
                    ps.setString(6, kartSahibi);
                    ps.setString(7, kartNo);
                    ps.setString(8, kartSkt);
                    ps.setString(9, kartCvv);
                    ps.setInt(10, id);
                    ps.executeUpdate();
                }
            } else {
                try (PreparedStatement ps = conn.prepareStatement(
                        "UPDATE musteriler SET ad = ?, soyad = ?, telefon = ?, email = ?, adres = ? WHERE id = ?")) {
                    ps.setString(1, ad);
                    ps.setString(2, soyad);
                    ps.setString(3, telefon);
                    ps.setString(4, email);
                    ps.setString(5, adres);
                    ps.setInt(6, id);
                    ps.executeUpdate();
                }
            }
            String yeniSifre = data.getOrDefault("yeniSifre", "").trim();
            if (!yeniSifre.isEmpty()) {
                if (yeniSifre.length() < 4) {
                    return JsonUtil.error("Yeni şifre en az 4 karakter olmalıdır.");
                }
                try (PreparedStatement psPw = conn.prepareStatement("UPDATE musteriler SET sifre_hash = ? WHERE id = ?")) {
                    psPw.setString(1, SecurityUtil.sha256(yeniSifre));
                    psPw.setInt(2, id);
                    psPw.executeUpdate();
                }
            }
            
        } catch (SQLIntegrityConstraintViolationException ex) {
            return JsonUtil.error("Bu telefon veya e-posta başka bir hesapta kullanılıyor.");
        }
        return JsonUtil.ok("{\"mesaj\":\"Bilgileriniz güncellendi\"}");
    }

    private String cancelOrderByCustomer(Map<String, String> data) throws SQLException {
        int siparisId = parseInt(data.get("siparisId"), 0);
        int musteriId = parseInt(data.get("musteriId"), 0);
        try (Connection conn = Db.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String durum = null;
                try (PreparedStatement ps = conn.prepareStatement("SELECT durum FROM siparisler WHERE id = ? AND musteri_id = ? FOR UPDATE")) {
                    ps.setInt(1, siparisId);
                    ps.setInt(2, musteriId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) durum = rs.getString("durum");
                    }
                }
                if (!"Onay Bekliyor".equals(durum)) {
                    conn.rollback();
                    return JsonUtil.error("Yalnızca 'Onay Bekliyor' aşamasındaki siparişler iptal edilebilir.");
                }
                try (PreparedStatement ups = conn.prepareStatement("UPDATE siparisler SET durum = 'İptal Edildi' WHERE id = ?")) {
                    ups.setInt(1, siparisId);
                    ups.executeUpdate();
                }
                restoreOrderStock(conn, siparisId);
                conn.commit();
                return JsonUtil.ok("{\"iptal\":true}");
            } catch (Exception ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    private void restoreOrderStock(Connection conn, int siparisId) throws SQLException {
        try (PreparedStatement kps = conn.prepareStatement("SELECT ton_id, adet FROM siparis_kalemleri WHERE siparis_id = ?");
             PreparedStatement sps = conn.prepareStatement("UPDATE urun_tonlari SET stok = stok + ? WHERE id = ?")) {
            kps.setInt(1, siparisId);
            try (ResultSet rs = kps.executeQuery()) {
                while (rs.next()) {
                    sps.setInt(1, rs.getInt("adet"));
                    sps.setInt(2, rs.getInt("ton_id"));
                    sps.executeUpdate();
                }
            }
        }
    }

    // ------------------- YÖNETİCİ PANELİ -------------------

    private String getAdminSummary() throws SQLException {
        int toplamUrun = 0;
        int kritikStokSayisi = 0;
        int bekleyenSiparis = 0;
        double toplamCiro = 0;
        StringBuilder kritikListe = new StringBuilder("[");

        try (Connection conn = Db.getConnection()) {
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM urunler WHERE aktif = 1");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) toplamUrun = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM urun_tonlari t JOIN urunler u ON t.urun_id = u.id WHERE u.aktif = 1 AND t.stok < 5");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) kritikStokSayisi = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement("SELECT COUNT(*) FROM siparisler WHERE durum IN ('Onay Bekliyor', 'Hazırlanıyor')");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) bekleyenSiparis = rs.getInt(1);
            }
            try (PreparedStatement ps = conn.prepareStatement("SELECT COALESCE(SUM(toplam_tutar), 0) FROM siparisler WHERE durum != 'İptal Edildi'");
                 ResultSet rs = ps.executeQuery()) {
                if (rs.next()) toplamCiro = rs.getDouble(1);
            }
            try (PreparedStatement ps = conn.prepareStatement(
                    "SELECT u.ad AS urun_ad, m.ad AS marka_ad, t.id AS ton_id, t.ton_adi, t.stok " +
                    "FROM urun_tonlari t JOIN urunler u ON t.urun_id = u.id JOIN markalar m ON u.marka_id = m.id " +
                    "WHERE u.aktif = 1 AND t.stok < 5 ORDER BY t.stok ASC");
                 ResultSet rs = ps.executeQuery()) {
                boolean first = true;
                while (rs.next()) {
                    if (!first) kritikListe.append(",");
                    first = false;
                    kritikListe.append("{\"tonId\":").append(rs.getInt("ton_id"))
                            .append(",\"urunAd\":").append(JsonUtil.str(rs.getString("urun_ad")))
                            .append(",\"markaAd\":").append(JsonUtil.str(rs.getString("marka_ad")))
                            .append(",\"tonAdi\":").append(JsonUtil.str(rs.getString("ton_adi")))
                            .append(",\"stok\":").append(rs.getInt("stok")).append("}");
                }
            }
        }
        kritikListe.append("]");
        return JsonUtil.ok("{\"toplamUrun\":" + toplamUrun + ",\"kritikStokSayisi\":" + kritikStokSayisi +
                ",\"bekleyenSiparis\":" + bekleyenSiparis + ",\"toplamCiro\":" + toplamCiro +
                ",\"kritikListe\":" + kritikListe + "}");
    }

    private String adminAddProduct(Map<String, String> data) throws SQLException {
        String ad = data.getOrDefault("ad", "").trim();
        int markaId = parseInt(data.get("markaId"), 0);
        int kategoriId = parseInt(data.get("kategoriId"), 0);
        double fiyat = parseDouble(data.get("fiyat"), 0);
        String gorselYolu = data.getOrDefault("gorselYolu", "").trim();
        boolean cokSatan = "true".equals(data.get("cokSatan")) || "1".equals(data.get("cokSatan"));

        if (ad.isEmpty() || markaId <= 0 || kategoriId <= 0 || fiyat <= 0) {
            return JsonUtil.error("Ürün adı, marka, kategori ve geçerli bir fiyat giriniz.");
        }

        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "INSERT INTO urunler (ad, marka_id, kategori_id, fiyat, puan, gorsel_yolu, cok_satan) VALUES (?, ?, ?, ?, 4.8, ?, ?)",
                     Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, ad);
            ps.setInt(2, markaId);
            ps.setInt(3, kategoriId);
            ps.setDouble(4, fiyat);
            ps.setString(5, gorselYolu);
            ps.setInt(6, cokSatan ? 1 : 0);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                int id = keys.next() ? keys.getInt(1) : 0;
                return JsonUtil.ok("{\"id\":" + id + "}");
            }
        }
    }

    private String adminUpdatePrice(Map<String, String> data) throws SQLException {
        int urunId = parseInt(data.get("urunId"), 0);
        double fiyat = parseDouble(data.get("fiyat"), 0);
        if (urunId <= 0 || fiyat <= 0) return JsonUtil.error("Geçerli fiyat giriniz.");
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("UPDATE urunler SET fiyat = ? WHERE id = ?")) {
            ps.setDouble(1, fiyat);
            ps.setInt(2, urunId);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"guncellendi\":true}");
    }

    private String adminDeleteProduct(Map<String, String> data) throws SQLException {
        int urunId = parseInt(data.get("urunId"), 0);
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("UPDATE urunler SET aktif = 0 WHERE id = ?")) {
            ps.setInt(1, urunId);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"silindi\":true}");
    }

    private String adminAddTone(Map<String, String> data) throws SQLException {
        int urunId = parseInt(data.get("urunId"), 0);
        String tonAdi = data.getOrDefault("tonAdi", "").trim();
        String renkKodu = data.getOrDefault("renkKodu", "#B86F8A").trim();
        int stok = Math.max(0, parseInt(data.get("stok"), 0));
        if (urunId <= 0 || tonAdi.isEmpty()) return JsonUtil.error("Ürün ve ton adı zorunludur.");

        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("INSERT INTO urun_tonlari (urun_id, ton_adi, renk_kodu, stok) VALUES (?, ?, ?, ?)")) {
            ps.setInt(1, urunId);
            ps.setString(2, tonAdi);
            ps.setString(3, renkKodu);
            ps.setInt(4, stok);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"eklendi\":true}");
    }

    private String adminUpdateStock(Map<String, String> data) throws SQLException {
        int tonId = parseInt(data.get("tonId"), 0);
        int stok = Math.max(0, parseInt(data.get("stok"), 0));
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("UPDATE urun_tonlari SET stok = ? WHERE id = ?")) {
            ps.setInt(1, stok);
            ps.setInt(2, tonId);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"guncellendi\":true}");
    }

    private String getAdminOrders() throws SQLException {
        StringBuilder arr = new StringBuilder("[");
        try (Connection conn = Db.getConnection()) {
        Map<Integer, StringBuilder> itemsByOrder = new HashMap<>();
            try (PreparedStatement ips = conn.prepareStatement(
                    "SELECT k.siparis_id, k.urun_adi, k.ton_adi, k.birim_fiyat, k.adet, u.gorsel_yolu " +
                    "FROM siparis_kalemleri k LEFT JOIN urunler u ON k.urun_id = u.id");
                 ResultSet irs = ips.executeQuery()) {
                while (irs.next()) {
                    int sid = irs.getInt("siparis_id");
                    String gorsel = irs.getString("gorsel_yolu");
                    StringBuilder sb = itemsByOrder.computeIfAbsent(sid, k -> new StringBuilder("["));
                    if (sb.length() > 1) sb.append(",");
                    sb.append("{\"urunAdi\":").append(JsonUtil.str(irs.getString("urun_adi")))
                            .append(",\"tonAdi\":").append(JsonUtil.str(irs.getString("ton_adi")))
                            .append(",\"birimFiyat\":").append(irs.getDouble("birim_fiyat"))
                            .append(",\"adet\":").append(irs.getInt("adet"))
                            .append(",\"gorselYolu\":").append(JsonUtil.str(gorsel == null ? "" : gorsel))
                            .append("}");
                }
            }

            String sql = "SELECT s.id, s.toplam_tutar, s.kart_ozeti, s.durum, s.olusturma_tarihi, " +
                         "m.ad, m.soyad, m.telefon, m.adres, y.ad_soyad AS yonetici_ad " +
                         "FROM siparisler s " +
                         "JOIN musteriler m ON s.musteri_id = m.id " +
                         "LEFT JOIN yoneticiler y ON s.son_islem_yonetici_id = y.id " +
                         "ORDER BY s.id DESC";
            try (PreparedStatement ps = conn.prepareStatement(sql); ResultSet rs = ps.executeQuery()) {
                boolean first = true;
                while (rs.next()) {
                    if (!first) arr.append(",");
                    first = false;
                    int sid = rs.getInt("id");
                    String kalemler = itemsByOrder.containsKey(sid) ? itemsByOrder.get(sid).toString() + "]" : "[]";
                    String yoneticiAd = rs.getString("yonetici_ad");
                    arr.append("{")
                            .append("\"id\":").append(sid).append(",")
                            .append("\"musteriAd\":").append(JsonUtil.str(rs.getString("ad") + " " + rs.getString("soyad"))).append(",")
                            .append("\"telefon\":").append(JsonUtil.str(rs.getString("telefon"))).append(",")
                            .append("\"adres\":").append(JsonUtil.str(rs.getString("adres"))).append(",")
                            .append("\"kartOzeti\":").append(JsonUtil.str(rs.getString("kart_ozeti") == null ? "" : rs.getString("kart_ozeti"))).append(",")
                            .append("\"toplamTutar\":").append(rs.getDouble("toplam_tutar")).append(",")
                            .append("\"durum\":").append(JsonUtil.str(rs.getString("durum"))).append(",")
                            .append("\"tarih\":").append(JsonUtil.str(rs.getString("olusturma_tarihi"))).append(",")
                            .append("\"yoneticiAd\":").append(JsonUtil.str(yoneticiAd == null ? "-" : yoneticiAd)).append(",")
                            .append("\"kalemler\":").append(kalemler)
                            .append("}");
                }
            }
        }
        arr.append("]");
        return JsonUtil.ok(arr.toString());
    }

    private String adminUpdateOrderStatus(Map<String, String> data) throws SQLException {
        int siparisId = parseInt(data.get("siparisId"), 0);
        int yoneticiId = parseInt(data.get("yoneticiId"), 0);
        String yeniDurum = data.getOrDefault("durum", "").trim();

        try (Connection conn = Db.getConnection()) {
            conn.setAutoCommit(false);
            try {
                String eskiDurum = null;
                try (PreparedStatement ps = conn.prepareStatement("SELECT durum FROM siparisler WHERE id = ? FOR UPDATE")) {
                    ps.setInt(1, siparisId);
                    try (ResultSet rs = ps.executeQuery()) {
                        if (rs.next()) eskiDurum = rs.getString("durum");
                    }
                }
                if (eskiDurum == null) {
                    conn.rollback();
                    return JsonUtil.error("Sipariş bulunamadı.");
                }

                try (PreparedStatement ups = conn.prepareStatement("UPDATE siparisler SET durum = ?, son_islem_yonetici_id = ? WHERE id = ?")) {
                    ups.setString(1, yeniDurum);
                    if (yoneticiId > 0) ups.setInt(2, yoneticiId);
                    else ups.setNull(2, Types.INTEGER);
                    ups.setInt(3, siparisId);
                    ups.executeUpdate();
                }

                if (!"İptal Edildi".equals(eskiDurum) && "İptal Edildi".equals(yeniDurum)) {
                    restoreOrderStock(conn, siparisId);
                }

                conn.commit();
                return JsonUtil.ok("{\"guncellendi\":true}");
            } catch (Exception ex) {
                conn.rollback();
                throw ex;
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }

    private String getAdminCoupons() throws SQLException {
        StringBuilder arr = new StringBuilder("[");
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("SELECT id, kod, indirim_orani, aktif FROM kuponlar ORDER BY id DESC");
             ResultSet rs = ps.executeQuery()) {
            boolean first = true;
            while (rs.next()) {
                if (!first) arr.append(",");
                first = false;
                arr.append("{\"id\":").append(rs.getInt("id"))
                        .append(",\"kod\":").append(JsonUtil.str(rs.getString("kod")))
                        .append(",\"indirimOrani\":").append(rs.getInt("indirim_orani"))
                        .append(",\"aktif\":").append(rs.getInt("aktif") == 1).append("}");
            }
        }
        arr.append("]");
        return JsonUtil.ok(arr.toString());
    }

    private String adminAddCoupon(Map<String, String> data) throws SQLException {
        String kod = data.getOrDefault("kod", "").trim().toUpperCase(Locale.ROOT);
        int oran = parseInt(data.get("indirimOrani"), 0);
        if (kod.isEmpty() || oran <= 0 || oran > 90) {
            return JsonUtil.error("Geçerli bir kupon kodu ve %1-%90 arası indirim oranı giriniz.");
        }
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("INSERT INTO kuponlar (kod, indirim_orani, aktif) VALUES (?, ?, 1)")) {
            ps.setString(1, kod);
            ps.setInt(2, oran);
            ps.executeUpdate();
        } catch (SQLIntegrityConstraintViolationException ex) {
            return JsonUtil.error("Bu kupon kodu zaten mevcut.");
        }
        return JsonUtil.ok("{\"eklendi\":true}");
    }

    private String adminToggleCoupon(Map<String, String> data) throws SQLException {
        int id = parseInt(data.get("kuponId"), 0);
        boolean aktif = "true".equals(data.get("aktif")) || "1".equals(data.get("aktif"));
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("UPDATE kuponlar SET aktif = ? WHERE id = ?")) {
            ps.setInt(1, aktif ? 1 : 0);
            ps.setInt(2, id);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"guncellendi\":true}");
    }

    private String adminDeleteCoupon(Map<String, String> data) throws SQLException {
        int id = parseInt(data.get("kuponId"), 0);
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("DELETE FROM kuponlar WHERE id = ?")) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"silindi\":true}");
    }

    private String getAdminCustomers() throws SQLException {
        StringBuilder arr = new StringBuilder("[");
        String sql = "SELECT m.id, m.ad, m.soyad, m.telefon, m.email, m.adres, " +
                     "m.kart_sahibi, m.kart_numarasi, m.sifre_hash, " +
                     "COUNT(s.id) AS siparis_sayisi, " +
                     "COALESCE(SUM(CASE WHEN s.durum != 'İptal Edildi' THEN s.toplam_tutar ELSE 0 END), 0) AS toplam_harcama " +
                     "FROM musteriler m " +
                     "LEFT JOIN siparisler s ON m.id = s.musteri_id " +
                     "GROUP BY m.id, m.ad, m.soyad, m.telefon, m.email, m.adres, m.kart_sahibi, m.kart_numarasi, m.sifre_hash " +
                     "ORDER BY m.id DESC";
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            boolean first = true;
            while (rs.next()) {
                if (!first) arr.append(",");
                first = false;
                String sifreHash = rs.getString("sifre_hash");
                String kisaHash = (sifreHash != null && sifreHash.length() >= 10)
                        ? sifreHash.substring(0, 10) + "..."
                        : "••••••••";
                arr.append("{")
                        .append("\"id\":").append(rs.getInt("id")).append(",")
                        .append("\"adSoyad\":").append(JsonUtil.str(rs.getString("ad") + " " + rs.getString("soyad"))).append(",")
                        .append("\"telefon\":").append(JsonUtil.str(rs.getString("telefon"))).append(",")
                        .append("\"email\":").append(JsonUtil.str(rs.getString("email"))).append(",")
                        .append("\"adres\":").append(JsonUtil.str(rs.getString("adres"))).append(",")
                        .append("\"kartSahibi\":").append(JsonUtil.str(rs.getString("kart_sahibi"))).append(",")
                        .append("\"kartMaskeli\":").append(JsonUtil.str(maskCard(rs.getString("kart_numarasi")))).append(",")
                        .append("\"sifreHashOnizleme\":").append(JsonUtil.str(kisaHash)).append(",")
                        .append("\"siparisSayisi\":").append(rs.getInt("siparis_sayisi")).append(",")
                        .append("\"toplamHarcama\":").append(rs.getDouble("toplam_harcama"))
                        .append("}");
            }
        }
        arr.append("]");
        return JsonUtil.ok(arr.toString());
    }

    private String adminResetCustomerPassword(Map<String, String> data) throws SQLException {
        int musteriId = parseInt(data.get("musteriId"), 0);
        String yeniSifre = data.getOrDefault("yeniSifre", "").trim();
        if (musteriId <= 0 || yeniSifre.length() < 4) {
            return JsonUtil.error("Yeni şifre en az 4 karakter olmalıdır.");
        }
        String hash = SecurityUtil.sha256(yeniSifre);
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("UPDATE musteriler SET sifre_hash = ? WHERE id = ?")) {
            ps.setString(1, hash);
            ps.setInt(2, musteriId);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"guncellendi\":true}");
    }

    // ------------------- YARDIMCI METOTLAR -------------------

    private String maskCard(String kartNo) {
        if (kartNo == null) return "****";
        String digits = kartNo.replaceAll("[^0-9]", "");
        if (digits.length() < 4) return "****";
        return "**** **** **** " + digits.substring(digits.length() - 4);
    }

    private String readBody(HttpExchange exchange) throws IOException {
        try (InputStream is = exchange.getRequestBody()) {
            return new String(is.readAllBytes(), StandardCharsets.UTF_8);
        }
    }

    private void sendResponse(HttpExchange exchange, int status, String json) throws IOException {
        byte[] bytes = json.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().set("Content-Type", "application/json; charset=utf-8");
        exchange.getResponseHeaders().set("Access-Control-Allow-Origin", "*");
        exchange.getResponseHeaders().set("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        exchange.getResponseHeaders().set("Access-Control-Allow-Headers", "Content-Type");
        exchange.sendResponseHeaders(status, bytes.length == 0 ? -1 : bytes.length);
        if (bytes.length > 0) {
            try (OutputStream os = exchange.getResponseBody()) {
                os.write(bytes);
            }
        }
    }

    private Map<String, String> parseQuery(String raw) {
        Map<String, String> map = new HashMap<>();
        if (raw == null || raw.isEmpty()) return map;
        for (String pair : raw.split("&")) {
            String[] kv = pair.split("=", 2);
            if (kv.length == 2) {
                map.put(URLDecoder.decode(kv[0], StandardCharsets.UTF_8),
                        URLDecoder.decode(kv[1], StandardCharsets.UTF_8));
            }
        }
        return map;
    }

    private int parseInt(String s, int def) {
        try { return Integer.parseInt(s.trim()); } catch (Exception e) { return def; }
    }

    private double parseDouble(String s, double def) {
        try { return Double.parseDouble(s.trim().replace(",", ".")); } catch (Exception e) { return def; }
    }


    // ------------------- YÖNETİCİ GÖRSEL YÜKLEME -------------------

    private String adminUploadProductImage(HttpExchange exchange, Map<String, String> query) throws IOException, SQLException {
        int urunId = parseInt(query.get("urunId"), 0);
        if (urunId <= 0) return JsonUtil.error("Geçersiz ürün ID.");

        byte[] bytes;
        try (InputStream is = exchange.getRequestBody()) {
            bytes = is.readAllBytes();
        }
        if (bytes.length == 0) return JsonUtil.error("Dosya boş veya seçilmedi.");
        if (bytes.length > 10 * 1024 * 1024) return JsonUtil.error("Görsel en fazla 10 MB olabilir.");

        String ext = detectImageExt(bytes);
        if (ext == null) {
            return JsonUtil.error("Yalnızca JPG, PNG veya WEBP formatında görsel yükleyebilirsiniz.");
        }
        return saveProductImageBytes(urunId, bytes, ext);
    }

    private String adminSaveProductImageFromUrl(int urunId, String rawUrl) throws SQLException {
        if (urunId <= 0) return JsonUtil.error("Geçersiz ürün ID.");
        if (rawUrl == null || rawUrl.isEmpty()) return JsonUtil.error("Lütfen bir resim linki yapıştırın.");

        String url = rawUrl.trim();
        if (url.startsWith("data:image/")) {
            int comma = url.indexOf(',');
            if (comma <= 0) return JsonUtil.error("Geçersiz görsel verisi.");
            try {
                byte[] bytes = Base64.getDecoder().decode(url.substring(comma + 1).replaceAll("\\s+", ""));
                String ext = detectImageExt(bytes);
                if (ext == null) return JsonUtil.error("Desteklenmeyen format (JPG, PNG veya WEBP kullanın).");
                return saveProductImageBytes(urunId, bytes, ext);
            } catch (Exception e) {
                return JsonUtil.error("Base64 görsel çözümlenemedi.");
            }
        }

        if (!url.startsWith("http://") && !url.startsWith("https://")) {
            return JsonUtil.error("Link http:// veya https:// ile başlamalıdır.");
        }

        try {
            URI uri = URI.create(url);
            String origin = uri.getScheme() + "://" + uri.getHost() + "/";
            HttpClient client = HttpClient.newBuilder()
                    .followRedirects(HttpClient.Redirect.NORMAL)
                    .connectTimeout(Duration.ofSeconds(10))
                    .build();
            HttpRequest req = HttpRequest.newBuilder()
                    .uri(uri)
                    .timeout(Duration.ofSeconds(15))
                    .header("User-Agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36")
                    .header("Accept", "image/avif,image/webp,image/png,image/jpeg,*/*;q=0.8")
                    .header("Referer", origin)
                    .GET()
                    .build();

            HttpResponse<byte[]> resp = client.send(req, HttpResponse.BodyHandlers.ofByteArray());
            if (resp.statusCode() != 200) {
                return JsonUtil.error("Site görsele izin vermedi (Kod: " + resp.statusCode() + "). Resmi bilgisayara indirip 'Dosya Seç' ile yükleyin.");
            }
            byte[] bytes = resp.body();
            if (bytes == null || bytes.length < 300) {
                return JsonUtil.error("İndirilen görsel boş veya çok küçük.");
            }
            String ext = detectImageExt(bytes);
            if (ext == null) {
                return JsonUtil.error("Bu link doğrudan JPG/PNG/WEBP resim dosyası değil (site koruma sayfası döndürmüş olabilir). Resmi indirip 'Dosya Seç' ile yükleyin.");
            }
            return saveProductImageBytes(urunId, bytes, ext);
        } catch (Exception e) {
            return JsonUtil.error("Görsel indirilemedi: " + e.getMessage());
        }
    }

    private String saveProductImageBytes(int urunId, byte[] bytes, String ext) throws IOException, SQLException {
        Path assetsDir = Paths.get("web", "assets").toAbsolutePath().normalize();
        Files.createDirectories(assetsDir);

        for (String oldExt : new String[]{"jpg", "jpeg", "png", "webp"}) {
            Files.deleteIfExists(assetsDir.resolve("urun" + urunId + "." + oldExt));
        }

        String fileName = "urun" + urunId + "." + ext;
        Files.write(assetsDir.resolve(fileName), bytes);

        String dbPath = "assets/" + fileName + "?v=" + System.currentTimeMillis();
        try (Connection conn = Db.getConnection();
             PreparedStatement ps = conn.prepareStatement("UPDATE urunler SET gorsel_yolu = ? WHERE id = ?")) {
            ps.setString(1, dbPath);
            ps.setInt(2, urunId);
            ps.executeUpdate();
        }
        return JsonUtil.ok("{\"gorselYolu\":" + JsonUtil.str(dbPath) + "}");
    }

    private String detectImageExt(byte[] b) {
        if (b.length >= 8 && (b[0] & 0xFF) == 0x89 && b[1] == 'P' && b[2] == 'N' && b[3] == 'G') {
            return "png";
        }
        if (b.length >= 3 && (b[0] & 0xFF) == 0xFF && (b[1] & 0xFF) == 0xD8 && (b[2] & 0xFF) == 0xFF) {
            return "jpg";
        }
        if (b.length >= 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F'
                && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P') {
            return "webp";
        }
        return null;
    }
}