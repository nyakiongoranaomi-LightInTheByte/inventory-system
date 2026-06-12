-- ============================================
-- Computer Inventory Management System
-- Database: inventory_db
-- ============================================

CREATE DATABASE IF NOT EXISTS inventory_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE inventory_db;

-- Users table (for login)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('admin', 'staff') DEFAULT 'staff',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Departments
CREATE TABLE IF NOT EXISTS departments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Suppliers
CREATE TABLE IF NOT EXISTS suppliers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    contact_person VARCHAR(100),
    phone VARCHAR(30),
    email VARCHAR(100),
    address TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Computers / Assets
CREATE TABLE IF NOT EXISTS computers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    asset_tag VARCHAR(50) NOT NULL UNIQUE,
    serial_number VARCHAR(100) UNIQUE,
    computer_name VARCHAR(100),
    brand VARCHAR(50),
    model VARCHAR(100),
    type ENUM('Desktop', 'Laptop', 'Server', 'Workstation', 'Tablet') DEFAULT 'Desktop',
    processor VARCHAR(100),
    ram_gb INT,
    storage_gb INT,
    storage_type ENUM('HDD', 'SSD', 'NVMe', 'eMMC') DEFAULT 'SSD',
    os VARCHAR(100),
    os_version VARCHAR(50),
    ip_address VARCHAR(45),
    mac_address VARCHAR(20),
    purchase_date DATE,
    purchase_price DECIMAL(10,2),
    warranty_expiry DATE,
    department_id INT,
    assigned_to VARCHAR(100),
    supplier_id INT,
    status ENUM('Active', 'In Storage', 'Under Repair', 'Retired', 'Stolen') DEFAULT 'Active',
    condition_status ENUM('Excellent', 'Good', 'Fair', 'Poor') DEFAULT 'Good',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(id) ON DELETE SET NULL
);

-- Maintenance / Repair logs
CREATE TABLE IF NOT EXISTS maintenance_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    computer_id INT NOT NULL,
    maintenance_type ENUM('Repair', 'Upgrade', 'Routine Check', 'Software Install', 'Other') DEFAULT 'Routine Check',
    description TEXT,
    performed_by VARCHAR(100),
    cost DECIMAL(10,2) DEFAULT 0,
    maintenance_date DATE NOT NULL,
    next_maintenance_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (computer_id) REFERENCES computers(id) ON DELETE CASCADE
);

-- Assignment history
CREATE TABLE IF NOT EXISTS assignment_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    computer_id INT NOT NULL,
    assigned_to VARCHAR(100),
    department_id INT,
    assigned_date DATE,
    returned_date DATE,
    notes TEXT,
    FOREIGN KEY (computer_id) REFERENCES computers(id) ON DELETE CASCADE,
    FOREIGN KEY (department_id) REFERENCES departments(id) ON DELETE SET NULL
);

-- ============================================
-- SEED DATA
-- ============================================

-- Default admin user (password: admin123)
INSERT INTO users (username, password, full_name, role) VALUES
('admin', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'System Administrator', 'admin'),
('staff', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Staff User', 'staff');

-- Departments
INSERT INTO departments (name) VALUES
('IT Department'),
('Finance'),
('Human Resources'),
('Sales & Marketing'),
('Operations'),
('Executive'),
('Customer Support');

-- Suppliers
INSERT INTO suppliers (name, contact_person, phone, email) VALUES
('Dell Technologies', 'John Mwangi', '+254 700 123456', 'sales@dell.co.ke'),
('HP Kenya', 'Anne Wanjiku', '+254 722 234567', 'kenya@hp.com'),
('Lenovo East Africa', 'Peter Odhiambo', '+254 733 345678', 'ea@lenovo.com'),
('Computer Palace Nairobi', 'Grace Njeri', '+254 711 456789', 'info@computerpalace.co.ke');

-- Sample computers
INSERT INTO computers (asset_tag, serial_number, computer_name, brand, model, type, processor, ram_gb, storage_gb, storage_type, os, os_version, ip_address, purchase_date, purchase_price, warranty_expiry, department_id, assigned_to, supplier_id, status, condition_status) VALUES
('AST-001', 'SN-DELL-001', 'IT-PC-01', 'Dell', 'OptiPlex 7090', 'Desktop', 'Intel Core i7-11700', 16, 512, 'SSD', 'Windows', '11 Pro', '192.168.1.10', '2022-01-15', 85000, '2025-01-15', 1, 'James Kariuki', 1, 'Active', 'Excellent'),
('AST-002', 'SN-HP-001', 'FIN-LT-01', 'HP', 'EliteBook 840 G8', 'Laptop', 'Intel Core i5-1135G7', 8, 256, 'SSD', 'Windows', '11 Pro', '192.168.1.20', '2022-03-10', 95000, '2025-03-10', 2, 'Mary Akinyi', 2, 'Active', 'Good'),
('AST-003', 'SN-LEN-001', 'HR-LT-01', 'Lenovo', 'ThinkPad E15', 'Laptop', 'Intel Core i5-1135G7', 16, 512, 'NVMe', 'Windows', '11 Pro', '192.168.1.30', '2021-08-20', 88000, '2024-08-20', 3, 'Sarah Otieno', 3, 'Active', 'Good'),
('AST-004', 'SN-DELL-002', 'SALES-PC-01', 'Dell', 'Inspiron 15', 'Laptop', 'Intel Core i7-1165G7', 16, 512, 'SSD', 'Windows', '10 Pro', '192.168.1.40', '2021-05-05', 75000, '2024-05-05', 4, 'Brian Njoroge', 1, 'Active', 'Fair'),
('AST-005', 'SN-HP-002', 'IT-SRV-01', 'HP', 'ProLiant DL380', 'Server', 'Intel Xeon Silver 4210', 64, 4000, 'SSD', 'Windows Server', '2022', '192.168.1.5', '2020-11-01', 450000, '2023-11-01', 1, 'IT Team', 2, 'Active', 'Excellent'),
('AST-006', 'SN-LEN-002', 'EXEC-LT-01', 'Lenovo', 'ThinkPad X1 Carbon', 'Laptop', 'Intel Core i7-1185G7', 16, 1000, 'NVMe', 'Windows', '11 Pro', '192.168.1.50', '2023-01-10', 180000, '2026-01-10', 6, 'CEO Office', 3, 'Active', 'Excellent'),
('AST-007', 'SN-DELL-003', 'OPS-PC-01', 'Dell', 'OptiPlex 5090', 'Desktop', 'Intel Core i5-10500', 8, 256, 'SSD', 'Windows', '10 Pro', NULL, '2020-07-15', 62000, '2023-07-15', 5, 'Tom Mutua', 1, 'Under Repair', 'Poor'),
('AST-008', 'SN-HP-003', 'SUPPORT-LT-01', 'HP', 'ProBook 450 G8', 'Laptop', 'Intel Core i5-1135G7', 8, 512, 'SSD', 'Windows', '11 Home', '192.168.1.60', '2022-06-20', 72000, '2025-06-20', 7, 'Lucy Wambui', 2, 'Active', 'Good');

-- Sample maintenance logs
INSERT INTO maintenance_logs (computer_id, maintenance_type, description, performed_by, cost, maintenance_date) VALUES
(7, 'Repair', 'Replaced faulty HDD with SSD, system was not booting', 'James Kariuki', 5500, '2024-03-15'),
(1, 'Routine Check', 'Annual maintenance check, cleaned internals, updated drivers', 'James Kariuki', 0, '2024-01-10'),
(5, 'Upgrade', 'Added 32GB RAM to improve server performance', 'IT Vendor', 25000, '2023-12-05');
