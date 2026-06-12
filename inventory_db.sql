-- IT Inventory Management System — Database Schema
-- Updated to support ETR Machines and expanded equipment types
-- Default credentials: admin / password

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";
SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS `inventory_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `inventory_db`;

CREATE TABLE `assignment_history` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `computer_id` int(11) NOT NULL,
  `assigned_to` varchar(100) DEFAULT NULL,
  `department_id` int(11) DEFAULT NULL,
  `assigned_date` date DEFAULT NULL,
  `returned_date` date DEFAULT NULL,
  `notes` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `computer_id` (`computer_id`),
  KEY `department_id` (`department_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `computers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `asset_tag` varchar(50) NOT NULL,
  `serial_number` varchar(100) DEFAULT NULL,
  `computer_name` varchar(100) DEFAULT NULL,
  `brand` varchar(50) DEFAULT NULL,
  `model` varchar(100) DEFAULT NULL,
  `type` enum('Desktop','Laptop','Server','Workstation','Tablet','ETR Machine','Printer','Network Device','UPS','Phone','Scanner','Other') DEFAULT 'Desktop',
  `processor` varchar(200) DEFAULT NULL,
  `ram_gb` int(11) DEFAULT NULL,
  `storage_gb` int(11) DEFAULT NULL,
  `storage_type` enum('HDD','SSD','NVMe','eMMC') DEFAULT 'SSD',
  `os` varchar(100) DEFAULT NULL,
  `os_version` varchar(50) DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `mac_address` varchar(20) DEFAULT NULL,
  `purchase_date` date DEFAULT NULL,
  `purchase_price` decimal(10,2) DEFAULT NULL,
  `warranty_expiry` date DEFAULT NULL,
  `department_id` int(11) DEFAULT NULL,
  `assigned_to` varchar(100) DEFAULT NULL,
  `supplier_id` int(11) DEFAULT NULL,
  `status` enum('Active','In Storage','Under Repair','Retired','Stolen') DEFAULT 'Active',
  `condition_status` enum('Excellent','Good','Fair','Poor') DEFAULT 'Good',
  `notes` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `asset_tag` (`asset_tag`),
  UNIQUE KEY `serial_number` (`serial_number`),
  KEY `department_id` (`department_id`),
  KEY `supplier_id` (`supplier_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `computers` VALUES
(1,'AST-001','SN-DELL-001','IT-PC-01','Dell','OptiPlex 7090','Desktop','Intel Core i7-11700',16,512,'SSD','Windows','11 Pro','192.168.1.10',NULL,'2022-01-15',85000.00,'2025-01-15',1,'James Kariuki',1,'Active','Excellent',NULL,NOW(),NOW()),
(2,'AST-002','SN-HP-001','FIN-LT-01','HP','EliteBook 840 G8','Laptop','Intel Core i5-1135G7',8,256,'SSD','Windows','11 Pro','192.168.1.20',NULL,'2022-03-10',95000.00,'2025-03-10',2,'Mary Akinyi',2,'Active','Good',NULL,NOW(),NOW()),
(3,'AST-003','SN-LEN-001','HR-LT-01','Lenovo','ThinkPad E15','Laptop','Intel Core i5-1135G7',16,512,'NVMe','Windows','11 Pro','192.168.1.30',NULL,'2021-08-20',88000.00,'2024-08-20',3,'Sarah Otieno',3,'Active','Good',NULL,NOW(),NOW()),
(4,'AST-004','SN-DELL-002','SALES-PC-01','Dell','Inspiron 15','Laptop','Intel Core i7-1165G7',16,512,'SSD','Windows','10 Pro','192.168.1.40',NULL,'2021-05-05',75000.00,'2024-05-05',4,'Brian Njoroge',1,'Active','Fair',NULL,NOW(),NOW()),
(5,'AST-005','SN-HP-002','IT-SRV-01','HP','ProLiant DL380','Server','Intel Xeon Silver 4210',64,4000,'SSD','Windows Server','2022','192.168.1.5',NULL,'2020-11-01',450000.00,'2023-11-01',1,'IT Team',2,'Active','Excellent',NULL,NOW(),NOW()),
(6,'AST-006','SN-LEN-002','EXEC-LT-01','Lenovo','ThinkPad X1 Carbon','Laptop','Intel Core i7-1185G7',16,1000,'NVMe','Windows','11 Pro','192.168.1.50',NULL,'2023-01-10',180000.00,'2026-01-10',6,'CEO Office',3,'Active','Excellent',NULL,NOW(),NOW()),
(7,'AST-007','SN-DELL-003','OPS-PC-01','Dell','OptiPlex 5090','Desktop','Intel Core i5-10500',8,256,'SSD','Windows','10 Pro',NULL,NULL,'2020-07-15',62000.00,'2023-07-15',5,'Tom Mutua',1,'Under Repair','Poor',NULL,NOW(),NOW()),
(8,'AST-008','SN-HP-003','SUPPORT-LT-01','HP','ProBook 450 G8','Laptop','Intel Core i5-1135G7',8,512,'SSD','Windows','11 Home','192.168.1.60',NULL,'2022-06-20',72000.00,'2025-06-20',7,'Lucy Wambui',2,'Active','Good',NULL,NOW(),NOW()),
(9,'ETR-001','ETR-KRA-001','ETR-MAIN-01','EPSON','TM-T20III','ETR Machine',NULL,NULL,NULL,'SSD','USB',NULL,NULL,NULL,'2023-03-15',18500.00,'2026-03-15',2,'Finance Team',4,'Active','Good','KRA PIN: A123456789Z\nRegistered: 2023-03-20\nLast Inspection: 2024-03-15',NOW(),NOW()),
(10,'ETR-002','ETR-KRA-002','ETR-BRANCH-01','STAR','TSP143III','ETR Machine',NULL,NULL,NULL,'SSD','USB',NULL,NULL,NULL,'2023-06-10',16000.00,'2026-06-10',4,'Branch Cashier',4,'Active','Good','KRA PIN: A987654321Z\nRegistered: 2023-06-15',NOW(),NOW());

CREATE TABLE `departments` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `departments` VALUES
(1,'IT Department',NOW()),(2,'Finance',NOW()),(3,'Human Resources',NOW()),
(4,'Sales & Marketing',NOW()),(5,'Operations',NOW()),(6,'Executive',NOW()),(7,'Customer Support',NOW());

CREATE TABLE `maintenance_logs` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `computer_id` int(11) NOT NULL,
  `maintenance_type` enum('Repair','Upgrade','Routine Check','Software Install','Other') DEFAULT 'Routine Check',
  `description` text DEFAULT NULL,
  `performed_by` varchar(100) DEFAULT NULL,
  `cost` decimal(10,2) DEFAULT 0.00,
  `maintenance_date` date NOT NULL,
  `next_maintenance_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `computer_id` (`computer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `maintenance_logs` VALUES
(1,7,'Repair','Replaced faulty HDD with SSD, system was not booting','James Kariuki',5500.00,'2024-03-15',NULL,NOW()),
(2,1,'Routine Check','Annual maintenance check, cleaned internals, updated drivers','James Kariuki',0.00,'2024-01-10',NULL,NOW()),
(3,5,'Upgrade','Added 32GB RAM to improve server performance','IT Vendor',25000.00,'2023-12-05',NULL,NOW()),
(4,9,'Routine Check','ETR printer head cleaned, paper feed tested, KRA connection verified','James Kariuki',0.00,'2024-06-01','2025-06-01',NOW());

CREATE TABLE `suppliers` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `contact_person` varchar(100) DEFAULT NULL,
  `phone` varchar(30) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `suppliers` VALUES
(1,'Dell Technologies Kenya','John Mwangi','+254 700 123456','sales@dell.co.ke',NULL,NOW()),
(2,'HP Kenya','Anne Wanjiku','+254 722 234567','kenya@hp.com',NULL,NOW()),
(3,'Lenovo East Africa','Peter Odhiambo','+254 733 345678','ea@lenovo.com',NULL,NOW()),
(4,'Computer Palace Nairobi','Grace Njeri','+254 711 456789','info@computerpalace.co.ke','Tom Mboya Street, Nairobi',NOW());

CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL,
  `password` varchar(255) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `role` enum('admin','staff') DEFAULT 'staff',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Password for both accounts is: password
INSERT INTO `users` VALUES
(1,'admin','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','System Administrator','admin',NOW()),
(2,'staff','$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi','Staff User','staff',NOW());

ALTER TABLE `assignment_history`
  ADD CONSTRAINT `assignment_history_ibfk_1` FOREIGN KEY (`computer_id`) REFERENCES `computers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `assignment_history_ibfk_2` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE SET NULL;

ALTER TABLE `computers`
  ADD CONSTRAINT `computers_ibfk_1` FOREIGN KEY (`department_id`) REFERENCES `departments` (`id`) ON DELETE SET NULL,
  ADD CONSTRAINT `computers_ibfk_2` FOREIGN KEY (`supplier_id`) REFERENCES `suppliers` (`id`) ON DELETE SET NULL;

ALTER TABLE `maintenance_logs`
  ADD CONSTRAINT `maintenance_logs_ibfk_1` FOREIGN KEY (`computer_id`) REFERENCES `computers` (`id`) ON DELETE CASCADE;

COMMIT;
