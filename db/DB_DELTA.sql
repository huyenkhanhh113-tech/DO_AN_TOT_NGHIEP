-- ============================================================
-- HealthyCare - Bo sung schema cho DB DA CO DU LIEU
-- ============================================================
-- Dung khi may dich da co database `testdb` (du lieu cu) nhung thieu
-- cac thay doi moi:
--   1. Bang `homepagesettings` (CMS trang chu)
--   2. Bang `serviceitems` (o dich vu trang chu)
--   3. Cot `bookings.confirmChannel` (kenh xac nhan: email/zalo)
--   4. Cot `bookings.contactPhone` (so dien thoai nhan xac nhan)
--
-- Script KHONG xoa bang/cot, KHONG sua du lieu cu.
-- Chay: mysql -u root testdb -e "source E:/DATN/FullStack-JS/db/DB_DELTA.sql"
-- Hoac: mysql -u root testdb < db/DB_DELTA.sql
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 1. Bang CMS trang chu
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `homepagesettings` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `badgeVi` varchar(255) DEFAULT NULL,
  `badgeEn` varchar(255) DEFAULT NULL,
  `titleVi` varchar(255) DEFAULT NULL,
  `titleEn` varchar(255) DEFAULT NULL,
  `searchPlaceholderVi` varchar(255) DEFAULT NULL,
  `searchPlaceholderEn` varchar(255) DEFAULT NULL,
  `searchButtonVi` varchar(100) DEFAULT NULL,
  `searchButtonEn` varchar(100) DEFAULT NULL,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- 2. Bang o dich vu trang chu
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `serviceitems` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `nameVi` varchar(255) DEFAULT NULL,
  `nameEn` varchar(255) DEFAULT NULL,
  `iconClass` varchar(100) DEFAULT NULL,
  `link` varchar(255) DEFAULT NULL,
  `sortOrder` int(11) NOT NULL DEFAULT 0,
  `isActive` tinyint(1) NOT NULL DEFAULT 1,
  `createdAt` datetime NOT NULL DEFAULT current_timestamp(),
  `updatedAt` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `ix_service_items_sort` (`sortOrder`),
  KEY `ix_service_items_isActive` (`isActive`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- 3. Them cot moi cho bang da co (idempotent)
-- ------------------------------------------------------------
DROP PROCEDURE IF EXISTS `hc_add_column`;
DELIMITER $$
CREATE PROCEDURE `hc_add_column`(
  IN p_table VARCHAR(64),
  IN p_column VARCHAR(64),
  IN p_definition TEXT
)
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = DATABASE()
      AND table_name = p_table
      AND column_name = p_column
  ) THEN
    SET @hc_sql = CONCAT(
      'ALTER TABLE `', p_table, '` ADD COLUMN `', p_column, '` ', p_definition
    );
    PREPARE hc_stmt FROM @hc_sql;
    EXECUTE hc_stmt;
    DEALLOCATE PREPARE hc_stmt;
  END IF;
END$$
DELIMITER ;

CALL `hc_add_column`('bookings', 'confirmChannel', 'varchar(20) DEFAULT ''email''');
CALL `hc_add_column`('bookings', 'contactPhone', 'varchar(20) DEFAULT NULL');

DROP PROCEDURE IF EXISTS `hc_add_column`;

-- ------------------------------------------------------------
-- 4. Du lieu mau cho 2 bang moi (chi them neu chua co id do)
-- ------------------------------------------------------------
INSERT IGNORE INTO `homepagesettings` (`id`, `badgeVi`, `badgeEn`, `titleVi`, `titleEn`, `searchPlaceholderVi`, `searchPlaceholderEn`, `searchButtonVi`, `searchButtonEn`, `createdAt`, `updatedAt`) VALUES (1,'NỀN TẢNG Y TẾ','MEDICAL FOUNDATION','CHĂM SÓC SỨC KHOẺ TOÀN DIỆN','COMPREHENSIVE HEALTH CARE','Tìm chuyên khoa khám bệnh','Find a medical specialist','Tìm kiếm','Search','2026-10-02 14:21:10','2026-10-02 14:38:16');

INSERT IGNORE INTO `serviceitems` (`id`, `nameVi`, `nameEn`, `iconClass`, `link`, `sortOrder`, `isActive`, `createdAt`, `updatedAt`) VALUES (1,'Khám chuyên khoa','Specialized examination','fas fa-hospital','/all-specialty',1,1,'2026-10-02 14:21:10','2026-10-02 14:21:10');
INSERT IGNORE INTO `serviceitems` (`id`, `nameVi`, `nameEn`, `iconClass`, `link`, `sortOrder`, `isActive`, `createdAt`, `updatedAt`) VALUES (2,'Khám từ xa','Remote examination','fas fa-mobile-alt','/all-doctor',2,1,'2026-10-02 14:21:10','2026-10-02 14:21:10');
INSERT IGNORE INTO `serviceitems` (`id`, `nameVi`, `nameEn`, `iconClass`, `link`, `sortOrder`, `isActive`, `createdAt`, `updatedAt`) VALUES (3,'Khám tổng quát','General examination','fas fa-hospital-alt','/all-clinic',3,1,'2026-10-02 14:21:10','2026-10-02 14:21:10');
INSERT IGNORE INTO `serviceitems` (`id`, `nameVi`, `nameEn`, `iconClass`, `link`, `sortOrder`, `isActive`, `createdAt`, `updatedAt`) VALUES (4,'Xét nghiệm y học','Medical tests','fas fa-vial','/all-specialty',4,1,'2026-10-02 14:21:10','2026-10-02 14:21:10');
INSERT IGNORE INTO `serviceitems` (`id`, `nameVi`, `nameEn`, `iconClass`, `link`, `sortOrder`, `isActive`, `createdAt`, `updatedAt`) VALUES (5,'Sức khỏe tinh thần','Mental health','fas fa-universal-access','/all-specialty',5,1,'2026-10-02 14:21:10','2026-10-02 14:21:10');
INSERT IGNORE INTO `serviceitems` (`id`, `nameVi`, `nameEn`, `iconClass`, `link`, `sortOrder`, `isActive`, `createdAt`, `updatedAt`) VALUES (6,'Khám nha khoa','Dental examination','fas fa-user-md','/all-doctor',6,1,'2026-10-02 14:21:10','2026-10-02 14:21:10');

-- ------------------------------------------------------------
-- 5. Kiem tra nhanh sau khi chay
-- ------------------------------------------------------------
SELECT
  (SELECT COUNT(*) FROM information_schema.tables
   WHERE table_schema = DATABASE() AND table_name = 'homepagesettings') AS has_homepagesettings,
  (SELECT COUNT(*) FROM information_schema.tables
   WHERE table_schema = DATABASE() AND table_name = 'serviceitems') AS has_serviceitems,
  (SELECT COUNT(*) FROM information_schema.columns
   WHERE table_schema = DATABASE() AND table_name = 'bookings' AND column_name = 'confirmChannel') AS has_confirmChannel,
  (SELECT COUNT(*) FROM information_schema.columns
   WHERE table_schema = DATABASE() AND table_name = 'bookings' AND column_name = 'contactPhone') AS has_contactPhone;
