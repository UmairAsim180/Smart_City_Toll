-- =====================================================================
-- seed.sql : sample data for toll_system
-- Run AFTER schema.sql (it only works on a fresh, empty database).
-- Order matters: parent tables first, child tables after.
-- Auto-increment IDs start at 1, so the ids used in the child tables
-- below (owner_id = 1, lane_id = 4 ...) match the order of the inserts.
-- =====================================================================

USE toll_system;

-- ---------------------------------------------------------------------
-- 1. Vehicle_Owner (ids 1-6)
-- ---------------------------------------------------------------------
INSERT INTO Vehicle_Owner (cnic, full_name, phone, email, address) VALUES
('35202-1111111-1', 'Ahmed Raza',    '0300-1111111', 'ahmed.raza@gmail.com',    'House 12, Gulberg III, Lahore'),
('35202-2222222-2', 'Sara Khan',     '0301-2222222', 'sara.khan@gmail.com',     'F-8 Markaz, Islamabad'),
('35201-3333333-3', 'Bilal Hussain', '0302-3333333', 'bilal.hussain@gmail.com', 'Model Town, Lahore'),
('35202-4444444-4', 'Ayesha Malik',  '0303-4444444', 'ayesha.malik@gmail.com',  'Satellite Town, Rawalpindi'),
('35200-5555555-5', 'Hamza Tariq',   '0304-5555555', 'hamza.tariq@gmail.com',   'Johar Town, Lahore'),
('35201-6666666-6', 'Fatima Noor',   '0305-6666666', 'fatima.noor@gmail.com',   'DHA Phase 5, Lahore');

-- ---------------------------------------------------------------------
-- 2. Vehicle (8 vehicles; Ahmed and Hamza own two each)
-- ---------------------------------------------------------------------
INSERT INTO Vehicle (plate_no, owner_id, make, model, color, registration_city) VALUES
('LEA-1234', 1, 'Toyota',  'Corolla',  'White',  'Lahore'),
('LEB-5678', 1, 'Honda',   'Civic',    'Black',  'Lahore'),
('ICT-9012', 2, 'Suzuki',  'Alto',     'Silver', 'Islamabad'),
('LEC-3456', 3, 'Toyota',  'Hilux',    'Grey',   'Lahore'),
('RIA-7890', 4, 'Honda',   'City',     'Red',    'Rawalpindi'),
('LED-1122', 5, 'Suzuki',  'Cultus',   'Blue',   'Lahore'),
('FSD-3344', 5, 'Kia',     'Sportage', 'White',  'Faisalabad'),
('LEE-5566', 6, 'Hyundai', 'Tucson',   'Black',  'Lahore');

-- ---------------------------------------------------------------------
-- 3. RFID_Tag (6 tags; LEB-5678 and FSD-3344 have no tag on purpose)
--    TAG-0004 has a very low balance -> its toll will fail
--    TAG-0005 is Blocked
-- ---------------------------------------------------------------------
INSERT INTO RFID_Tag (tag_id, plate_no, balance, issue_date, status) VALUES
('TAG-0001', 'LEA-1234', 2500.00, '2025-01-10', 'Active'),
('TAG-0002', 'ICT-9012',  150.00, '2025-03-15', 'Active'),
('TAG-0003', 'LEC-3456', 5000.00, '2025-06-01', 'Active'),
('TAG-0004', 'RIA-7890',   20.00, '2025-08-20', 'Active'),
('TAG-0005', 'LED-1122', 1200.00, '2025-09-05', 'Blocked'),
('TAG-0006', 'LEE-5566',  800.00, '2026-02-14', 'Active');

-- ---------------------------------------------------------------------
-- 4. Toll_Plaza (ids 1-3)
-- ---------------------------------------------------------------------
INSERT INTO Toll_Plaza (name, highway_name, city) VALUES
('Ravi Toll Plaza',        'M-2 Motorway',     'Lahore'),
('Kala Shah Kaku Plaza',   'M-2 Motorway',     'Sheikhupura'),
('Thokar Niaz Baig Plaza', 'Lahore Ring Road', 'Lahore');

-- ---------------------------------------------------------------------
-- 5. Toll_Lane (ids 1-7)
--    Plaza 1 -> lanes 1,2,3 | Plaza 2 -> lanes 4,5 | Plaza 3 -> lanes 6,7
-- ---------------------------------------------------------------------
INSERT INTO Toll_Lane (plaza_id, lane_number, lane_type) VALUES
(1, 1, 'M-Tag'),
(1, 2, 'M-Tag'),
(1, 3, 'Cash'),
(2, 1, 'M-Tag'),
(2, 2, 'Hybrid'),
(3, 1, 'M-Tag'),
(3, 2, 'Cash');

-- ---------------------------------------------------------------------
-- 6. Toll_Transaction (ids 1-8)
--    Failed transactions deduct 0 (nothing could be taken)
-- ---------------------------------------------------------------------
INSERT INTO Toll_Transaction (tag_id, lane_id, amount_deducted, `timestamp`, status) VALUES
('TAG-0001', 1, 150.00, '2026-12-01 08:15:00', 'Success'),
('TAG-0003', 2, 150.00, '2026-12-01 09:40:00', 'Success'),
('TAG-0002', 4, 200.00, '2026-12-02 11:05:00', 'Success'),
('TAG-0004', 1,   0.00, '2026-12-03 07:30:00', 'Failed (Insufficient Funds)'),
('TAG-0006', 6, 100.00, '2026-12-03 18:20:00', 'Success'),
('TAG-0001', 5, 200.00, '2026-12-05 14:10:00', 'Success'),
('TAG-0002', 2,   0.00, '2026-12-06 10:00:00', 'Failed (Insufficient Funds)'),
('TAG-0003', 6, 100.00, '2026-12-07 16:45:00', 'Success');

-- ---------------------------------------------------------------------
-- 7. Device (6 devices; speed radars are roadside, so lane_id is NULL)
-- ---------------------------------------------------------------------
INSERT INTO Device (device_id, lane_id, device_type, gps_coordinates, status) VALUES
('DEV-ANPR-01', 1,    'ANPR Camera', '31.6200,74.2500', 'Online'),
('DEV-ANPR-02', 4,    'ANPR Camera', '31.7300,74.1200', 'Online'),
('DEV-ANPR-03', 6,    'ANPR Camera', '31.4000,74.2000', 'Online'),
('DEV-RAD-01',  NULL, 'Speed Radar', '31.5800,74.3000', 'Online'),
('DEV-RAD-02',  NULL, 'Speed Radar', '31.6900,74.1500', 'Online'),
('DEV-RAD-03',  NULL, 'Speed Radar', '31.5000,74.2200', 'Maintenance');

-- ---------------------------------------------------------------------
-- 8. Violation_Type (5 types)
-- ---------------------------------------------------------------------
INSERT INTO Violation_Type (violation_code, description, base_fine_amount) VALUES
('V01', 'Over-speeding',        1500.00),
('V02', 'Red light jumping',    2000.00),
('V03', 'Wrong-way driving',    3000.00),
('V04', 'Not wearing seat belt', 500.00),
('V05', 'Illegal parking',      1000.00);

-- ---------------------------------------------------------------------
-- 9. System_User (inserted BEFORE Traffic_Violation: it is referenced by verified_by) (password_hash values are dummy placeholders)
-- ---------------------------------------------------------------------
INSERT INTO System_User (username, password_hash, role) VALUES
('admin',        '$2b$10$dummyhashadmin000000000000000000000000000000000000', 'Admin'),
('operator_ravi','$2b$10$dummyhashoperator0000000000000000000000000000000', 'Toll_Operator'),
('police_ali',   '$2b$10$dummyhashpolice000000000000000000000000000000000', 'Traffic_Police'),
('police_sara',  '$2b$10$dummyhashpolice200000000000000000000000000000000', 'Traffic_Police');

-- ---------------------------------------------------------------------
-- 9. Traffic_Violation (ids 1-8)
--    speed_recorded is filled only for V01 (speeding)
--    verified_by = police user id; NULL for violations still under review (5, 6, 8)
-- ---------------------------------------------------------------------
INSERT INTO Traffic_Violation (plate_no, device_id, violation_code, `timestamp`, evidence_image_url, speed_recorded, verified_by) VALUES
('LEA-1234', 'DEV-RAD-01',  'V01', '2026-12-02 13:20:00', 'https://evidence.example/img/001.jpg', 132, 3),
('LEB-5678', 'DEV-ANPR-01', 'V02', '2026-12-03 09:10:00', 'https://evidence.example/img/002.jpg', NULL, 4),
('LEC-3456', 'DEV-RAD-02',  'V01', '2026-12-04 15:30:00', 'https://evidence.example/img/003.jpg', 145, 3),
('ICT-9012', 'DEV-ANPR-02', 'V04', '2026-12-05 12:00:00', 'https://evidence.example/img/004.jpg', NULL, 4),
('RIA-7890', 'DEV-ANPR-03', 'V05', '2026-12-06 19:45:00', 'https://evidence.example/img/005.jpg', NULL, NULL),
('LED-1122', 'DEV-RAD-01',  'V01', '2026-12-08 08:05:00', 'https://evidence.example/img/006.jpg', 125, NULL),
('FSD-3344', 'DEV-ANPR-01', 'V03', '2026-12-09 21:15:00', 'https://evidence.example/img/007.jpg', NULL, 3),
('LEE-5566', 'DEV-RAD-02',  'V01', '2026-12-10 10:50:00', 'https://evidence.example/img/008.jpg', 128, NULL);

-- ---------------------------------------------------------------------
-- 10. Fine_Challan (ids 1-7)
--     1-5: issued for violations | 6-7: penalty for failed tolls
--     Violations 5, 6, 8 have no challan yet (still under review)
-- ---------------------------------------------------------------------
INSERT INTO Fine_Challan (violation_id, transaction_id, total_amount, issue_date, due_date, status) VALUES
(1,    NULL, 1500.00, '2026-12-03', '2026-12-17', 'Paid'),
(2,    NULL, 2000.00, '2026-12-04', '2026-12-18', 'Unpaid'),
(3,    NULL, 1500.00, '2026-12-05', '2026-12-19', 'Paid'),
(4,    NULL,  500.00, '2026-12-05', '2026-12-12', 'Overdue'),
(7,    NULL, 3000.00, '2026-12-10', '2026-12-24', 'Unpaid'),
(NULL, 4,    500.00, '2026-12-04', '2026-12-18', 'Unpaid'),
(NULL, 7,    400.00, '2026-12-07', '2026-12-21', 'Paid');

-- ---------------------------------------------------------------------
-- 11. Payment (ids 1-8)
--     Rows 1-3 pay a challan (tag_id NULL)
--     Rows 4-8 are tag top-ups (challan_id NULL)
-- ---------------------------------------------------------------------
INSERT INTO Payment (owner_id, challan_id, tag_id, amount_paid, payment_method, `timestamp`) VALUES
(1, 1,    NULL,       1500.00, 'JazzCash',      '2026-12-03 10:00:00'),
(3, 3,    NULL,       1500.00, 'EasyPaisa',     '2026-12-06 11:30:00'),
(2, 7,    NULL,        400.00, 'Credit Card',   '2026-12-08 09:15:00'),
(1, NULL, 'TAG-0001', 2000.00, 'JazzCash',      '2026-11-28 12:00:00'),
(2, NULL, 'TAG-0002',  500.00, 'EasyPaisa',     '2026-11-30 17:20:00'),
(3, NULL, 'TAG-0003', 3000.00, 'Bank Transfer', '2026-11-25 14:05:00'),
(4, NULL, 'TAG-0004',  100.00, 'Credit Card',   '2026-12-02 08:40:00'),
(6, NULL, 'TAG-0006', 1000.00, 'JazzCash',      '2026-12-01 19:10:00');


-- =====================================================================
-- Quick sanity check: row count per table
-- =====================================================================
SELECT 'Vehicle_Owner' AS tbl, COUNT(*) AS total FROM Vehicle_Owner
UNION ALL SELECT 'Vehicle',           COUNT(*) FROM Vehicle
UNION ALL SELECT 'RFID_Tag',          COUNT(*) FROM RFID_Tag
UNION ALL SELECT 'Toll_Plaza',        COUNT(*) FROM Toll_Plaza
UNION ALL SELECT 'Toll_Lane',         COUNT(*) FROM Toll_Lane
UNION ALL SELECT 'Toll_Transaction',  COUNT(*) FROM Toll_Transaction
UNION ALL SELECT 'Device',            COUNT(*) FROM Device
UNION ALL SELECT 'Violation_Type',    COUNT(*) FROM Violation_Type
UNION ALL SELECT 'Traffic_Violation', COUNT(*) FROM Traffic_Violation
UNION ALL SELECT 'Fine_Challan',      COUNT(*) FROM Fine_Challan
UNION ALL SELECT 'Payment',           COUNT(*) FROM Payment
UNION ALL SELECT 'System_User',       COUNT(*) FROM System_User;
