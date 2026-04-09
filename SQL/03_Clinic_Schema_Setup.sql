-- ============================================================
-- 03_Clinic_Schema_Setup.sql
-- Clinic Management System - Table Creation & Sample Data
-- ============================================================

DROP TABLE IF EXISTS expenses;
DROP TABLE IF EXISTS clinic_sales;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS clinics;

-- ============================================================
-- TABLE: clinics
-- ============================================================
CREATE TABLE clinics (
    cid         VARCHAR(50) PRIMARY KEY,
    clinic_name VARCHAR(100),
    city        VARCHAR(100),
    state       VARCHAR(100),
    country     VARCHAR(100)
);

-- ============================================================
-- TABLE: customer
-- ============================================================
CREATE TABLE customer (
    uid     VARCHAR(50) PRIMARY KEY,
    name    VARCHAR(100),
    mobile  VARCHAR(20)
);

-- ============================================================
-- TABLE: clinic_sales
-- ============================================================
CREATE TABLE clinic_sales (
    oid           VARCHAR(50) PRIMARY KEY,
    uid           VARCHAR(50),
    cid           VARCHAR(50),
    amount        DECIMAL(10, 2),
    datetime      DATETIME,
    sales_channel VARCHAR(100),
    FOREIGN KEY (uid) REFERENCES customer(uid),
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

-- ============================================================
-- TABLE: expenses
-- ============================================================
CREATE TABLE expenses (
    eid         VARCHAR(50) PRIMARY KEY,
    cid         VARCHAR(50),
    description VARCHAR(200),
    amount      DECIMAL(10, 2),
    datetime    DATETIME,
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

-- ============================================================
-- SAMPLE DATA
-- ============================================================

INSERT INTO clinics VALUES
('cnc-0100001', 'HealthFirst Clinic',  'Mumbai',    'Maharashtra', 'India'),
('cnc-0100002', 'CureWell Center',     'Pune',      'Maharashtra', 'India'),
('cnc-0100003', 'MedPlus Clinic',      'Bangalore', 'Karnataka',   'India'),
('cnc-0100004', 'Apollo Mini',         'Mysore',    'Karnataka',   'India'),
('cnc-0100005', 'CityMed Clinic',      'Hyderabad', 'Telangana',   'India');

INSERT INTO customer VALUES
('cust-001', 'Jon Doe',    '9700000001'),
('cust-002', 'Mary Jane',  '9700000002'),
('cust-003', 'Sam Patel',  '9700000003'),
('cust-004', 'Priya Rao',  '9700000004'),
('cust-005', 'Arjun Singh','9700000005');

-- clinic_sales: varied months, channels, amounts
INSERT INTO clinic_sales VALUES
('ord-001', 'cust-001', 'cnc-0100001', 24999, '2021-01-15 10:00:00', 'online'),
('ord-002', 'cust-002', 'cnc-0100001', 15000, '2021-01-20 11:00:00', 'walkin'),
('ord-003', 'cust-003', 'cnc-0100002', 30000, '2021-02-10 09:00:00', 'online'),
('ord-004', 'cust-001', 'cnc-0100002', 12000, '2021-02-18 14:00:00', 'referral'),
('ord-005', 'cust-004', 'cnc-0100003', 45000, '2021-03-05 10:00:00', 'online'),
('ord-006', 'cust-005', 'cnc-0100001', 20000, '2021-03-15 12:00:00', 'walkin'),
('ord-007', 'cust-002', 'cnc-0100004', 18000, '2021-04-10 09:00:00', 'referral'),
('ord-008', 'cust-003', 'cnc-0100005', 22000, '2021-05-05 10:00:00', 'online'),
('ord-009', 'cust-004', 'cnc-0100001', 35000, '2021-06-12 11:00:00', 'walkin'),
('ord-010', 'cust-001', 'cnc-0100003', 28000, '2021-07-20 09:00:00', 'online'),
('ord-011', 'cust-005', 'cnc-0100002', 19000, '2021-08-10 14:00:00', 'referral'),
('ord-012', 'cust-003', 'cnc-0100004', 50000, '2021-09-25 10:00:00', 'online'),
('ord-013', 'cust-002', 'cnc-0100005', 16000, '2021-10-05 12:00:00', 'walkin'),
('ord-014', 'cust-004', 'cnc-0100001', 40000, '2021-11-15 09:00:00', 'online'),
('ord-015', 'cust-001', 'cnc-0100002', 25000, '2021-12-20 11:00:00', 'referral'),
('ord-016', 'cust-005', 'cnc-0100003', 33000, '2021-12-28 14:00:00', 'online');

-- expenses: costs per clinic per month
INSERT INTO expenses VALUES
('exp-001', 'cnc-0100001', 'First-aid supplies',   5570,  '2021-01-15 07:36:48'),
('exp-002', 'cnc-0100001', 'Staff salaries',       80000, '2021-02-01 09:00:00'),
('exp-003', 'cnc-0100002', 'Equipment maintenance',12000, '2021-02-10 08:00:00'),
('exp-004', 'cnc-0100001', 'Medicines restock',    15000, '2021-03-01 10:00:00'),
('exp-005', 'cnc-0100003', 'Rent',                 25000, '2021-03-05 09:00:00'),
('exp-006', 'cnc-0100002', 'Utilities',             8000, '2021-04-01 10:00:00'),
('exp-007', 'cnc-0100004', 'Staff salaries',       50000, '2021-04-10 09:00:00'),
('exp-008', 'cnc-0100005', 'Equipment maintenance', 9000, '2021-05-05 08:00:00'),
('exp-009', 'cnc-0100001', 'Rent',                 30000, '2021-06-01 10:00:00'),
('exp-010', 'cnc-0100003', 'Medicines restock',    12000, '2021-07-20 09:00:00'),
('exp-011', 'cnc-0100002', 'Staff salaries',       60000, '2021-08-10 09:00:00'),
('exp-012', 'cnc-0100004', 'Utilities',             7000, '2021-09-25 08:00:00'),
('exp-013', 'cnc-0100005', 'Rent',                 18000, '2021-10-05 10:00:00'),
('exp-014', 'cnc-0100001', 'Equipment maintenance',20000, '2021-11-15 09:00:00'),
('exp-015', 'cnc-0100002', 'Medicines restock',    11000, '2021-12-20 09:00:00'),
('exp-016', 'cnc-0100003', 'Staff salaries',       70000, '2021-12-28 09:00:00');
