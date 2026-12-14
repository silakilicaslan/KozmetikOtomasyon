DROP DATABASE IF EXISTS kozmetik_db;
CREATE DATABASE kozmetik_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE kozmetik_db;

CREATE TABLE yoneticiler (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ad_soyad VARCHAR(100) NOT NULL,
  kullanici_kodu VARCHAR(50) NOT NULL UNIQUE,
  sifre_hash VARCHAR(64) NOT NULL
);

CREATE TABLE musteriler (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ad VARCHAR(60) NOT NULL,
  soyad VARCHAR(60) NOT NULL,
  telefon VARCHAR(20) NOT NULL UNIQUE,
  email VARCHAR(120) NOT NULL UNIQUE,
  adres TEXT NOT NULL,
  kart_sahibi VARCHAR(100) NOT NULL,
  kart_numarasi VARCHAR(25) NOT NULL,
  kart_skt VARCHAR(10) NOT NULL,
  kart_cvv VARCHAR(5) NOT NULL,
  sifre_hash VARCHAR(64) NOT NULL,
  kayit_tarihi TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE kategoriler (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ad VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE markalar (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ad VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE urunler (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ad VARCHAR(150) NOT NULL,
  marka_id INT NOT NULL,
  kategori_id INT NOT NULL,
  fiyat DECIMAL(10,2) NOT NULL,
  puan DECIMAL(2,1) NOT NULL DEFAULT 4.8,
  gorsel_yolu VARCHAR(255) DEFAULT '',
  cok_satan TINYINT(1) NOT NULL DEFAULT 0,
  aktif TINYINT(1) NOT NULL DEFAULT 1,
  FOREIGN KEY (marka_id) REFERENCES markalar(id),
  FOREIGN KEY (kategori_id) REFERENCES kategoriler(id)
);

CREATE TABLE urun_tonlari (
  id INT AUTO_INCREMENT PRIMARY KEY,
  urun_id INT NOT NULL,
  ton_adi VARCHAR(80) NOT NULL,
  renk_kodu VARCHAR(20) NOT NULL DEFAULT '#B86F8A',
  stok INT NOT NULL DEFAULT 0,
  FOREIGN KEY (urun_id) REFERENCES urunler(id) ON DELETE CASCADE
);

CREATE TABLE kampanyalar (
  id INT AUTO_INCREMENT PRIMARY KEY,
  baslik VARCHAR(120) NOT NULL,
  alt_baslik VARCHAR(200) NOT NULL,
  gorsel_yolu VARCHAR(255) DEFAULT '',
  arka_plan_renk VARCHAR(100) DEFAULT 'linear-gradient(135deg, #4C2248, #B86F8A)',
  sira INT NOT NULL DEFAULT 1
);

CREATE TABLE favoriler (
  id INT AUTO_INCREMENT PRIMARY KEY,
  musteri_id INT NOT NULL,
  urun_id INT NOT NULL,
  UNIQUE KEY uk_fav (musteri_id, urun_id),
  FOREIGN KEY (musteri_id) REFERENCES musteriler(id) ON DELETE CASCADE,
  FOREIGN KEY (urun_id) REFERENCES urunler(id) ON DELETE CASCADE
);

CREATE TABLE sepet (
  id INT AUTO_INCREMENT PRIMARY KEY,
  musteri_id INT NOT NULL,
  urun_id INT NOT NULL,
  ton_id INT NOT NULL,
  adet INT NOT NULL DEFAULT 1,
  secili TINYINT(1) NOT NULL DEFAULT 1,
  UNIQUE KEY uk_sepet (musteri_id, urun_id, ton_id),
  FOREIGN KEY (musteri_id) REFERENCES musteriler(id) ON DELETE CASCADE,
  FOREIGN KEY (urun_id) REFERENCES urunler(id) ON DELETE CASCADE,
  FOREIGN KEY (ton_id) REFERENCES urun_tonlari(id) ON DELETE CASCADE
);

CREATE TABLE kuponlar (
  id INT AUTO_INCREMENT PRIMARY KEY,
  kod VARCHAR(40) NOT NULL UNIQUE,
  indirim_orani INT NOT NULL,
  aktif TINYINT(1) NOT NULL DEFAULT 1
);

CREATE TABLE siparisler (
  id INT AUTO_INCREMENT PRIMARY KEY,
  musteri_id INT NOT NULL,
  kupon_kodu VARCHAR(40) DEFAULT NULL,
  ara_toplam DECIMAL(10,2) NOT NULL,
  indirim_tutari DECIMAL(10,2) NOT NULL DEFAULT 0,
  toplam_tutar DECIMAL(10,2) NOT NULL,
  kart_ozeti VARCHAR(30) DEFAULT '',
  durum VARCHAR(50) NOT NULL DEFAULT 'Onay Bekliyor',
  son_islem_yonetici_id INT DEFAULT NULL,
  olusturma_tarihi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (musteri_id) REFERENCES musteriler(id),
  FOREIGN KEY (son_islem_yonetici_id) REFERENCES yoneticiler(id)
);

CREATE TABLE siparis_kalemleri (
  id INT AUTO_INCREMENT PRIMARY KEY,
  siparis_id INT NOT NULL,
  urun_id INT NOT NULL,
  ton_id INT NOT NULL,
  urun_adi VARCHAR(150) NOT NULL,
  ton_adi VARCHAR(80) NOT NULL,
  birim_fiyat DECIMAL(10,2) NOT NULL,
  adet INT NOT NULL,
  FOREIGN KEY (siparis_id) REFERENCES siparisler(id) ON DELETE CASCADE
);

-- 30 Makyaj Kategorisi
INSERT INTO kategoriler (id, ad) VALUES
(1, 'Makyaj Bazı (Primer)'),
(2, 'Fondöten'),
(3, 'Renkli Nemlendirici (Skin Tint)'),
(4, 'BB Krem'),
(5, 'CC Krem'),
(6, 'Renk Düzenleyici (Color Corrector)'),
(7, 'Kapatıcı (Concealer)'),
(8, 'Sabitleyici Pudra'),
(9, 'Kontür'),
(10, 'Bronzer'),
(11, 'Allık'),
(12, 'Aydınlatıcı (Highlighter)'),
(13, 'Makyaj Sabitleme Spreyi'),
(14, 'Far Paleti (Göz Farı)'),
(15, 'Tekli & Likit Göz Farı'),
(16, 'Maskara'),
(17, 'Eyeliner'),
(18, 'Göz Kalemi'),
(19, 'Takma Kirpik & Kirpik Kıvırıcı'),
(20, 'Kaş Kalemi'),
(21, 'Kaş Sabitleyici / Jeli'),
(22, 'Ruj'),
(23, 'Dudak Kalemi'),
(24, 'Dudak Parlatıcısı (Lip Gloss)'),
(25, 'Dudak Yağı & Balmı (Lip Oil / Balm)'),
(26, 'Dudak & Yanak Renklendirici (Tint)'),
(27, 'Makyaj Süngeri (Beauty Blender)'),
(28, 'Pudra Pufu (Powder Puff)'),
(29, 'Yüz Fırçaları (Fondöten, Pudra, Allık)'),
(30, 'Göz Fırçaları & Fırça Setleri');

-- 15 Popüler Marka
INSERT INTO markalar (id, ad) VALUES
(1, 'MAC'),
(2, 'NARS'),
(3, 'Rare Beauty'),
(4, 'Fenty Beauty'),
(5, 'Charlotte Tilbury'),
(6, 'Kiko Milano'),
(7, 'NYX Professional Makeup'),
(8, 'Maybelline'),
(9, 'L''Oréal Paris'),
(10, 'Dior'),
(11, 'Yves Saint Laurent (YSL)'),
(12, 'Chanel'),
(13, 'Lancôme'),
(14, 'Estée Lauder'),
(15, 'Giorgio Armani Beauty');

-- Kayan Reklamlar
INSERT INTO kampanyalar (id, baslik, alt_baslik, gorsel_yolu, arka_plan_renk, sira) VALUES
(1, 'Duskino Gece Işıltısı', 'Dior & YSL Dudak Serilerinde Özel Seçki', 'assets/kampanya1.jpg', 'linear-gradient(135deg, #4C2248, #B86F8A)', 1),
(2, 'Kusursuz Ten İkonları', 'Armani Luminous Silk ve NARS Kapatıcıda Avantaj', 'assets/kampanya2.jpg', 'linear-gradient(135deg, #3A1837, #8B4A6E)', 2),
(3, 'Sepette Hoş Geldin Fırsatı', 'DUSKINO20 Kodu ile Tüm Seçili Ürünlerde %20 İndirim', 'assets/kampanya3.jpg', 'linear-gradient(135deg, #5C2955, #C7829B)', 3),
(4, 'Lüks Göz & Kirpik Koleksiyonu', 'YSL Lash Clash ve Maybelline İle Çarpıcı Bakışlar', 'assets/kampanya4.jpg', 'linear-gradient(135deg, #2D152B, #7D446B)', 4),
(5, 'Profesyonel Fırça & Süngerler', 'Kusursuz Uygulama İçin Yeni Nesil Aksesuarlar', 'assets/kampanya5.jpg', 'linear-gradient(135deg, #68335E, #B86F8A)', 5);

-- Çok Satanlar + diğer
INSERT INTO urunler (id, ad, marka_id, kategori_id, fiyat, puan, gorsel_yolu, cok_satan) VALUES
(1, 'Dior Addict Lip Glow Oil', 10, 25, 2700.00, 4.9, 'assets/urun1.jpg', 1),
(2, 'Soft Pinch Likit Allık', 3, 11, 2390.00, 4.9, 'assets/urun2.jpg', 1),
(3, 'Gloss Bomb Heat Dudak Parlatıcısı', 4, 24, 2390.00, 4.8, 'assets/urun3.jpg', 1),
(4, 'Hollywood Flawless Filter', 5, 1, 3990.00, 4.9, 'assets/urun4.jpg', 1),
(5, 'Luminous Silk Fondöten', 15, 2, 4550.00, 4.9, 'assets/urun5.jpg', 1),
(6, 'Les Beiges Cream-Gel Bronzer', 12, 10, 3500.00, 4.8, 'assets/urun6.jpg', 1),
(7, 'Radiant Creamy Kapatıcı', 2, 7, 3690.00, 4.9, 'assets/urun7.jpg', 1),
(8, 'Lash Clash Hacim Maskara', 11, 16, 3150.00, 4.8, 'assets/urun8.jpg', 1),
(9, 'MACximal Silky Matte Ruj', 1, 22, 1699.00, 4.9, 'assets/urun9.jpg', 1),
(10, '3D Hydra Lip Gloss', 6, 24, 1399.00, 4.8, 'assets/urun10.jpg', 1),
(11, 'Lash Sensational Sky High Maskara', 8, 16, 599.00, 4.7, 'assets/urun11.jpg', 1),
(12, 'Epic Ink Waterproof Eyeliner', 7, 17, 499.00, 4.8, 'assets/urun12.jpg', 1),
(13, 'True Match Nude Plumping Tinted Serum', 9, 3, 749.00, 4.7, 'assets/urun13.jpg', 1),
(14, 'Double Wear Stay-in-Place BB Krem', 14, 4, 2450.00, 4.7, 'assets/urun14.jpg', 1),
(15, 'CC Cream Complete Correction SPF 50', 12, 5, 3850.00, 4.8, 'assets/urun15.jpg', 1),

(16, 'Pro Fix Stick Renk Düzenleyici', 7, 6, 549.00, 4.6, 'assets/urun16.jpg', 0),
(17, 'Airbrush Flawless Finish Sabitleyici Pudra', 5, 8, 2950.00, 4.9, 'assets/urun17.jpg', 0),
(18, 'Match Stix Matte Contour Skinstick', 4, 9, 2190.00, 4.7, 'assets/urun18.jpg', 0),
(19, 'Positive Light Silky Touch Aydınlatıcı', 3, 12, 2150.00, 4.8, 'assets/urun19.jpg', 0),
(20, 'Fix+ Stay Over Makyaj Sabitleme Spreyi', 1, 13, 1850.00, 4.8, 'assets/urun20.jpg', 0),
(21, 'Couture Mini Clutch Far Paleti', 11, 14, 3990.00, 4.9, 'assets/urun21.jpg', 0),
(22, 'Eye Tint Likit Göz Farı', 15, 15, 2350.00, 4.8, 'assets/urun22.jpg', 0),
(23, 'Le Crayon Khôl Göz Kalemi', 13, 18, 1650.00, 4.7, 'assets/urun23.jpg', 0),
(24, 'Full Lash Curler & Kirpik Seti', 1, 19, 1490.00, 4.6, 'assets/urun24.jpg', 0),
(25, 'Express Brow Ultra Slim Kaş Kalemi', 8, 20, 429.00, 4.6, 'assets/urun25.jpg', 0),
(26, 'The Brow Glue Şekillendirici Kaş Jeli', 7, 21, 489.00, 4.7, 'assets/urun26.jpg', 0),
(27, 'Creamy Comfort Dudak Kalemi', 6, 23, 599.00, 4.7, 'assets/urun27.jpg', 0),
(28, 'Dior Addict Lip Tattoo Tint', 10, 26, 2490.00, 4.8, 'assets/urun28.jpg', 0),
(29, 'Precision Makeup Sponge 100 Sünger', 4, 27, 1150.00, 4.7, 'assets/urun29.jpg', 0),
(30, 'Always an Optimist Kadife Pudra Pufu', 3, 28, 990.00, 4.6, 'assets/urun30.jpg', 0),
(31, 'Sculpting Foundation Yüz Fırçası', 14, 29, 2650.00, 4.8, 'assets/urun31.jpg', 0),
(32, 'Precision Göz Fırçaları 3''lü Set', 13, 30, 3100.00, 4.8, 'assets/urun32.jpg', 0);

-- Ton ve Stok
INSERT INTO urun_tonlari (urun_id, ton_adi, renk_kodu, stok) VALUES
(1, '015 Cherry', '#C82538', 14),
(1, '001 Pink', '#F5BACB', 18),
(1, '012 Rosewood', '#B66F75', 9),
(2, 'Happy (Soğuk Pembe)', '#E25E84', 16),
(2, 'Hope (Nude Gül)', '#CC7A7A', 12),
(2, 'Joy (Şeftali)', '#EA7763', 4),
(3, 'Hot Chocolit', '#6D4339', 15),
(3, 'Fu$$y', '#D98E96', 11),
(3, 'Fenty Glow', '#C67B6B', 13),
(4, '1 Fair', '#F5E1D3', 10),
(4, '2.5 Fair/Medium', '#E9C5AD', 14),
(4, '4 Medium', '#D4A582', 7),
(5, '2 Fair', '#F3D8C6', 9),
(5, '4 Light Golden', '#E7C19D', 11),
(5, '7.5 Medium', '#C99B75', 6),
(6, 'Soleil Tan Bronze', '#B98562', 12),
(6, 'Medium Bronze', '#9E6847', 8),
(6, 'Deep Bronze', '#7B4D35', 3),
(7, 'Vanilla', '#F4DAC8', 15),
(7, 'Custard', '#E8C2A0', 11),
(7, 'Macadamia', '#DBAE86', 7),
(8, '01 Noir (Siyah)', '#141414', 20),
(8, '02 Unapologetic Brown', '#432B23', 9),
(9, 'Ruby Woo', '#B11226', 14),
(9, 'Velvet Teddy', '#B8786A', 17),
(9, 'Hot Girl Pink', '#D84E89', 10),
(10, '17 Pearly Mauve', '#C58A9D', 22),
(10, '20 Chestnut', '#8B584C', 13),
(10, '01 Clear', '#F6EFF4', 19),
(11, 'Very Black', '#101010', 25),
(11, 'Cosmic Black', '#1D1A24', 14),
(12, 'Black (Siyah)', '#0F0F0F', 21),
(12, 'Dark Chocolate', '#3E2720', 11),
(13, '0.5-2 Very Light', '#F5DDD0', 14),
(13, '2-3 Light', '#EBC7B2', 12),
(14, '01 Light', '#EBD0BC', 10),
(14, '02 Medium', '#D6B092', 8),
(15, '10 Beige', '#EDD3BF', 9),
(15, '20 Beige', '#DEC0A8', 7),
(16, '02 Pink (Göz Altı)', '#F2A7B0', 16),
(16, '04 Green (Kızarıklık)', '#A3C9A8', 12),
(17, '1 Fair', '#F5E0CF', 13),
(17, '2 Medium', '#E6C2A3', 9),
(18, 'Amber (Soğuk Kontür)', '#8C7466', 11),
(18, 'Mocha', '#755342', 8),
(19, 'Enlighten (Şampanya)', '#F6E5D4', 15),
(19, 'Exhilarate (Altın)', '#EED0A7', 10),
(20, '100 ml Şeffaf', '#EAE3EB', 18),
(21, '100 Stora Dolls', '#9E736D', 9),
(21, '400 Babylone Roses', '#A14E65', 7),
(22, '9 Cold Copper', '#B37E6E', 12),
(22, '11 Bronze', '#8F624D', 10),
(23, '01 Noir', '#161616', 15),
(23, '02 Brun', '#4F352B', 11),
(24, 'Siyah / Doğal Hacim', '#211A20', 14),
(25, 'Medium Brown', '#5C4337', 18),
(25, 'Dark Brown', '#3B2921', 15),
(26, 'Transparent (Şeffaf)', '#EFEAEF', 24),
(27, '302 Gül Kurusu', '#A95C68', 20),
(27, '314 Sıcak Nude', '#9C6859', 16),
(28, '541 Natural Sienna', '#9F4B47', 11),
(28, '351 Natural Nude', '#BA737B', 13),
(29, 'Gül Kurusu Sünger', '#C98A9E', 22),
(30, 'Mürdüm Kadife Puf', '#6E3B63', 19),
(31, 'Siyah & Gold Sap', '#2A2126', 10),
(32, '3''lü Göz Seti', '#4C2248', 12);

-- Kuponlar
INSERT INTO kuponlar (kod, indirim_orani, aktif) VALUES
('DUSKINO20', 20, 1),
('GUZELLIK10', 10, 1);






USE kozmetik_db;

-- 157 Yeni Ürün (ID: 33 - 189)
INSERT INTO urunler (id, ad, marka_id, kategori_id, fiyat, puan, gorsel_yolu, cok_satan) VALUES
-- 1: Makyaj Bazı (Primer)
(33, 'Backstage Face & Body Primer', 10, 1, 2450.00, 4.8, 'assets/urun33.jpg', 0),
(34, 'Touche Éclat Blur Primer', 11, 1, 2850.00, 4.8, 'assets/urun34.jpg', 0),
(35, 'Luminous Silk Hydrating Primer', 15, 1, 2990.00, 4.8, 'assets/urun35.jpg', 0),
(36, 'Futurist Aqua Brilliance Primer', 14, 1, 2350.00, 4.7, 'assets/urun36.jpg', 0),
(37, 'La Base Pro Makyaj Bazı', 13, 1, 2290.00, 4.7, 'assets/urun37.jpg', 0),
(38, 'Strobe Cream Aydınlatıcı Baz', 1, 1, 1890.00, 4.8, 'assets/urun38.jpg', 0),
(39, 'Always an Optimist Illuminating Primer', 3, 1, 1650.00, 4.7, 'assets/urun39.jpg', 0),
(40, 'Pro Filt''r Instant Retouch Primer', 4, 1, 1950.00, 4.7, 'assets/urun40.jpg', 0),
(41, 'The Marshmellow Smoothing Primer', 7, 1, 699.00, 4.6, 'assets/urun41.jpg', 0),

-- 2: Fondöten
(42, 'Forever Skin Glow Fondöten', 10, 2, 3450.00, 4.9, 'assets/urun42.jpg', 0),
(43, 'All Hours Luminous Matte Fondöten', 11, 2, 3650.00, 4.8, 'assets/urun43.jpg', 0),
(44, 'Ultra Le Teint Fondöten', 12, 2, 3950.00, 4.8, 'assets/urun44.jpg', 0),
(45, 'Double Wear Stay-in-Place Fondöten', 14, 2, 3290.00, 4.9, 'assets/urun45.jpg', 0),
(46, 'Teint Idole Ultra Wear Fondöten', 13, 2, 3190.00, 4.8, 'assets/urun46.jpg', 0),
(47, 'Beautiful Skin Fondöten', 5, 2, 3100.00, 4.7, 'assets/urun47.jpg', 0),
(48, 'Light Reflecting Fondöten', 2, 2, 2950.00, 4.8, 'assets/urun48.jpg', 0),
(49, 'Studio Fix Fluid SPF 15 Fondöten', 1, 2, 2190.00, 4.8, 'assets/urun49.jpg', 0),
(50, 'Pro Filt''r Soft Matte Fondöten', 4, 2, 2290.00, 4.7, 'assets/urun50.jpg', 0),

-- 3: Renkli Nemlendirici (Skin Tint)
(51, 'Les Beiges Water-Fresh Tint', 12, 3, 3750.00, 4.8, 'assets/urun51.jpg', 0),
(52, 'Pure Radiant Tinted Moisturizer', 2, 3, 2450.00, 4.7, 'assets/urun52.jpg', 0),
(53, 'Positive Light Tinted Moisturizer', 3, 3, 1890.00, 4.7, 'assets/urun53.jpg', 0),
(54, 'Eaze Drop Blurring Skin Tint', 4, 3, 1950.00, 4.8, 'assets/urun54.jpg', 0),

-- 4: BB Krem
(55, 'Diorskin Forever Skin Veil BB', 10, 4, 2890.00, 4.7, 'assets/urun55.jpg', 0),
(56, 'Daily Protection BB Cream SPF 30', 6, 4, 690.00, 4.6, 'assets/urun56.jpg', 0),
(57, 'Dream Fresh BB Cream', 8, 4, 429.00, 4.5, 'assets/urun57.jpg', 0),

-- 5: CC Krem
(58, 'Skin Trainer CC Blur Krem', 6, 5, 890.00, 4.6, 'assets/urun58.jpg', 0),
(59, 'C''est Magic CC Krem Kızarıklık Karşıtı', 9, 5, 599.00, 4.6, 'assets/urun59.jpg', 0),
(60, 'Absolue Precious Cells CC Cream', 13, 5, 3450.00, 4.8, 'assets/urun60.jpg', 0),

-- 6: Renk Düzenleyici (Color Corrector)
(61, 'Radiant Creamy Color Corrector', 2, 6, 1790.00, 4.7, 'assets/urun61.jpg', 0),
(62, 'Magic Vanish Color Corrector', 5, 6, 2050.00, 4.8, 'assets/urun62.jpg', 0),
(63, 'Bright Fix Eye Brightener Corrector', 4, 6, 1450.00, 4.7, 'assets/urun63.jpg', 0),

-- 7: Kapatıcı (Concealer)
(64, 'Forever Skin Correct Kapatıcı', 10, 7, 2390.00, 4.9, 'assets/urun64.jpg', 0),
(65, 'Touche Éclat Aydınlatıcı Kapatıcı', 11, 7, 2290.00, 4.8, 'assets/urun65.jpg', 0),
(66, 'Luminous Silk Kapatıcı', 15, 7, 2590.00, 4.8, 'assets/urun66.jpg', 0),
(67, 'Double Wear Radiant Kapatıcı', 14, 7, 2150.00, 4.7, 'assets/urun67.jpg', 0),
(68, 'Teint Idole Ultra Wear Care & Glow Kapatıcı', 13, 7, 1990.00, 4.7, 'assets/urun68.jpg', 0),
(69, 'Beautiful Skin Radiant Kapatıcı', 5, 7, 2190.00, 4.8, 'assets/urun69.jpg', 0),
(70, 'Studio Fix 24-Hour Smooth Wear Kapatıcı', 1, 7, 1490.00, 4.7, 'assets/urun70.jpg', 0),
(71, 'Bare With Me Concealer Serum', 7, 7, 549.00, 4.8, 'assets/urun71.jpg', 0),
(72, 'Instant Anti Age Eraser Kapatıcı', 8, 7, 449.00, 4.8, 'assets/urun72.jpg', 0),

-- 8: Sabitleyici Pudra
(73, 'Poudre Universelle Libre Pudra', 12, 8, 3290.00, 4.9, 'assets/urun73.jpg', 0),
(74, 'Light Reflecting Setting Powder', 2, 8, 2290.00, 4.8, 'assets/urun74.jpg', 0),
(75, 'Studio Fix Pro Set + Blur Pudra', 1, 8, 1790.00, 4.7, 'assets/urun75.jpg', 0),
(76, 'Pro Filt''r Instant Retouch Setting Powder', 4, 8, 2090.00, 4.8, 'assets/urun76.jpg', 0),

-- 9: Kontür
(77, 'Hollywood Contour Wand', 5, 9, 2390.00, 4.8, 'assets/urun77.jpg', 0),
(78, 'Backstage Contour Palette', 10, 9, 2950.00, 4.7, 'assets/urun78.jpg', 0),
(79, 'Sculpting Stick Kontür', 6, 9, 649.00, 4.6, 'assets/urun79.jpg', 0),
(80, 'Wonder Stick Dual-Ended Kontür', 7, 9, 629.00, 4.7, 'assets/urun80.jpg', 0),

-- 10: Bronzer
(81, 'Laguna Bronzing Cream', 2, 10, 2390.00, 4.9, 'assets/urun81.jpg', 0),
(82, 'Airbrush Bronzer', 5, 10, 2890.00, 4.8, 'assets/urun82.jpg', 0),
(83, 'Warm Wishes Effortless Bronzer Stick', 3, 10, 1590.00, 4.8, 'assets/urun83.jpg', 0),
(84, 'Buttermelt Bronzer', 7, 10, 579.00, 4.7, 'assets/urun84.jpg', 0),

-- 11: Allık
(85, 'Rosy Glow Allık', 10, 11, 2450.00, 4.9, 'assets/urun85.jpg', 0),
(86, 'Make Me Blush Likit Allık', 11, 11, 2350.00, 4.8, 'assets/urun86.jpg', 0),
(87, 'Luminous Silk Cheek Tint Allık', 15, 11, 2550.00, 4.8, 'assets/urun87.jpg', 0),
(88, 'Pillow Talk Matte Beauty Blush Wand', 5, 11, 2290.00, 4.8, 'assets/urun88.jpg', 0),
(89, 'Orgasm Edge Pudra Allık', 2, 11, 2150.00, 4.9, 'assets/urun89.jpg', 0),
(90, 'Glow Play Cushiony Blush Allık', 1, 11, 1690.00, 4.8, 'assets/urun90.jpg', 0),
(91, 'Cheeks Out Freestyle Cream Allık', 4, 11, 1590.00, 4.7, 'assets/urun91.jpg', 0),
(92, 'Velvet Touch Creamy Stick Allık', 6, 11, 699.00, 4.7, 'assets/urun92.jpg', 0),
(93, 'Buttermelt Blush Allık', 7, 11, 549.00, 4.7, 'assets/urun93.jpg', 0),

-- 12: Aydınlatıcı (Highlighter)
(94, 'Forever Glow Maximizer Aydınlatıcı', 10, 12, 2490.00, 4.9, 'assets/urun94.jpg', 0),
(95, 'Baume Essentiel Aydınlatıcı Stick', 12, 12, 2790.00, 4.8, 'assets/urun95.jpg', 0),
(96, 'Beauty Light Wand Aydınlatıcı', 5, 12, 2390.00, 4.9, 'assets/urun96.jpg', 0),
(97, 'Killawatt Freestyle Aydınlatıcı', 4, 12, 2090.00, 4.8, 'assets/urun97.jpg', 0),

-- 13: Makyaj Sabitleme Spreyi
(98, 'Airbrush Flawless Setting Spray', 5, 13, 2150.00, 4.9, 'assets/urun98.jpg', 0),
(99, 'Always an Optimist 4-in-1 Mist', 3, 13, 1590.00, 4.7, 'assets/urun99.jpg', 0),
(100, 'Matte Finish Setting Spray', 7, 13, 499.00, 4.7, 'assets/urun100.jpg', 0),
(101, 'Infaillible 3-Second Setting Mist', 9, 13, 529.00, 4.8, 'assets/urun101.jpg', 0),

-- 14: Far Paleti (Göz Farı)
(102, 'Diorshow 5 Couleurs Far Paleti', 10, 14, 3750.00, 4.9, 'assets/urun102.jpg', 0),
(103, 'Les 4 Ombres Far Paleti', 12, 14, 3890.00, 4.8, 'assets/urun103.jpg', 0),
(104, 'Luxury Palette Pillow Talk Far Paleti', 5, 14, 3290.00, 4.8, 'assets/urun104.jpg', 0),
(105, 'Connect In Colour 6''lı Far Paleti', 1, 14, 2190.00, 4.7, 'assets/urun105.jpg', 0),

-- 15: Tekli & Likit Göz Farı
(106, 'Ombre Première Laque Likit Far', 12, 15, 2290.00, 4.7, 'assets/urun106.jpg', 0),
(107, 'Dazzleshadow Extreme Tekli Far', 1, 15, 1190.00, 4.7, 'assets/urun107.jpg', 0),
(108, 'Water Eyeshadow Tekli Göz Farı', 6, 15, 599.00, 4.8, 'assets/urun108.jpg', 0),
(109, 'Ultimate Glow Shots Likit Far', 7, 15, 489.00, 4.6, 'assets/urun109.jpg', 0),

-- 16: Maskara
(110, 'Diorshow Iconic Overcurl Maskara', 10, 16, 2290.00, 4.9, 'assets/urun110.jpg', 0),
(111, 'Le Volume de Chanel Maskara', 12, 16, 2450.00, 4.8, 'assets/urun111.jpg', 0),
(112, 'Sumptuous Extreme Hacim Maskara', 14, 16, 2090.00, 4.7, 'assets/urun112.jpg', 0),
(113, 'Lash Idôle Lifting Maskara', 13, 16, 1950.00, 4.9, 'assets/urun113.jpg', 0),
(114, 'Climax Extreme Maskara', 2, 16, 1790.00, 4.7, 'assets/urun114.jpg', 0),
(115, 'MACStack Mega Brush Maskara', 1, 16, 1590.00, 4.8, 'assets/urun115.jpg', 0),
(116, 'Perfect Strokes Universal Maskara', 3, 16, 1390.00, 4.7, 'assets/urun116.jpg', 0),
(117, 'Panorama Hacim Veren Maskara', 9, 16, 579.00, 4.8, 'assets/urun117.jpg', 0),

-- 17: Eyeliner
(118, 'Diorshow On Stage Liner', 10, 17, 2150.00, 4.8, 'assets/urun118.jpg', 0),
(119, 'Lines Liberated Waterproof Eyeliner', 11, 17, 2090.00, 4.7, 'assets/urun119.jpg', 0),
(120, 'Ultimate Pen Long Wear Eyeliner', 6, 17, 549.00, 4.7, 'assets/urun120.jpg', 0),
(121, 'Tattoo Liner Ink Pen Eyeliner', 8, 17, 479.00, 4.7, 'assets/urun121.jpg', 0),

-- 18: Göz Kalemi
(122, 'Stylo Yeux Waterproof Göz Kalemi', 12, 18, 2150.00, 4.8, 'assets/urun122.jpg', 0),
(123, 'Colour Excess Gel Pencil Göz Kalemi', 1, 18, 1190.00, 4.8, 'assets/urun123.jpg', 0),
(124, 'Lasting Precision Automatic Göz Kalemi', 6, 18, 499.00, 4.7, 'assets/urun124.jpg', 0),
(125, 'Tattoo Liner Gel Pencil Göz Kalemi', 8, 18, 399.00, 4.7, 'assets/urun125.jpg', 0),

-- 19: Takma Kirpik & Kirpik Kıvırıcı
(126, 'Backstage Eyelash Curler Kirpik Kıvırıcı', 10, 19, 1750.00, 4.8, 'assets/urun126.jpg', 0),
(127, 'Le Curler Profesyonel Kirpik Kıvırıcı', 13, 19, 1590.00, 4.7, 'assets/urun127.jpg', 0),
(128, 'Eyelash Curler Kirpik Kıvırıcı', 6, 19, 449.00, 4.6, 'assets/urun128.jpg', 0),
(129, 'Jumbo Lash Vegan Takma Kirpik', 7, 19, 549.00, 4.6, 'assets/urun129.jpg', 0),

-- 20: Kaş Kalemi
(130, 'Diorshow Brow Styler Kaş Kalemi', 10, 20, 1950.00, 4.8, 'assets/urun130.jpg', 0),
(131, 'Brow Harmony Precision Kaş Kalemi', 3, 20, 1290.00, 4.7, 'assets/urun131.jpg', 0),
(132, 'Micro Brow Pencil Kaş Kalemi', 7, 20, 459.00, 4.8, 'assets/urun132.jpg', 0),
(133, 'Skinny Definer Kaş Kalemi', 9, 20, 439.00, 4.6, 'assets/urun133.jpg', 0),

-- 21: Kaş Sabitleyici / Jeli
(134, 'Brow Harmony Flexible Lifting Gel', 3, 21, 1190.00, 4.8, 'assets/urun134.jpg', 0),
(135, 'Legendary Brows Kaş Jeli', 5, 21, 1650.00, 4.7, 'assets/urun135.jpg', 0),
(136, 'Pro Locked Brow Gel Şeffaf Kaş Jeli', 1, 21, 1150.00, 4.7, 'assets/urun136.jpg', 0),
(137, 'Super Lock Brow Glue Kaş Jeli', 8, 21, 419.00, 4.7, 'assets/urun137.jpg', 0),

-- 22: Ruj
(138, 'Rouge Dior Satin Ruj', 10, 22, 2490.00, 4.9, 'assets/urun138.jpg', 0),
(139, 'Rouge Pur Couture Satin Ruj', 11, 22, 2550.00, 4.8, 'assets/urun139.jpg', 0),
(140, 'Rouge Coco Flash Ruj', 12, 22, 2690.00, 4.9, 'assets/urun140.jpg', 0),
(141, 'Lip Power Longwear Satin Ruj', 15, 22, 2450.00, 4.8, 'assets/urun141.jpg', 0),
(142, 'Pure Color Matte Ruj', 14, 22, 2190.00, 4.7, 'assets/urun142.jpg', 0),
(143, 'L''Absolu Rouge Drama Matte Ruj', 13, 22, 2250.00, 4.8, 'assets/urun143.jpg', 0),
(144, 'Matte Revolution Pillow Talk Ruj', 5, 22, 2050.00, 4.9, 'assets/urun144.jpg', 0),
(145, 'Explicit Lipstick Satin Ruj', 2, 22, 2150.00, 4.8, 'assets/urun145.jpg', 0),
(146, 'Super Stay Vinyl Ink Likit Ruj', 8, 22, 549.00, 4.8, 'assets/urun146.jpg', 0),

-- 23: Dudak Kalemi
(147, 'Lip Cheat Dudak Kalemi', 5, 23, 1490.00, 4.9, 'assets/urun147.jpg', 0),
(148, 'Lip Pencil İkonik Dudak Kalemi', 1, 23, 1150.00, 4.9, 'assets/urun148.jpg', 0),
(149, 'Precision Lip Liner Dudak Kalemi', 2, 23, 1390.00, 4.7, 'assets/urun149.jpg', 0),
(150, 'Line Loud Lip Pencil Dudak Kalemi', 7, 23, 429.00, 4.7, 'assets/urun150.jpg', 0),
(151, 'Color Riche Couture Dudak Kalemi', 9, 23, 389.00, 4.6, 'assets/urun151.jpg', 0),

-- 24: Dudak Parlatıcısı (Lip Gloss)
(152, 'Dior Addict Lip Maximizer Gloss', 10, 24, 2490.00, 4.9, 'assets/urun152.jpg', 0),
(153, 'Prisma Glass Dudak Parlatıcısı', 15, 24, 2250.00, 4.8, 'assets/urun153.jpg', 0),
(154, 'Juicy Tubes Dudak Parlatıcısı', 13, 24, 1590.00, 4.8, 'assets/urun154.jpg', 0),
(155, 'Butter Gloss Dudak Parlatıcısı', 7, 24, 399.00, 4.8, 'assets/urun155.jpg', 0),
(156, 'Lifter Gloss Hyaluronik Parlatıcı', 8, 24, 499.00, 4.9, 'assets/urun156.jpg', 0),

-- 25: Dudak Yağı & Balmı (Lip Oil / Balm)
(157, 'Loveshine Candy Glaze Lip Balm', 11, 25, 2390.00, 4.9, 'assets/urun157.jpg', 0),
(158, 'Rouge Coco Baume Dudak Balmı', 12, 25, 2490.00, 4.8, 'assets/urun158.jpg', 0),
(159, 'Afterglow Lip Oil Dudak Yağı', 2, 25, 1790.00, 4.8, 'assets/urun159.jpg', 0),
(160, 'Soft Pinch Tinted Lip Oil', 3, 25, 1290.00, 4.8, 'assets/urun160.jpg', 0),
(161, 'Fat Oil Lip Drip Dudak Yağı', 7, 25, 489.00, 4.8, 'assets/urun161.jpg', 0),
(162, 'Lip Volume Plumping Balm', 6, 25, 529.00, 4.6, 'assets/urun162.jpg', 0),

-- 26: Dudak & Yanak Renklendirici (Tint)
(163, 'Rouge Sur Mesure Velvet Lip Tint', 11, 26, 2350.00, 4.7, 'assets/urun163.jpg', 0),
(164, 'Lip Maestro Velvet Lip Tint', 15, 26, 2390.00, 4.8, 'assets/urun164.jpg', 0),
(165, 'Soft Pinch Cheek & Lip Tint', 3, 26, 1390.00, 4.8, 'assets/urun165.jpg', 0),
(166, 'Long Lasting Colour Lip Tint', 6, 26, 599.00, 4.6, 'assets/urun166.jpg', 0),
(167, 'Color Sensational Ultimatte Tint', 8, 26, 449.00, 4.6, 'assets/urun167.jpg', 0),

-- 27: Makyaj Süngeri (Beauty Blender)
(168, 'Backstage Blender Makyaj Süngeri', 10, 27, 1390.00, 4.7, 'assets/urun168.jpg', 0),
(169, 'Liquid Touch Multi-Tasking Sponge', 3, 27, 890.00, 4.7, 'assets/urun169.jpg', 0),
(170, '3D Precision Makeup Blender', 6, 27, 399.00, 4.7, 'assets/urun170.jpg', 0),
(171, 'Marshmellow Blending Sponge', 7, 27, 429.00, 4.7, 'assets/urun171.jpg', 0),

-- 28: Pudra Pufu (Powder Puff)
(172, 'Lil Precision Setting Powder Puff', 4, 28, 850.00, 4.7, 'assets/urun172.jpg', 0),
(173, 'Airbrush Flawless Powder Puff', 5, 28, 990.00, 4.8, 'assets/urun173.jpg', 0),
(174, 'Velvet Powder Puff Set', 1, 28, 790.00, 4.7, 'assets/urun174.jpg', 0),
(175, 'Soft Velvet Powder Puff', 6, 28, 349.00, 4.6, 'assets/urun175.jpg', 0),

-- 29: Yüz Fırçaları
(176, 'Backstage N°11 Fondöten Fırçası', 10, 29, 2590.00, 4.9, 'assets/urun176.jpg', 0),
(177, 'Les Pinceaux N°101 Fondöten Fırçası', 12, 29, 2790.00, 4.8, 'assets/urun177.jpg', 0),
(178, '170S Synthetic Rounded Slant Fırça', 1, 29, 1990.00, 4.9, 'assets/urun178.jpg', 0),
(179, 'Soft Pinch Liquid Blush Brush', 3, 29, 1390.00, 4.8, 'assets/urun179.jpg', 0),

-- 30: Göz Fırçaları & Fırça Setleri
(180, '217S Göz Farı Karıştırma Fırçası', 1, 30, 1490.00, 4.9, 'assets/urun180.jpg', 0),
(181, 'Backstage N°21 Far Gölgelendirme Fırçası', 10, 30, 1890.00, 4.8, 'assets/urun181.jpg', 0),
(182, 'High-Pigment Eyeshadow Brush #22', 2, 30, 1650.00, 4.7, 'assets/urun182.jpg', 0),
(183, 'Eyes 51 Shader & Blending Fırça Seti', 6, 30, 699.00, 4.7, 'assets/urun183.jpg', 0),

-- Marka Dengesi Tamamlayıcı İkon Ürünler
(184, 'Bronze Goddess Powder Bronzer', 14, 10, 2690.00, 4.8, 'assets/urun184.jpg', 0),
(185, 'Double Wear Stay-in-Place Pudra', 14, 8, 2590.00, 4.8, 'assets/urun185.jpg', 0),
(186, 'Prime Lab Pore Minimizer Primer', 9, 1, 589.00, 4.7, 'assets/urun186.jpg', 0),
(187, 'Infaillible 32H Fresh Wear Fondöten', 9, 2, 649.00, 4.8, 'assets/urun187.jpg', 0),
(188, 'Lumi Le Liquid Blush Allık', 9, 11, 529.00, 4.7, 'assets/urun188.jpg', 0),
(189, 'Color Riche Satin Ruj', 9, 22, 479.00, 4.8, 'assets/urun189.jpg', 0);

-- Yeni ürünlerin ton ve stok durumu
INSERT INTO urun_tonlari (urun_id, ton_adi, renk_kodu, stok) VALUES
(33, '001 Universal Blur', '#F4EAE1', 15), (33, '002 Glow Boost', '#F7DEC8', 11),
(34, 'Gold Blur (Orijinal)', '#EED6B8', 14), (34, 'Silver Blur', '#EAE6E3', 9),
(35, 'Natural Glow', '#F2E5DC', 12), (35, 'Rose Hydrating', '#F3D8D6', 10),
(36, 'Aqua Dewy Base', '#EAF3F5', 13), (36, 'Luminous Beige', '#EBDAC9', 8),
(37, 'Oil-Free Smoothing', '#F0EAE4', 14), (37, 'Radiant Satin', '#F3DFD2', 11),
(38, 'Pinklite', '#F5D5DC', 18), (38, 'Goldlite', '#F3DFB8', 12),
(39, 'Illuminating Dew', '#F4E3D3', 16), (39, 'Pore Diffusing', '#F2E8DF', 13),
(40, 'Soft Matte', '#EFE4DA', 15), (40, 'Hydrating', '#F5EAE0', 11),
(41, '10-in-1 Marshmellow', '#F8E3E8', 22), (41, 'Smooth & Grip', '#F5EAE5', 16),

(42, '1N Neutral', '#F2DAC8', 14), (42, '2W Warm', '#E4C3A5', 12),
(43, 'LN4 Light Neutral', '#EDD3BE', 13), (43, 'MN1 Medium Neutral', '#DFBA99', 10),
(44, 'BD21 Beige Dore', '#EED3BA', 11), (44, 'B30 Beige', '#DFBA98', 9),
(45, '1N1 Ivory Nude', '#F1D9C4', 18), (45, '2W1 Dawn', '#E3BF9E', 15),
(46, '210C Light Cool', '#F2D6C7', 14), (46, '315W Medium Warm', '#DFB694', 11),
(47, '2 Neutral', '#F0D8C3', 13), (47, '5 Neutral', '#DEB898', 10),
(48, 'Mont Blanc (Light)', '#F3DAC8', 15), (48, 'Punjab (Medium)', '#E2BC9A', 12),
(49, 'NC15 Fair', '#F1D8C1', 20), (49, 'NC25 Light Medium', '#E3C09E', 16),
(50, '150 Light Neutral', '#F1D9C6', 14), (50, '230 Medium', '#DFB998', 12),

(51, 'Light', '#F2DAC9', 12), (51, 'Medium Light', '#E5C4A8', 10),
(52, 'Finland (Light)', '#F3DCCB', 14), (52, 'Alaska (Light-Medium)', '#E6C3A4', 11),
(53, '16N Fair-Light', '#F1D7C4', 15), (53, '24N Light-Medium', '#E2BE9F', 12),
(54, '2 Fair-Light', '#F2D9C6', 16), (54, '6 Light-Medium', '#E2BD9C', 13),

(55, '01 Light', '#F0D8C7', 11), (55, '02 Medium', '#E2BC9F', 9),
(56, '02 Natural', '#EBD0B9', 18), (56, '03 Medium', '#DFBA9A', 14),
(57, 'Light Sheer Tint', '#F1D9C7', 22), (57, 'Medium Sheer Tint', '#E2BD9E', 19),

(58, '01 Light', '#F1DCD0', 15), (58, '02 Medium', '#E4C3AA', 12),
(59, 'Anti-Redness Green', '#B6D3B0', 20), (59, 'Universal Peach', '#ECC6B1', 15),
(60, '01 Ivory Glow', '#F2DDD0', 10), (60, '02 Beige Glow', '#E5C3A8', 8),

(61, 'Light Peach', '#F2BAA3', 14), (61, 'Medium Deep Red-Orange', '#D97B5C', 10),
(62, '1 Fair', '#F4C5AE', 13), (62, '2 Medium', '#E6A07E', 11),
(63, '02 Peach', '#F0B69D', 15), (63, '04 Rose Quartz', '#EAB2BA', 12),

(64, '1N Neutral', '#F4DFCE', 16), (64, '2N Neutral', '#E7C7AC', 13),
(65, '1 Luminous Radiance', '#F6DFD2', 14), (65, '2 Luminous Ivory', '#EDD0BC', 11),
(66, '3 Fair-Light', '#F3DCCB', 13), (66, '4.5 Light-Medium', '#E6C3A5', 10),
(67, '1C Light', '#F4DCD0', 15), (67, '2W Light Medium', '#E6C2A3', 12),
(68, '105W Fair', '#F5E0CF', 14), (68, '215C Light', '#E8C5B0', 11),
(69, '2 Fair', '#F4DEC9', 15), (69, '5 Medium', '#E4BE9C', 12),
(70, 'NC15', '#F3DBC6', 18), (70, 'NC20', '#EAD0B5', 15),
(71, 'Light', '#F4DEC9', 22), (71, 'Beige', '#E7C5A8', 18),
(72, '00 Ivory', '#F5DFD0', 25), (72, '01 Light', '#ECD0BA', 21),

(73, '10 Clair (Translucent)', '#F6EAE0', 14), (73, '20 Clair Translucent', '#EED8C5', 11),
(74, 'Crystal (Transparan)', '#F5EFEA', 16), (74, 'Shore', '#E7C9AE', 10),
(75, 'Translucent', '#F5ECE4', 15), (75, 'Light', '#EED7C2', 12),
(76, 'Butter (Light)', '#F3DFC8', 14), (76, 'Banana (Light-Medium)', '#EBD0AA', 11),

(77, 'Fair-Medium', '#9A7D6B', 15), (77, 'Medium-Deep', '#7A5B49', 11),
(78, '001 Universal', '#A58673', 13), (78, '002 Smoky', '#836454', 10),
(79, '200 Hazelnut', '#9E7B64', 16), (79, '201 Chocolate', '#765341', 12),
(80, 'Fair', '#A68773', 20), (80, 'Medium', '#8B6854', 16),

(81, '01 Light-Medium', '#B58362', 15), (81, '02 Original Laguna', '#9E6E4E', 13),
(82, '1 Fair', '#C59574', 14), (82, '2 Medium', '#AA7755', 11),
(83, 'Power Boost', '#B88464', 16), (83, 'Happy Sol', '#9D6A4C', 12),
(84, 'All Butt''d Up', '#C4916E', 20), (84, 'Deserve Butta', '#A67251', 17),

(85, '001 Pink', '#F5A9C4', 18), (85, '004 Coral', '#EE8B79', 13),
(86, '37 Peachy Nude', '#E69B88', 14), (86, '44 Nude Lavalliere', '#CA7C8F', 12),
(87, '53 Bold Pink', '#E5748E', 13), (87, '62 Delicate Mauve', '#C98595', 11),
(88, 'Pillow Talk', '#D88D96', 15), (88, 'Pink Pop', '#EC7FA0', 12),
(89, 'Orgasm (Şeftali Altın)', '#E77B7F', 19), (89, 'Behave (Soft Matte Pembe)', '#D68A8E', 14),
(90, 'Blush, Please', '#C8807E', 17), (90, 'So Natural', '#D18E7F', 14),
(91, 'Petal Poppin', '#E98FA8', 15), (91, 'Cool Berry', '#A95272', 12),
(92, '04 Golden Peach', '#E68A75', 18), (92, '07 Natural Rose', '#CF7C88', 15),
(93, 'My Butta Half', '#D98594', 21), (93, 'U Know Butta', '#E88B7D', 17),

(94, '01 Pearly', '#F7EAE3', 14), (94, '02 Rosy', '#F2D0D4', 12),
(95, 'Sculpting (Islak Görünüm)', '#F4EDE8', 12), (95, 'Golden Light', '#EED3AC', 10),
(96, 'Spotlight', '#F2DFCC', 16), (96, 'Pinkgasm', '#ECAFB9', 14),
(97, 'Lightning Dust / Fire Crystal', '#F3DFCA', 15), (97, 'Mean Money / Hu$tla Baby', '#E8C5A5', 12),

(98, '100 ml Orijinal', '#EFE7EB', 18), (98, '200 ml Jumbo', '#E5D9DF', 10),
(99, '85 ml Mist', '#F5EAE8', 16), (99, '35 ml Seyahat Boy', '#EEDAD7', 14),
(100, '60 ml Matte Finish', '#EAEAE8', 22), (100, '180 ml Jumbo Matte', '#DCDCD9', 15),
(101, '75 ml 3-Second Mist', '#EFE9EC', 24), (101, '150 ml Büyük Boy', '#E3DCE0', 16),

(102, '669 Soft Cashmere', '#9C7E77', 12), (102, '743 Petal Tutu', '#C9989E', 10),
(103, '308 Clair-Obscur', '#8A6F63', 11), (103, '352 Elemental', '#A6887D', 9),
(104, 'Pillow Talk (Gül Kurusu)', '#C48A8E', 14), (104, 'Exaggereyes', '#A88276', 11),
(105, 'Rose Lens', '#BE8189', 15), (105, 'Encrypted Kryptonite', '#75686E', 12),

(106, '22 Rayon', '#D4B69F', 12), (106, '26 Quartz Rose', '#C9969B', 10),
(107, 'Discotheque', '#B5897C', 14), (107, 'Joie de Glitz', '#C9A886', 11),
(108, '200 Champagne', '#DEC1A5', 19), (108, '218 Grapefruit Pink', '#DC8E91', 15),
(109, 'Wowza Peach', '#E6A88E', 20), (109, 'Grape Soda', '#AE82B5', 15),

(110, '090 Black', '#141414', 20), (110, '694 Brown', '#4A3429', 12),
(111, '10 Noir', '#111111', 16), (111, '20 Brun', '#473127', 10),
(112, '01 Extreme Black', '#151515', 17), (112, '02 Extreme Brown', '#4D3529', 11),
(113, '01 Glossy Black', '#121212', 22), (113, '01 Waterproof Black', '#1A1A1A', 15),
(114, 'Explicit Black', '#101010', 18), (114, 'Brown', '#4A3227', 12),
(115, 'Black Stack', '#141414', 21), (115, 'Chestnut Stack', '#54382B', 13),
(116, 'True Black', '#131313', 19), (116, 'Waterproof Black', '#1B1B1B', 14),
(117, 'Black', '#141414', 25), (117, 'Very Black', '#0C0C0C', 20),

(118, '091 Matte Black', '#141414', 18), (118, '781 Matte Brown', '#4E3629', 12),
(119, '01 Noir', '#121212', 15), (119, '02 Brun', '#4B3328', 11),
(120, '01 Black', '#151515', 22), (120, '02 Brown', '#523A2E', 16),
(121, '800 Intense Black', '#111111', 24), (121, '810 Deep Brown', '#493227', 18),

(122, '88 Noir Intense', '#141414', 16), (122, '928 Eros (Bordo)', '#5C2232', 11),
(123, 'Glide or Die (Siyah)', '#121212', 19), (123, 'Skip the Waitlist (Kahve)', '#4E362A', 15),
(124, '16 Black', '#151515', 22), (124, '04 Deep Brown', '#483126', 17),
(125, '900 Deep Onyx', '#131313', 24), (125, '910 Bold Brown', '#4D3529', 19),

(126, 'Matte Silver & Black', '#2C2C2E', 14), (126, 'Limited Edition Gold', '#C6A364', 9),
(127, 'Classic Black Ergonomic', '#1E1E20', 15), (127, 'Chrome Silver', '#B5B8BD', 11),
(128, 'Rose Gold Curler', '#C9988E', 20), (128, 'Matte Black Curler', '#222224', 16),
(129, 'Wispy Flutter', '#1F1B1A', 18), (129, 'Fringe Glam', '#181515', 14),

(130, '02 Chestnut', '#664838', 16), (130, '03 Brown', '#4B3428', 14),
(131, 'Warm Brown', '#5D4032', 17), (131, 'Dark Brown', '#412C22', 15),
(132, 'Taupe', '#7B6759', 22), (132, 'Espresso', '#432F25', 19),
(133, '105 Brunette', '#5B4133', 21), (133, '109 Ebony', '#33251F', 17),

(134, 'Clear (Şeffaf)', '#EFEFEF', 20), (134, 'Soft Hold', '#E5E3E1', 15),
(135, 'Clear Brow Gel', '#F0F0F0', 16), (135, 'Brigitte (Medium Brown)', '#614436', 12),
(136, 'Clear (Şeffaf Sabitleyici)', '#F2F2F2', 18), (136, 'Medium Warm', '#6A4C3C', 13),
(137, 'Clear Glue', '#EDEDED', 25), (137, 'Medium Brown', '#5E4335', 19),

(138, '999 Velvet (İkonik Kırmızı)', '#B61A2A', 16), (138, '100 Nude Look', '#BA8077', 14),
(139, 'NM Nu Muse', '#B26E6E', 14), (139, 'RM Rouge Muse', '#A81C2E', 11),
(140, '90 Jour', '#C7797D', 15), (140, '56 Moment', '#8E534F', 12),
(141, '104 Selfless', '#B87B75', 14), (141, '400 Four Hundred', '#A91926', 11),
(142, '557 Persuasive', '#B26E68', 13), (142, '333 Persuasive Coral', '#C25148', 10),
(143, '274 French Tea', '#BA7772', 16), (143, '196 French Touch', '#A83330', 12),
(144, 'Pillow Talk Original', '#B9787A', 22), (144, 'Walk of No Shame', '#8F3C46', 15),
(145, '805 Rendez-Vous', '#BD7674', 15), (145, '863 Unauthorized', '#A51D2B', 11),
(146, '35 Cheeky', '#B97475', 24), (146, '10 Lippy', '#9D595C', 20),

(147, 'Pillow Talk Original', '#B87B7D', 20), (147, 'Pillow Talk Medium', '#955C60', 16),
(148, 'Whirl', '#8E5B57', 22), (148, 'Soar', '#A35E69', 18),
(149, 'Spiteful (Cool Taupe)', '#8F655E', 14), (149, 'Dolce Vita', '#B4696C', 12),
(150, 'Goal Crusher', '#8D5854', 21), (150, 'Rebel Kind', '#A8696A', 17),
(151, '107 Seine Sunset', '#B97877', 20), (151, '302 Bois de Rose', '#A15E65', 16),

(152, '001 Pink', '#F4B8C9', 18), (152, '012 Rosewood', '#B56B70', 14),
(153, '01 Clear Shine', '#F7EFF1', 15), (153, '03 Honey Gleam', '#CFA18A', 12),
(154, '02 Spring Fling', '#EAA5B3', 17), (154, '05 Marshmallow Electro', '#F5D5DE', 13),
(155, 'Crème Brulee', '#D99E8E', 24), (155, 'Praline', '#AE7366', 20),
(156, '002 Ice', '#F5DDE3', 25), (156, '003 Moon', '#E59FA8', 22),

(157, '02 Sweet Fig', '#B86972', 16), (157, '15 Showcasing Nude', '#CA8B7E', 13),
(158, '914 Natural Charm', '#C58B84', 14), (158, '928 Pink Delight', '#E490A4', 11),
(159, 'Orgasm (Şeftali Parıltı)', '#E98D91', 15), (159, 'Laguna (Bronz Nude)', '#B57D6A', 12),
(160, 'Hope (Nude Mauve)', '#C17A7C', 18), (160, 'Happy (Cool Pink)', '#E46A8E', 15),
(161, 'My Main (Clear)', '#F5ECEE', 23), (161, 'Scrollin (Mocha)', '#8B594B', 19),
(162, '01 Tutu Rose', '#F2B8C6', 20), (162, '02 Organza Sky', '#E7D8DF', 15),

(163, '202 Velvet Pink', '#CC7382', 14), (163, '416 Chili', '#A73634', 11),
(164, '500 Immaculate Pink', '#C67B81', 15), (164, '400 The Red', '#AA1D2B', 12),
(165, 'Serenity', '#BC746E', 18), (165, 'Affection', '#914357', 14),
(166, '03 Strawberry', '#CA4C5D', 19), (166, '07 Rosewood', '#9E5B61', 15),
(167, '299 More Scarlet', '#B8333D', 22), (167, '399 More Taupe', '#9B6561', 18),

(168, 'Dior Black Pro Sponge', '#262326', 15), (168, 'Dior Nude Rose Sponge', '#DFB6BE', 12),
(169, 'Burgundy Multi-Sponge', '#8A3B53', 18), (169, 'Soft Mauve Sponge', '#C7A2B1', 14),
(170, 'Kiko Magenta Blender', '#C45379', 22), (170, 'Soft Beige Blender', '#E4C8BC', 18),
(171, 'Marshmellow Pink Sponge', '#F1BBC9', 24), (171, 'Lilac Sponge', '#CBB2D6', 19),

(172, 'Lil Precision Puff (Tekli)', '#6A4252', 18), (172, 'Duo Pack Puff', '#7D5465', 14),
(173, 'Night Crimson Puff', '#5D2337', 16), (173, 'Champagne Velvet Puff', '#E6D0C5', 13),
(174, '2''li Siyah Kadife Puf', '#242224', 19), (174, '2''li Pudra Pembe Puf', '#E4C4CA', 15),
(175, 'Kare Kadife Puf', '#C29BB0', 22), (175, 'Üçgen Detay Puf', '#DFC7D2', 18),

(176, 'N°11 Fluid Foundation', '#211F21', 14), (176, 'N°16 Kabuki Powder', '#383236', 11),
(177, 'N°101 2-in-1 Foundation', '#1C1B1D', 12), (177, 'N°110 Blush Brush', '#322E32', 10),
(178, '170S Slant Kabuki', '#1E1D1F', 17), (178, '159S Duo Fibre Blush', '#2F2C30', 13),
(179, 'Liquid Blush Brush', '#D5B2B7', 19), (179, 'Concealer Brush', '#C49EA5', 16),

(180, '217S Blending Brush', '#222022', 18), (180, '239S Eye Shader Brush', '#353135', 14),
(181, 'N°21 Eyeshadow Shader', '#1E1D1F', 14), (181, 'N°24 Eyeliner Brush', '#2E2B2E', 11),
(182, 'High-Pigment #22', '#262325', 15), (182, 'Precision Crease #24', '#383437', 12),
(183, 'Eyes 51 (2''li Göz Seti)', '#4A214D', 20), (183, 'Eyes 56 Round Blending', '#693B6B', 16),

(184, '02 Medium', '#B6805A', 15), (184, '03 Medium Deep', '#996444', 11),
(185, '1N1 Ivory Nude', '#EFD4BE', 14), (185, '2W1 Dawn', '#DFB898', 12),
(186, 'Pore Minimizer', '#F1E8E4', 22), (186, '32H Matte Setter', '#EAEAE8', 18),
(187, '120 Vanilla', '#EDD1BC', 20), (187, '220 Sand', '#DFB895', 17),
(188, '620 Worthy', '#D97C86', 21), (188, '630 Glowy Rose', '#E68FA3', 18),
(189, '107 Seine Sunset', '#B4696C', 22), (189, '297 Red Passion', '#A81C29', 16);