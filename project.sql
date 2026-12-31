-- PARKING LOT MANAGEMENT SYSTEM
-- Combined SQL project file
-- Database: MySQL 8.x


==============================================================================
-- FILE: 01_database_and_tables.sql
==============================================================================

CREATE DATABASE parking_lot_management_system;
USE parking_lot_management_system;

CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL,
    email VARCHAR(100) UNIQUE,
    address VARCHAR(200)
);

CREATE TABLE Vehicle (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    vehicle_name VARCHAR(100) NOT NULL,
    vehicle_number VARCHAR(20) UNIQUE NOT NULL,
    vehicle_type ENUM('Two-Wheeler', 'Four-Wheeler', 'Heavy Vehicle') NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE Parking_Slot (
    slot_id INT AUTO_INCREMENT PRIMARY KEY,
    slot_number VARCHAR(10) UNIQUE NOT NULL,
    slot_type ENUM('Two-Wheeler', 'Four-Wheeler', 'Heavy Vehicle') NOT NULL,
    slot_status ENUM('Available', 'Occupied', 'Maintenance') DEFAULT 'Available'
);

CREATE TABLE Parking_Entry (
    entry_id INT AUTO_INCREMENT PRIMARY KEY,
    vehicle_id INT NOT NULL,
    slot_id INT NOT NULL,
    entry_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    entry_status ENUM('Parked', 'Exited') DEFAULT 'Parked',
    FOREIGN KEY (vehicle_id) REFERENCES Vehicle(vehicle_id),
    FOREIGN KEY (slot_id) REFERENCES Parking_Slot(slot_id)
);

CREATE TABLE Parking_Exit (
    exit_id INT AUTO_INCREMENT PRIMARY KEY,
    entry_id INT NOT NULL UNIQUE,
    exit_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    parking_hours DECIMAL(10,2) NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (entry_id) REFERENCES Parking_Entry(entry_id),
    CHECK (parking_hours >= 0),
    CHECK (total_amount >= 0)
);

CREATE TABLE Payment (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    entry_id INT NOT NULL UNIQUE,
    amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('Cash', 'UPI', 'Card'),
    payment_status ENUM('Pending', 'Paid', 'Failed') DEFAULT 'Pending',
    payment_time DATETIME,
    FOREIGN KEY (entry_id) REFERENCES Parking_Entry(entry_id),
    CHECK (amount >= 0)
);

CREATE TABLE Parking_Rate (
    vehicle_type ENUM('Two-Wheeler', 'Four-Wheeler', 'Heavy Vehicle') PRIMARY KEY,
    hourly_rate DECIMAL(10,2) NOT NULL,
    CHECK (hourly_rate > 0)
);

SHOW TABLES;
DESC Customer;
DESC Vehicle;
DESC Parking_Slot;
DESC Parking_Entry;
DESC Parking_Exit;
DESC Payment;
DESC Parking_Rate;

==============================================================================
-- FILE: 02_insert_sample_data.sql
==============================================================================

USE parking_lot_management_system;

INSERT INTO Customer (customer_name, phone_number, email, address) VALUES
('Rakshitha', '9876500001', 'rakshitha@gmail.com', 'Hyderabad'),
('Krupa', '9876500002', 'krupa@gmail.com', 'Kukatpally'),
('Arun', '9876500003', 'arun@gmail.com', 'Nirmal'),
('Priya', '9876500004', 'priya@gmail.com', 'Hyderabad'),
('Rahul', '9876500005', 'rahul@gmail.com', 'Secunderabad');

INSERT INTO Vehicle (customer_id, vehicle_name, vehicle_number, vehicle_type) VALUES
(1, 'Honda Activa', 'TS01AB1234', 'Two-Wheeler'),
(1, 'Hyundai Creta', 'TS01CD5678', 'Four-Wheeler'),
(2, 'TVS Jupiter', 'TS02EF1234', 'Two-Wheeler'),
(2, 'Swift', 'TS02GH5678', 'Four-Wheeler'),
(3, 'Tata Truck', 'TS03IJ1234', 'Heavy Vehicle'),
(3, 'KTM Duke', 'TS03KL5678', 'Two-Wheeler'),
(4, 'Honda City', 'TS04MN1234', 'Four-Wheeler'),
(5, 'Thar', 'TS05OP5678', 'Four-Wheeler');

INSERT INTO Parking_Slot (slot_number, slot_type, slot_status) VALUES
('A101', 'Two-Wheeler', 'Available'),
('A102', 'Two-Wheeler', 'Available'),
('B101', 'Four-Wheeler', 'Available'),
('B102', 'Four-Wheeler', 'Available'),
('B103', 'Four-Wheeler', 'Available'),
('C101', 'Heavy Vehicle', 'Available'),
('C102', 'Heavy Vehicle', 'Maintenance'),
('A103', 'Two-Wheeler', 'Available');

INSERT INTO Parking_Rate (vehicle_type, hourly_rate) VALUES
('Two-Wheeler', 10),
('Four-Wheeler', 30),
('Heavy Vehicle', 50);

INSERT INTO Parking_Entry (vehicle_id, slot_id, entry_time, entry_status) VALUES
(1, 1, '2026-12-16 09:00:00', 'Exited'),
(2, 3, '2026-12-16 10:00:00', 'Parked'),
(3, 2, '2026-12-16 11:00:00', 'Parked'),
(4, 4, '2026-12-16 12:00:00', 'Parked'),
(5, 6, '2026-12-16 13:00:00', 'Parked');

INSERT INTO Parking_Exit (entry_id, exit_time, parking_hours, total_amount)
VALUES (1, '2026-12-16 11:00:00', 2.00, 60.00);

INSERT INTO Payment (entry_id, amount, payment_method, payment_status, payment_time)
VALUES (1, 60.00, 'UPI', 'Paid', '2026-12-16 11:05:00');

SHOW TABLES;
SELECT * FROM Customer;
SELECT * FROM Vehicle;
SELECT * FROM Parking_Slot;
SELECT * FROM Parking_Entry;
SELECT * FROM Parking_Exit;
SELECT * FROM Payment;
SELECT * FROM Parking_Rate;

==============================================================================
-- FILE: 03_project_operations.sql
==============================================================================

USE parking_lot_management_system;

-- 1. Register a new customer
INSERT INTO Customer (customer_name, phone_number, email, address)
VALUES ('Anil', '9876500006', 'anil@gmail.com', 'Hyderabad');

-- 2. Register a new vehicle for Anil
INSERT INTO Vehicle (customer_id, vehicle_name, vehicle_number, vehicle_type)
VALUES (6, 'Honda City', 'TS06QR1234', 'Four-Wheeler');

-- 3. Add a new parking slot
INSERT INTO Parking_Slot (slot_number, slot_type, slot_status)
VALUES ('A104', 'Two-Wheeler', 'Available');

-- 4. Check available four-wheeler slots
SELECT *
FROM Parking_Slot
WHERE slot_type = 'Four-Wheeler'
  AND slot_status = 'Available';

-- 5. Allocate a parking slot and record vehicle entry
UPDATE Parking_Slot
SET slot_status = 'Occupied'
WHERE slot_id = 5
  AND slot_status = 'Available';

INSERT INTO Parking_Entry (vehicle_id, slot_id, entry_time, entry_status)
VALUES (6, 5, CURRENT_TIMESTAMP, 'Parked');

-- 6. Record vehicle exit
INSERT INTO Parking_Exit (entry_id, exit_time, parking_hours, total_amount)
VALUES (1, CURRENT_TIMESTAMP, 2.00, 60.00);

-- 7. Update parking entry status
UPDATE Parking_Entry
SET entry_status = 'Exited'
WHERE entry_id = 1;

-- 8. Release the parking slot
UPDATE Parking_Slot
SET slot_status = 'Available'
WHERE slot_id = 1;

-- 9. Record payment
INSERT INTO Payment (entry_id, amount, payment_method, payment_status, payment_time)
VALUES (1, 60.00, 'UPI', 'Paid', CURRENT_TIMESTAMP);

-- 10. Update payment status
UPDATE Payment
SET payment_status = 'Paid',
    payment_method = 'UPI',
    payment_time = CURRENT_TIMESTAMP
WHERE entry_id = 1;

-- 11. Update four-wheeler parking rate
UPDATE Parking_Rate
SET hourly_rate = 40
WHERE vehicle_type = 'Four-Wheeler';

-- 12. Mark a parking slot under maintenance
UPDATE Parking_Slot
SET slot_status = 'Maintenance'
WHERE slot_id = 7;

==============================================================================
-- FILE: 04_basic_and_join_queries.sql
==============================================================================

USE parking_lot_management_system;

-- Basic queries
SELECT * FROM Customer;

SELECT vehicle_name, vehicle_number
FROM Vehicle;

SELECT *
FROM Parking_Entry
WHERE entry_status = 'Parked';

SELECT *
FROM Parking_Entry
WHERE entry_status = 'Exited';

SELECT *
FROM Parking_Slot
WHERE slot_status = 'Available';

SELECT *
FROM Parking_Slot
WHERE slot_status = 'Occupied';

SELECT vehicle_type, COUNT(*) AS total_vehicles
FROM Vehicle
GROUP BY vehicle_type;

SELECT SUM(amount) AS total_revenue
FROM Payment
WHERE payment_status = 'Paid';

SELECT c.customer_name, v.vehicle_name, v.vehicle_number, v.vehicle_type
FROM Customer c
JOIN Vehicle v ON c.customer_id = v.customer_id;

SELECT *
FROM Payment
WHERE payment_status = 'Pending';

SELECT *
FROM Parking_Slot
WHERE slot_type = 'Two-Wheeler';

SELECT *
FROM Parking_Rate
ORDER BY hourly_rate;

-- JOIN queries
SELECT c.customer_name, v.vehicle_name, v.vehicle_number, v.vehicle_type
FROM Customer c
INNER JOIN Vehicle v ON c.customer_id = v.customer_id;

SELECT v.vehicle_name, v.vehicle_number, pe.entry_id, pe.entry_time, pe.entry_status
FROM Vehicle v
INNER JOIN Parking_Entry pe ON v.vehicle_id = pe.vehicle_id;

SELECT ps.slot_number, ps.slot_type, ps.slot_status, pe.entry_id, pe.entry_time
FROM Parking_Slot ps
INNER JOIN Parking_Entry pe ON ps.slot_id = pe.slot_id;

SELECT pe.entry_id, pe.vehicle_id, pe.entry_time, px.exit_time,
       px.parking_hours, px.total_amount
FROM Parking_Entry pe
INNER JOIN Parking_Exit px ON pe.entry_id = px.entry_id;

SELECT pe.entry_id, p.amount, p.payment_method, p.payment_status, p.payment_time
FROM Parking_Entry pe
INNER JOIN Payment p ON pe.entry_id = p.entry_id;

SELECT c.customer_name, v.vehicle_name, v.vehicle_number, ps.slot_number,
       pe.entry_time, px.exit_time, px.parking_hours, px.total_amount
FROM Parking_Entry pe
JOIN Vehicle v ON pe.vehicle_id = v.vehicle_id
JOIN Customer c ON v.customer_id = c.customer_id
JOIN Parking_Slot ps ON pe.slot_id = ps.slot_id
LEFT JOIN Parking_Exit px ON pe.entry_id = px.entry_id;

SELECT c.customer_id, c.customer_name
FROM Customer c
LEFT JOIN Vehicle v ON c.customer_id = v.customer_id
WHERE v.vehicle_id IS NULL;

SELECT v.vehicle_name, v.vehicle_number, v.vehicle_type, pr.hourly_rate
FROM Vehicle v
JOIN Parking_Rate pr ON v.vehicle_type = pr.vehicle_type;

==============================================================================
-- FILE: 05_views.sql
==============================================================================

USE parking_lot_management_system;

CREATE VIEW Customer_Vehicle_View AS
SELECT c.customer_id, c.customer_name, c.phone_number,
       v.vehicle_name, v.vehicle_number, v.vehicle_type
FROM Customer c
JOIN Vehicle v ON c.customer_id = v.customer_id;

SELECT * FROM Customer_Vehicle_View;

CREATE VIEW Current_Parking_View AS
SELECT pe.entry_id, v.vehicle_name, v.vehicle_number, v.vehicle_type,
       ps.slot_number, pe.entry_time
FROM Parking_Entry pe
JOIN Vehicle v ON pe.vehicle_id = v.vehicle_id
JOIN Parking_Slot ps ON pe.slot_id = ps.slot_id
WHERE pe.entry_status = 'Parked';

SELECT * FROM Current_Parking_View;

CREATE VIEW Payment_Details_View AS
SELECT p.payment_id, pe.entry_id, v.vehicle_number,
       p.amount, p.payment_method, p.payment_status, p.payment_time
FROM Payment p
JOIN Parking_Entry pe ON p.entry_id = pe.entry_id
JOIN Vehicle v ON pe.vehicle_id = v.vehicle_id;

SELECT * FROM Payment_Details_View;
SELECT * FROM Payment_Details_View;
==============================================================================
-- FILE: 06_stored_procedures.sql
==============================================================================

USE parking_lot_management_system;

DELIMITER //
CREATE PROCEDURE GetCustomerVehicles(IN p_customer_id INT)
BEGIN
    SELECT c.customer_name, v.vehicle_name, v.vehicle_number, v.vehicle_type
    FROM Customer c
    JOIN Vehicle v ON c.customer_id = v.customer_id
    WHERE c.customer_id = p_customer_id;
END //
DELIMITER ;

CALL GetCustomerVehicles(1);

DELIMITER //
CREATE PROCEDURE GetParkedVehicleCount(OUT p_total INT)
BEGIN
    SELECT COUNT(*)
    INTO p_total
    FROM Parking_Entry
    WHERE entry_status = 'Parked';
END //
DELIMITER ;

CALL GetParkedVehicleCount(@total);
SELECT @total;

DELIMITER //
CREATE PROCEDURE UpdateEntryStatus(
    IN p_entry_id INT,
    INOUT p_status VARCHAR(20)
)
BEGIN
    UPDATE Parking_Entry
    SET entry_status = p_status
    WHERE entry_id = p_entry_id;

    SELECT entry_status
    INTO p_status
    FROM Parking_Entry
    WHERE entry_id = p_entry_id;
END //
DELIMITER ;

SET @status = 'Exited';
CALL UpdateEntryStatus(1, @status);
SELECT @status;

==============================================================================
-- FILE: 07_triggers.sql
==============================================================================

USE parking_lot_management_system;

DELIMITER //
CREATE TRIGGER ValidateParkingSlot
BEFORE INSERT ON Parking_Entry
FOR EACH ROW
BEGIN
    DECLARE current_status VARCHAR(20);
    DECLARE current_type VARCHAR(30);
    DECLARE vehicle_type_value VARCHAR(30);

    SELECT slot_status, slot_type
    INTO current_status, current_type
    FROM Parking_Slot
    WHERE slot_id = NEW.slot_id;

    SELECT vehicle_type
    INTO vehicle_type_value
    FROM Vehicle
    WHERE vehicle_id = NEW.vehicle_id;

    IF current_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Parking slot is not available';
    END IF;

    IF current_type <> vehicle_type_value THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Vehicle type does not match parking slot type';
    END IF;
END //
DELIMITER ;

-- Test for validation trigger (use a slot and vehicle that satisfy the rules)
-- INSERT INTO Parking_Entry (vehicle_id, slot_id) VALUES (1, 3);

DELIMITER //
CREATE TRIGGER UpdateSlotAfterEntry
AFTER INSERT ON Parking_Entry
FOR EACH ROW
BEGIN
    UPDATE Parking_Slot
    SET slot_status = 'Occupied'
    WHERE slot_id = NEW.slot_id;
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER ReleaseSlotAfterExit
AFTER INSERT ON Parking_Exit
FOR EACH ROW
BEGIN
    DECLARE assigned_slot INT;

    SELECT slot_id
    INTO assigned_slot
    FROM Parking_Entry
    WHERE entry_id = NEW.entry_id;

    UPDATE Parking_Entry
    SET entry_status = 'Exited'
    WHERE entry_id = NEW.entry_id;

    UPDATE Parking_Slot
    SET slot_status = 'Available'
    WHERE slot_id = assigned_slot;
END //
DELIMITER ;

-- Note: This trigger updates entry status and releases the slot.
-- It does not calculate parking charges or create a payment record.
