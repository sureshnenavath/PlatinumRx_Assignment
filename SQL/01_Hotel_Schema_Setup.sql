-- ============================================================
-- 01_Hotel_Schema_Setup.sql
-- Hotel Management System - Table Creation & Sample Data
-- ============================================================

-- Drop tables if they exist (for clean re-runs)
DROP TABLE IF EXISTS booking_commercials;
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS items;
DROP TABLE IF EXISTS users;

-- ============================================================
-- TABLE: users
-- ============================================================
CREATE TABLE users (
    user_id         VARCHAR(50) PRIMARY KEY,
    name            VARCHAR(100),
    phone_number    VARCHAR(20),
    mail_id         VARCHAR(100),
    billing_address TEXT
);

-- ============================================================
-- TABLE: items
-- ============================================================
CREATE TABLE items (
    item_id     VARCHAR(50) PRIMARY KEY,
    item_name   VARCHAR(100),
    item_rate   DECIMAL(10, 2)
);

-- ============================================================
-- TABLE: bookings
-- ============================================================
CREATE TABLE bookings (
    booking_id      VARCHAR(50) PRIMARY KEY,
    booking_date    DATETIME,
    room_no         VARCHAR(50),
    user_id         VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- ============================================================
-- TABLE: booking_commercials
-- ============================================================
CREATE TABLE booking_commercials (
    id              VARCHAR(50) PRIMARY KEY,
    booking_id      VARCHAR(50),
    bill_id         VARCHAR(50),
    bill_date       DATETIME,
    item_id         VARCHAR(50),
    item_quantity   DECIMAL(10, 2),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);

-- ============================================================
-- SAMPLE DATA
-- ============================================================

INSERT INTO users (user_id, name, phone_number, mail_id, billing_address) VALUES
('21wrcxuy-67erfn', 'John Doe',   '9700000001', 'john.doe@example.com',   '12, Street A, City X'),
('usr-b2c3d4-efgh', 'Jane Smith', '9700000002', 'jane.smith@example.com', '34, Street B, City Y'),
('usr-c3d4e5-ijkl', 'Bob Roy',    '9700000003', 'bob.roy@example.com',    '56, Street C, City Z'),
('usr-d4e5f6-mnop', 'Alice Fox',  '9700000004', 'alice.fox@example.com',  '78, Street D, City W');

INSERT INTO items (item_id, item_name, item_rate) VALUES
('itm-a9e8-q8fu',   'Tawa Paratha',  18.00),
('itm-a07vh-aer8',  'Mix Veg',       89.00),
('itm-w978-23u4',   'Butter Naan',   25.00),
('itm-x111-aaaa',   'Paneer Tikka', 150.00),
('itm-x222-bbbb',   'Dal Fry',       75.00),
('itm-x333-cccc',   'Chicken Curry',180.00),
('itm-x444-dddd',   'Ice Cream',     60.00),
('itm-x555-eeee',   'Biryani',      200.00);

INSERT INTO bookings (booking_id, booking_date, room_no, user_id) VALUES
('bk-09f3e-95hj',   '2021-09-23 07:36:48', 'rm-bhf9-aerjn', '21wrcxuy-67erfn'),
('bk-q034-q4o',     '2021-09-25 10:00:00', 'rm-abc1-room1', 'usr-b2c3d4-efgh'),
('bk-nov01-aabb',   '2021-11-02 09:00:00', 'rm-bhf9-aerjn', '21wrcxuy-67erfn'),
('bk-nov02-ccdd',   '2021-11-10 11:00:00', 'rm-abc1-room1', 'usr-b2c3d4-efgh'),
('bk-nov03-eeff',   '2021-11-20 08:00:00', 'rm-xyz2-room2', 'usr-c3d4e5-ijkl'),
('bk-oct01-gghh',   '2021-10-05 14:00:00', 'rm-pqr3-room3', 'usr-d4e5f6-mnop'),
('bk-oct02-iijj',   '2021-10-15 12:00:00', 'rm-bhf9-aerjn', 'usr-c3d4e5-ijkl'),
('bk-jan01-kkll',   '2021-01-10 10:00:00', 'rm-abc1-room1', 'usr-d4e5f6-mnop'),
('bk-feb01-mmnn',   '2021-02-14 09:00:00', 'rm-xyz2-room2', '21wrcxuy-67erfn'),
('bk-mar01-oopq',   '2021-03-05 11:00:00', 'rm-pqr3-room3', 'usr-b2c3d4-efgh');

INSERT INTO booking_commercials (id, booking_id, bill_id, bill_date, item_id, item_quantity) VALUES
-- September bookings
('q34r-3q4o8-q34u', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a9e8-q8fu',  3.0),
('q3o4-ahf32-o2u4', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a07vh-aer8', 1.0),
('134lr-oyfo8-3qk4','bk-q034-q4o',   'bl-34qhd-r7h8', '2021-09-25 12:05:37', 'itm-w978-23u4',  0.5),
-- November bookings
('nov01-item01',    'bk-nov01-aabb',  'bl-nov01-1111', '2021-11-02 13:00:00', 'itm-x333-cccc',  2.0),
('nov01-item02',    'bk-nov01-aabb',  'bl-nov01-1111', '2021-11-02 13:00:00', 'itm-x222-bbbb',  1.0),
('nov02-item01',    'bk-nov02-ccdd',  'bl-nov02-2222', '2021-11-10 14:00:00', 'itm-x111-aaaa',  3.0),
('nov02-item02',    'bk-nov02-ccdd',  'bl-nov02-2222', '2021-11-10 14:00:00', 'itm-x555-eeee',  2.0),
('nov03-item01',    'bk-nov03-eeff',  'bl-nov03-3333', '2021-11-20 15:00:00', 'itm-a9e8-q8fu',  5.0),
('nov03-item02',    'bk-nov03-eeff',  'bl-nov03-3333', '2021-11-20 15:00:00', 'itm-x444-dddd',  2.0),
-- October bookings
('oct01-item01',    'bk-oct01-gghh',  'bl-oct01-4444', '2021-10-05 14:00:00', 'itm-x333-cccc',  4.0),
('oct01-item02',    'bk-oct01-gghh',  'bl-oct01-4444', '2021-10-05 14:00:00', 'itm-x555-eeee',  3.0),
('oct02-item01',    'bk-oct02-iijj',  'bl-oct02-5555', '2021-10-15 12:00:00', 'itm-x111-aaaa',  2.0),
('oct02-item02',    'bk-oct02-iijj',  'bl-oct02-5555', '2021-10-15 12:00:00', 'itm-w978-23u4',  1.0),
-- January bookings
('jan01-item01',    'bk-jan01-kkll',  'bl-jan01-6666', '2021-01-10 12:00:00', 'itm-x555-eeee',  2.0),
('jan01-item02',    'bk-jan01-kkll',  'bl-jan01-6666', '2021-01-10 12:00:00', 'itm-a07vh-aer8', 3.0),
-- February bookings
('feb01-item01',    'bk-feb01-mmnn',  'bl-feb01-7777', '2021-02-14 12:00:00', 'itm-a9e8-q8fu',  4.0),
('feb01-item02',    'bk-feb01-mmnn',  'bl-feb01-7777', '2021-02-14 12:00:00', 'itm-x111-aaaa',  1.0),
-- March bookings
('mar01-item01',    'bk-mar01-oopq',  'bl-mar01-8888', '2021-03-05 12:00:00', 'itm-x333-cccc',  3.0),
('mar01-item02',    'bk-mar01-oopq',  'bl-mar01-8888', '2021-03-05 12:00:00', 'itm-x222-bbbb',  2.0);
