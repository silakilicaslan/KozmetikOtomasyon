-- MySQL dump 10.13  Distrib 8.0.46, for Win64 (x86_64)
--
-- Host: localhost    Database: kozmetik_db
-- ------------------------------------------------------
-- Server version	8.0.46

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `favoriler`
--
CREATE DATABASE IF NOT EXISTS kozmetik_db;
USE kozmetik_db;

DROP TABLE IF EXISTS `favoriler`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `favoriler` (
  `id` int NOT NULL AUTO_INCREMENT,
  `musteri_id` int NOT NULL,
  `urun_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_fav` (`musteri_id`,`urun_id`),
  KEY `urun_id` (`urun_id`),
  CONSTRAINT `favoriler_ibfk_1` FOREIGN KEY (`musteri_id`) REFERENCES `musteriler` (`id`) ON DELETE CASCADE,
  CONSTRAINT `favoriler_ibfk_2` FOREIGN KEY (`urun_id`) REFERENCES `urunler` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `favoriler`
--

LOCK TABLES `favoriler` WRITE;
/*!40000 ALTER TABLE `favoriler` DISABLE KEYS */;
INSERT INTO `favoriler` VALUES (11,1,1),(5,1,4),(4,1,5),(3,2,4),(10,2,61),(7,2,67),(8,3,46),(9,3,47);
/*!40000 ALTER TABLE `favoriler` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kampanyalar`
--

DROP TABLE IF EXISTS `kampanyalar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `kampanyalar` (
  `id` int NOT NULL AUTO_INCREMENT,
  `baslik` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `alt_baslik` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gorsel_yolu` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `arka_plan_renk` varchar(100) COLLATE utf8mb4_unicode_ci DEFAULT 'linear-gradient(135deg, #4C2248, #B86F8A)',
  `sira` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kampanyalar`
--

LOCK TABLES `kampanyalar` WRITE;
/*!40000 ALTER TABLE `kampanyalar` DISABLE KEYS */;
INSERT INTO `kampanyalar` VALUES (6,'','','assets/kampanya1.jpg','#120B13',1),(7,'','','assets/kampanya2.jpg','#120B13',2),(8,'','','assets/kampanya3.jpg','#120B13',3),(9,'','','assets/kampanya4.jpg','#120B13',4),(10,'','','assets/kampanya5.jpg','#120B13',5);
/*!40000 ALTER TABLE `kampanyalar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kategoriler`
--

DROP TABLE IF EXISTS `kategoriler`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `kategoriler` (
  `id` int NOT NULL AUTO_INCREMENT,
  `ad` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ad` (`ad`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kategoriler`
--

LOCK TABLES `kategoriler` WRITE;
/*!40000 ALTER TABLE `kategoriler` DISABLE KEYS */;
INSERT INTO `kategoriler` VALUES (11,'Allık'),(12,'Aydınlatıcı (Highlighter)'),(4,'BB Krem'),(10,'Bronzer'),(5,'CC Krem'),(26,'Dudak & Yanak Renklendirici (Tint)'),(23,'Dudak Kalemi'),(24,'Dudak Parlatıcısı (Lip Gloss)'),(25,'Dudak Yağı & Balmı (Lip Oil / Balm)'),(17,'Eyeliner'),(14,'Far Paleti (Göz Farı)'),(2,'Fondöten'),(30,'Göz Fırçaları & Fırça Setleri'),(18,'Göz Kalemi'),(7,'Kapatıcı (Concealer)'),(20,'Kaş Kalemi'),(21,'Kaş Sabitleyici / Jeli'),(9,'Kontür'),(1,'Makyaj Bazı (Primer)'),(13,'Makyaj Sabitleme Spreyi'),(27,'Makyaj Süngeri (Beauty Blender)'),(16,'Maskara'),(28,'Pudra Pufu (Powder Puff)'),(6,'Renk Düzenleyici (Color Corrector)'),(3,'Renkli Nemlendirici (Skin Tint)'),(22,'Ruj'),(8,'Sabitleyici Pudra'),(19,'Takma Kirpik & Kirpik Kıvırıcı'),(15,'Tekli & Likit Göz Farı'),(29,'Yüz Fırçaları (Fondöten, Pudra, Allık)');
/*!40000 ALTER TABLE `kategoriler` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kuponlar`
--

DROP TABLE IF EXISTS `kuponlar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `kuponlar` (
  `id` int NOT NULL AUTO_INCREMENT,
  `kod` varchar(40) COLLATE utf8mb4_unicode_ci NOT NULL,
  `indirim_orani` int NOT NULL,
  `aktif` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `kod` (`kod`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kuponlar`
--

LOCK TABLES `kuponlar` WRITE;
/*!40000 ALTER TABLE `kuponlar` DISABLE KEYS */;
INSERT INTO `kuponlar` VALUES (1,'DUSKINO20',20,1),(3,'PROJE100',10,1);
/*!40000 ALTER TABLE `kuponlar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `markalar`
--

DROP TABLE IF EXISTS `markalar`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `markalar` (
  `id` int NOT NULL AUTO_INCREMENT,
  `ad` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `ad` (`ad`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `markalar`
--

LOCK TABLES `markalar` WRITE;
/*!40000 ALTER TABLE `markalar` DISABLE KEYS */;
INSERT INTO `markalar` VALUES (12,'Chanel'),(5,'Charlotte Tilbury'),(10,'Dior'),(14,'Estée Lauder'),(4,'Fenty Beauty'),(15,'Giorgio Armani Beauty'),(6,'Kiko Milano'),(9,'L\'Oréal Paris'),(13,'Lancôme'),(1,'MAC'),(8,'Maybelline'),(2,'NARS'),(7,'NYX Professional Makeup'),(3,'Rare Beauty'),(11,'Yves Saint Laurent (YSL)');
/*!40000 ALTER TABLE `markalar` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `musteriler`
--

DROP TABLE IF EXISTS `musteriler`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `musteriler` (
  `id` int NOT NULL AUTO_INCREMENT,
  `ad` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `soyad` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `telefon` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `adres` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `kart_sahibi` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kart_numarasi` varchar(25) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kart_skt` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kart_cvv` varchar(5) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sifre_hash` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kayit_tarihi` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `telefon` (`telefon`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `musteriler`
--

LOCK TABLES `musteriler` WRITE;
/*!40000 ALTER TABLE `musteriler` DISABLE KEYS */;
INSERT INTO `musteriler` VALUES (1,'Sıla','Kılıçaslan','05300482647','aklcsla7@gmail.com','Hayreddin Tokadi Kyk','sıla kılıcaslan','1234567890123456','12/29','123','900fc4cbbf2b1ccff3706d5db6fd80732b43162157de6d17a2efde5868ad3f72','2026-12-09 17:51:07'),(2,'zeynep','alişan','05438354032','zeynepalisan61@gmail.com','Hayreddin kız kyk','zeynep alişan','1234567890123456','12/28','234','2acf4fc88f78608358304523f1c3d2c691edad795d727c02619b64839f417015','2026-12-09 18:01:02'),(3,'betül','kunduz','05510347077','btlkunduz25@gmail.comb','bursa','betül kunduz','1234567890123456','12/29','234','68024719b6362ed0afa267116cd9c898577a8b4faf8f6652e8a2cde3dbc76b58','2026-12-10 19:19:14'),(4,'elif','kılıcaslan','05300482648','elfelff@gmail.com','ankara sincan','elif kılıcaslan','1234567890121226','12/12','111','30f4e2297a568e8f7d1ee327782312c80cc7db72f0944fe45b9e8b9bec79b1fa','2026-12-13 11:36:05');
/*!40000 ALTER TABLE `musteriler` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sepet`
--

DROP TABLE IF EXISTS `sepet`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sepet` (
  `id` int NOT NULL AUTO_INCREMENT,
  `musteri_id` int NOT NULL,
  `urun_id` int NOT NULL,
  `ton_id` int NOT NULL,
  `adet` int NOT NULL DEFAULT '1',
  `secili` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_sepet` (`musteri_id`,`urun_id`,`ton_id`),
  KEY `urun_id` (`urun_id`),
  KEY `ton_id` (`ton_id`),
  CONSTRAINT `sepet_ibfk_1` FOREIGN KEY (`musteri_id`) REFERENCES `musteriler` (`id`) ON DELETE CASCADE,
  CONSTRAINT `sepet_ibfk_2` FOREIGN KEY (`urun_id`) REFERENCES `urunler` (`id`) ON DELETE CASCADE,
  CONSTRAINT `sepet_ibfk_3` FOREIGN KEY (`ton_id`) REFERENCES `urun_tonlari` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sepet`
--

LOCK TABLES `sepet` WRITE;
/*!40000 ALTER TABLE `sepet` DISABLE KEYS */;
INSERT INTO `sepet` VALUES (13,2,82,167,1,1);
/*!40000 ALTER TABLE `sepet` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `siparis_kalemleri`
--

DROP TABLE IF EXISTS `siparis_kalemleri`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `siparis_kalemleri` (
  `id` int NOT NULL AUTO_INCREMENT,
  `siparis_id` int NOT NULL,
  `urun_id` int NOT NULL,
  `ton_id` int NOT NULL,
  `urun_adi` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `ton_adi` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `birim_fiyat` decimal(10,2) NOT NULL,
  `adet` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `siparis_id` (`siparis_id`),
  CONSTRAINT `siparis_kalemleri_ibfk_1` FOREIGN KEY (`siparis_id`) REFERENCES `siparisler` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `siparis_kalemleri`
--

LOCK TABLES `siparis_kalemleri` WRITE;
/*!40000 ALTER TABLE `siparis_kalemleri` DISABLE KEYS */;
INSERT INTO `siparis_kalemleri` VALUES (1,1,1,3,'Dior Addict Lip Glow Oil','012 Rosewood',2700.00,1),(2,1,2,6,'Soft Pinch Likit Allık','Joy (Şeftali)',2390.00,1),(3,2,1,1,'Dior Addict Lip Glow Oil','015 Cherry',2700.00,3),(4,2,4,10,'Hollywood Flawless Filter','1 Fair',3990.00,1),(5,3,3,8,'Gloss Bomb Heat Dudak Parlatıcısı','Fu$$y',2390.00,1),(6,3,4,11,'Hollywood Flawless Filter','2.5 Fair/Medium',3990.00,2),(7,3,10,27,'3D Hydra Lip Gloss','17 Pearly Mauve',1399.00,1),(8,4,1,3,'Dior Addict Lip Glow Oil','012 Rosewood',2700.00,1),(9,4,6,16,'Les Beiges Cream-Gel Bronzer','Soleil Tan Bronze',3500.00,1),(10,5,61,124,'Radiant Creamy Color Corrector','Light Peach',1790.00,1),(11,5,66,134,'Luminous Silk Kapatıcı','3 Fair-Light',2590.00,2),(12,5,67,137,'Double Wear Radiant Kapatıcı','2W Light Medium',2150.00,1),(13,6,8,22,'Lash Clash Hacim Maskara','01 Noir (Siyah)',3150.00,1),(14,6,11,30,'Lash Sensational Sky High Maskara','Very Black',599.00,1),(15,6,14,36,'Double Wear Stay-in-Place BB Krem','01 Light',2450.00,1),(16,6,96,195,'Beauty Light Wand Aydınlatıcı','Pinkgasm',2390.00,1),(17,6,104,210,'Luxury Palette Pillow Talk Far Paleti','Pillow Talk (Gül Kurusu)',3290.00,1),(18,6,123,248,'Colour Excess Gel Pencil Göz Kalemi','Glide or Die (Siyah)',1190.00,1),(19,7,3,8,'Gloss Bomb Heat Dudak Parlatıcısı','Fu$$y',2390.00,1),(20,7,4,11,'Hollywood Flawless Filter','2.5 Fair/Medium',3990.00,1),(21,7,21,50,'Couture Mini Clutch Far Paleti','400 Babylone Roses',3990.00,4);
/*!40000 ALTER TABLE `siparis_kalemleri` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `siparisler`
--

DROP TABLE IF EXISTS `siparisler`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `siparisler` (
  `id` int NOT NULL AUTO_INCREMENT,
  `musteri_id` int NOT NULL,
  `kupon_kodu` varchar(40) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `ara_toplam` decimal(10,2) NOT NULL,
  `indirim_tutari` decimal(10,2) NOT NULL DEFAULT '0.00',
  `toplam_tutar` decimal(10,2) NOT NULL,
  `kart_ozeti` varchar(30) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `durum` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Onay Bekliyor',
  `son_islem_yonetici_id` int DEFAULT NULL,
  `olusturma_tarihi` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `musteri_id` (`musteri_id`),
  KEY `son_islem_yonetici_id` (`son_islem_yonetici_id`),
  CONSTRAINT `siparisler_ibfk_1` FOREIGN KEY (`musteri_id`) REFERENCES `musteriler` (`id`),
  CONSTRAINT `siparisler_ibfk_2` FOREIGN KEY (`son_islem_yonetici_id`) REFERENCES `yoneticiler` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `siparisler`
--

LOCK TABLES `siparisler` WRITE;
/*!40000 ALTER TABLE `siparisler` DISABLE KEYS */;
INSERT INTO `siparisler` VALUES (1,1,'DUSKINO20',5090.00,1018.00,4072.00,'**** **** **** 3456','Tamamlandı',1,'2026-12-09 17:52:26'),(2,2,'DUSKINO20',12090.00,2418.00,9672.00,'**** **** **** 3456','Tamamlandı',1,'2026-12-09 18:03:47'),(3,1,'DUSKINO20',11769.00,2353.80,9415.20,'**** **** **** 3456','Tamamlandı',1,'2026-12-10 10:42:54'),(4,3,'DUSKINO20',6200.00,1240.00,4960.00,'**** **** **** 3456','Tamamlandı',1,'2026-12-10 19:20:30'),(5,2,NULL,9120.00,0.00,9120.00,'**** **** **** 3456','Kargoda / Teslime Hazır',1,'2026-12-11 10:17:26'),(6,1,NULL,13069.00,0.00,13069.00,'**** **** **** 3456','Hazırlanıyor',1,'2026-12-12 13:00:18'),(7,1,NULL,22340.00,0.00,22340.00,'**** **** **** 3456','Onay Bekliyor',NULL,'2026-12-14 17:59:43');
/*!40000 ALTER TABLE `siparisler` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `urun_tonlari`
--

DROP TABLE IF EXISTS `urun_tonlari`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `urun_tonlari` (
  `id` int NOT NULL AUTO_INCREMENT,
  `urun_id` int NOT NULL,
  `ton_adi` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  `renk_kodu` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '#B86F8A',
  `stok` int NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `urun_id` (`urun_id`),
  CONSTRAINT `urun_tonlari_ibfk_1` FOREIGN KEY (`urun_id`) REFERENCES `urunler` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=382 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `urun_tonlari`
--

LOCK TABLES `urun_tonlari` WRITE;
/*!40000 ALTER TABLE `urun_tonlari` DISABLE KEYS */;
INSERT INTO `urun_tonlari` VALUES (1,1,'015 Cherry','#C82538',13),(2,1,'001 Pink','#F5BACB',18),(3,1,'012 Rosewood','#B66F75',7),(4,2,'Happy (Soğuk Pembe)','#E25E84',16),(5,2,'Hope (Nude Gül)','#CC7A7A',12),(6,2,'Joy (Şeftali)','#EA7763',8),(7,3,'Hot Chocolit','#6D4339',15),(8,3,'Fu$$y','#D98E96',9),(9,3,'Fenty Glow','#C67B6B',13),(10,4,'1 Fair','#F5E1D3',9),(11,4,'2.5 Fair/Medium','#E9C5AD',11),(12,4,'4 Medium','#D4A582',7),(13,5,'2 Fair','#F3D8C6',9),(14,5,'4 Light Golden','#E7C19D',11),(15,5,'7.5 Medium','#C99B75',6),(16,6,'Soleil Tan Bronze','#B98562',11),(17,6,'Medium Bronze','#9E6847',8),(18,6,'Deep Bronze','#7B4D35',3),(19,7,'Vanilla','#F4DAC8',15),(20,7,'Custard','#E8C2A0',11),(21,7,'Macadamia','#DBAE86',7),(22,8,'01 Noir (Siyah)','#141414',19),(23,8,'02 Unapologetic Brown','#432B23',9),(24,9,'Ruby Woo','#B11226',14),(25,9,'Velvet Teddy','#B8786A',17),(26,9,'Hot Girl Pink','#D84E89',10),(27,10,'17 Pearly Mauve','#C58A9D',21),(28,10,'20 Chestnut','#8B584C',13),(29,10,'01 Clear','#F6EFF4',19),(30,11,'Very Black','#101010',24),(31,11,'Cosmic Black','#1D1A24',14),(32,12,'Black (Siyah)','#0F0F0F',21),(33,12,'Dark Chocolate','#3E2720',11),(34,13,'0.5-2 Very Light','#F5DDD0',14),(35,13,'2-3 Light','#EBC7B2',12),(36,14,'01 Light','#EBD0BC',9),(37,14,'02 Medium','#D6B092',8),(38,15,'10 Beige','#EDD3BF',9),(39,15,'20 Beige','#DEC0A8',7),(40,16,'02 Pink (Göz Altı)','#F2A7B0',16),(41,16,'04 Green (Kızarıklık)','#A3C9A8',12),(42,17,'1 Fair','#F5E0CF',13),(43,17,'2 Medium','#E6C2A3',9),(44,18,'Amber (Soğuk Kontür)','#8C7466',11),(45,18,'Mocha','#755342',8),(46,19,'Enlighten (Şampanya)','#F6E5D4',15),(47,19,'Exhilarate (Altın)','#EED0A7',10),(48,20,'100 ml Şeffaf','#EAE3EB',18),(49,21,'100 Stora Dolls','#9E736D',9),(50,21,'400 Babylone Roses','#A14E65',3),(51,22,'9 Cold Copper','#B37E6E',12),(52,22,'11 Bronze','#8F624D',10),(53,23,'01 Noir','#161616',15),(54,23,'02 Brun','#4F352B',11),(55,24,'Siyah / Doğal Hacim','#211A20',14),(56,25,'Medium Brown','#5C4337',18),(57,25,'Dark Brown','#3B2921',15),(58,26,'Transparent (Şeffaf)','#EFEAEF',24),(59,27,'302 Gül Kurusu','#A95C68',20),(60,27,'314 Sıcak Nude','#9C6859',16),(61,28,'541 Natural Sienna','#9F4B47',11),(62,28,'351 Natural Nude','#BA737B',13),(63,29,'Gül Kurusu Sünger','#C98A9E',22),(64,30,'Mürdüm Kadife Puf','#6E3B63',19),(65,31,'Siyah & Gold Sap','#2A2126',10),(66,32,'3\'lü Göz Seti','#4C2248',12),(67,1,'pearl pink','#eba2bd',10),(68,33,'001 Universal Blur','#F4EAE1',15),(69,33,'002 Glow Boost','#F7DEC8',11),(70,34,'Gold Blur (Orijinal)','#EED6B8',14),(71,34,'Silver Blur','#EAE6E3',9),(72,35,'Natural Glow','#F2E5DC',12),(73,35,'Rose Hydrating','#F3D8D6',10),(74,36,'Aqua Dewy Base','#EAF3F5',13),(75,36,'Luminous Beige','#EBDAC9',8),(76,37,'Oil-Free Smoothing','#F0EAE4',14),(77,37,'Radiant Satin','#F3DFD2',11),(78,38,'Pinklite','#F5D5DC',18),(79,38,'Goldlite','#F3DFB8',12),(80,39,'Illuminating Dew','#F4E3D3',16),(81,39,'Pore Diffusing','#F2E8DF',13),(82,40,'Soft Matte','#EFE4DA',15),(83,40,'Hydrating','#F5EAE0',11),(84,41,'10-in-1 Marshmellow','#F8E3E8',22),(85,41,'Smooth & Grip','#F5EAE5',16),(86,42,'1N Neutral','#F2DAC8',14),(87,42,'2W Warm','#E4C3A5',12),(88,43,'LN4 Light Neutral','#EDD3BE',13),(89,43,'MN1 Medium Neutral','#DFBA99',10),(90,44,'BD21 Beige Dore','#EED3BA',11),(91,44,'B30 Beige','#DFBA98',9),(92,45,'1N1 Ivory Nude','#F1D9C4',18),(93,45,'2W1 Dawn','#E3BF9E',15),(94,46,'210C Light Cool','#F2D6C7',14),(95,46,'315W Medium Warm','#DFB694',11),(96,47,'2 Neutral','#F0D8C3',13),(97,47,'5 Neutral','#DEB898',10),(98,48,'Mont Blanc (Light)','#F3DAC8',15),(99,48,'Punjab (Medium)','#E2BC9A',12),(100,49,'NC15 Fair','#F1D8C1',20),(101,49,'NC25 Light Medium','#E3C09E',16),(102,50,'150 Light Neutral','#F1D9C6',14),(103,50,'230 Medium','#DFB998',12),(104,51,'Light','#F2DAC9',12),(105,51,'Medium Light','#E5C4A8',10),(106,52,'Finland (Light)','#F3DCCB',14),(107,52,'Alaska (Light-Medium)','#E6C3A4',11),(108,53,'16N Fair-Light','#F1D7C4',15),(109,53,'24N Light-Medium','#E2BE9F',12),(110,54,'2 Fair-Light','#F2D9C6',16),(111,54,'6 Light-Medium','#E2BD9C',13),(112,55,'01 Light','#F0D8C7',11),(113,55,'02 Medium','#E2BC9F',9),(114,56,'02 Natural','#EBD0B9',18),(115,56,'03 Medium','#DFBA9A',14),(116,57,'Light Sheer Tint','#F1D9C7',22),(117,57,'Medium Sheer Tint','#E2BD9E',19),(118,58,'01 Light','#F1DCD0',15),(119,58,'02 Medium','#E4C3AA',12),(120,59,'Anti-Redness Green','#B6D3B0',20),(121,59,'Universal Peach','#ECC6B1',15),(122,60,'01 Ivory Glow','#F2DDD0',10),(123,60,'02 Beige Glow','#E5C3A8',8),(124,61,'Light Peach','#F2BAA3',13),(125,61,'Medium Deep Red-Orange','#D97B5C',10),(126,62,'1 Fair','#F4C5AE',13),(127,62,'2 Medium','#E6A07E',11),(128,63,'02 Peach','#F0B69D',15),(129,63,'04 Rose Quartz','#EAB2BA',12),(130,64,'1N Neutral','#F4DFCE',16),(131,64,'2N Neutral','#E7C7AC',13),(132,65,'1 Luminous Radiance','#F6DFD2',14),(133,65,'2 Luminous Ivory','#EDD0BC',11),(134,66,'3 Fair-Light','#F3DCCB',11),(135,66,'4.5 Light-Medium','#E6C3A5',10),(136,67,'1C Light','#F4DCD0',15),(137,67,'2W Light Medium','#E6C2A3',11),(138,68,'105W Fair','#F5E0CF',14),(139,68,'215C Light','#E8C5B0',11),(140,69,'2 Fair','#F4DEC9',15),(141,69,'5 Medium','#E4BE9C',12),(142,70,'NC15','#F3DBC6',18),(143,70,'NC20','#EAD0B5',15),(144,71,'Light','#F4DEC9',22),(145,71,'Beige','#E7C5A8',18),(146,72,'00 Ivory','#F5DFD0',25),(147,72,'01 Light','#ECD0BA',21),(148,73,'10 Clair (Translucent)','#F6EAE0',14),(149,73,'20 Clair Translucent','#EED8C5',11),(150,74,'Crystal (Transparan)','#F5EFEA',16),(151,74,'Shore','#E7C9AE',10),(152,75,'Translucent','#F5ECE4',15),(153,75,'Light','#EED7C2',12),(154,76,'Butter (Light)','#F3DFC8',14),(155,76,'Banana (Light-Medium)','#EBD0AA',11),(156,77,'Fair-Medium','#9A7D6B',15),(157,77,'Medium-Deep','#7A5B49',11),(158,78,'001 Universal','#A58673',13),(159,78,'002 Smoky','#836454',10),(160,79,'200 Hazelnut','#9E7B64',16),(161,79,'201 Chocolate','#765341',12),(162,80,'Fair','#A68773',20),(163,80,'Medium','#8B6854',16),(164,81,'01 Light-Medium','#B58362',15),(165,81,'02 Original Laguna','#9E6E4E',13),(166,82,'1 Fair','#C59574',14),(167,82,'2 Medium','#AA7755',11),(168,83,'Power Boost','#B88464',16),(169,83,'Happy Sol','#9D6A4C',12),(170,84,'All Butt\'d Up','#C4916E',20),(171,84,'Deserve Butta','#A67251',17),(172,85,'001 Pink','#F5A9C4',18),(173,85,'004 Coral','#EE8B79',13),(174,86,'37 Peachy Nude','#E69B88',14),(175,86,'44 Nude Lavalliere','#CA7C8F',12),(176,87,'53 Bold Pink','#E5748E',13),(177,87,'62 Delicate Mauve','#C98595',11),(178,88,'Pillow Talk','#D88D96',15),(179,88,'Pink Pop','#EC7FA0',12),(180,89,'Orgasm (Şeftali Altın)','#E77B7F',19),(181,89,'Behave (Soft Matte Pembe)','#D68A8E',14),(182,90,'Blush, Please','#C8807E',17),(183,90,'So Natural','#D18E7F',14),(184,91,'Petal Poppin','#E98FA8',15),(185,91,'Cool Berry','#A95272',12),(186,92,'04 Golden Peach','#E68A75',18),(187,92,'07 Natural Rose','#CF7C88',15),(188,93,'My Butta Half','#D98594',21),(189,93,'U Know Butta','#E88B7D',17),(190,94,'01 Pearly','#F7EAE3',14),(191,94,'02 Rosy','#F2D0D4',12),(192,95,'Sculpting (Islak Görünüm)','#F4EDE8',12),(193,95,'Golden Light','#EED3AC',10),(194,96,'Spotlight','#F2DFCC',16),(195,96,'Pinkgasm','#ECAFB9',13),(196,97,'Lightning Dust / Fire Crystal','#F3DFCA',15),(197,97,'Mean Money / Hu$tla Baby','#E8C5A5',12),(198,98,'100 ml Orijinal','#EFE7EB',18),(199,98,'200 ml Jumbo','#E5D9DF',10),(200,99,'85 ml Mist','#F5EAE8',16),(201,99,'35 ml Seyahat Boy','#EEDAD7',14),(202,100,'60 ml Matte Finish','#EAEAE8',22),(203,100,'180 ml Jumbo Matte','#DCDCD9',15),(204,101,'75 ml 3-Second Mist','#EFE9EC',24),(205,101,'150 ml Büyük Boy','#E3DCE0',16),(206,102,'669 Soft Cashmere','#9C7E77',12),(207,102,'743 Petal Tutu','#C9989E',10),(208,103,'308 Clair-Obscur','#8A6F63',11),(209,103,'352 Elemental','#A6887D',9),(210,104,'Pillow Talk (Gül Kurusu)','#C48A8E',13),(211,104,'Exaggereyes','#A88276',11),(212,105,'Rose Lens','#BE8189',15),(213,105,'Encrypted Kryptonite','#75686E',12),(214,106,'22 Rayon','#D4B69F',12),(215,106,'26 Quartz Rose','#C9969B',10),(216,107,'Discotheque','#B5897C',14),(217,107,'Joie de Glitz','#C9A886',11),(218,108,'200 Champagne','#DEC1A5',19),(219,108,'218 Grapefruit Pink','#DC8E91',15),(220,109,'Wowza Peach','#E6A88E',20),(221,109,'Grape Soda','#AE82B5',15),(222,110,'090 Black','#141414',20),(223,110,'694 Brown','#4A3429',12),(224,111,'10 Noir','#111111',16),(225,111,'20 Brun','#473127',10),(226,112,'01 Extreme Black','#151515',17),(227,112,'02 Extreme Brown','#4D3529',11),(228,113,'01 Glossy Black','#121212',22),(229,113,'01 Waterproof Black','#1A1A1A',15),(230,114,'Explicit Black','#101010',18),(231,114,'Brown','#4A3227',12),(232,115,'Black Stack','#141414',21),(233,115,'Chestnut Stack','#54382B',13),(234,116,'True Black','#131313',19),(235,116,'Waterproof Black','#1B1B1B',14),(236,117,'Black','#141414',25),(237,117,'Very Black','#0C0C0C',20),(238,118,'091 Matte Black','#141414',18),(239,118,'781 Matte Brown','#4E3629',12),(240,119,'01 Noir','#121212',15),(241,119,'02 Brun','#4B3328',11),(242,120,'01 Black','#151515',22),(243,120,'02 Brown','#523A2E',16),(244,121,'800 Intense Black','#111111',24),(245,121,'810 Deep Brown','#493227',18),(246,122,'88 Noir Intense','#141414',16),(247,122,'928 Eros (Bordo)','#5C2232',11),(248,123,'Glide or Die (Siyah)','#121212',18),(249,123,'Skip the Waitlist (Kahve)','#4E362A',15),(250,124,'16 Black','#151515',22),(251,124,'04 Deep Brown','#483126',17),(252,125,'900 Deep Onyx','#131313',24),(253,125,'910 Bold Brown','#4D3529',19),(254,126,'Matte Silver & Black','#2C2C2E',14),(255,126,'Limited Edition Gold','#C6A364',9),(256,127,'Classic Black Ergonomic','#1E1E20',15),(257,127,'Chrome Silver','#B5B8BD',11),(258,128,'Rose Gold Curler','#C9988E',20),(259,128,'Matte Black Curler','#222224',16),(260,129,'Wispy Flutter','#1F1B1A',18),(261,129,'Fringe Glam','#181515',14),(262,130,'02 Chestnut','#664838',16),(263,130,'03 Brown','#4B3428',14),(264,131,'Warm Brown','#5D4032',17),(265,131,'Dark Brown','#412C22',15),(266,132,'Taupe','#7B6759',22),(267,132,'Espresso','#432F25',19),(268,133,'105 Brunette','#5B4133',21),(269,133,'109 Ebony','#33251F',17),(270,134,'Clear (Şeffaf)','#EFEFEF',20),(271,134,'Soft Hold','#E5E3E1',15),(272,135,'Clear Brow Gel','#F0F0F0',16),(273,135,'Brigitte (Medium Brown)','#614436',12),(274,136,'Clear (Şeffaf Sabitleyici)','#F2F2F2',18),(275,136,'Medium Warm','#6A4C3C',13),(276,137,'Clear Glue','#EDEDED',25),(277,137,'Medium Brown','#5E4335',19),(278,138,'999 Velvet (İkonik Kırmızı)','#B61A2A',16),(279,138,'100 Nude Look','#BA8077',14),(280,139,'NM Nu Muse','#B26E6E',14),(281,139,'RM Rouge Muse','#A81C2E',11),(282,140,'90 Jour','#C7797D',15),(283,140,'56 Moment','#8E534F',12),(284,141,'104 Selfless','#B87B75',14),(285,141,'400 Four Hundred','#A91926',11),(286,142,'557 Persuasive','#B26E68',13),(287,142,'333 Persuasive Coral','#C25148',10),(288,143,'274 French Tea','#BA7772',16),(289,143,'196 French Touch','#A83330',12),(290,144,'Pillow Talk Original','#B9787A',22),(291,144,'Walk of No Shame','#8F3C46',15),(292,145,'805 Rendez-Vous','#BD7674',15),(293,145,'863 Unauthorized','#A51D2B',11),(294,146,'35 Cheeky','#B97475',24),(295,146,'10 Lippy','#9D595C',20),(296,147,'Pillow Talk Original','#B87B7D',20),(297,147,'Pillow Talk Medium','#955C60',16),(298,148,'Whirl','#8E5B57',22),(299,148,'Soar','#A35E69',18),(300,149,'Spiteful (Cool Taupe)','#8F655E',14),(301,149,'Dolce Vita','#B4696C',12),(302,150,'Goal Crusher','#8D5854',21),(303,150,'Rebel Kind','#A8696A',17),(304,151,'107 Seine Sunset','#B97877',20),(305,151,'302 Bois de Rose','#A15E65',16),(306,152,'001 Pink','#F4B8C9',18),(307,152,'012 Rosewood','#B56B70',14),(308,153,'01 Clear Shine','#F7EFF1',15),(309,153,'03 Honey Gleam','#CFA18A',12),(310,154,'02 Spring Fling','#EAA5B3',17),(311,154,'05 Marshmallow Electro','#F5D5DE',13),(312,155,'Crème Brulee','#D99E8E',24),(313,155,'Praline','#AE7366',20),(314,156,'002 Ice','#F5DDE3',25),(315,156,'003 Moon','#E59FA8',22),(316,157,'02 Sweet Fig','#B86972',16),(317,157,'15 Showcasing Nude','#CA8B7E',13),(318,158,'914 Natural Charm','#C58B84',14),(319,158,'928 Pink Delight','#E490A4',11),(320,159,'Orgasm (Şeftali Parıltı)','#E98D91',15),(321,159,'Laguna (Bronz Nude)','#B57D6A',12),(322,160,'Hope (Nude Mauve)','#C17A7C',18),(323,160,'Happy (Cool Pink)','#E46A8E',15),(324,161,'My Main (Clear)','#F5ECEE',23),(325,161,'Scrollin (Mocha)','#8B594B',19),(326,162,'01 Tutu Rose','#F2B8C6',20),(327,162,'02 Organza Sky','#E7D8DF',15),(328,163,'202 Velvet Pink','#CC7382',14),(329,163,'416 Chili','#A73634',11),(330,164,'500 Immaculate Pink','#C67B81',15),(331,164,'400 The Red','#AA1D2B',12),(332,165,'Serenity','#BC746E',18),(333,165,'Affection','#914357',14),(334,166,'03 Strawberry','#CA4C5D',19),(335,166,'07 Rosewood','#9E5B61',15),(336,167,'299 More Scarlet','#B8333D',22),(337,167,'399 More Taupe','#9B6561',18),(338,168,'Dior Black Pro Sponge','#262326',15),(339,168,'Dior Nude Rose Sponge','#DFB6BE',12),(340,169,'Burgundy Multi-Sponge','#8A3B53',18),(341,169,'Soft Mauve Sponge','#C7A2B1',14),(342,170,'Kiko Magenta Blender','#C45379',22),(343,170,'Soft Beige Blender','#E4C8BC',18),(344,171,'Marshmellow Pink Sponge','#F1BBC9',24),(345,171,'Lilac Sponge','#CBB2D6',19),(346,172,'Lil Precision Puff (Tekli)','#6A4252',18),(347,172,'Duo Pack Puff','#7D5465',14),(348,173,'Night Crimson Puff','#5D2337',16),(349,173,'Champagne Velvet Puff','#E6D0C5',13),(350,174,'2\'li Siyah Kadife Puf','#242224',19),(351,174,'2\'li Pudra Pembe Puf','#E4C4CA',15),(352,175,'Kare Kadife Puf','#C29BB0',22),(353,175,'Üçgen Detay Puf','#DFC7D2',18),(354,176,'N°11 Fluid Foundation','#211F21',14),(355,176,'N°16 Kabuki Powder','#383236',11),(356,177,'N°101 2-in-1 Foundation','#1C1B1D',12),(357,177,'N°110 Blush Brush','#322E32',10),(358,178,'170S Slant Kabuki','#1E1D1F',17),(359,178,'159S Duo Fibre Blush','#2F2C30',13),(360,179,'Liquid Blush Brush','#D5B2B7',19),(361,179,'Concealer Brush','#C49EA5',16),(362,180,'217S Blending Brush','#222022',18),(363,180,'239S Eye Shader Brush','#353135',14),(364,181,'N°21 Eyeshadow Shader','#1E1D1F',14),(365,181,'N°24 Eyeliner Brush','#2E2B2E',11),(366,182,'High-Pigment #22','#262325',15),(367,182,'Precision Crease #24','#383437',12),(368,183,'Eyes 51 (2\'li Göz Seti)','#4A214D',20),(369,183,'Eyes 56 Round Blending','#693B6B',16),(370,184,'02 Medium','#B6805A',15),(371,184,'03 Medium Deep','#996444',11),(372,185,'1N1 Ivory Nude','#EFD4BE',14),(373,185,'2W1 Dawn','#DFB898',12),(374,186,'Pore Minimizer','#F1E8E4',22),(375,186,'32H Matte Setter','#EAEAE8',18),(376,187,'120 Vanilla','#EDD1BC',20),(377,187,'220 Sand','#DFB895',17),(378,188,'620 Worthy','#D97C86',21),(379,188,'630 Glowy Rose','#E68FA3',18),(380,189,'107 Seine Sunset','#B4696C',22),(381,189,'297 Red Passion','#A81C29',16);
/*!40000 ALTER TABLE `urun_tonlari` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `urunler`
--

DROP TABLE IF EXISTS `urunler`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `urunler` (
  `id` int NOT NULL AUTO_INCREMENT,
  `ad` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `marka_id` int NOT NULL,
  `kategori_id` int NOT NULL,
  `fiyat` decimal(10,2) NOT NULL,
  `puan` decimal(2,1) NOT NULL DEFAULT '4.8',
  `gorsel_yolu` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT '',
  `cok_satan` tinyint(1) NOT NULL DEFAULT '0',
  `aktif` tinyint(1) NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  KEY `marka_id` (`marka_id`),
  KEY `kategori_id` (`kategori_id`),
  CONSTRAINT `urunler_ibfk_1` FOREIGN KEY (`marka_id`) REFERENCES `markalar` (`id`),
  CONSTRAINT `urunler_ibfk_2` FOREIGN KEY (`kategori_id`) REFERENCES `kategoriler` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=190 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `urunler`
--

LOCK TABLES `urunler` WRITE;
/*!40000 ALTER TABLE `urunler` DISABLE KEYS */;
INSERT INTO `urunler` VALUES (1,'Dior Addict Lip Glow Oil',10,25,2700.00,4.9,'assets/urun1.webp?v=1796923202467',1,1),(2,'Soft Pinch Likit Allık',3,11,2390.00,4.9,'assets/urun2.webp?v=1796923106359',1,1),(3,'Gloss Bomb Heat Dudak Parlatıcısı',4,24,2390.00,4.8,'assets/urun3.png?v=1796923277216',1,1),(4,'Hollywood Flawless Filter',5,1,3990.00,4.9,'assets/urun4.webp?v=1796923065508',1,1),(5,'Luminous Silk Fondöten',15,2,4550.00,4.9,'assets/urun5.webp?v=1796923311631',1,1),(6,'Les Beiges Cream-Gel Bronzer',12,10,3500.00,4.8,'assets/urun6.webp?v=1796923135961',1,1),(7,'Radiant Creamy Kapatıcı',2,7,3690.00,4.9,'assets/urun7.jpg?v=1796922404699',1,1),(8,'Lash Clash Hacim Maskara',11,16,3150.00,4.8,'assets/urun8.webp?v=1796923392443',1,1),(9,'MACximal Silky Matte Ruj',1,22,1699.00,4.9,'assets/urun9.webp?v=1796923434280',1,1),(10,'3D Hydra Lip Gloss',6,24,1399.00,4.8,'assets/urun10.webp?v=1796923496545',1,1),(11,'Lash Sensational Sky High Maskara',8,16,599.00,4.7,'assets/urun11.webp?v=1796923564258',1,1),(12,'Epic Ink Waterproof Eyeliner',7,17,499.00,4.8,'assets/urun12.jpg?v=1796923620773',1,1),(13,'True Match Nude Plumping Tinted Serum',9,3,749.00,4.7,'assets/urun13.jpg?v=1796923846415',1,1),(14,'Double Wear Stay-in-Place BB Krem',14,4,2450.00,4.7,'assets/urun14.jpg?v=1796923871775',1,1),(15,'CC Cream Complete Correction SPF 50',12,5,3850.00,4.8,'assets/urun15.jpg?v=1796923971944',1,1),(16,'Pro Fix Stick Renk Düzenleyici',7,6,549.00,4.6,'assets/urun16.jpg?v=1796924082880',0,1),(17,'Airbrush Flawless Finish Sabitleyici Pudra',5,8,2950.00,4.9,'assets/urun17.webp?v=1796924111519',0,1),(18,'Match Stix Matte Contour Skinstick',4,9,2190.00,4.7,'assets/urun18.jpg?v=1796924176300',0,1),(19,'Positive Light Silky Touch Aydınlatıcı',3,12,2150.00,4.8,'assets/urun19.jpg?v=1796924295191',0,1),(20,'Fix+ Stay Over Makyaj Sabitleme Spreyi',1,13,1850.00,4.8,'assets/urun20.webp?v=1796924458491',0,1),(21,'Couture Mini Clutch Far Paleti',11,14,3990.00,4.9,'assets/urun21.webp?v=1796924564485',0,1),(22,'Eye Tint Likit Göz Farı',15,15,2350.00,4.8,'assets/urun22.webp?v=1796924619083',0,1),(23,'Le Crayon Khôl Göz Kalemi',13,18,1650.00,4.7,'assets/urun23.webp?v=1796924653376',0,1),(24,'Full Lash Curler & Kirpik Seti',1,19,1490.00,4.6,'assets/urun24.webp?v=1796924683280',0,1),(25,'Express Brow Ultra Slim Kaş Kalemi',8,20,429.00,4.6,'assets/urun25.webp?v=1796924718929',0,1),(26,'The Brow Glue Şekillendirici Kaş Jeli',7,21,489.00,4.7,'assets/urun26.webp?v=1796924824383',0,1),(27,'Creamy Comfort Dudak Kalemi',6,23,599.00,4.7,'assets/urun27.jpg?v=1796924865500',0,1),(28,'Dior Addict Lip Tattoo Tint',10,26,2490.00,4.8,'assets/urun28.png?v=1796924908622',0,1),(29,'Precision Makeup Sponge 100 Sünger',4,27,1150.00,4.7,'assets/urun29.webp?v=1796924955706',0,1),(30,'Always an Optimist Kadife Pudra Pufu',3,28,990.00,4.6,'assets/urun30.jpg?v=1796925018901',0,1),(31,'Sculpting Foundation Yüz Fırçası',14,29,2650.00,4.8,'assets/urun31.webp?v=1796925054111',0,1),(32,'Precision Göz Fırçaları 3\'lü Set',13,30,3100.00,4.8,'assets/urun32.jpg?v=1796925114787',0,1),(33,'Backstage Face & Body Primer',10,1,2450.00,4.8,'assets/urun33.jpg?v=1796925199467',0,1),(34,'Touche Éclat Blur Primer',11,1,2850.00,4.8,'assets/urun34.webp?v=1796925229265',0,1),(35,'Luminous Silk Hydrating Primer',15,1,2990.00,4.8,'assets/urun35.webp?v=1796925262972',0,1),(36,'Futurist Aqua Brilliance Primer',14,1,2350.00,4.7,'assets/urun36.jpg?v=1796925302248',0,1),(37,'La Base Pro Makyaj Bazı',13,1,2290.00,4.7,'assets/urun37.jpg?v=1796925368797',0,1),(38,'Strobe Cream Aydınlatıcı Baz',1,1,1890.00,4.8,'assets/urun38.webp?v=1796925413446',0,1),(39,'Always an Optimist Illuminating Primer',3,1,1650.00,4.7,'assets/urun39.jpg?v=1796925453934',0,1),(40,'Pro Filt\'r Instant Retouch Primer',4,1,1950.00,4.7,'assets/urun40.jpg?v=1796925496521',0,1),(41,'The Marshmellow Smoothing Primer',7,1,699.00,4.6,'assets/urun41.webp?v=1796925546900',0,1),(42,'Forever Skin Glow Fondöten',10,2,3450.00,4.9,'assets/urun42.webp?v=1796925580763',0,1),(43,'All Hours Luminous Matte Fondöten',11,2,3650.00,4.8,'assets/urun43.webp?v=1796925630600',0,1),(44,'Ultra Le Teint Fondöten',12,2,3950.00,4.8,'assets/urun44.webp?v=1796925665516',0,1),(45,'Double Wear Stay-in-Place Fondöten',14,2,3290.00,4.9,'assets/urun45.webp?v=1796925705838',0,1),(46,'Teint Idole Ultra Wear Fondöten',13,2,3190.00,4.8,'assets/urun46.webp?v=1796925734781',0,1),(47,'Beautiful Skin Fondöten',5,2,3100.00,4.7,'assets/urun47.webp?v=1796925784623',0,1),(48,'Light Reflecting Fondöten',2,2,2950.00,4.8,'assets/urun48.jpg?v=1796925848530',0,1),(49,'Studio Fix Fluid SPF 15 Fondöten',1,2,2190.00,4.8,'assets/urun49.webp?v=1796925923122',0,1),(50,'Pro Filt\'r Soft Matte Fondöten',4,2,2290.00,4.7,'assets/urun50.webp?v=1796926135860',0,1),(51,'Les Beiges Water-Fresh Tint',12,3,3750.00,4.8,'assets/urun51.webp?v=1796926197198',0,1),(52,'Pure Radiant Tinted Moisturizer',2,3,2450.00,4.7,'assets/urun52.webp?v=1796926229742',0,1),(53,'Positive Light Tinted Moisturizer',3,3,1890.00,4.7,'assets/urun53.webp?v=1796926335717',0,1),(54,'Eaze Drop Blurring Skin Tint',4,3,1950.00,4.8,'assets/urun54.jpg?v=1796926366640',0,1),(55,'Diorskin Forever Skin Veil BB',10,4,2890.00,4.7,'assets/urun55.webp?v=1796926438541',0,1),(56,'Daily Protection BB Cream SPF 30',6,4,690.00,4.6,'assets/urun56.jpg?v=1796926480835',0,1),(57,'Dream Fresh BB Cream',8,4,429.00,4.5,'assets/urun57.jpg?v=1796926641755',0,1),(58,'Skin Trainer CC Blur Krem',6,5,890.00,4.6,'assets/urun58.jpg?v=1796926691468',0,1),(59,'C\'est Magic CC Krem Kızarıklık Karşıtı',9,5,599.00,4.6,'assets/urun59.jpg?v=1796931305143',0,1),(60,'Absolue Precious Cells CC Cream',13,5,3450.00,4.8,'assets/urun60.webp?v=1796931393389',0,1),(61,'Radiant Creamy Color Corrector',2,6,1790.00,4.7,'assets/urun61.webp?v=1796931443655',0,1),(62,'Magic Vanish Color Corrector',5,6,2050.00,4.8,'assets/urun62.webp?v=1796931529949',0,1),(63,'Bright Fix Eye Brightener Corrector',4,6,1450.00,4.7,'assets/urun63.jpg?v=1796931643648',0,1),(64,'Forever Skin Correct Kapatıcı',10,7,2390.00,4.9,'assets/urun64.webp?v=1796931719551',0,1),(65,'Touche Éclat Aydınlatıcı Kapatıcı',11,7,2290.00,4.8,'assets/urun65.jpg?v=1796931795937',0,1),(66,'Luminous Silk Kapatıcı',15,7,2590.00,4.8,'assets/urun66.jpg?v=1796931849938',0,1),(67,'Double Wear Radiant Kapatıcı',14,7,2150.00,4.7,'assets/urun67.webp?v=1796931987607',0,1),(68,'Teint Idole Ultra Wear Care & Glow Kapatıcı',13,7,1990.00,4.7,'assets/urun68.webp?v=1796932047574',0,1),(69,'Beautiful Skin Radiant Kapatıcı',5,7,2190.00,4.8,'assets/urun69.webp?v=1796932114427',0,1),(70,'Studio Fix 24-Hour Smooth Wear Kapatıcı',1,7,1490.00,4.7,'assets/urun70.webp?v=1796932292653',0,1),(71,'Bare With Me Concealer Serum',7,7,549.00,4.8,'assets/urun71.webp?v=1796932382893',0,1),(72,'Instant Anti Age Eraser Kapatıcı',8,7,449.00,4.8,'assets/urun72.webp?v=1796932463310',0,1),(73,'Poudre Universelle Libre Pudra',12,8,3290.00,4.9,'assets/urun73.jpg?v=1796932506948',0,1),(74,'Light Reflecting Setting Powder',2,8,2290.00,4.8,'assets/urun74.webp?v=1796932554245',0,1),(75,'Studio Fix Pro Set + Blur Pudra',1,8,1790.00,4.7,'assets/urun75.jpg?v=1796932600451',0,1),(76,'Pro Filt\'r Instant Retouch Setting Powder',4,8,2090.00,4.8,'assets/urun76.webp?v=1796932665515',0,1),(77,'Hollywood Contour Wand',5,9,2390.00,4.8,'assets/urun77.jpg?v=1796932708065',0,1),(78,'Backstage Contour Palette',10,9,2950.00,4.7,'assets/urun78.webp?v=1796932812447',0,1),(79,'Sculpting Stick Kontür',6,9,649.00,4.6,'assets/urun79.jpg?v=1796932857104',0,1),(80,'Wonder Stick Dual-Ended Kontür',7,9,629.00,4.7,'assets/urun80.jpg?v=1796932908705',0,1),(81,'Laguna Bronzing Cream',2,10,2390.00,4.9,'assets/urun81.jpg?v=1796932971221',0,1),(82,'Airbrush Bronzer',5,10,2890.00,4.8,'assets/urun82.webp?v=1796933015016',0,1),(83,'Warm Wishes Effortless Bronzer Stick',3,10,1590.00,4.8,'assets/urun83.webp?v=1796933220608',0,1),(84,'Buttermelt Bronzer',7,10,579.00,4.7,'assets/urun84.webp?v=1796933305953',0,1),(85,'Rosy Glow Allık',10,11,2450.00,4.9,'assets/urun85.webp?v=1796933346000',0,1),(86,'Make Me Blush Likit Allık',11,11,2350.00,4.8,'assets/urun86.jpg?v=1796933393979',0,1),(87,'Luminous Silk Cheek Tint Allık',15,11,2550.00,4.8,'assets/urun87.webp?v=1796933438148',0,1),(88,'Pillow Talk Matte Beauty Blush Wand',5,11,2290.00,4.8,'assets/urun88.webp?v=1796933471947',0,1),(89,'Orgasm Edge Pudra Allık',2,11,2150.00,4.9,'assets/urun89.webp?v=1796933514993',0,1),(90,'Glow Play Cushiony Blush Allık',1,11,1690.00,4.8,'assets/urun90.webp?v=1796933564922',0,1),(91,'Cheeks Out Freestyle Cream Allık',4,11,1590.00,4.7,'assets/urun91.webp?v=1796933619429',0,1),(92,'Velvet Touch Creamy Stick Allık',6,11,699.00,4.7,'assets/urun92.jpg?v=1796933671854',0,1),(93,'Buttermelt Blush Allık',7,11,549.00,4.7,'assets/urun93.webp?v=1796933715415',0,1),(94,'Forever Glow Maximizer Aydınlatıcı',10,12,2490.00,4.9,'assets/urun94.png?v=1796933792590',0,1),(95,'Baume Essentiel Aydınlatıcı Stick',12,12,2790.00,4.8,'assets/urun95.webp?v=1796933826383',0,1),(96,'Beauty Light Wand Aydınlatıcı',5,12,2390.00,4.9,'assets/urun96.webp?v=1796933866046',0,1),(97,'Killawatt Freestyle Aydınlatıcı',4,12,2090.00,4.8,'assets/urun97.webp?v=1796933916893',0,1),(98,'Airbrush Flawless Setting Spray',5,13,2150.00,4.9,'assets/urun98.png?v=1796933959279',0,1),(99,'Always an Optimist 4-in-1 Mist',3,13,1590.00,4.7,'assets/urun99.png?v=1796934044668',0,1),(100,'Matte Finish Setting Spray',7,13,499.00,4.7,'assets/urun100.webp?v=1796934107943',0,1),(101,'Infaillible 3-Second Setting Mist',9,13,529.00,4.8,'assets/urun101.webp?v=1796934146639',0,1),(102,'Diorshow 5 Couleurs Far Paleti',10,14,3750.00,4.9,'assets/urun102.webp?v=1796934184158',0,1),(103,'Les 4 Ombres Far Paleti',12,14,3890.00,4.8,'assets/urun103.jpg?v=1796934276071',0,1),(104,'Luxury Palette Pillow Talk Far Paleti',5,14,3290.00,4.8,'assets/urun104.webp?v=1796979610968',0,1),(105,'Connect In Colour 6\'lı Far Paleti',1,14,2190.00,4.7,'assets/urun105.webp?v=1796979656300',0,1),(106,'Ombre Première Laque Likit Far',12,15,2290.00,4.7,'assets/urun106.jpg?v=1796979688143',0,1),(107,'Dazzleshadow Extreme Tekli Far',1,15,1190.00,4.7,'assets/urun107.png?v=1796979753409',0,1),(108,'Water Eyeshadow Tekli Göz Farı',6,15,599.00,4.8,'assets/urun108.webp?v=1796979817110',0,1),(109,'Ultimate Glow Shots Likit Far',7,15,489.00,4.6,'assets/urun109.webp?v=1796979845272',0,1),(110,'Diorshow Iconic Overcurl Maskara',10,16,2290.00,4.9,'assets/urun110.webp?v=1796979879754',0,1),(111,'Le Volume de Chanel Maskara',12,16,2450.00,4.8,'assets/urun111.webp?v=1796979921254',0,1),(112,'Sumptuous Extreme Hacim Maskara',14,16,2090.00,4.7,'assets/urun112.webp?v=1796979956481',0,1),(113,'Lash Idôle Lifting Maskara',13,16,1950.00,4.9,'assets/urun113.webp?v=1796980001982',0,1),(114,'Climax Extreme Maskara',2,16,1790.00,4.7,'assets/urun114.webp?v=1796980072984',0,1),(115,'MACStack Mega Brush Maskara',1,16,1590.00,4.8,'assets/urun115.jpg?v=1796980108999',0,1),(116,'Perfect Strokes Universal Maskara',3,16,1390.00,4.7,'assets/urun116.jpg?v=1796980149520',0,1),(117,'Panorama Hacim Veren Maskara',9,16,579.00,4.8,'assets/urun117.webp?v=1796980189540',0,1),(118,'Diorshow On Stage Liner',10,17,2150.00,4.8,'assets/urun118.webp?v=1796980232757',0,1),(119,'Lines Liberated Waterproof Eyeliner',11,17,2090.00,4.7,'assets/urun119.webp?v=1796980296221',0,1),(120,'Ultimate Pen Long Wear Eyeliner',6,17,549.00,4.7,'assets/urun120.jpg?v=1796980357093',0,1),(121,'Tattoo Liner Ink Pen Eyeliner',8,17,479.00,4.7,'assets/urun121.webp?v=1796980534551',0,1),(122,'Stylo Yeux Waterproof Göz Kalemi',12,18,2150.00,4.8,'assets/urun122.webp?v=1796980610645',0,1),(123,'Colour Excess Gel Pencil Göz Kalemi',1,18,1190.00,4.8,'assets/urun123.jpg?v=1796980762723',0,1),(124,'Lasting Precision Automatic Göz Kalemi',6,18,499.00,4.7,'assets/urun124.webp?v=1796980908748',0,1),(125,'Tattoo Liner Gel Pencil Göz Kalemi',8,18,399.00,4.7,'assets/urun125.jpg?v=1796980957846',0,1),(126,'Backstage Eyelash Curler Kirpik Kıvırıcı',10,19,1750.00,4.8,'assets/urun126.webp?v=1796980983989',0,1),(127,'Le Curler Profesyonel Kirpik Kıvırıcı',13,19,1590.00,4.7,'assets/urun127.jpg?v=1796981031752',0,1),(128,'Eyelash Curler Kirpik Kıvırıcı',6,19,449.00,4.6,'assets/urun128.jpg?v=1796981081111',0,1),(129,'Jumbo Lash Vegan Takma Kirpik',7,19,549.00,4.6,'assets/urun129.jpg?v=1796981137658',0,1),(130,'Diorshow Brow Styler Kaş Kalemi',10,20,1950.00,4.8,'assets/urun130.webp?v=1796981171737',0,1),(131,'Brow Harmony Precision Kaş Kalemi',3,20,1290.00,4.7,'assets/urun131.jpg?v=1796981211515',0,1),(132,'Micro Brow Pencil Kaş Kalemi',7,20,459.00,4.8,'assets/urun132.jpg?v=1796981263412',0,1),(133,'Skinny Definer Kaş Kalemi',9,20,439.00,4.6,'assets/urun133.webp?v=1796981360010',0,1),(134,'Brow Harmony Flexible Lifting Gel',3,21,1190.00,4.8,'assets/urun134.webp?v=1796981405652',0,1),(135,'Legendary Brows Kaş Jeli',5,21,1650.00,4.7,'assets/urun135.webp?v=1796981464763',0,1),(136,'Pro Locked Brow Gel Şeffaf Kaş Jeli',1,21,1150.00,4.7,'assets/urun136.webp?v=1796981495548',0,1),(137,'Super Lock Brow Glue Kaş Jeli',8,21,419.00,4.7,'assets/urun137.webp?v=1796981533150',0,1),(138,'Rouge Dior Satin Ruj',10,22,2490.00,4.9,'assets/urun138.webp?v=1796981575176',0,1),(139,'Rouge Pur Couture Satin Ruj',11,22,2550.00,4.8,'assets/urun139.webp?v=1796981606579',0,1),(140,'Rouge Coco Flash Ruj',12,22,2690.00,4.9,'assets/urun140.webp?v=1796981638382',0,1),(141,'Lip Power Longwear Satin Ruj',15,22,2450.00,4.8,'assets/urun141.webp?v=1796981670455',0,1),(142,'Pure Color Matte Ruj',14,22,2190.00,4.7,'assets/urun142.jpg?v=1796981719350',0,1),(143,'L\'Absolu Rouge Drama Matte Ruj',13,22,2250.00,4.8,'assets/urun143.webp?v=1796981752629',0,1),(144,'Matte Revolution Pillow Talk Ruj',5,22,2050.00,4.9,'assets/urun144.webp?v=1796981797086',0,1),(145,'Explicit Lipstick Satin Ruj',2,22,2150.00,4.8,'assets/urun145.webp?v=1796981839465',0,1),(146,'Super Stay Vinyl Ink Likit Ruj',8,22,549.00,4.8,'assets/urun146.jpg?v=1796981905410',0,1),(147,'Lip Cheat Dudak Kalemi',5,23,1490.00,4.9,'assets/urun147.webp?v=1796981947615',0,1),(148,'Lip Pencil İkonik Dudak Kalemi',1,23,1150.00,4.9,'assets/urun148.png?v=1796981981099',0,1),(149,'Precision Lip Liner Dudak Kalemi',2,23,1390.00,4.7,'assets/urun149.jpg?v=1796982032088',0,1),(150,'Line Loud Lip Pencil Dudak Kalemi',7,23,429.00,4.7,'assets/urun150.png?v=1796982069572',0,1),(151,'Color Riche Couture Dudak Kalemi',9,23,389.00,4.6,'assets/urun151.webp?v=1796982113567',0,1),(152,'Dior Addict Lip Maximizer Gloss',10,24,2490.00,4.9,'assets/urun152.webp?v=1796982161419',0,1),(153,'Prisma Glass Dudak Parlatıcısı',15,24,2250.00,4.8,'assets/urun153.webp?v=1796982198372',0,1),(154,'Juicy Tubes Dudak Parlatıcısı',13,24,1590.00,4.8,'assets/urun154.jpg?v=1796982251524',0,1),(155,'Butter Gloss Dudak Parlatıcısı',7,24,399.00,4.8,'assets/urun155.webp?v=1796982379190',0,1),(156,'Lifter Gloss Hyaluronik Parlatıcı',8,24,499.00,4.9,'assets/urun156.jpg?v=1796982425106',0,1),(157,'Loveshine Candy Glaze Lip Balm',11,25,2390.00,4.9,'assets/urun157.webp?v=1796982464849',0,1),(158,'Rouge Coco Baume Dudak Balmı',12,25,2490.00,4.8,'assets/urun158.jpg?v=1796982510812',0,1),(159,'Afterglow Lip Oil Dudak Yağı',2,25,1790.00,4.8,'assets/urun159.webp?v=1796982540866',0,1),(160,'Soft Pinch Tinted Lip Oil',3,25,1290.00,4.8,'assets/urun160.webp?v=1796982577415',0,1),(161,'Fat Oil Lip Drip Dudak Yağı',7,25,489.00,4.8,'assets/urun161.webp?v=1796982603796',0,1),(162,'Lip Volume Plumping Balm',6,25,529.00,4.6,'assets/urun162.webp?v=1796982679191',0,1),(163,'Rouge Sur Mesure Velvet Lip Tint',11,26,2350.00,4.7,'assets/urun163.webp?v=1796982758484',0,1),(164,'Lip Maestro Velvet Lip Tint',15,26,2390.00,4.8,'assets/urun164.webp?v=1796982783663',0,1),(165,'Soft Pinch Cheek & Lip Tint',3,26,1390.00,4.8,'assets/urun165.webp?v=1796982831249',0,1),(166,'Long Lasting Colour Lip Tint',6,26,599.00,4.6,'assets/urun166.webp?v=1796982889954',0,1),(167,'Color Sensational Ultimatte Tint',8,26,449.00,4.6,'assets/urun167.jpg?v=1796983065070',0,1),(168,'Backstage Blender Makyaj Süngeri',10,27,1390.00,4.7,'assets/urun168.webp?v=1796983100063',0,1),(169,'Liquid Touch Multi-Tasking Sponge',3,27,890.00,4.7,'assets/urun169.jpg',0,0),(170,'3D Precision Makeup Blender',6,27,399.00,4.7,'assets/urun170.webp?v=1796983171342',0,1),(171,'Marshmellow Blending Sponge',7,27,429.00,4.7,'assets/urun171.webp?v=1796983237033',0,1),(172,'Lil Precision Setting Powder Puff',4,28,850.00,4.7,'assets/urun172.jpg',0,0),(173,'Airbrush Flawless Powder Puff',5,28,990.00,4.8,'assets/urun173.png?v=1796983287235',0,1),(174,'Velvet Powder Puff Set',1,28,790.00,4.7,'assets/urun174.webp?v=1796983372996',0,1),(175,'Soft Velvet Powder Puff',6,28,349.00,4.6,'assets/urun175.webp?v=1796983403061',0,1),(176,'Backstage N°11 Fondöten Fırçası',10,29,2590.00,4.9,'assets/urun176.webp?v=1796983430019',0,1),(177,'Les Pinceaux N°101 Fondöten Fırçası',12,29,2790.00,4.8,'assets/urun177.jpg?v=1796983471806',0,1),(178,'170S Synthetic Rounded Slant Fırça',1,29,1990.00,4.9,'assets/urun178.jpg?v=1796983511943',0,1),(179,'Soft Pinch Liquid Blush Brush',3,29,1390.00,4.8,'assets/urun179.jpg?v=1796983559282',0,1),(180,'217S Göz Farı Karıştırma Fırçası',1,30,1490.00,4.9,'assets/urun180.png?v=1796983603829',0,1),(181,'Backstage N°21 Far Gölgelendirme Fırçası',10,30,1890.00,4.8,'assets/urun181.jpg?v=1796983705225',0,1),(182,'High-Pigment Eyeshadow Brush #22',2,30,1650.00,4.7,'assets/urun182.jpg?v=1796983748108',0,1),(183,'Eyes 51 Shader & Blending Fırça Seti',6,30,699.00,4.7,'assets/urun183.webp?v=1796983778629',0,1),(184,'Bronze Goddess Powder Bronzer',14,10,2690.00,4.8,'assets/urun184.jpg?v=1796983837149',0,1),(185,'Double Wear Stay-in-Place Pudra',14,8,2590.00,4.8,'assets/urun185.webp?v=1796983870131',0,1),(186,'Prime Lab Pore Minimizer Primer',9,1,589.00,4.7,'assets/urun186.jpg?v=1796983900200',0,1),(187,'Infaillible 32H Fresh Wear Fondöten',9,2,649.00,4.8,'assets/urun187.webp?v=1796983941019',0,1),(188,'Lumi Le Liquid Blush Allık',9,11,529.00,4.7,'assets/urun188.webp?v=1796984009394',0,1),(189,'Color Riche Satin Ruj',9,22,479.00,4.8,'assets/urun189.jpg?v=1796984066802',0,1);
/*!40000 ALTER TABLE `urunler` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `yoneticiler`
--

DROP TABLE IF EXISTS `yoneticiler`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `yoneticiler` (
  `id` int NOT NULL AUTO_INCREMENT,
  `ad_soyad` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `kullanici_kodu` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sifre_hash` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `kullanici_kodu` (`kullanici_kodu`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `yoneticiler`
--

LOCK TABLES `yoneticiler` WRITE;
/*!40000 ALTER TABLE `yoneticiler` DISABLE KEYS */;
INSERT INTO `yoneticiler` VALUES (1,'Sıla Kılıçaslan','yonetici1','8d969eef6ecad3c29a3a629280e686cf0c3f5d5a86aff3ca12020c923adc6c92'),(2,'Zeynep Alişan','yonetici2','481f6cc0511143ccdd7e2d1b1b94faf0a700a8b49cd13922a70b5ae28acaa8c5');
/*!40000 ALTER TABLE `yoneticiler` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-15  0:22:16
