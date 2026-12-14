-- MySQL dump 10.13  Distrib 8.4.13, for Linux (x86_64)
--
-- Host: 127.0.0.1    Database: pharmaledger
-- ------------------------------------------------------
-- Server version	8.4.13-0ubuntu0.26.04.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `app_users`
--

DROP TABLE IF EXISTS `app_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `app_users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `password_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL,
  `role` enum('admin','staff') CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'staff',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_app_username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_users`
--

LOCK TABLES `app_users` WRITE;
/*!40000 ALTER TABLE `app_users` DISABLE KEYS */;
INSERT INTO `app_users` VALUES (1,'shirshankit','pbkdf2_sha256$200000$54139d8809a8a9bd1d602c735ca6ae9a$4ae219df1bcafdafabd604600023d2962dc6c4b90b3b8c74d952bf6c72c4e061','admin','2026-12-14 15:59:08');
/*!40000 ALTER TABLE `app_users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `customers`
--

DROP TABLE IF EXISTS `customers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `customers` (
  `customer_id` int NOT NULL AUTO_INCREMENT,
  `customer_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `patient_or_animal_name` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `doctor_name` varchar(120) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `customer_gstin` char(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `state_code` char(2) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '09',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`customer_id`),
  KEY `idx_customer_phone` (`phone`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `customers`
--

LOCK TABLES `customers` WRITE;
/*!40000 ALTER TABLE `customers` DISABLE KEYS */;
INSERT INTO `customers` VALUES (1,'Walk-in Retail Customer','9000000000',NULL,NULL,NULL,'09','2026-12-12 16:35:58'),(2,'Ramesh Sharma','9897123456','Aarav Sharma (Child)','Dr. V.K. Gupta',NULL,'09','2026-12-12 16:35:58'),(3,'Suresh Yadav (Dairy Farm)','9411987654','Murrah Buffalo #4','Dr. R.P. Singh (Vet)',NULL,'09','2026-12-12 16:35:58'),(4,'Apex Pet Clinic Mumbai (B2B)','9820112233','Canine Ward Stock','Dr. Neha Kulkarni','27AABCA8819P1Z5','27','2026-12-12 16:35:58'),(5,'sakshi verma','9876785647',NULL,'Dr. S.k.  singh',NULL,'09','2026-12-13 17:04:18');
/*!40000 ALTER TABLE `customers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoice_items`
--

DROP TABLE IF EXISTS `invoice_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoice_items` (
  `item_id` int NOT NULL AUTO_INCREMENT,
  `invoice_id` int NOT NULL,
  `batch_id` int NOT NULL,
  `qty` int NOT NULL,
  `unit_price` decimal(10,2) NOT NULL,
  `discount_pct` decimal(5,2) NOT NULL DEFAULT '0.00',
  `taxable_amount` decimal(12,2) NOT NULL,
  `gst_rate` decimal(5,2) NOT NULL,
  `cgst_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `sgst_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `igst_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `line_total` decimal(12,2) NOT NULL,
  PRIMARY KEY (`item_id`),
  KEY `fk_item_invoice` (`invoice_id`),
  KEY `fk_item_batch` (`batch_id`),
  CONSTRAINT `fk_item_batch` FOREIGN KEY (`batch_id`) REFERENCES `medicine_batches` (`batch_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_item_invoice` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`invoice_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `chk_item_discount` CHECK (((`discount_pct` >= 0.00) and (`discount_pct` <= 100.00))),
  CONSTRAINT `chk_item_qty` CHECK ((`qty` > 0))
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoice_items`
--

LOCK TABLES `invoice_items` WRITE;
/*!40000 ALTER TABLE `invoice_items` DISABLE KEYS */;
INSERT INTO `invoice_items` VALUES (1,1,1,2,31.27,0.00,62.54,5.00,1.56,1.56,0.00,65.66),(2,1,108,1,126.63,5.00,120.30,5.00,3.01,3.01,0.00,126.32),(3,1,210,1,559.23,0.00,559.23,18.00,50.33,50.33,0.00,659.89),(4,2,24,2,63.03,0.00,126.06,5.00,3.15,3.15,0.00,132.36),(5,2,147,1,62.01,5.00,58.91,5.00,1.47,1.47,0.00,61.85),(6,2,229,1,185.17,0.00,185.17,5.00,4.63,4.63,0.00,194.43),(7,3,49,2,391.21,0.00,782.42,5.00,19.56,19.56,0.00,821.54),(8,3,184,1,353.13,5.00,335.47,18.00,30.19,30.19,0.00,395.85),(9,3,248,1,942.64,0.00,942.64,5.00,23.57,23.57,0.00,989.78),(10,4,72,2,38.73,0.00,77.46,5.00,0.00,0.00,3.87,81.33),(11,4,221,1,125.76,5.00,119.47,5.00,0.00,0.00,5.97,125.44),(12,4,7,1,133.96,0.00,133.96,5.00,0.00,0.00,6.70,140.66),(13,5,95,2,17.70,0.00,35.40,5.00,0.89,0.89,0.00,37.18),(14,5,258,1,994.09,5.00,944.39,5.00,23.61,23.61,0.00,991.61),(15,5,27,1,203.79,0.00,203.79,5.00,5.09,5.09,0.00,213.97),(16,6,119,2,164.65,0.00,329.30,5.00,8.23,8.23,0.00,345.76),(17,6,37,1,51.14,5.00,48.58,5.00,1.21,1.21,0.00,51.00),(18,6,47,1,117.04,0.00,117.04,5.00,2.93,2.93,0.00,122.90),(19,7,143,2,49.92,0.00,99.84,5.00,2.50,2.50,0.00,104.84),(20,7,74,1,125.46,5.00,119.19,5.00,2.98,2.98,0.00,125.15),(21,7,66,1,158.99,0.00,158.99,5.00,3.97,3.97,0.00,166.93),(22,8,166,2,447.00,0.00,894.00,18.00,80.46,80.46,0.00,1054.92),(23,8,112,1,106.27,5.00,100.96,5.00,2.52,2.52,0.00,106.00),(24,8,85,1,141.69,0.00,141.69,5.00,3.54,3.54,0.00,148.77),(25,9,189,2,554.95,0.00,1109.90,18.00,0.00,0.00,199.78,1309.68),(26,9,150,1,63.23,5.00,60.07,5.00,0.00,0.00,3.00,63.07),(27,9,104,1,79.34,0.00,79.34,5.00,0.00,0.00,3.97,83.31),(28,10,212,2,9.33,0.00,18.66,5.00,0.47,0.47,0.00,19.60),(29,10,187,1,461.59,5.00,438.51,18.00,39.47,39.47,0.00,517.45),(30,10,125,1,89.35,0.00,89.35,5.00,2.23,2.23,0.00,93.81);
/*!40000 ALTER TABLE `invoice_items` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`pharma_app`@`127.0.0.1`*/ /*!50003 TRIGGER `trg_validate_batch_before_sale` BEFORE INSERT ON `invoice_items` FOR EACH ROW BEGIN
    DECLARE v_expiry DATE;
    DECLARE v_stock INT;

    SELECT expiry_date, stock_qty
    INTO v_expiry, v_stock
    FROM medicine_batches
    WHERE batch_id = NEW.batch_id;

    IF v_expiry IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BLOCKED: Referenced medicine batch does not exist.';
    END IF;

    IF v_expiry <= CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BLOCKED: Cannot sell an expired medicine batch.';
    END IF;

    IF v_stock < NEW.qty THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BLOCKED: Insufficient batch stock available.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`pharma_app`@`127.0.0.1`*/ /*!50003 TRIGGER `trg_deduct_stock_after_sale` AFTER INSERT ON `invoice_items` FOR EACH ROW BEGIN
    UPDATE medicine_batches
    SET stock_qty = stock_qty - NEW.qty
    WHERE batch_id = NEW.batch_id;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`pharma_app`@`127.0.0.1`*/ /*!50003 TRIGGER `trg_restore_stock_after_item_delete` AFTER DELETE ON `invoice_items` FOR EACH ROW BEGIN
    UPDATE medicine_batches
    SET stock_qty = stock_qty + OLD.qty
    WHERE batch_id = OLD.batch_id;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `invoices`
--

DROP TABLE IF EXISTS `invoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invoices` (
  `invoice_id` int NOT NULL AUTO_INCREMENT,
  `invoice_number` varchar(30) COLLATE utf8mb4_unicode_ci NOT NULL,
  `invoice_date` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `customer_id` int NOT NULL,
  `payment_mode` enum('Cash','UPI','Card','Credit') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'Cash',
  `subtotal` decimal(12,2) NOT NULL DEFAULT '0.00',
  `cgst_total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `sgst_total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `igst_total` decimal(12,2) NOT NULL DEFAULT '0.00',
  `grand_total` decimal(12,2) NOT NULL DEFAULT '0.00',
  PRIMARY KEY (`invoice_id`),
  UNIQUE KEY `invoice_number` (`invoice_number`),
  KEY `idx_invoice_date` (`invoice_date`),
  KEY `fk_invoice_customer` (`customer_id`),
  CONSTRAINT `fk_invoice_customer` FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoices`
--

LOCK TABLES `invoices` WRITE;
/*!40000 ALTER TABLE `invoices` DISABLE KEYS */;
INSERT INTO `invoices` VALUES (1,'INV-202612-00001','2026-09-15 22:15:12',1,'Cash',742.07,54.90,54.90,0.00,851.87),(2,'INV-202612-00002','2026-10-13 22:15:12',2,'UPI',370.14,9.25,9.25,0.00,388.64),(3,'INV-202612-00003','2026-10-30 22:15:12',3,'Card',2060.53,73.32,73.32,0.00,2207.17),(4,'INV-202612-00004','2026-11-16 22:15:12',4,'UPI',330.89,0.00,0.00,16.54,347.43),(5,'INV-202612-00005','2026-11-30 22:15:12',5,'Cash',1183.58,29.59,29.59,0.00,1242.76),(6,'INV-202612-00006','2026-12-07 22:15:12',1,'Cash',494.92,12.37,12.37,0.00,519.66),(7,'INV-202612-00007','2026-12-10 22:15:12',2,'UPI',378.02,9.45,9.45,0.00,396.92),(8,'INV-202612-00008','2026-12-12 22:15:12',3,'Card',1136.65,86.52,86.52,0.00,1309.69),(9,'INV-202612-00009','2026-12-13 22:15:12',4,'UPI',1249.31,0.00,0.00,206.75,1456.06),(10,'INV-202612-00010','2026-12-14 22:15:12',5,'Cash',546.52,42.17,42.17,0.00,630.86);
/*!40000 ALTER TABLE `invoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicine_batches`
--

DROP TABLE IF EXISTS `medicine_batches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `medicine_batches` (
  `batch_id` int NOT NULL AUTO_INCREMENT,
  `medicine_id` int NOT NULL,
  `supplier_id` int NOT NULL,
  `batch_number` varchar(50) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mfg_date` date NOT NULL,
  `expiry_date` date NOT NULL,
  `purchase_rate` decimal(10,2) NOT NULL,
  `mrp` decimal(10,2) NOT NULL,
  `selling_rate` decimal(10,2) NOT NULL,
  `stock_qty` int NOT NULL,
  PRIMARY KEY (`batch_id`),
  UNIQUE KEY `uq_med_batch` (`medicine_id`,`batch_number`),
  KEY `idx_fefo_lookup` (`medicine_id`,`expiry_date`,`stock_qty`),
  KEY `fk_batch_supplier` (`supplier_id`),
  CONSTRAINT `fk_batch_medicine` FOREIGN KEY (`medicine_id`) REFERENCES `medicines` (`medicine_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_batch_supplier` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`supplier_id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `chk_batch_dates` CHECK ((`expiry_date` > `mfg_date`)),
  CONSTRAINT `chk_batch_rates` CHECK (((`purchase_rate` >= 0) and (`selling_rate` > 0) and (`mrp` >= `selling_rate`))),
  CONSTRAINT `chk_batch_stock` CHECK ((`stock_qty` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=261 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicine_batches`
--

LOCK TABLES `medicine_batches` WRITE;
/*!40000 ALTER TABLE `medicine_batches` DISABLE KEYS */;
INSERT INTO `medicine_batches` VALUES (1,1,1,'HM-001-26A','2026-10-15','2028-02-04',24.54,33.60,31.27,61),(2,2,1,'HM-002-26A','2026-09-18','2028-11-18',11.21,15.10,13.97,123),(3,3,1,'HM-003-26A','2026-06-27','2028-07-28',15.10,20.00,18.70,75),(4,4,1,'HM-004-26A','2026-11-14','2028-12-01',31.31,45.50,41.73,52),(5,5,1,'HM-005-26A','2026-07-22','2027-03-25',89.85,118.00,111.05,121),(6,6,1,'HM-006-26A','2026-08-26','2027-10-15',47.50,66.00,60.78,80),(7,7,1,'HM-007-26A','2026-08-10','2028-08-20',105.62,142.00,133.96,40),(8,8,1,'HM-008-26A','2026-06-25','2028-09-14',166.66,235.00,217.95,112),(9,9,1,'HM-009-26A','2026-06-20','2028-01-24',35.49,52.00,49.02,86),(10,10,1,'HM-010-26A','2026-07-19','2028-05-19',184.67,268.00,255.53,100),(11,11,1,'HM-011-26A','2026-07-10','2027-07-11',161.42,223.40,211.82,116),(12,12,1,'HM-012-26A','2026-07-12','2028-04-24',157.42,204.00,186.77,93),(13,13,1,'HM-013-26A','2026-06-23','2028-07-16',96.17,131.50,124.70,113),(14,14,1,'HM-014-26A','2026-09-18','2027-07-24',100.56,132.00,126.42,106),(15,15,1,'HM-015-26A','2026-10-19','2028-05-26',86.15,118.50,110.08,64),(16,16,1,'HM-016-26A','2026-10-14','2028-06-23',88.94,119.00,112.20,104),(17,17,1,'HM-017-26A','2026-09-11','2028-10-07',154.84,215.00,206.38,100),(18,18,1,'HM-018-26A','2026-07-09','2028-07-16',35.59,46.80,43.25,60),(19,19,1,'HM-019-26A','2026-08-31','2027-12-14',65.37,96.00,87.26,106),(20,20,1,'HM-020-26A','2026-07-20','2028-08-30',73.02,94.50,87.09,60),(21,21,1,'HM-021-26A','2026-09-09','2028-07-23',122.08,168.00,158.93,98),(22,22,1,'HM-022-26A','2026-07-26','2028-10-05',17.47,23.40,21.11,77),(23,23,1,'HM-023-26A','2026-08-25','2028-06-24',68.68,89.00,80.63,118),(24,24,1,'HM-024-26A','2026-07-06','2027-12-04',47.72,65.80,63.03,82),(25,25,1,'HM-025-26A','2026-07-15','2027-05-18',361.25,485.00,462.78,6),(26,26,1,'HM-026-26A','2026-10-21','2027-09-29',128.31,170.00,157.20,102),(27,27,1,'HM-027-26A','2026-11-11','2027-06-16',148.24,218.00,203.79,54),(28,28,1,'HM-028-26A','2026-09-25','2027-11-22',42.91,62.00,55.97,109),(29,29,1,'HM-029-26A','2026-09-07','2028-03-13',162.74,234.00,215.00,109),(30,30,1,'HM-030-26A','2026-06-20','2027-01-22',34.38,44.50,42.35,123),(31,31,1,'HM-031-26A','2026-10-11','2028-09-22',103.94,148.00,138.42,106),(32,32,1,'HM-032-26A','2026-07-08','2028-01-05',95.69,139.00,130.68,47),(33,33,1,'HM-033-26A','2026-06-17','2028-01-21',39.46,54.00,49.86,54),(34,34,1,'HM-034-26A','2026-07-04','2027-10-01',22.60,31.50,30.16,84),(35,35,1,'HM-035-26A','2026-10-27','2027-05-05',187.79,246.00,230.94,128),(36,36,1,'HM-036-26A','2026-11-08','2027-04-09',144.75,198.00,182.09,68),(37,37,1,'HM-037-26A','2026-07-22','2028-02-10',42.43,55.00,51.14,98),(38,38,1,'HM-038-26A','2026-06-21','2027-09-04',43.46,62.50,58.20,95),(39,39,1,'HM-039-26A','2026-08-20','2028-06-25',16.65,22.50,21.17,68),(40,40,1,'HM-040-26A','2026-06-27','2028-04-25',149.53,218.80,205.42,57),(41,41,1,'HM-041-26A','2026-11-03','2028-09-21',16.24,21.00,18.96,132),(42,42,1,'HM-042-26A','2026-09-27','2028-07-21',236.59,315.00,300.09,56),(43,43,1,'HM-043-26A','2026-07-02','2027-10-23',66.75,88.00,81.93,47),(44,44,1,'HM-044-26A','2026-10-04','2027-09-20',84.84,118.00,109.21,93),(45,45,1,'HM-045-26A','2026-10-25','2028-04-09',90.94,128.00,117.84,68),(46,46,1,'HM-046-26A','2026-07-19','2028-08-04',107.63,138.00,130.95,71),(47,47,1,'HM-047-26A','2026-07-18','2027-09-11',89.78,126.00,117.04,44),(48,48,1,'HM-048-26A','2026-07-03','2028-09-01',123.07,162.00,153.73,138),(49,49,1,'HM-049-26A','2026-09-21','2027-11-05',293.97,432.00,391.21,86),(50,50,1,'HM-050-26A','2026-08-22','2028-05-04',19.46,26.50,25.18,125),(51,51,1,'HM-051-26A','2026-09-29','2027-04-10',165.93,232.00,210.98,106),(52,52,1,'HM-052-26A','2026-06-21','2028-09-15',188.04,268.00,251.18,65),(53,53,1,'HM-053-26A','2026-06-25','2028-10-15',102.42,136.00,127.05,107),(54,54,1,'HM-054-26A','2026-09-07','2028-10-03',81.80,118.00,111.73,42),(55,55,1,'HM-055-26A','2026-07-26','2027-09-05',77.35,112.00,101.21,75),(56,56,1,'HM-056-26A','2026-09-28','2027-06-30',13.30,18.20,16.68,43),(57,57,1,'HM-057-26A','2026-09-01','2028-01-30',66.83,96.00,87.88,31),(58,58,1,'HM-058-26A','2026-08-01','2027-12-02',3.90,5.40,4.86,62),(59,59,1,'HM-059-26A','2026-09-15','2027-04-06',81.05,114.00,103.24,101),(60,60,1,'HM-060-26A','2026-06-20','2028-03-06',68.66,96.50,89.49,115),(61,61,1,'HM-061-26A','2026-11-05','2028-04-30',140.90,198.00,180.76,89),(62,62,1,'HM-062-26A','2026-07-28','2027-07-14',34.44,46.00,43.78,127),(63,63,1,'HM-063-26A','2026-09-11','2028-04-15',100.70,142.00,134.76,42),(64,64,1,'HM-064-26A','2026-07-26','2027-04-07',260.60,368.00,338.50,123),(65,65,1,'HM-065-26A','2026-10-14','2028-01-12',450.29,595.00,546.88,32),(66,66,1,'HM-066-26A','2026-06-29','2028-02-27',123.16,176.00,158.99,43),(67,67,1,'HM-067-26A','2026-10-04','2027-07-17',501.58,725.00,657.97,75),(68,68,1,'HM-068-26A','2026-08-29','2027-04-12',132.94,184.00,166.99,83),(69,69,1,'HM-069-26A','2026-08-08','2028-04-03',152.05,216.00,199.86,58),(70,70,1,'HM-070-26A','2026-10-13','2027-09-17',25.33,34.50,32.42,104),(71,71,1,'HM-071-26A','2026-06-25','2028-04-23',101.50,132.00,125.03,59),(72,72,1,'HM-072-26A','2026-11-09','2027-03-30',29.51,41.70,38.73,76),(73,73,1,'HM-073-26A','2026-08-26','2027-08-02',42.44,54.80,51.27,67),(74,74,1,'HM-074-26A','2026-06-26','2027-04-21',97.60,131.00,125.46,104),(75,75,1,'HM-075-26A','2026-09-08','2028-02-25',199.20,268.00,253.33,70),(76,76,1,'HM-076-26A','2026-10-31','2027-03-25',18.42,24.80,22.68,52),(77,77,1,'HM-077-26A','2026-09-19','2028-08-15',29.81,38.90,37.17,91),(78,78,1,'HM-078-26A','2026-08-14','2027-11-07',80.98,110.00,100.82,65),(79,79,1,'HM-079-26A','2026-08-11','2028-03-15',141.56,195.00,180.85,133),(80,80,1,'HM-080-26A','2026-07-16','2028-10-28',119.48,168.00,152.80,87),(81,81,1,'HM-081-26A','2026-10-06','2028-07-22',133.87,174.00,166.52,134),(82,82,1,'HM-082-26A','2026-07-04','2028-05-05',54.69,72.00,67.56,45),(83,83,1,'HM-083-26A','2026-08-30','2028-03-29',218.93,298.00,272.94,121),(84,84,1,'HM-084-26A','2026-10-20','2027-04-01',123.20,168.00,159.77,119),(85,85,1,'HM-085-26A','2026-06-18','2028-01-22',109.11,148.00,141.69,77),(86,86,1,'HM-086-26A','2026-06-30','2028-08-23',42.63,56.00,52.62,95),(87,87,1,'HM-087-26A','2026-10-19','2027-06-09',98.57,142.00,131.12,100),(88,88,1,'HM-088-26A','2026-09-09','2028-01-25',175.14,256.00,239.50,130),(89,89,1,'HM-089-26A','2026-09-27','2027-08-27',95.47,124.00,113.80,66),(90,90,1,'HM-090-26A','2026-08-15','2027-07-29',45.08,58.00,52.86,130),(91,91,1,'HM-091-26A','2026-11-12','2028-11-23',83.42,112.00,107.11,80),(92,92,1,'HM-092-26A','2026-06-30','2027-09-04',85.75,114.00,102.80,75),(93,93,1,'HM-093-26A','2026-06-29','2027-08-09',156.69,225.00,214.48,95),(94,94,1,'HM-094-26A','2026-11-14','2028-03-31',97.46,142.00,130.38,103),(95,95,1,'HM-095-26A','2026-10-06','2028-11-16',14.45,19.50,17.70,79),(96,96,1,'HM-096-26A','2026-07-13','2027-07-01',113.57,148.00,139.65,78),(97,97,1,'HM-097-26A','2026-09-08','2028-01-16',117.67,158.00,145.50,93),(98,98,1,'HM-098-26A','2026-10-15','2028-10-02',71.73,98.00,93.07,122),(99,99,1,'HM-099-26A','2026-07-21','2028-11-02',27.15,38.00,34.36,51),(100,100,1,'HM-100-26A','2026-07-11','2028-01-27',32.50,46.00,43.23,61),(101,101,2,'VT-001-26A','2026-08-23','2028-05-29',71.60,98.00,90.15,122),(102,102,2,'VT-002-26A','2026-07-11','2028-04-29',27.03,38.00,34.65,94),(103,103,2,'VT-003-26A','2026-09-19','2028-03-04',39.31,52.00,47.89,136),(104,104,2,'VT-004-26A','2026-08-09','2027-10-17',58.42,84.00,79.34,118),(105,105,2,'VT-005-26A','2026-10-13','2028-05-28',65.02,92.00,87.41,70),(106,106,2,'VT-006-26A','2026-09-07','2028-06-11',180.12,255.00,237.84,64),(107,107,2,'VT-007-26A','2026-09-16','2028-02-16',264.26,340.00,317.45,45),(108,108,2,'VT-008-26A','2026-09-07','2028-01-08',99.55,135.00,126.63,80),(109,109,2,'VT-009-26A','2026-11-09','2028-09-26',1841.53,2450.00,2304.10,5),(110,110,2,'VT-010-26A','2026-10-21','2028-08-01',686.06,890.00,846.25,137),(111,111,2,'VT-011-26A','2026-06-28','2028-08-24',392.56,560.00,515.83,72),(112,112,2,'VT-012-26A','2026-10-30','2028-04-26',88.79,118.00,106.27,100),(113,113,2,'VT-013-26A','2026-09-11','2027-07-25',101.30,142.00,133.29,83),(114,114,2,'VT-014-26A','2026-07-16','2028-07-20',132.07,185.00,166.92,58),(115,115,2,'VT-015-26A','2026-10-15','2027-12-14',188.86,265.00,250.90,131),(116,116,2,'VT-016-26A','2026-07-20','2028-08-22',104.74,148.00,138.80,40),(117,117,2,'VT-017-26A','2026-06-25','2027-09-22',99.81,136.00,122.49,42),(118,118,2,'VT-018-26A','2026-10-06','2028-02-14',112.70,145.00,138.70,56),(119,119,2,'VT-019-26A','2026-10-02','2028-01-24',122.54,178.00,164.65,94),(120,120,2,'VT-020-26A','2026-06-17','2028-10-06',47.15,68.00,61.32,83),(121,121,2,'VT-021-26A','2026-11-03','2027-01-03',52.92,72.00,67.02,59),(122,122,2,'VT-022-26A','2026-07-17','2028-02-26',153.59,215.00,197.60,91),(123,123,2,'VT-023-26A','2026-09-10','2028-07-26',376.48,490.00,465.67,34),(124,124,2,'VT-024-26A','2026-07-12','2027-07-28',58.67,86.00,81.57,62),(125,125,2,'VT-025-26A','2026-07-18','2027-10-03',68.81,96.00,89.35,127),(126,126,2,'VT-026-26A','2026-08-04','2028-01-19',182.48,260.00,234.85,82),(127,127,2,'VT-027-26A','2026-10-29','2028-08-16',216.98,290.00,274.33,68),(128,128,2,'VT-028-26A','2026-07-14','2027-06-14',36.73,48.00,46.01,106),(129,129,2,'VT-029-26A','2026-08-23','2028-07-26',45.55,64.00,58.90,53),(130,130,2,'VT-030-26A','2026-10-26','2028-10-09',128.75,168.00,152.96,62),(131,131,2,'VT-031-26A','2026-07-02','2028-08-28',72.08,94.00,88.16,107),(132,132,2,'VT-032-26A','2026-09-21','2027-04-12',56.66,78.00,71.18,95),(133,133,2,'VT-033-26A','2026-07-03','2027-07-21',133.11,182.00,172.45,64),(134,134,2,'VT-034-26A','2026-07-12','2027-07-31',70.65,96.00,91.24,71),(135,135,2,'VT-035-26A','2026-08-13','2028-04-18',142.99,195.00,184.00,54),(136,136,2,'VT-036-26A','2026-10-07','2028-11-24',172.76,235.00,225.31,123),(137,137,2,'VT-037-26A','2026-10-09','2027-07-26',124.60,164.00,155.46,103),(138,138,2,'VT-038-26A','2026-10-30','2027-04-18',173.47,245.00,224.90,134),(139,139,2,'VT-039-26A','2026-09-30','2027-08-03',132.87,188.00,175.29,75),(140,140,2,'VT-040-26A','2026-10-13','2028-06-24',195.11,280.00,263.64,126),(141,141,2,'VT-041-26A','2026-09-28','2027-08-18',104.60,145.00,135.92,99),(142,142,2,'VT-042-26A','2026-11-07','2028-01-15',43.53,62.00,57.15,99),(143,143,2,'VT-043-26A','2026-10-22','2028-07-02',40.39,54.00,49.92,74),(144,144,2,'VT-044-26A','2026-10-08','2028-08-15',31.47,46.00,41.42,47),(145,145,2,'VT-045-26A','2026-08-16','2028-11-03',72.62,95.00,89.48,134),(146,146,2,'VT-046-26A','2026-09-10','2028-02-13',57.43,76.00,69.15,54),(147,147,2,'VT-047-26A','2026-10-22','2028-05-19',50.75,68.00,62.01,55),(148,148,2,'VT-048-26A','2026-09-14','2027-10-30',110.43,148.00,137.59,77),(149,149,2,'VT-049-26A','2026-10-05','2028-09-12',49.87,64.00,59.22,84),(150,150,2,'VT-050-26A','2026-07-20','2028-03-19',49.53,66.00,63.23,109),(151,151,2,'VT-051-26A','2026-07-25','2028-10-06',124.43,168.00,152.12,57),(152,152,2,'VT-052-26A','2026-09-25','2027-07-10',438.25,580.00,534.32,116),(153,153,2,'VT-053-26A','2026-10-05','2027-07-09',80.18,115.00,107.92,54),(154,154,2,'VT-054-26A','2026-07-28','2027-04-14',154.28,210.00,190.83,111),(155,155,2,'VT-055-26A','2026-09-07','2028-01-02',256.33,340.00,314.13,91),(156,156,2,'VT-056-26A','2026-07-04','2028-06-27',219.07,285.00,270.87,92),(157,157,2,'VT-057-26A','2026-10-10','2027-07-02',242.99,320.00,298.75,75),(158,158,2,'VT-058-26A','2026-07-21','2028-04-03',177.80,240.00,224.54,119),(159,159,2,'VT-059-26A','2026-06-24','2028-02-11',351.30,465.00,445.49,40),(160,160,2,'VT-060-26A','2026-07-19','2028-07-05',393.03,550.00,522.26,97),(161,161,3,'CS-001-26A','2026-07-02','2027-06-22',303.78,399.00,366.20,40),(162,162,3,'CS-002-26A','2026-11-04','2027-05-24',414.01,565.00,523.84,43),(163,163,3,'CS-003-26A','2026-08-08','2028-10-22',419.01,540.00,505.87,99),(164,164,3,'CS-004-26A','2026-11-09','2027-08-17',384.14,499.00,453.12,43),(165,165,3,'CS-005-26A','2026-08-06','2027-06-16',487.08,699.00,665.19,32),(166,166,3,'CS-006-26A','2026-11-03','2027-05-25',362.52,480.00,447.00,121),(167,167,3,'CS-007-26A','2026-08-21','2027-08-17',319.82,450.00,417.71,71),(168,168,3,'CS-008-26A','2026-07-18','2027-11-17',446.40,620.00,577.12,138),(169,169,3,'CS-009-26A','2026-08-26','2028-05-15',369.43,540.00,494.07,53),(170,170,3,'CS-010-26A','2026-07-25','2027-09-23',450.34,595.00,556.50,105),(171,171,3,'CS-011-26A','2026-08-09','2028-07-20',512.36,699.00,650.03,57),(172,172,3,'CS-012-26A','2026-08-08','2027-04-17',582.70,795.00,752.93,67),(173,173,3,'CS-013-26A','2026-09-14','2028-08-28',512.20,720.00,681.13,140),(174,174,3,'CS-014-26A','2026-06-19','2027-04-09',404.17,565.00,537.98,51),(175,175,3,'CS-015-26A','2026-07-02','2027-07-17',220.15,299.00,283.56,105),(176,176,3,'CS-016-26A','2026-10-26','2028-10-01',801.56,1150.00,1062.97,44),(177,177,3,'CS-017-26A','2026-10-18','2028-05-12',565.27,785.00,706.77,55),(178,178,3,'CS-018-26A','2026-11-01','2027-12-07',388.92,515.00,468.72,64),(179,179,3,'CS-019-26A','2026-08-11','2027-06-08',328.07,465.00,444.63,34),(180,180,3,'CS-020-26A','2026-09-20','2028-10-09',183.27,265.00,245.61,115),(181,181,3,'CS-021-26A','2026-11-05','2028-03-12',461.72,595.00,570.44,118),(182,182,3,'CS-022-26A','2026-07-18','2028-08-22',215.48,290.00,261.60,139),(183,183,3,'CS-023-26A','2026-09-27','2028-07-19',256.76,375.00,339.55,113),(184,184,3,'CS-024-26A','2026-10-29','2027-12-24',269.68,385.00,353.13,111),(185,185,3,'CS-025-26A','2026-11-03','2028-07-08',382.38,495.00,447.62,119),(186,186,3,'CS-026-26A','2026-06-28','2027-09-01',473.91,645.00,600.50,99),(187,187,3,'CS-027-26A','2026-09-15','2028-08-02',377.20,495.00,461.59,58),(188,188,3,'CS-028-26A','2026-06-30','2028-04-19',163.44,225.00,205.77,31),(189,189,3,'CS-029-26A','2026-08-01','2028-04-12',440.62,599.00,554.95,107),(190,190,3,'CS-030-26A','2026-09-30','2027-09-05',386.33,549.00,512.52,94),(191,191,3,'CS-031-26A','2026-08-20','2028-04-26',353.24,499.00,468.45,51),(192,192,3,'CS-032-26A','2026-07-18','2027-06-16',313.67,460.00,416.05,126),(193,193,3,'CS-033-26A','2026-10-12','2028-10-14',363.98,475.00,449.70,135),(194,194,3,'CS-034-26A','2026-07-16','2027-08-13',138.50,185.00,170.08,93),(195,195,3,'CS-035-26A','2026-06-27','2027-07-10',149.18,215.00,204.01,41),(196,196,3,'CS-036-26A','2026-07-10','2028-05-15',220.39,295.00,271.49,75),(197,197,3,'CS-037-26A','2026-10-24','2028-11-08',80.49,118.00,107.99,44),(198,198,3,'CS-038-26A','2026-08-10','2027-11-19',185.84,240.00,224.56,103),(199,199,3,'CS-039-26A','2026-06-22','2027-09-13',131.48,185.00,172.40,33),(200,200,3,'CS-040-26A','2026-08-19','2027-09-09',54.10,72.00,67.35,66),(201,201,3,'CS-041-26A','2026-07-17','2027-08-23',366.66,495.00,460.43,114),(202,202,3,'CS-042-26A','2026-07-15','2027-07-07',429.22,625.00,562.65,97),(203,203,3,'CS-043-26A','2026-08-27','2027-08-12',34.60,48.00,43.93,96),(204,204,3,'CS-044-26A','2026-08-31','2027-08-15',142.90,199.00,186.57,86),(205,205,3,'CS-045-26A','2026-06-17','2027-07-16',100.00,145.00,137.74,86),(206,206,3,'CS-046-26A','2026-10-28','2028-04-11',231.05,298.00,276.05,86),(207,207,3,'CS-047-26A','2026-08-30','2027-11-25',286.21,395.00,370.24,90),(208,208,3,'CS-048-26A','2026-08-31','2028-01-28',495.17,650.00,588.96,100),(209,209,3,'CS-049-26A','2026-11-07','2027-10-09',171.83,245.00,230.78,121),(210,210,3,'CS-050-26A','2026-08-03','2027-10-30',456.22,595.00,559.23,50),(211,211,1,'SG-001-26A','2026-10-20','2027-11-04',5.39,7.50,7.02,130),(212,212,3,'SG-002-26A','2026-06-30','2028-04-21',7.01,10.00,9.33,137),(213,213,1,'SG-003-26A','2026-06-29','2028-09-15',12.04,15.50,14.60,112),(214,214,3,'SG-004-26A','2026-07-22','2027-11-17',94.17,135.00,123.95,134),(215,215,1,'SG-005-26A','2026-09-25','2028-01-15',223.03,320.00,296.27,104),(216,216,3,'SG-006-26A','2026-10-13','2028-06-11',112.91,145.00,136.04,127),(217,217,1,'SG-007-26A','2026-10-30','2028-11-29',103.05,145.00,130.81,116),(218,218,3,'SG-008-26A','2026-07-06','2028-02-22',33.13,45.00,42.76,88),(219,219,1,'SG-009-26A','2026-07-01','2028-08-18',116.91,165.00,155.08,108),(220,220,3,'SG-010-26A','2026-07-08','2028-03-06',16.79,22.00,20.26,99),(221,221,1,'SG-011-26A','2026-07-03','2027-10-25',91.98,135.00,125.76,78),(222,222,3,'SG-012-26A','2026-08-13','2027-11-18',80.95,110.00,101.49,130),(223,223,1,'SG-013-26A','2026-11-07','2027-07-01',45.73,65.00,59.18,114),(224,224,3,'SG-014-26A','2026-08-06','2028-07-10',21.83,28.00,25.46,105),(225,225,1,'SG-015-26A','2026-09-27','2028-03-30',64.90,95.00,85.98,42),(226,226,3,'SG-016-26A','2026-10-16','2027-10-22',100.77,140.00,129.84,74),(227,227,1,'SG-017-26A','2026-07-05','2027-06-22',349.99,485.00,445.85,30),(228,228,3,'SG-018-26A','2026-10-21','2027-05-20',185.26,245.00,230.19,88),(229,229,1,'SG-019-26A','2026-08-01','2027-06-23',145.15,195.00,185.17,53),(230,230,3,'SG-020-26A','2026-06-26','2028-07-23',278.49,390.00,355.24,41),(231,231,1,'SG-021-26A','2026-08-18','2027-11-11',451.71,650.00,603.18,139),(232,232,3,'SG-022-26A','2026-10-20','2028-09-27',493.72,650.00,601.52,46),(233,233,1,'SG-023-26A','2026-10-22','2027-04-04',31.44,42.00,38.87,58),(234,234,3,'SG-024-26A','2026-07-24','2028-08-04',28.82,42.00,39.00,62),(235,235,1,'SG-025-26A','2026-11-02','2028-05-04',404.92,580.00,544.28,62),(236,236,3,'SG-026-26A','2026-06-28','2028-08-31',66.96,95.00,86.12,61),(237,237,1,'SG-027-26A','2026-11-12','2027-08-06',129.54,175.00,165.81,68),(238,238,3,'SG-028-26A','2026-07-26','2027-06-26',53.96,72.00,66.38,136),(239,239,1,'SG-029-26A','2026-10-26','2028-05-07',203.42,265.00,239.82,128),(240,240,3,'SG-030-26A','2026-09-08','2028-02-03',39.75,55.00,51.53,124),(241,241,1,'SG-031-26A','2026-08-27','2027-11-08',43.74,58.00,54.30,63),(242,242,3,'SG-032-26A','2026-07-02','2028-05-16',33.85,48.00,44.80,82),(243,243,1,'SG-033-26A','2026-07-03','2028-06-27',170.16,240.00,226.63,63),(244,244,3,'SG-034-26A','2026-09-22','2028-11-07',139.04,192.00,176.92,96),(245,245,1,'SG-035-26A','2026-08-27','2027-12-10',103.11,145.00,138.09,61),(246,246,3,'SG-036-26A','2026-11-14','2027-10-02',55.51,75.00,69.02,70),(247,247,1,'SG-037-26A','2026-10-14','2028-02-21',118.90,165.00,152.70,94),(248,248,3,'SG-038-26A','2026-08-10','2027-07-01',769.79,990.00,942.64,84),(249,249,1,'SG-039-26A','2026-07-22','2028-11-01',256.48,360.00,332.15,31),(250,250,3,'SG-040-26A','2026-08-15','2028-04-12',599.07,795.00,753.29,130),(251,251,1,'SG-041-26A','2026-07-15','2027-03-24',179.00,250.00,231.99,112),(252,252,3,'SG-042-26A','2026-11-09','2028-01-09',69.73,95.00,88.60,56),(253,253,1,'SG-043-26A','2026-10-16','2028-02-15',202.49,280.00,258.45,140),(254,254,3,'SG-044-26A','2026-09-10','2027-03-16',129.62,185.00,167.14,59),(255,255,1,'SG-045-26A','2026-09-30','2027-05-03',120.14,160.00,152.98,109),(256,256,3,'SG-046-26A','2026-06-29','2028-06-23',293.38,425.00,398.12,96),(257,257,1,'SG-047-26A','2026-11-01','2028-01-04',374.05,540.00,514.32,59),(258,258,3,'SG-048-26A','2026-10-16','2027-05-21',808.55,1049.00,994.09,38),(259,259,1,'SG-049-26A','2026-06-17','2028-04-14',198.27,290.00,268.67,136),(260,260,3,'SG-050-26A','2026-06-24','2027-04-07',974.78,1290.00,1227.73,82);
/*!40000 ALTER TABLE `medicine_batches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `medicines`
--

DROP TABLE IF EXISTS `medicines`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `medicines` (
  `medicine_id` int NOT NULL AUTO_INCREMENT,
  `brand_name` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `generic_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `manufacturer` varchar(120) COLLATE utf8mb4_unicode_ci NOT NULL,
  `category` enum('Human','Veterinary','Cosmetic','Generic','Surgical') COLLATE utf8mb4_unicode_ci NOT NULL,
  `schedule_type` enum('OTC','H','H1','X') COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'OTC',
  `hsn_code` varchar(10) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gst_rate` decimal(5,2) NOT NULL,
  `reorder_level` int NOT NULL DEFAULT '10',
  PRIMARY KEY (`medicine_id`),
  KEY `idx_med_search` (`brand_name`,`generic_name`),
  CONSTRAINT `chk_med_gst_slab` CHECK ((`gst_rate` in (5.00,18.00))),
  CONSTRAINT `chk_med_reorder` CHECK ((`reorder_level` >= 0))
) ENGINE=InnoDB AUTO_INCREMENT=261 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `medicines`
--

LOCK TABLES `medicines` WRITE;
/*!40000 ALTER TABLE `medicines` DISABLE KEYS */;
INSERT INTO `medicines` VALUES (1,'Dolo 650 Tablet','Paracetamol 650 mg (15 Tabs)','Micro Labs','Human','OTC','30049099',5.00,40),(2,'Calpol 500 Tablet','Paracetamol 500 mg (15 Tabs)','GSK','Human','OTC','30049099',5.00,40),(3,'Crocin Advance 500','Paracetamol 500 mg (20 Tabs)','Haleon','Human','OTC','30049099',5.00,35),(4,'Combiflam Tablet','Ibuprofen 400 mg + Paracetamol 325 mg (20 Tabs)','Sanofi','Human','OTC','30049099',5.00,30),(5,'Zerodol-SP Tablet','Aceclofenac 100 mg + Paracetamol 325 mg + Serratiopeptidase 15 mg (10 Tabs)','Ipca','Human','H','30049099',5.00,25),(6,'Zerodol-P Tablet','Aceclofenac 100 mg + Paracetamol 325 mg (10 Tabs)','Ipca','Human','H','30049099',5.00,25),(7,'Voveran SR 100','Diclofenac Sodium 100 mg (15 Tabs)','Novartis','Human','H','30049099',5.00,20),(8,'Ultracet Tablet','Tramadol 37.5 mg + Paracetamol 325 mg (15 Tabs)','Janssen','Human','H','30049099',5.00,15),(9,'Meftal-Spas Tablet','Mefenamic Acid 250 mg + Dicyclomine 10 mg (10 Tabs)','Blue Cross','Human','H','30049099',5.00,30),(10,'Nucoxia 90 Tablet','Etoricoxib 90 mg (15 Tabs)','Zydus','Human','H','30049099',5.00,20),(11,'Augmentin 625 Duo','Amoxicillin 500 mg + Clavulanic Acid 125 mg (10 Tabs)','GSK','Human','H','30041030',5.00,30),(12,'Moxikind-CV 625','Amoxicillin 500 mg + Clavulanic Acid 125 mg (10 Tabs)','Mankind','Human','H','30041030',5.00,30),(13,'Azithral 500 Tablet','Azithromycin 500 mg (5 Tabs)','Alembic','Human','H','30042019',5.00,30),(14,'Azee 500 Tablet','Azithromycin 500 mg (5 Tabs)','Cipla','Human','H','30042019',5.00,30),(15,'Taxim-O 200 Tablet','Cefixime 200 mg (10 Tabs)','Alkem','Human','H1','30042019',5.00,25),(16,'Zifi 200 Tablet','Cefixime 200 mg (10 Tabs)','FDC','Human','H1','30042019',5.00,25),(17,'Cepodem 200 Tablet','Cefpodoxime Proxetil 200 mg (10 Tabs)','Sun Pharma','Human','H1','30042019',5.00,20),(18,'Ciplox 500 Tablet','Ciprofloxacin 500 mg (10 Tabs)','Cipla','Human','H','30042019',5.00,25),(19,'Levomac 500 Tablet','Levofloxacin 500 mg (10 Tabs)','Macleods','Human','H','30042019',5.00,20),(20,'Norflox-TZ Tablet','Norfloxacin 400 mg + Tinidazole 600 mg (10 Tabs)','Cipla','Human','H','30042019',5.00,25),(21,'O2 Tablet','Ofloxacin 200 mg + Ornidazole 500 mg (10 Tabs)','Medley','Human','H','30042019',5.00,25),(22,'Flagyl 400 Tablet','Metronidazole 400 mg (15 Tabs)','Abbott','Human','H','30049099',5.00,30),(23,'Doxy-1 L-DR Forte','Doxycycline 100 mg + Lactic Acid Bacillus (10 Caps)','USV Ltd','Human','H','30042019',5.00,20),(24,'Monocef 1g Injection','Ceftriaxone 1000 mg (1 Vial)','Aristo','Human','H1','30042019',5.00,20),(25,'Piptaz 4.5g Injection','Piperacillin 4000 mg + Tazobactam 500 mg (1 Vial)','Cipla','Human','H1','30041030',5.00,10),(26,'Pan 40 Tablet','Pantoprazole 40 mg (15 Tabs)','Alkem','Human','H','30049099',5.00,35),(27,'Pan-D Capsule','Pantoprazole 40 mg + Domperidone 30 mg (15 Caps)','Alkem','Human','H','30049099',5.00,35),(28,'Omez 20 Capsule','Omeprazole 20 mg (20 Caps)','Dr. Reddy\'s','Human','OTC','30049099',5.00,30),(29,'Razo-D Capsule','Rabeprazole 20 mg + Domperidone 30 mg (15 Caps)','Dr. Reddy\'s','Human','H','30049099',5.00,25),(30,'Aciloc 150 Tablet','Ranitidine 150 mg (30 Tabs)','Cadila','Human','H','30049099',5.00,25),(31,'Digene Gel Mint','Magnesium Hydroxide + Simethicone + Magaldrate (200 ml)','Abbott','Human','OTC','30049099',5.00,20),(32,'Gelusil MPS Liquid','Activated Dimethicone + Magnesium Hydroxide (200 ml)','Pfizer','Human','OTC','30049099',5.00,20),(33,'Ondem 4 Tablet','Ondansetron 4 mg (10 Tabs)','Alkem','Human','H','30049099',5.00,25),(34,'Domstal 10 Tablet','Domperidone 10 mg (10 Tabs)','Torrent','Human','H','30049099',5.00,25),(35,'Cremaffin Plus Syrup','Liquid Paraffin + Milk of Magnesia + Sodium Picosulfate (225 ml)','Abbott','Human','OTC','30049099',5.00,15),(36,'Duphalac Oral Solution','Lactulose 10 g/15 ml (150 ml)','Abbott','Human','OTC','30049099',5.00,15),(37,'Econorm 250 Sachet','Saccharomyces boulardii 250 mg (1 Sachet)','Dr. Reddy\'s','Human','OTC','30049099',5.00,30),(38,'Enterogermina Respules','Bacillus clausii 2 Billion Spores (5 ml)','Sanofi','Human','OTC','30049099',5.00,30),(39,'Electral Powder','WHO Oral Rehydration Salts (ORS) (21.8 g)','FDC','Human','OTC','30049099',5.00,50),(40,'Allegra 120 Tablet','Fexofenadine 120 mg (10 Tabs)','Sanofi','Human','OTC','30049099',5.00,25),(41,'Okacet Tablet','Cetirizine 10 mg (10 Tabs)','Cipla','Human','OTC','30049099',5.00,40),(42,'Montair-LC Tablet','Montelukast 10 mg + Levocetirizine 5 mg (15 Tabs)','Cipla','Human','H','30049099',5.00,30),(43,'Atarax 25 Tablet','Hydroxyzine 25 mg (15 Tabs)','Dr. Reddy\'s','Human','H','30049099',5.00,20),(44,'Sinarest New Tablet','Paracetamol + Phenylephrine + Chlorpheniramine (15 Tabs)','Centaur','Human','OTC','30049099',5.00,30),(45,'Ascoril LS Syrup','Levosalbutamol + Ambroxol + Guaifenesin (100 ml)','Glenmark','Human','H','30049099',5.00,25),(46,'Benadryl Cough Formula','Diphenhydramine + Ammonium Chloride + Sodium Citrate (150 ml)','Johnson & Johnson','Human','OTC','30049099',5.00,25),(47,'Grilinctus Syrup','Dextromethorphan + Chlorpheniramine + Guaifenesin (100 ml)','Franco-Indian','Human','H','30049099',5.00,20),(48,'Asthalin Inhaler','Salbutamol 100 mcg/puff (200 MDI)','Cipla','Human','H','30049099',5.00,15),(49,'Foracort 200 Inhaler','Formoterol 6 mcg + Budesonide 200 mcg (120 MDI)','Cipla','Human','H','30049099',5.00,12),(50,'Budecort 0.5mg Respules','Budesonide 0.5 mg/2 ml (2 ml)','Cipla','Human','H','30049099',5.00,30),(51,'Telma 40 Tablet','Telmisartan 40 mg (15 Tabs)','Glenmark','Human','H','30049099',5.00,25),(52,'Telma-H Tablet','Telmisartan 40 mg + Hydrochlorothiazide 12.5 mg (15 Tabs)','Glenmark','Human','H','30049099',5.00,20),(53,'Stamlo 5 Tablet','Amlodipine 5 mg (15 Tabs)','Dr. Reddy\'s','Human','H','30049099',5.00,25),(54,'Metolar XR 50 Tablet','Metoprolol Succinate 50 mg (15 Tabs)','Cipla','Human','H','30049099',5.00,20),(55,'Concor 5 Tablet','Bisoprolol 5 mg (10 Tabs)','Merck','Human','H','30049099',5.00,20),(56,'Lasix 40 Tablet','Furosemide 40 mg (15 Tabs)','Sanofi','Human','H','30049099',5.00,25),(57,'Dytor 10 Tablet','Torsemide 10 mg (15 Tabs)','Cipla','Human','H','30049099',5.00,20),(58,'Ecosprin 75 Tablet','Aspirin 75 mg (14 Tabs)','USV Ltd','Human','OTC','30049099',5.00,40),(59,'Clopitab 75 Tablet','Clopidogrel 75 mg (15 Tabs)','Lupin','Human','H','30049099',5.00,20),(60,'Atorva 10 Tablet','Atorvastatin 10 mg (15 Tabs)','Zydus','Human','H','30049099',5.00,25),(61,'Rosuvas 10 Tablet','Rosuvastatin 10 mg (15 Tabs)','Sun Pharma','Human','H','30049099',5.00,20),(62,'Glycomet 500 SR Tablet','Metformin 500 mg Sustained Release (20 Tabs)','USV Ltd','Human','H','30049099',5.00,30),(63,'Glycomet-GP 1 Tablet','Glimepiride 1 mg + Metformin 500 mg (15 Tabs)','USV Ltd','Human','H','30049099',5.00,25),(64,'Janumet 50/500 Tablet','Sitagliptin 50 mg + Metformin 500 mg (15 Tabs)','MSD','Human','H','30049099',5.00,15),(65,'Jardiance 10 Tablet','Empagliflozin 10 mg (10 Tabs)','Boehringer Ingelheim','Human','H','30049099',5.00,12),(66,'Human Mixtard 30/70','Biphasic Isophane Insulin 40 IU/ml (10 ml Vial)','Novo Nordisk','Human','H','30043110',5.00,15),(67,'Lantus Solostar Pen','Insulin Glargine 100 IU/ml (3 ml Pen)','Sanofi','Human','H','30043110',5.00,10),(68,'Thyronorm 50 mcg','Levothyroxine Sodium 50 mcg (120 Tabs)','Abbott','Human','H','30043919',5.00,20),(69,'Eltroxin 100 mcg','Levothyroxine Sodium 100 mcg (120 Tabs)','GSK','Human','H','30043919',5.00,20),(70,'Wysolone 10 Tablet','Prednisolone 10 mg (15 Tabs)','Pfizer','Human','H','30043200',5.00,25),(71,'Defcort 6 Tablet','Deflazacort 6 mg (10 Tabs)','Macleods','Human','H','30043200',5.00,20),(72,'Neurobion Forte Tablet','Vitamin B1 + B2 + B3 + B5 + B6 + B12 (30 Tabs)','Procter & Gamble','Human','OTC','30045020',5.00,35),(73,'Becosules Capsule','B-Complex Forte with Vitamin C (20 Caps)','Pfizer','Human','OTC','30045020',5.00,35),(74,'Shelcal 500 Tablet','Elemental Calcium 500 mg + Vitamin D3 250 IU (15 Tabs)','Torrent','Human','OTC','30045090',5.00,30),(75,'Uprise-D3 60K Capsule','Cholecalciferol 60,000 IU (8 Caps)','Alkem','Human','OTC','30045090',5.00,20),(76,'Limcee 500 Chewable','Ascorbic Acid (Vitamin C) 500 mg (15 Tabs)','Abbott','Human','OTC','30045020',5.00,35),(77,'Evion 400 Capsule','Tocopheryl Acetate (Vitamin E) 400 mg (10 Caps)','Procter & Gamble','Human','OTC','30045020',5.00,30),(78,'Zincovit Tablet','Multivitamin + Multiminerals + Grape Seed Extract (15 Tabs)','Apex','Human','OTC','30045090',5.00,30),(79,'Liv.52 DS Tablet','Herbal Hepatoprotective Formulation (60 Tabs)','Himalaya Wellness','Human','OTC','30049011',5.00,20),(80,'Orofer-XT Tablet','Ferrous Ascorbate 100 mg + Folic Acid 1.5 mg (10 Tabs)','Emcure','Human','OTC','30049099',5.00,25),(81,'Dexorange Syrup','Ferric Ammonium Citrate + Cyanocobalamin + Folic Acid (200 ml)','Franco-Indian','Human','OTC','30049099',5.00,20),(82,'Folvite 5 mg Tablet','Folic Acid 5 mg (45 Tabs)','Pfizer','Human','OTC','30045020',5.00,25),(83,'Vertin 16 Tablet','Betahistine 16 mg (15 Tabs)','Abbott','Human','H','30049099',5.00,20),(84,'Stugeron Tablet','Cinnarizine 25 mg (25 Tabs)','Janssen','Human','H','30049099',5.00,20),(85,'Nexito 10 Tablet','Escitalopram 10 mg (15 Tabs)','Sun Pharma','Human','H','30049099',5.00,15),(86,'Zapiz 0.5 Tablet','Clonazepam 0.5 mg (15 Tabs)','Intas','Human','H1','30049099',5.00,15),(87,'Levipil 500 Tablet','Levetiracetam 500 mg (10 Tabs)','Sun Pharma','Human','H','30049099',5.00,15),(88,'Gabapin NT 100 Tablet','Gabapentin 100 mg + Nortriptyline 10 mg (15 Tabs)','Intas','Human','H','30049099',5.00,15),(89,'T-Bact Ointment','Mupirocin 2% w/w (5 g)','GSK','Human','H','30042019',5.00,20),(90,'Soframycin Skin Cream','Framycetin Sulphate 1% w/w (30 g)','Sanofi','Human','OTC','30042019',5.00,25),(91,'Betadine 5% Ointment','Povidone-Iodine 5% w/w (20 g)','Win-Medicare','Human','OTC','30049099',5.00,25),(92,'Candid Cream','Clotrimazole 1% w/w (30 g)','Glenmark','Human','OTC','30049099',5.00,25),(93,'Lulifin Cream','Luliconazole 1% w/w (20 g)','Sun Pharma','Human','H','30049099',5.00,20),(94,'Volini Pain Relief Gel','Diclofenac Diethylamine + Methyl Salicylate + Menthol (30 g)','Sun Pharma','Human','OTC','30049099',5.00,25),(95,'Ciplox Eye/Ear Drops','Ciprofloxacin 0.3% w/v (10 ml)','Cipla','Human','H','30042019',5.00,30),(96,'Moxicip Eye Drops','Moxifloxacin 0.5% w/v (5 ml)','Cipla','Human','H','30042019',5.00,20),(97,'Refresh Tears Eye Drops','Carboxymethylcellulose Sodium 0.5% w/v (10 ml)','Allergan','Human','OTC','30049099',5.00,20),(98,'Otrivin Adult Nasal Spray','Xylometazoline Hydrochloride 0.1% w/v (10 ml)','Haleon','Human','OTC','30049099',5.00,25),(99,'Normal Saline (NS) 0.9%','Sodium Chloride 0.9% w/v IV Infusion (500 ml)','Otsuka','Human','OTC','30049099',5.00,30),(100,'Ringer Lactate (RL) IV','Compound Sodium Lactate IV Infusion (500 ml)','Otsuka','Human','OTC','30049099',5.00,30),(101,'Hitek Injection','Ivermectin 1% w/v (Cattle/Sheep/Swine) (10 ml)','Virbac Animal Health','Veterinary','H','30049099',5.00,20),(102,'Neomec Bolus','Ivermectin 100 mg (Livestock) (1 Bolus)','Intas Animal Health','Veterinary','H','30049099',5.00,25),(103,'Albomar Oral Suspension','Albendazole 2.5% w/v (Ruminants) (60 ml)','Virbac Animal Health','Veterinary','OTC','30049099',5.00,20),(104,'Fentas Plus Bolus','Fenbendazole 3000 mg + Ivermectin 100 mg (1 Bolus)','Intas Animal Health','Veterinary','OTC','30049099',5.00,25),(105,'Nilzan Oral Suspension','Levamisole 1.5% + Oxyclozanide 3% (100 ml)','Virbac Animal Health','Veterinary','OTC','30049099',5.00,20),(106,'Drontal Plus Tasty','Praziquantel + Pyrantel + Febantel (Canine) (2 Tabs)','Elanco Animal Health','Veterinary','OTC','30049099',5.00,15),(107,'Kiwof Plus Tablet','Praziquantel 50 mg + Pyrantel 144 mg + Febantel 150 mg (4 Tabs)','Sava Vet','Veterinary','OTC','30049099',5.00,15),(108,'Kiwof Puppy Suspension','Pyrantel Pamoate + Febantel (Puppies) (15 ml)','Sava Vet','Veterinary','OTC','30049099',5.00,15),(109,'Bravecto Chewable 20-40kg','Fluralaner 1000 mg (Canine Ectoparasiticide) (1 Chew)','MSD Animal Health','Veterinary','H','30049099',5.00,5),(110,'NexGard 10-25kg','Afoxolaner 68 mg Chewable (Canine) (1 Chew)','Boehringer Ingelheim','Veterinary','H','30049099',5.00,8),(111,'Frontline Plus Medium Dog','Fipronil 9.8% + (S)-Methoprene 8.8% Spot-On (1.34 ml)','Boehringer Ingelheim','Veterinary','OTC','38089199',5.00,10),(112,'Butox Vet Liquid','Deltamethrin 1.25% w/v Ectoparasiticide (50 ml)','MSD Animal Health','Veterinary','OTC','38089199',5.00,20),(113,'Taktic Liquid','Amitraz 12.5% w/v Dip/Spray (50 ml)','MSD Animal Health','Veterinary','OTC','38089199',5.00,15),(114,'Intacef 3g Injection','Ceftriaxone 3000 mg Vet Vial (1 Vial)','Intas Animal Health','Veterinary','H','30042019',5.00,15),(115,'Intacef Tazo 3375mg','Ceftriaxone 3000 mg + Tazobactam 375 mg (1 Vial)','Intas Animal Health','Veterinary','H','30042019',5.00,15),(116,'Moxel 3g Injection','Amoxicillin 2000 mg + Cloxacillin 1000 mg (1 Vial)','Alembic Vet','Veterinary','H','30041030',5.00,15),(117,'Enrocin 10% Injection','Enrofloxacin 100 mg/ml (Livestock) (30 ml)','MSD Animal Health','Veterinary','H','30042019',5.00,15),(118,'Bayrocin 50mg Tablet','Enrofloxacin 50 mg (Canine/Feline) (10 Tabs)','Elanco Animal Health','Veterinary','H','30042019',5.00,15),(119,'Terramycin LA Injection','Oxytetracycline Long Acting 200 mg/ml (30 ml)','Zoetis India','Veterinary','H','30042019',5.00,15),(120,'Dicrysticin-S Large Dose','Procaine Penicillin + Streptomycin Sulphate (1 Vial)','Zydus Animal Health','Veterinary','H','30041030',5.00,20),(121,'Gentamicin Vet Injection','Gentamicin Sulphate 40 mg/ml (30 ml)','Intervet','Veterinary','H','30042019',5.00,20),(122,'Berenil RTU Injection','Diminazene Aceturate + Phenazone (30 ml)','MSD Animal Health','Veterinary','H','30049099',5.00,15),(123,'Butalex Injection','Buparvaquone 50 mg/ml (Theileriosis) (20 ml)','MSD Animal Health','Veterinary','H','30049099',5.00,10),(124,'Melonex Injection','Meloxicam 5 mg/ml (Cattle/Dogs) (30 ml)','Intas Animal Health','Veterinary','H','30049099',5.00,20),(125,'Melonex Plus Bolus','Meloxicam 100 mg + Paracetamol 1500 mg (4 Bolus)','Intas Animal Health','Veterinary','H','30049099',5.00,25),(126,'Megludyne Injection','Flunixin Meglumine 50 mg/ml (30 ml)','Virbac Animal Health','Veterinary','H','30049099',5.00,15),(127,'Carodyl 75mg Tablet','Carprofen 75 mg Chewable (Canine) (10 Tabs)','Sava Vet','Veterinary','H','30049099',5.00,15),(128,'Avilin Vet Injection','Pheniramine Maleate 22.75 mg/ml (30 ml)','MSD Animal Health','Veterinary','H','30049099',5.00,20),(129,'Dexona Vet Injection','Dexamethasone Sodium Phosphate 4 mg/ml (30 ml)','Zydus Animal Health','Veterinary','H','30043200',5.00,20),(130,'Isoflud Injection','Isoflupredone Acetate 2 mg/ml (10 ml)','Zydus Animal Health','Veterinary','H','30043200',5.00,15),(131,'Tribivet Injection','Vitamin B1 + B6 + B12 Vet (30 ml)','Intas Animal Health','Veterinary','OTC','30045020',5.00,20),(132,'Belamyl Vet Injection','Liver Extract + Vitamin B-Complex (30 ml)','Zydus Animal Health','Veterinary','OTC','30045020',5.00,20),(133,'Tonophosphan Injection','Toldimfos Sodium 20% w/v (30 ml)','MSD Animal Health','Veterinary','OTC','30049099',5.00,15),(134,'Caldee-12 Injection','Calcium Levulinate + Vitamin D3 + B12 (30 ml)','Vetoquinol India','Veterinary','OTC','30045090',5.00,20),(135,'Mifex IV Infusion','Calcium Borogluconate + Magnesium + Phosphorus (450 ml)','Elanco Animal Health','Veterinary','OTC','30049099',5.00,15),(136,'Ostovet Forte Liquid','Chelated Calcium + Phosphorus + Vitamin D3 + B12 (1 Litre)','Virbac Animal Health','Veterinary','OTC','23099090',5.00,20),(137,'Vimeral Liquid','Vitamin A, D3, E & B12 Supplement (120 ml)','Virbac Animal Health','Veterinary','OTC','23099090',5.00,20),(138,'Agrimin Forte Powder','Chelated Mineral Mixture (Dairy Cattle) (1 kg)','Virbac Animal Health','Veterinary','OTC','23099090',5.00,20),(139,'Brotone Liver Tonic','Hepatic Stimulant & Growth Promoter (500 ml)','Virbac Animal Health','Veterinary','OTC','23099090',5.00,20),(140,'Liv.52 Protec Liquid','Herbal Liver & Appetite Tonic (Livestock) (1 Litre)','Himalaya Animal Health','Veterinary','OTC','30049011',5.00,20),(141,'Rumentas Bolus','Probiotics + Prebiotics + Amino Acids (Rumen) (10 Bolus)','Intas Animal Health','Veterinary','OTC','23099090',5.00,20),(142,'Bloatosil Suspension','Simethicone 1% w/v Antifoaming Agent (100 ml)','Vetoquinol India','Veterinary','OTC','30049099',5.00,20),(143,'Neblon Powder','Herbal Antidiarrheal & Astringent Powder (100 g)','Natural Remedies','Veterinary','OTC','30049011',5.00,25),(144,'Pendistrin-SH Tube','Procaine Penicillin + Streptomycin + Hydrocortisone (6 ml Tube)','Zydus Animal Health','Veterinary','H','30041030',5.00,25),(145,'Mammitel Intramammary','Cefoperazone 250 mg Mastitis Suspension (10 ml Syringe)','Alivira Animal Health','Veterinary','H','30042019',5.00,20),(146,'Wisprec Cream','Herbal Antimastitis & Anti-inflammatory Cream (50 g)','Natural Remedies','Veterinary','OTC','30049011',5.00,20),(147,'Himax Ointment','Herbal Antiseptic & Fly-Repellent Wound Ointment (50 g)','Indian Herbs','Veterinary','OTC','30049011',5.00,25),(148,'Topicure Spray','Herbal Maggoticidal & Wound Healing Spray (100 ml)','Natural Remedies','Veterinary','OTC','30049011',5.00,20),(149,'Lorexane Cream','Gamma Benzene Hexachloride + Proflavine + Cetrimide (50 g)','Virbac Animal Health','Veterinary','OTC','30049099',5.00,20),(150,'Replanta Powder','Herbal Uterine Ecbolic & Cleansing Powder (100 g)','Indian Herbs','Veterinary','OTC','30049011',5.00,20),(151,'Uterotone Liquid','Herbal Uterine Tonic & Placenta Expeller (450 ml)','Cattle Remedies','Veterinary','OTC','30049011',5.00,15),(152,'Receptal Injection','Buserelin Acetate 0.004 mg/ml (GnRH) (10 ml)','MSD Animal Health','Veterinary','H','30043919',5.00,10),(153,'Pragma Injection','Cloprostenol Sodium 250 mcg/ml (2 ml)','Intas Animal Health','Veterinary','H','30049099',5.00,15),(154,'Sharkoferrol Pet Syrup','Iron + Calcium + Vitamins (Canine/Feline) (200 ml)','Alembic Vet','Veterinary','OTC','30045090',5.00,15),(155,'Nutricoat Advance Syrup','Omega-3 & Omega-6 Fatty Acids (Pet Coat) (200 ml)','Virbac Animal Health','Veterinary','OTC','23099090',5.00,15),(156,'Petben Shampoo','Benzoyl Peroxide 2.5% Medicated Pet Shampoo (200 ml)','Sava Vet','Veterinary','OTC','33051090',18.00,15),(157,'Micodin Shampoo','Miconazole 2% + Chlorhexidine 2% Vet Shampoo (200 ml)','Intas Animal Health','Veterinary','OTC','33051090',18.00,15),(158,'Oticlear Ear Cleanser','Salicylic Acid + Lactic Acid Canine Ear Wash (100 ml)','Sava Vet','Veterinary','OTC','30049099',5.00,15),(159,'Canitone Joint Support','Glucosamine + Chondroitin + MSM (Canine) (30 Tabs)','Venky\'s','Veterinary','OTC','23099090',5.00,12),(160,'Nobivac DHPPi + RL','Canine Core Combination Vaccine (Cold Chain) (1 Dose)','MSD Animal Health','Veterinary','H','30023000',5.00,10),(161,'Cetaphil Gentle Skin Cleanser','Niacinamide + Panthenol + Glycerin Cleanser (125 ml)','Galderma','Cosmetic','OTC','34013090',18.00,15),(162,'Cetaphil Moisturising Cream','Sweet Almond Oil + Vitamin E + Glycerin (80 g)','Galderma','Cosmetic','OTC','33049910',18.00,15),(163,'Cetaphil DAM Lotion','Daily Advance Ultra Hydrating Lotion (100 g)','Galderma','Cosmetic','OTC','33049990',18.00,15),(164,'Bioderma Sensibio H2O','Micellar Water Makeup Remover & Cleanser (100 ml)','NAOS Skin Care','Cosmetic','OTC','33049990',18.00,12),(165,'Bioderma Atoderm Creme','Skin Protect Complex Barrier Moisturizer (200 ml)','NAOS Skin Care','Cosmetic','OTC','33049910',18.00,12),(166,'CeraVe Moisturising Cream','3 Essential Ceramides + Hyaluronic Acid (50 g)','L\'Oreal','Cosmetic','OTC','33049910',18.00,15),(167,'CeraVe Foaming Cleanser','Ceramides + Niacinamide + Hyaluronic Acid (88 ml)','L\'Oreal','Cosmetic','OTC','34013090',18.00,15),(168,'Sebamed Cleansing Foam','pH 5.5 Montaline C40 Acne Care Foam (150 ml)','Sebapharma','Cosmetic','OTC','34013090',18.00,12),(169,'Sebamed Baby Lotion','pH 5.5 Allantoin + Chamomile Emollient (200 ml)','Sebapharma','Cosmetic','OTC','33049990',18.00,12),(170,'Episoft AC Moisturizer SPF 30','Microencapsulated Sunscreen + Emollient (75 g)','Glenmark','Cosmetic','OTC','33049990',18.00,15),(171,'UV Doux Silicone Gel SPF 50','Broad Spectrum PA+++ Matte Sunscreen (50 g)','Brinton','Cosmetic','OTC','33049990',18.00,15),(172,'Photostable Gold Matte Gel','SPF 55 PA+++ Broad Spectrum Sunscreen (50 g)','Sun Pharma','Cosmetic','OTC','33049990',18.00,12),(173,'La Shield Fisico Matte SPF 50','100% Mineral Zinc Oxide Sunscreen (50 g)','Glenmark','Cosmetic','OTC','33049990',18.00,12),(174,'Blynds Emulgel SPF 40+','Non-Comedogenic Broad Spectrum Sunscreen (50 g)','Intas','Cosmetic','OTC','33049990',18.00,15),(175,'Neutrogena Ultra Sheer SPF 50+','Helioplex Dry-Touch Sunblock (30 ml)','Johnson & Johnson','Cosmetic','OTC','33049990',18.00,15),(176,'Neutrogena Hydro Boost Gel','Hyaluronic Acid Water Gel Moisturizer (50 g)','Johnson & Johnson','Cosmetic','OTC','33049910',18.00,10),(177,'Acne-UV Gel SPF 50','Oil-Free Broad Spectrum PA+++ Gel (50 g)','Ipca','Cosmetic','OTC','33049990',18.00,12),(178,'Ahaglow S Foaming Face Wash','Glycolic Acid 1% + Salicylic Acid 2% (100 ml)','Torrent','Cosmetic','OTC','34013090',18.00,15),(179,'Saslic DS Foaming Face Wash','Salicylic Acid 2% w/v Acne Cleanser (60 ml)','Cipla','Cosmetic','OTC','34013090',18.00,15),(180,'CleanseMe Gentle Cleanser','Colloidal Oatmeal + Allantoin Cleanser (125 ml)','Curatio','Cosmetic','OTC','34013090',18.00,15),(181,'Venusia Max Intensive Cream','Shea, Mango, Cocoa & Aloe Butters (150 g)','Dr. Reddy\'s','Cosmetic','OTC','33049910',18.00,15),(182,'Moisturex Soft Cream','White Soft Paraffin + Light Liquid Paraffin (100 g)','Croslands','Cosmetic','OTC','33049910',18.00,15),(183,'Elovera IMF Moisturizing Cream','Aloe Vera + Vitamin E + Shea Butter (100 g)','Glenmark','Cosmetic','OTC','33049910',18.00,15),(184,'Aveeno Daily Moisturizing Lotion','Active Naturals Colloidal Oatmeal (71 ml)','Johnson & Johnson','Cosmetic','OTC','33049990',18.00,15),(185,'Physiogel Hypoallergenic Lotion','BioMimic Lipid Barrier Technology (100 ml)','GSK','Cosmetic','OTC','33049990',18.00,12),(186,'Kojivit Ultra Gel','Kojic Acid Dipalmitate + Arbutin + Niacinamide (30 g)','Micro Labs','Cosmetic','OTC','33049990',18.00,12),(187,'Melaglow Rich Cream','Kojic Acid + Licorice + Niacinamide (20 g)','Abbott','Cosmetic','OTC','33049910',18.00,15),(188,'Glyco-6 Cream','Glycolic Acid 6% w/w Exfoliating Cream (30 g)','Micro Labs','Cosmetic','OTC','33049910',18.00,15),(189,'Minimalist 10% Niacinamide','Niacinamide 10% + Zinc PCA 1% Serum (30 ml)','Uprising Science','Cosmetic','OTC','33049990',18.00,15),(190,'Minimalist 2% Salicylic Acid','Salicylic Acid 2% Exfoliating Serum (30 ml)','Uprising Science','Cosmetic','OTC','33049990',18.00,15),(191,'Derma Co 1% Hyaluronic Sunscreen','Hyaluronic Acid + Vitamin E SPF 50 (50 g)','Honasa Consumer','Cosmetic','OTC','33049990',18.00,15),(192,'Re\'equil Oxybenzone Free SPF 50','OM-Cinnamate & Titanium Dioxide Sunscreen (50 g)','Re\'equil','Cosmetic','OTC','33049990',18.00,15),(193,'Sebamed Lip Defense Stick','SPF 30 Jojoba Oil & Vitamin E Lip Balm (4.8 g)','Sebapharma','Cosmetic','OTC','33041000',18.00,15),(194,'Chaptex Lip Care','SPF 15 Petrolatum & Beeswax Lip Balm (10 g)','Curatio','Cosmetic','OTC','33041000',18.00,20),(195,'Cotaryl AF Foot Cream','Urea 12% + Lactic Acid 6% + Glycine (75 g)','Croslands','Cosmetic','OTC','33049910',18.00,15),(196,'Moisturex Cream (Urea/Lactic)','Urea 10% + Lactic Acid 10% Keratolytic (100 g)','Croslands','Cosmetic','OTC','33049910',18.00,15),(197,'Caladryl Skin Allergy Lotion','Calamine 8% + Diphenhydramine 1% (125 ml)','Piramal','Cosmetic','OTC','30049099',5.00,20),(198,'Lacto Calamine Oil Balance','Kaolin Clay + Zinc Oxide + Glycerin (120 ml)','Piramal','Cosmetic','OTC','33049990',18.00,20),(199,'Tedibar Bathing Bar','pH 5.5 Syndet Soap-Free Cleansing Bar (75 g)','Curatio','Cosmetic','OTC','34011190',18.00,20),(200,'Dove Cream Beauty Bathing Bar','1/4 Moisturizing Cream Mild Cleanser (100 g)','Hindustan Unilever','Cosmetic','OTC','34011190',18.00,25),(201,'Bio-Oil Skincare Oil','PurCellin Oil + Vitamins A & E + Calendula (60 ml)','Marico','Cosmetic','OTC','33049990',18.00,12),(202,'Palmer\'s Cocoa Butter Lotion','Cocoa Butter + Vitamin E Stretch Mark Care (250 ml)','E.T. Browne','Cosmetic','OTC','33049990',18.00,12),(203,'Medimix Ayurvedic Classic Soap','18 Herbs Skin Care Bathing Bar (125 g)','Cholayil','Cosmetic','OTC','34011190',18.00,30),(204,'Himalaya Purifying Neem Face Wash','Neem & Turmeric Herbal Cleanser (150 ml)','Himalaya Wellness','Cosmetic','OTC','34013090',18.00,20),(205,'Biotique Bio Papaya Scrub','Papaya Fruit Revitalizing Tan-Removal Scrub (75 g)','Biotique','Cosmetic','OTC','33049990',18.00,15),(206,'Scalpe Plus Anti-Dandruff Shampoo','Ketoconazole 2% + Zinc Pyrithione 1% (75 ml)','Glenmark','Cosmetic','OTC','33051090',18.00,15),(207,'Selsun Suspension Shampoo','Selenium Sulfide 2.5% w/v Anti-Dandruff (120 ml)','Abbott','Cosmetic','OTC','33051090',18.00,15),(208,'Sebamed Anti-Hairloss Shampoo','NHE Formula + Caffeine + Ginkgo Biloba (200 ml)','Sebapharma','Cosmetic','OTC','33051090',18.00,12),(209,'VB7 Hair Supplement Tablet','Biotin 10 mg + Calcium Pantothenate + Zinc (10 Tabs)','Intas','Cosmetic','OTC','21069099',18.00,15),(210,'Triclenz Hair Cleanser','Mild Sulphate-Free Daily Conditioning Shampoo (250 ml)','Curatio','Cosmetic','OTC','33051090',18.00,12),(211,'Dispovan 2 ml Syringe','Sterile Single-Use with 24G Needle (1 Unit)','HMD Healthcare','Surgical','OTC','90183100',5.00,100),(212,'Dispovan 5 ml Syringe','Sterile Single-Use with 24G Needle (1 Unit)','HMD Healthcare','Surgical','OTC','90183100',5.00,100),(213,'Dispovan 10 ml Syringe','Sterile Single-Use with 22G Needle (1 Unit)','HMD Healthcare','Surgical','OTC','90183100',5.00,80),(214,'Dispovan Insulin Syringe','1 ml (40 IU) with 31G Fixed Needle (10 Units)','HMD Healthcare','Surgical','OTC','90183100',5.00,30),(215,'BD Microlance Hypodermic Needle','23G x 1.25\" Sterile Disposable Needle (100 Units)','BD Medical','Surgical','OTC','90183210',5.00,20),(216,'Vasofix Safety IV Cannula 20G','Pink FEP Cannula with Injection Port (1 Unit)','B. Braun','Surgical','OTC','90183930',5.00,30),(217,'Vasofix Safety IV Cannula 22G','Blue FEP Cannula with Injection Port (1 Unit)','B. Braun','Surgical','OTC','90183930',5.00,30),(218,'Romsons IV Infusion Set','Vented Drip Chamber with 21G Vein Needle (1 Unit)','Romsons Scientific','Surgical','OTC','90183930',5.00,50),(219,'Romsons Measured Volume Set','110 ml Burette Pediatric IV Set (1 Unit)','Romsons Scientific','Surgical','OTC','90183930',5.00,20),(220,'Romsons Scalp Vein Set 22G','Sterile Winged Infusion Butterfly Set (1 Unit)','Romsons Scientific','Surgical','OTC','90183930',5.00,40),(221,'Romsons Foley Balloon Catheter','2-Way Silicone Coated Latex 16 Fr (1 Unit)','Romsons Scientific','Surgical','OTC','90183930',5.00,20),(222,'Romsons Uro Bag (2000 ml)','Graduated Urine Collection Bag with NRV (1 Unit)','Romsons Scientific','Surgical','OTC','90183930',5.00,25),(223,'Romsons Ryles Nasogastric Tube','Radiopaque PVC Feeding Tube 14 Fr (1 Unit)','Romsons Scientific','Surgical','OTC','90183930',5.00,25),(224,'Romsons Suction Catheter','Sterile Atraumatic Tip 12 Fr (1 Unit)','Romsons Scientific','Surgical','OTC','90183930',5.00,30),(225,'Romsons Oxygen Mask Adult','Medical Grade PVC Mask with 2m Tubing (1 Unit)','Romsons Scientific','Surgical','OTC','90192090',5.00,20),(226,'Romsons Nebulizer Mask Kit','Medication Chamber + Adult Mask + Tubing (1 Kit)','Romsons Scientific','Surgical','OTC','90192090',5.00,20),(227,'Ethicon Vicryl 2-0 Suture','Polyglactin 910 Absorbable 90cm NW2317 (1 Foil)','J&J Medical','Surgical','OTC','30061010',5.00,15),(228,'Ethicon Ethilon 3-0 Suture','Monofilament Polyamide Non-Absorbable NW3328 (1 Foil)','J&J Medical','Surgical','OTC','30061010',5.00,15),(229,'Ethicon Mersilk 2-0 Suture','Braided Black Silk Non-Absorbable NW5036 (1 Foil)','J&J Medical','Surgical','OTC','30061010',5.00,15),(230,'Ethicon Prolene 4-0 Suture','Polypropylene Blue Monofilament NW843 (1 Foil)','J&J Medical','Surgical','OTC','30061010',5.00,15),(231,'Paramount Surgical Blade No. 11','Sterile Carbon Steel Scalpel Blade (100 Blades)','Paramount Surgimed','Surgical','OTC','90189099',5.00,10),(232,'Paramount Surgical Blade No. 22','Sterile Carbon Steel Scalpel Blade (100 Blades)','Paramount Surgimed','Surgical','OTC','90189099',5.00,10),(233,'Surgicare Latex Surgical Gloves','Sterile Powder-Free Size 7.0 (1 Pair)','Kanam Latex','Surgical','OTC','40151100',5.00,40),(234,'Surgicare Latex Surgical Gloves 7.5','Sterile Powder-Free Size 7.5 (1 Pair)','Kanam Latex','Surgical','OTC','40151100',5.00,40),(235,'Nitrile Examination Gloves','Non-Sterile Powder-Free Medium (Blue) (100 Gloves)','Kimberly-Clark','Surgical','OTC','40151900',18.00,15),(236,'3M Micropore Surgical Tape 1\"','Hypoallergenic Paper Tape 2.5cm x 9.1m (1 Roll)','3M India','Surgical','OTC','30051090',5.00,30),(237,'3M Micropore Surgical Tape 2\"','Hypoallergenic Paper Tape 5.0cm x 9.1m (1 Roll)','3M India','Surgical','OTC','30051090',5.00,25),(238,'3M Tegaderm Transparent Dressing','Sterile Film Dressing 6cm x 7cm (1624W) (1 Unit)','3M India','Surgical','OTC','30051090',5.00,30),(239,'3M Dynaplast Elastic Adhesive','Elastic Adhesive Bandage 10cm x 4m (1 Roll)','3M India','Surgical','OTC','30051090',5.00,20),(240,'Hansaplast Washproof Bandage','Water-Resistant Antiseptic Adhesive Strips (20 Strips)','Beiersdorf','Surgical','OTC','30051010',5.00,40),(241,'Bactigras Medicated Tulle','Chlorhexidine Acetate 0.5% Paraffin Gauze 10x10cm (1 Dressing)','Smith & Nephew','Surgical','OTC','30059090',5.00,30),(242,'Sterile Gauze Swabs 10x10cm','12-Ply 100% Bleached Absorbent Cotton (10 Swabs)','Datt Mediproducts','Surgical','OTC','30059040',5.00,40),(243,'Absorbent Cotton Wool IP','Surgical Grade Sterile Cotton Roll (500 g)','Jaycot Industries','Surgical','OTC','30059010',5.00,20),(244,'Rolled Cotton Bandage 10cm','Bleached Woven Gauze Bandage 10cm x 4m (12 Rolls)','Datt Mediproducts','Surgical','OTC','30059040',5.00,20),(245,'Gypsona Plaster of Paris Bandage','Fast-Setting POP Bandage 15cm x 2.7m (1 Roll)','BSN Medical','Surgical','OTC','30059090',5.00,20),(246,'Softroll Cast Padding','Orthopedic Synthetic Under-Cast Padding 15cm (1 Roll)','BSN Medical','Surgical','OTC','30059090',5.00,20),(247,'Flamingo Crepe Bandage 10cm','Cotton Elastic Compression Bandage with Clips (1 Roll)','Ascent Meditech','Surgical','OTC','30059040',5.00,25),(248,'Tynor Lumbo Sacral Belt','Orthopedic Back Support (Large) (1 Unit)','Tynor Orthotics','Surgical','OTC','90211000',5.00,10),(249,'Tynor Cervical Collar Soft','Anatomical Foam Neck Support (Medium) (1 Unit)','Tynor Orthotics','Surgical','OTC','90211000',5.00,12),(250,'Tynor Hinged Knee Cap','Neoprene Open Patella Knee Support (Large) (1 Unit)','Tynor Orthotics','Surgical','OTC','90211000',5.00,10),(251,'3-Ply Surgical Face Mask','Melt-Blown BFE >98% Earloop Mask (50 Masks)','Romsons Scientific','Surgical','OTC','63079090',5.00,25),(252,'3M 8210 N95 Particulate Respirator','NIOSH-Approved Particulate Mask (1 Unit)','3M India','Surgical','OTC','63079090',5.00,40),(253,'Disposable Bouffant Surgeon Cap','Non-Woven Elasticated Head Cover (100 Caps)','Romsons Scientific','Surgical','OTC','63079090',5.00,15),(254,'Sterile Disposable Surgical Gown','SMS Non-Woven Reinforced XL Gown (1 Unit)','Romsons Scientific','Surgical','OTC','62101000',5.00,20),(255,'BD Alcohol Swabs','70% Isopropyl Alcohol Prep Pads (100 Swabs)','BD Medical','Surgical','OTC','30059090',5.00,20),(256,'Betadine 10% Surgical Scrub','Povidone-Iodine Microbicidal Solution (500 ml)','Win-Medicare','Surgical','OTC','30049099',5.00,15),(257,'Sterillium Hand Disinfectant','Propanol-Based Surgical Hand Rub (500 ml)','Bode Chemie','Surgical','OTC','38089400',18.00,15),(258,'Accu-Chek Active Test Strips','Blood Glucose Diagnostic Strips (50 Strips)','Roche Diagnostics','Surgical','OTC','38220090',5.00,15),(259,'Omron Digital Clinical Thermometer','MC-246 Water-Resistant Fever Thermometer (1 Unit)','Omron Healthcare','Surgical','OTC','90251990',5.00,15),(260,'Dr. Morepen Fingertip Pulse Oximeter','SpO2 & Pulse Rate LED Monitor (1 Unit)','Morepen Labs','Surgical','OTC','90181990',5.00,10);
/*!40000 ALTER TABLE `medicines` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `store_profile`
--

DROP TABLE IF EXISTS `store_profile`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `store_profile` (
  `store_id` int NOT NULL AUTO_INCREMENT,
  `firm_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gstin` char(15) COLLATE utf8mb4_unicode_ci NOT NULL,
  `drug_license_no` varchar(60) COLLATE utf8mb4_unicode_ci NOT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `address` text COLLATE utf8mb4_unicode_ci NOT NULL,
  `state_code` char(2) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`store_id`),
  UNIQUE KEY `gstin` (`gstin`),
  CONSTRAINT `chk_store_gstin_len` CHECK ((char_length(`gstin`) = 15))
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `store_profile`
--

LOCK TABLES `store_profile` WRITE;
/*!40000 ALTER TABLE `store_profile` DISABLE KEYS */;
INSERT INTO `store_profile` VALUES (1,'Shri Mali Medical Hall','09AABCS4821M1Z7','UP-AGR-20B-2026-00419','+91-9837011223','Shop 12, Main Market Road, Agra, Uttar Pradesh','09');
/*!40000 ALTER TABLE `store_profile` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `suppliers`
--

DROP TABLE IF EXISTS `suppliers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `suppliers` (
  `supplier_id` int NOT NULL AUTO_INCREMENT,
  `supplier_name` varchar(150) COLLATE utf8mb4_unicode_ci NOT NULL,
  `gstin` char(15) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `phone` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `city` varchar(80) COLLATE utf8mb4_unicode_ci NOT NULL,
  PRIMARY KEY (`supplier_id`),
  UNIQUE KEY `gstin` (`gstin`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `suppliers`
--

LOCK TABLES `suppliers` WRITE;
/*!40000 ALTER TABLE `suppliers` DISABLE KEYS */;
INSERT INTO `suppliers` VALUES (1,'Agra Pharma Distributors Pvt Ltd','09AAACA7712D1Z4','9837100201','Agra'),(2,'Pashudhan VetCare Agencies','09AABCP9921K1Z9','9412200302','Mathura'),(3,'DermaGlow Cosmetics & Surgical Supply','09AAACD5518R1Z2','9719300403','Lucknow');
/*!40000 ALTER TABLE `suppliers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Temporary view structure for view `vw_fefo_available_stock`
--

DROP TABLE IF EXISTS `vw_fefo_available_stock`;
/*!50001 DROP VIEW IF EXISTS `vw_fefo_available_stock`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_fefo_available_stock` AS SELECT 
 1 AS `medicine_id`,
 1 AS `brand_name`,
 1 AS `generic_name`,
 1 AS `category`,
 1 AS `schedule_type`,
 1 AS `hsn_code`,
 1 AS `gst_rate`,
 1 AS `batch_id`,
 1 AS `batch_number`,
 1 AS `expiry_date`,
 1 AS `days_to_expiry`,
 1 AS `mrp`,
 1 AS `selling_rate`,
 1 AS `stock_qty`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_gstr1_hsn_summary`
--

DROP TABLE IF EXISTS `vw_gstr1_hsn_summary`;
/*!50001 DROP VIEW IF EXISTS `vw_gstr1_hsn_summary`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_gstr1_hsn_summary` AS SELECT 
 1 AS `tax_period`,
 1 AS `hsn_code`,
 1 AS `gst_rate`,
 1 AS `total_units_sold`,
 1 AS `total_taxable_value`,
 1 AS `total_cgst`,
 1 AS `total_sgst`,
 1 AS `total_igst`,
 1 AS `total_invoice_value`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_low_stock_alerts`
--

DROP TABLE IF EXISTS `vw_low_stock_alerts`;
/*!50001 DROP VIEW IF EXISTS `vw_low_stock_alerts`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_low_stock_alerts` AS SELECT 
 1 AS `medicine_id`,
 1 AS `brand_name`,
 1 AS `generic_name`,
 1 AS `category`,
 1 AS `reorder_level`,
 1 AS `active_stock_qty`,
 1 AS `units_to_order`*/;
SET character_set_client = @saved_cs_client;

--
-- Temporary view structure for view `vw_near_expiry_batches`
--

DROP TABLE IF EXISTS `vw_near_expiry_batches`;
/*!50001 DROP VIEW IF EXISTS `vw_near_expiry_batches`*/;
SET @saved_cs_client     = @@character_set_client;
/*!50503 SET character_set_client = utf8mb4 */;
/*!50001 CREATE VIEW `vw_near_expiry_batches` AS SELECT 
 1 AS `batch_id`,
 1 AS `brand_name`,
 1 AS `generic_name`,
 1 AS `category`,
 1 AS `batch_number`,
 1 AS `expiry_date`,
 1 AS `days_remaining`,
 1 AS `stock_qty`,
 1 AS `stock_value_at_cost`,
 1 AS `alert_status`*/;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'pharmaledger'
--
/*!50003 DROP PROCEDURE IF EXISTS `sp_generate_gst_invoice` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`pharma_app`@`127.0.0.1` PROCEDURE `sp_generate_gst_invoice`(
    IN p_customer_id INT,
    IN p_payment_mode VARCHAR(20),
    IN p_items_json JSON,
    OUT p_invoice_id INT,
    OUT p_invoice_number VARCHAR(30)
)
BEGIN
    -- 1. Variable Declarations
    DECLARE v_store_state CHAR(2);
    DECLARE v_cust_state CHAR(2);
    DECLARE v_is_intrastate BOOLEAN DEFAULT TRUE;
    DECLARE v_next_seq INT DEFAULT 1;

    DECLARE v_batch_id INT;
    DECLARE v_qty INT;
    DECLARE v_discount_pct DECIMAL(5,2);
    DECLARE v_unit_price DECIMAL(10,2);
    DECLARE v_gst_rate DECIMAL(5,2);

    DECLARE v_gross DECIMAL(12,2);
    DECLARE v_discount_amt DECIMAL(12,2);
    DECLARE v_taxable DECIMAL(12,2);
    DECLARE v_cgst DECIMAL(12,2);
    DECLARE v_sgst DECIMAL(12,2);
    DECLARE v_igst DECIMAL(12,2);
    DECLARE v_line_total DECIMAL(12,2);

    DECLARE v_subtotal DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_cgst_total DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_sgst_total DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_igst_total DECIMAL(12,2) DEFAULT 0.00;
    DECLARE v_grand_total DECIMAL(12,2) DEFAULT 0.00;

    DECLARE v_done BOOLEAN DEFAULT FALSE;

    -- 2. Cursor Declaration over JSON Cart Items
    DECLARE cur_items CURSOR FOR
        SELECT
            jt.batch_id,
            jt.qty,
            COALESCE(jt.discount_pct, 0.00) AS discount_pct
        FROM JSON_TABLE(
            p_items_json,
            '$[*]' COLUMNS (
                batch_id INT PATH '$.batch_id',
                qty INT PATH '$.qty',
                discount_pct DECIMAL(5,2) PATH '$.discount_pct'
            )
        ) AS jt;

    -- 3. Handler Declarations (Must follow Cursor Declaration)
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- 4. Input Validation
    IF p_items_json IS NULL OR JSON_LENGTH(p_items_json) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BLOCKED: Invoice must contain at least one line item.';
    END IF;

    START TRANSACTION;

    -- 5. Resolve Store & Customer State Codes for CGST+SGST vs IGST Split
    SELECT state_code INTO v_store_state
    FROM store_profile
    LIMIT 1;

    IF v_store_state IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BLOCKED: Store profile is not configured.';
    END IF;

    SELECT state_code INTO v_cust_state
    FROM customers
    WHERE customer_id = p_customer_id;

    IF v_cust_state IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'BLOCKED: Customer record not found.';
    END IF;

    SET v_is_intrastate = (v_store_state = v_cust_state);

    -- 6. Generate Sequential Invoice Number & Create Header
    SELECT COALESCE(MAX(invoice_id), 0) + 1 INTO v_next_seq
    FROM invoices
    FOR UPDATE;

    SET p_invoice_number = CONCAT('INV-', DATE_FORMAT(CURDATE(), '%Y%m'), '-', LPAD(v_next_seq, 5, '0'));

    INSERT INTO invoices (invoice_number, customer_id, payment_mode)
    VALUES (p_invoice_number, p_customer_id, COALESCE(p_payment_mode, 'Cash'));

    SET p_invoice_id = LAST_INSERT_ID();

    -- 7. Process Each Item with Row-Level Locking (FOR UPDATE)
    OPEN cur_items;

    read_loop: LOOP
        FETCH cur_items INTO v_batch_id, v_qty, v_discount_pct;
        IF v_done THEN
            LEAVE read_loop;
        END IF;

        SET v_unit_price = NULL;
        SET v_gst_rate = NULL;

        SELECT b.selling_rate, m.gst_rate
        INTO v_unit_price, v_gst_rate
        FROM medicine_batches b
        JOIN medicines m ON m.medicine_id = b.medicine_id
        WHERE b.batch_id = v_batch_id
        FOR UPDATE;

        IF v_unit_price IS NULL THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'BLOCKED: Invalid batch_id in cart payload.';
        END IF;

        SET v_gross = ROUND(v_unit_price * v_qty, 2);
        SET v_discount_amt = ROUND(v_gross * (v_discount_pct / 100), 2);
        SET v_taxable = ROUND(v_gross - v_discount_amt, 2);

        IF v_is_intrastate THEN
            SET v_cgst = ROUND(v_taxable * (v_gst_rate / 200), 2);
            SET v_sgst = ROUND(v_taxable * (v_gst_rate / 200), 2);
            SET v_igst = 0.00;
        ELSE
            SET v_cgst = 0.00;
            SET v_sgst = 0.00;
            SET v_igst = ROUND(v_taxable * (v_gst_rate / 100), 2);
        END IF;

        SET v_line_total = ROUND(v_taxable + v_cgst + v_sgst + v_igst, 2);

        -- Triggers validate expiry/stock and deduct stock_qty automatically here
        INSERT INTO invoice_items (
            invoice_id, batch_id, qty, unit_price, discount_pct,
            taxable_amount, gst_rate, cgst_amount, sgst_amount, igst_amount, line_total
        ) VALUES (
            p_invoice_id, v_batch_id, v_qty, v_unit_price, v_discount_pct,
            v_taxable, v_gst_rate, v_cgst, v_sgst, v_igst, v_line_total
        );

        SET v_subtotal = v_subtotal + v_taxable;
        SET v_cgst_total = v_cgst_total + v_cgst;
        SET v_sgst_total = v_sgst_total + v_sgst;
        SET v_igst_total = v_igst_total + v_igst;
        SET v_grand_total = v_grand_total + v_line_total;
    END LOOP;

    CLOSE cur_items;

    -- 8. Finalize Invoice Totals
    UPDATE invoices
    SET subtotal = ROUND(v_subtotal, 2),
        cgst_total = ROUND(v_cgst_total, 2),
        sgst_total = ROUND(v_sgst_total, 2),
        igst_total = ROUND(v_igst_total, 2),
        grand_total = ROUND(v_grand_total, 2)
    WHERE invoice_id = p_invoice_id;

    COMMIT;

    -- 9. Return Generated Bill Summary
    SELECT
        p_invoice_id AS invoice_id,
        p_invoice_number AS invoice_number,
        ROUND(v_subtotal, 2) AS subtotal,
        ROUND(v_cgst_total, 2) AS cgst_total,
        ROUND(v_sgst_total, 2) AS sgst_total,
        ROUND(v_igst_total, 2) AS igst_total,
        ROUND(v_grand_total, 2) AS grand_total;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Final view structure for view `vw_fefo_available_stock`
--

/*!50001 DROP VIEW IF EXISTS `vw_fefo_available_stock`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`pharma_app`@`127.0.0.1` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_fefo_available_stock` AS select `m`.`medicine_id` AS `medicine_id`,`m`.`brand_name` AS `brand_name`,`m`.`generic_name` AS `generic_name`,`m`.`category` AS `category`,`m`.`schedule_type` AS `schedule_type`,`m`.`hsn_code` AS `hsn_code`,`m`.`gst_rate` AS `gst_rate`,`b`.`batch_id` AS `batch_id`,`b`.`batch_number` AS `batch_number`,`b`.`expiry_date` AS `expiry_date`,(to_days(`b`.`expiry_date`) - to_days(curdate())) AS `days_to_expiry`,`b`.`mrp` AS `mrp`,`b`.`selling_rate` AS `selling_rate`,`b`.`stock_qty` AS `stock_qty` from (`medicines` `m` join `medicine_batches` `b` on((`b`.`medicine_id` = `m`.`medicine_id`))) where ((`b`.`expiry_date` > curdate()) and (`b`.`stock_qty` > 0)) order by `m`.`brand_name`,`b`.`expiry_date` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_gstr1_hsn_summary`
--

/*!50001 DROP VIEW IF EXISTS `vw_gstr1_hsn_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`pharma_app`@`127.0.0.1` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_gstr1_hsn_summary` AS select date_format(`i`.`invoice_date`,'%Y-%m') AS `tax_period`,`m`.`hsn_code` AS `hsn_code`,`ii`.`gst_rate` AS `gst_rate`,sum(`ii`.`qty`) AS `total_units_sold`,round(sum(`ii`.`taxable_amount`),2) AS `total_taxable_value`,round(sum(`ii`.`cgst_amount`),2) AS `total_cgst`,round(sum(`ii`.`sgst_amount`),2) AS `total_sgst`,round(sum(`ii`.`igst_amount`),2) AS `total_igst`,round(sum(`ii`.`line_total`),2) AS `total_invoice_value` from (((`invoice_items` `ii` join `invoices` `i` on((`i`.`invoice_id` = `ii`.`invoice_id`))) join `medicine_batches` `b` on((`b`.`batch_id` = `ii`.`batch_id`))) join `medicines` `m` on((`m`.`medicine_id` = `b`.`medicine_id`))) group by date_format(`i`.`invoice_date`,'%Y-%m'),`m`.`hsn_code`,`ii`.`gst_rate` order by `tax_period` desc,`m`.`hsn_code` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_low_stock_alerts`
--

/*!50001 DROP VIEW IF EXISTS `vw_low_stock_alerts`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`pharma_app`@`127.0.0.1` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_low_stock_alerts` AS select `m`.`medicine_id` AS `medicine_id`,`m`.`brand_name` AS `brand_name`,`m`.`generic_name` AS `generic_name`,`m`.`category` AS `category`,`m`.`reorder_level` AS `reorder_level`,coalesce(sum((case when (`b`.`expiry_date` > curdate()) then `b`.`stock_qty` else 0 end)),0) AS `active_stock_qty`,(`m`.`reorder_level` - coalesce(sum((case when (`b`.`expiry_date` > curdate()) then `b`.`stock_qty` else 0 end)),0)) AS `units_to_order` from (`medicines` `m` left join `medicine_batches` `b` on((`b`.`medicine_id` = `m`.`medicine_id`))) group by `m`.`medicine_id`,`m`.`brand_name`,`m`.`generic_name`,`m`.`category`,`m`.`reorder_level` having (`active_stock_qty` <= `m`.`reorder_level`) order by `active_stock_qty` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_near_expiry_batches`
--

/*!50001 DROP VIEW IF EXISTS `vw_near_expiry_batches`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_0900_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`pharma_app`@`127.0.0.1` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_near_expiry_batches` AS select `b`.`batch_id` AS `batch_id`,`m`.`brand_name` AS `brand_name`,`m`.`generic_name` AS `generic_name`,`m`.`category` AS `category`,`b`.`batch_number` AS `batch_number`,`b`.`expiry_date` AS `expiry_date`,(to_days(`b`.`expiry_date`) - to_days(curdate())) AS `days_remaining`,`b`.`stock_qty` AS `stock_qty`,round((`b`.`stock_qty` * `b`.`purchase_rate`),2) AS `stock_value_at_cost`,(case when (`b`.`expiry_date` <= curdate()) then 'EXPIRED' when ((to_days(`b`.`expiry_date`) - to_days(curdate())) <= 30) then 'CRITICAL (<=30 Days)' else 'WARNING (31-60 Days)' end) AS `alert_status` from (`medicine_batches` `b` join `medicines` `m` on((`m`.`medicine_id` = `b`.`medicine_id`))) where ((`b`.`stock_qty` > 0) and (`b`.`expiry_date` <= (curdate() + interval 60 day))) order by `b`.`expiry_date` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-14 22:15:42
