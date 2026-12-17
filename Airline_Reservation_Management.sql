-- ============================================================
-- AIRLINE RESERVATION & FLIGHT MANAGEMENT SYSTEM
-- MySQL 8.0 | Consolidated Phase 3 + Phase 4 SQL
-- Corrected revision: cursor cleanup handlers and reservation
-- status validation/record-existence checks have been improved.
-- Source: supplied Phase 3 PDF and Phase 4 PowerPoint.
--
-- IMPORTANT:
-- 1. This script drops and recreates the 11 project tables.
--    Back up any existing data before running it.
-- 2. The Phase 3 design explicitly defines the Baggage ->
--    Reservation foreign key. Other conceptual ER relationships
--    are not added here because the supplied Phase 3 SQL does
--    not define all corresponding FK columns.
-- 3. Phase 4 PowerPoint routine screenshots are labelled
--    illustrative mockups and show only partial code. The
--    stored-program definitions below are completed executable
--    implementations consistent with the documented table
--    structures and stated purposes.
-- 4. Run the negative constraint tests at the end separately;
--    they are expected to return errors.
-- ============================================================

CREATE DATABASE IF NOT EXISTS Airline_Reservation_Management;
USE Airline_Reservation_Management;

-- ------------------------------------------------------------
-- PHASE 3: NORMALIZED TABLE CREATION
-- ------------------------------------------------------------

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS Flight_Crew_Assignment_3NF;
DROP TABLE IF EXISTS Crew_Role_3NF;
DROP TABLE IF EXISTS Baggage;
DROP TABLE IF EXISTS Payment;
DROP TABLE IF EXISTS Reservation;
DROP TABLE IF EXISTS Passenger;
DROP TABLE IF EXISTS Flight;
DROP TABLE IF EXISTS Airport;
DROP TABLE IF EXISTS Aircraft;
DROP TABLE IF EXISTS Airline;
DROP TABLE IF EXISTS Crew;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. Airline
CREATE TABLE Airline (
    Airline_Id INT NOT NULL UNIQUE AUTO_INCREMENT,
    Airline_Name VARCHAR(120) NOT NULL,
    Airline_Code VARCHAR(10) NOT NULL,
    Country VARCHAR(80),
    CONSTRAINT uq_airline_code UNIQUE (Airline_Code),
    PRIMARY KEY (Airline_Id)
) ENGINE=InnoDB;

-- 2. Aircraft
CREATE TABLE Aircraft (
    Aircraft_Id INT AUTO_INCREMENT PRIMARY KEY,
    Aircraft_Model VARCHAR(100) NOT NULL,
    Manufacturer VARCHAR(100) NOT NULL,
    Seating_Capacity INT,
    Aircraft_Status VARCHAR(50)
) ENGINE=InnoDB;

-- 3. Airport
CREATE TABLE Airport (
    Airport_Id INT AUTO_INCREMENT PRIMARY KEY,
    Airport_Name VARCHAR(120) NOT NULL,
    Airport_Code VARCHAR(10) NOT NULL,
    Street VARCHAR(150),
    City VARCHAR(80),
    State VARCHAR(80),
    Pincode VARCHAR(12),
    CONSTRAINT uq_airport_code UNIQUE (Airport_Code)
) ENGINE=InnoDB;

-- 4. Flight
CREATE TABLE Flight (
    Flight_Id INT AUTO_INCREMENT PRIMARY KEY,
    Flight_Number VARCHAR(20) NOT NULL,
    Departure_Date DATE NOT NULL,
    Departure_Time TIME NOT NULL,
    Arrival_Date DATE NOT NULL,
    Arrival_Time TIME NOT NULL,
    Flight_Status ENUM(
        'Scheduled',
        'Boarding',
        'Departed',
        'Arrived',
        'Delayed',
        'Cancelled'
    ) NOT NULL
) ENGINE=InnoDB;

-- 5. Passenger
CREATE TABLE Passenger (
    Passenger_Id INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(80) NOT NULL,
    Last_Name VARCHAR(80) NOT NULL,
    Date_of_Birth DATE,
    Contact_Number VARCHAR(15),
    Passport_Number VARCHAR(20)
) ENGINE=InnoDB;

-- 6. Reservation
CREATE TABLE Reservation (
    Reservation_Id INT AUTO_INCREMENT PRIMARY KEY,
    PNR_Number VARCHAR(20) NOT NULL UNIQUE,
    Booking_Date DATE NOT NULL,
    Travel_Class ENUM(
        'Economy',
        'Premium Economy',
        'Business',
        'First Class'
    ) NOT NULL,
    Seat_Number VARCHAR(10),
    Reservation_Status ENUM(
        'Confirmed',
        'Pending',
        'Cancelled',
        'Completed'
    ) NOT NULL
) ENGINE=InnoDB;

-- 7. Payment
CREATE TABLE Payment (
    Payment_Id INT AUTO_INCREMENT PRIMARY KEY,
    Payment_Date DATE NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    Payment_Method VARCHAR(50) NOT NULL,
    Payment_Status VARCHAR(30)
) ENGINE=InnoDB;

-- 8. Baggage
CREATE TABLE Baggage (
    Reservation_Id INT NOT NULL,
    Baggage_No INT NOT NULL,
    Baggage_Type VARCHAR(50) NOT NULL,
    Baggage_Weight DECIMAL(6,2) NOT NULL,
    Baggage_Status ENUM(
        'Checked-In',
        'Loaded',
        'In Transit',
        'Delivered',
        'Lost'
    ),
    PRIMARY KEY (Reservation_Id, Baggage_No),
    CONSTRAINT fk_baggage_reservation
        FOREIGN KEY (Reservation_Id)
        REFERENCES Reservation(Reservation_Id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT chk_baggage_weight
        CHECK (Baggage_Weight > 0)
) ENGINE=InnoDB;

-- 9. Crew
CREATE TABLE Crew (
    Crew_Id INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(80) NOT NULL,
    Last_Name VARCHAR(80) NOT NULL
) ENGINE=InnoDB;

-- 10. Crew roles (multivalued Role separated into rows)
CREATE TABLE Crew_Role_3NF (
    Crew_Id INT NOT NULL,
    Role VARCHAR(100) NOT NULL,
    PRIMARY KEY (Crew_Id, Role)
) ENGINE=InnoDB;

-- 11. Flight-Crew assignment (M:N relationship)
CREATE TABLE Flight_Crew_Assignment_3NF (
    Flight_Id INT NOT NULL,
    Crew_Id INT NOT NULL,
    PRIMARY KEY (Flight_Id, Crew_Id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
-- PHASE 3: SAMPLE DATA
-- Insert the sample rows from the Phase 3 report.
-- ------------------------------------------------------------

INSERT INTO Airline
(Airline_Id, Airline_Name, Airline_Code, Country)
VALUES
(1, 'Air India', 'AI', 'India'),
(2, 'IndiGo', '6E', 'India');

INSERT INTO Aircraft
(Aircraft_Id, Aircraft_Model, Manufacturer, Seating_Capacity, Aircraft_Status)
VALUES
(101, 'A320', 'Airbus', 180, 'Active'),
(102, 'B737', 'Boeing', 189, 'Active');

INSERT INTO Airport
(Airport_Id, Airport_Name, Airport_Code, Street, City, State, Pincode)
VALUES
(1, 'Indira Gandhi International Airport', 'DEL', 'Palam', 'New Delhi', 'Delhi', '110037'),
(2, 'Chhatrapati Shivaji Maharaj International Airport', 'BOM', 'Sahar', 'Mumbai', 'Maharashtra', '400099');

INSERT INTO Flight
(Flight_Id, Flight_Number, Departure_Date, Departure_Time,
 Arrival_Date, Arrival_Time, Flight_Status)
VALUES
(301, 'AI202', '2026-12-10', '08:30:00', '2026-12-10', '10:45:00', 'Scheduled'),
(302, '6E305', '2026-12-11', '14:00:00', '2026-12-11', '16:20:00', 'Scheduled');

INSERT INTO Passenger
(Passenger_Id, First_Name, Last_Name, Date_of_Birth, Contact_Number, Passport_Number)
VALUES
(401, 'Rahul', 'Sharma', '2002-05-14', '9876543210', 'N1234567'),
(402, 'Priya', 'Verma', '2001-09-22', '9876501234', 'P7654321');

INSERT INTO Reservation
(Reservation_Id, PNR_Number, Booking_Date, Travel_Class, Seat_Number, Reservation_Status)
VALUES
(601, 'AI7K2P', '2026-11-16', 'Economy', '12A', 'Confirmed'),
(602, '6E9M4Q', '2026-11-16', 'Business', '03C', 'Pending');

INSERT INTO Payment
(Payment_Id, Payment_Date, Amount, Payment_Method, Payment_Status)
VALUES
(701, '2026-11-16', 4500.00, 'Credit Card', 'Successful'),
(702, '2026-11-16', 6200.00, 'UPI', 'Pending');

INSERT INTO Baggage
(Reservation_Id, Baggage_No, Baggage_Type, Baggage_Weight, Baggage_Status)
VALUES
(601, 1, 'Checked-In', 18.50, 'Checked-In'),
(602, 1, 'Cabin', 7.00, 'Loaded');

INSERT INTO Crew (Crew_Id, First_Name, Last_Name)
VALUES
(801, 'Aarav', 'Mehta'),
(802, 'Ananya', 'Rao');

INSERT INTO Crew_Role_3NF (Crew_Id, Role)
VALUES
(801, 'Pilot'),
(801, 'Co-Pilot'),
(802, 'Cabin Crew');

INSERT INTO Flight_Crew_Assignment_3NF (Flight_Id, Crew_Id)
VALUES
(301, 801),
(301, 802),
(302, 801);

-- ------------------------------------------------------------
-- PHASE 3: STRUCTURE AND DATA VERIFICATION
-- ------------------------------------------------------------

SELECT DATABASE();
SHOW TABLES;

SELECT COUNT(*) AS Total_Tables
FROM information_schema.tables
WHERE table_schema = DATABASE()
  AND table_type = 'BASE TABLE';

DESCRIBE Airline;
DESCRIBE Aircraft;
DESCRIBE Airport;
DESCRIBE Flight;
DESCRIBE Passenger;
DESCRIBE Reservation;
DESCRIBE Payment;
DESCRIBE Baggage;
DESCRIBE Crew;
DESCRIBE Crew_Role_3NF;
DESCRIBE Flight_Crew_Assignment_3NF;

SELECT * FROM Airline;
SELECT * FROM Aircraft;
SELECT * FROM Airport;
SELECT * FROM Flight;
SELECT * FROM Passenger;
SELECT * FROM Reservation;
SELECT * FROM Payment;
SELECT * FROM Baggage;
SELECT * FROM Crew;
SELECT * FROM Crew_Role_3NF;
SELECT * FROM Flight_Crew_Assignment_3NF;

-- ------------------------------------------------------------
-- PHASE 4: PRACTICAL SQL QUERIES
-- ------------------------------------------------------------

-- Display selected columns
SELECT Airline_Name, Airline_Code, Country FROM Airline;
SELECT Flight_Number, Departure_Date, Departure_Time, Flight_Status FROM Flight;
SELECT Passenger_Id, First_Name, Last_Name FROM Passenger;
SELECT PNR_Number, Travel_Class, Reservation_Status FROM Reservation;

-- WHERE
SELECT Flight_Number, Flight_Status
FROM Flight
WHERE Flight_Status = 'Scheduled';

-- LIKE
SELECT Passenger_Id, First_Name, Last_Name
FROM Passenger
WHERE First_Name LIKE 'P%';

SELECT Airport_Name, City
FROM Airport
WHERE Airport_Name LIKE '%International%';

-- IN
SELECT Reservation_Id, PNR_Number, Travel_Class
FROM Reservation
WHERE Travel_Class IN ('Economy', 'Business');

-- BETWEEN
SELECT Payment_Id, Amount, Payment_Method
FROM Payment
WHERE Amount BETWEEN 4000 AND 6500;

-- ORDER BY
SELECT Flight_Number, Departure_Date, Departure_Time, Flight_Status
FROM Flight
ORDER BY Departure_Date ASC, Departure_Time ASC;

-- DISTINCT
SELECT DISTINCT Travel_Class FROM Reservation;
SELECT DISTINCT Payment_Method FROM Payment;

-- AND / OR / NOT
SELECT Payment_Id, Amount, Payment_Status
FROM Payment
WHERE Amount > 4000 AND Payment_Status = 'Successful';

SELECT Reservation_Id, PNR_Number, Reservation_Status
FROM Reservation
WHERE Reservation_Status = 'Confirmed'
   OR Reservation_Status = 'Pending';

SELECT Reservation_Id, PNR_Number, Reservation_Status
FROM Reservation
WHERE NOT Reservation_Status = 'Cancelled';

-- UPDATE demonstration; restore original sample value afterwards
UPDATE Flight
SET Flight_Status = 'Delayed'
WHERE Flight_Id = 302;

SELECT Flight_Id, Flight_Number, Flight_Status
FROM Flight;

UPDATE Flight
SET Flight_Status = 'Scheduled'
WHERE Flight_Id = 302;

-- DELETE demonstration using a temporary role row
INSERT INTO Crew_Role_3NF (Crew_Id, Role)
VALUES (802, 'Temporary Training Role');

DELETE FROM Crew_Role_3NF
WHERE Crew_Id = 802
  AND Role = 'Temporary Training Role';

SELECT * FROM Crew_Role_3NF;

-- ALTER TABLE demonstration; add then remove the temporary column
ALTER TABLE Passenger
ADD COLUMN Loyalty_Category VARCHAR(20) NULL;

DESCRIBE Passenger;

ALTER TABLE Passenger
DROP COLUMN Loyalty_Category;

-- Verify table definitions and constraints
SHOW CREATE TABLE Airline;
SHOW CREATE TABLE Airport;
SHOW CREATE TABLE Reservation;
SHOW CREATE TABLE Baggage;
SHOW CREATE TABLE Crew_Role_3NF;
SHOW CREATE TABLE Flight_Crew_Assignment_3NF;

-- JOIN: Reservation and Baggage
SELECT r.Reservation_Id, r.PNR_Number,
       b.Baggage_No, b.Baggage_Type, b.Baggage_Weight, b.Baggage_Status
FROM Reservation AS r
INNER JOIN Baggage AS b
    ON r.Reservation_Id = b.Reservation_Id;

-- JOIN: Crew and Crew Roles
SELECT c.Crew_Id, c.First_Name, c.Last_Name, cr.Role
FROM Crew AS c
INNER JOIN Crew_Role_3NF AS cr
    ON c.Crew_Id = cr.Crew_Id;

-- JOIN: Flight and Assigned Crew
SELECT f.Flight_Id, f.Flight_Number,
       c.Crew_Id, c.First_Name, c.Last_Name
FROM Flight AS f
INNER JOIN Flight_Crew_Assignment_3NF AS fc
    ON f.Flight_Id = fc.Flight_Id
INNER JOIN Crew AS c
    ON fc.Crew_Id = c.Crew_Id;

-- Aggregate functions
SELECT COUNT(*) AS Total_Flights FROM Flight;
SELECT COUNT(*) AS Total_Passengers FROM Passenger;

SELECT SUM(Amount) AS Total_Payment_Amount,
       AVG(Amount) AS Average_Payment,
       MAX(Amount) AS Highest_Payment,
       MIN(Amount) AS Lowest_Payment
FROM Payment;

SELECT Reservation_Status, COUNT(*) AS Total_Reservations
FROM Reservation
GROUP BY Reservation_Status;

SELECT Reservation_Status, COUNT(*) AS Total_Reservations
FROM Reservation
GROUP BY Reservation_Status
HAVING COUNT(*) >= 1;

-- Transaction demonstration: ROLLBACK restores Payment 702 to Pending
START TRANSACTION;

UPDATE Payment
SET Payment_Status = 'Successful'
WHERE Payment_Id = 702;

SELECT Payment_Id, Amount, Payment_Status
FROM Payment
WHERE Payment_Id = 702;

ROLLBACK;

SELECT Payment_Id, Amount, Payment_Status
FROM Payment
WHERE Payment_Id = 702;

-- ------------------------------------------------------------
-- PHASE 4: STORED PROGRAMS
-- The following complete implementations follow the purposes
-- shown in the Phase 4 PowerPoint mockups.
-- ------------------------------------------------------------

DROP PROCEDURE IF EXISTS Cursor_Report_Flights;
DROP PROCEDURE IF EXISTS Cursor_Report_Reservations;
DROP PROCEDURE IF EXISTS Update_Reservation_Status;
DROP PROCEDURE IF EXISTS Add_Baggage_Record;
DROP FUNCTION IF EXISTS Get_Total_Baggage_Weight;
DROP FUNCTION IF EXISTS Get_Payment_Total_By_Status;
DROP TRIGGER IF EXISTS Before_Baggage_Insert_Validate_Weight;
DROP TRIGGER IF EXISTS Before_Payment_Update_Validate_Amount;

DELIMITER $$

-- Cursor 1: process all flight records
CREATE PROCEDURE Cursor_Report_Flights()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_no VARCHAR(20);
    DECLARE v_status VARCHAR(30);
    DECLARE v_cursor_open BOOLEAN DEFAULT FALSE;

    DECLARE flight_cursor CURSOR FOR
        SELECT Flight_Id, Flight_Number, Flight_Status
        FROM Flight
        ORDER BY Flight_Id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_cursor_open THEN
            CLOSE flight_cursor;
        END IF;
        DROP TEMPORARY TABLE IF EXISTS Flight_Cursor_Report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS Flight_Cursor_Report;
    CREATE TEMPORARY TABLE Flight_Cursor_Report (
        Flight_Id INT,
        Flight_Number VARCHAR(20),
        Flight_Status VARCHAR(30)
    );

    OPEN flight_cursor;
    SET v_cursor_open = TRUE;

    flight_loop: LOOP
        FETCH flight_cursor INTO v_id, v_no, v_status;

        IF v_done = 1 THEN
            LEAVE flight_loop;
        END IF;

        INSERT INTO Flight_Cursor_Report
        VALUES (v_id, v_no, v_status);
    END LOOP;

    CLOSE flight_cursor;
    SET v_cursor_open = FALSE;

    SELECT * FROM Flight_Cursor_Report ORDER BY Flight_Id;
END$$

-- Cursor 2: process reservation records
CREATE PROCEDURE Cursor_Report_Reservations()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE v_pnr VARCHAR(20);
    DECLARE v_class VARCHAR(30);
    DECLARE v_status VARCHAR(30);
    DECLARE v_cursor_open BOOLEAN DEFAULT FALSE;

    DECLARE reservation_cursor CURSOR FOR
        SELECT Reservation_Id, PNR_Number, Travel_Class, Reservation_Status
        FROM Reservation
        ORDER BY Reservation_Id;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        IF v_cursor_open THEN
            CLOSE reservation_cursor;
        END IF;
        DROP TEMPORARY TABLE IF EXISTS Reservation_Cursor_Report;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS Reservation_Cursor_Report;
    CREATE TEMPORARY TABLE Reservation_Cursor_Report (
        Reservation_Id INT,
        PNR_Number VARCHAR(20),
        Travel_Class VARCHAR(30),
        Reservation_Status VARCHAR(30)
    );

    OPEN reservation_cursor;
    SET v_cursor_open = TRUE;

    reservation_loop: LOOP
        FETCH reservation_cursor
        INTO v_id, v_pnr, v_class, v_status;

        IF v_done = 1 THEN
            LEAVE reservation_loop;
        END IF;

        INSERT INTO Reservation_Cursor_Report
        VALUES (v_id, v_pnr, v_class, v_status);
    END LOOP;

    CLOSE reservation_cursor;
    SET v_cursor_open = FALSE;

    SELECT * FROM Reservation_Cursor_Report ORDER BY Reservation_Id;
END$$

-- Procedure 1: update reservation status
CREATE PROCEDURE Update_Reservation_Status(
    IN p_reservation_id INT,
    IN p_new_status VARCHAR(30)
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_new_status IS NULL OR p_new_status NOT IN
       ('Confirmed', 'Pending', 'Cancelled', 'Completed') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid reservation status';
    END IF;

    SELECT COUNT(*)
    INTO v_exists
    FROM Reservation
    WHERE Reservation_Id = p_reservation_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Reservation not found';
    END IF;

    UPDATE Reservation
    SET Reservation_Status = p_new_status
    WHERE Reservation_Id = p_reservation_id;

    COMMIT;

    SELECT 'Reservation status updated' AS Message,
           p_reservation_id AS Reservation_Id,
           p_new_status AS New_Status;
END$$

-- Procedure 2: add baggage record
CREATE PROCEDURE Add_Baggage_Record(
    IN p_reservation_id INT,
    IN p_baggage_no INT,
    IN p_baggage_type VARCHAR(50),
    IN p_baggage_weight DECIMAL(6,2),
    IN p_baggage_status VARCHAR(30)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    IF p_baggage_weight IS NULL OR p_baggage_weight <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Baggage weight must be greater than zero';
    END IF;

    INSERT INTO Baggage
        (Reservation_Id, Baggage_No, Baggage_Type,
         Baggage_Weight, Baggage_Status)
    VALUES
        (p_reservation_id, p_baggage_no, p_baggage_type,
         p_baggage_weight, p_baggage_status);

    SELECT 'Baggage record inserted' AS Message;
END$$

-- Function 1: total baggage weight for a reservation
CREATE FUNCTION Get_Total_Baggage_Weight(p_reservation_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total_weight DECIMAL(10,2) DEFAULT 0.00;

    SELECT COALESCE(SUM(Baggage_Weight), 0.00)
    INTO v_total_weight
    FROM Baggage
    WHERE Reservation_Id = p_reservation_id;

    RETURN v_total_weight;
END$$

-- Function 2: payment total by status
CREATE FUNCTION Get_Payment_Total_By_Status(p_payment_status VARCHAR(30))
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2) DEFAULT 0.00;

    IF p_payment_status IS NULL OR TRIM(p_payment_status) = '' THEN
        RETURN 0.00;
    END IF;

    SELECT COALESCE(SUM(Amount), 0.00)
    INTO v_total
    FROM Payment
    WHERE Payment_Status = p_payment_status;

    RETURN v_total;
END$$

-- Trigger 1: validate baggage weight before insert
CREATE TRIGGER Before_Baggage_Insert_Validate_Weight
BEFORE INSERT ON Baggage
FOR EACH ROW
BEGIN
    IF NEW.Baggage_Weight IS NULL OR NEW.Baggage_Weight <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Baggage weight must be greater than zero';
    END IF;
END$$

-- Trigger 2: validate payment amount before update
CREATE TRIGGER Before_Payment_Update_Validate_Amount
BEFORE UPDATE ON Payment
FOR EACH ROW
BEGIN
    IF NEW.Amount IS NULL OR NEW.Amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
    END IF;
END$$

DELIMITER ;

-- ------------------------------------------------------------
-- PHASE 4: RUN STORED PROGRAMS
-- ------------------------------------------------------------

CALL Cursor_Report_Flights();
CALL Cursor_Report_Reservations();

-- Example: reservation 602 is Pending in the sample data.
CALL Update_Reservation_Status(602, 'Confirmed');

-- Example: add a second baggage item to reservation 601.
CALL Add_Baggage_Record(601, 2, 'Cabin', 7.00, 'Loaded');

SELECT Get_Total_Baggage_Weight(601) AS Total_Baggage_Weight;
SELECT Get_Payment_Total_By_Status('Successful') AS Successful_Payment_Total;

-- Trigger test: expected to be rejected because the weight is negative.
-- Run separately if you want to demonstrate the trigger error.
-- INSERT INTO Baggage
-- (Reservation_Id, Baggage_No, Baggage_Type, Baggage_Weight, Baggage_Status)
-- VALUES (601, 99, 'Checked-In', -2.00, 'Checked-In');

-- Trigger test: expected to be rejected because the amount is negative.
-- Run separately if you want to demonstrate the trigger error.
-- UPDATE Payment
-- SET Amount = -100
-- WHERE Payment_Id = 701;

-- Other expected-rejection tests from Phase 3; run separately.
-- Duplicate primary key:
-- INSERT INTO Airline (Airline_Id, Airline_Name, Airline_Code, Country)
-- VALUES (1, 'Test Airline', 'TA', 'India');

-- Invalid baggage foreign key:
-- INSERT INTO Baggage
-- (Reservation_Id, Baggage_No, Baggage_Type, Baggage_Weight, Baggage_Status)
-- VALUES (9999, 1, 'Checked-In', 18.50, 'Checked-In');

-- Invalid baggage CHECK:
-- INSERT INTO Baggage
-- (Reservation_Id, Baggage_No, Baggage_Type, Baggage_Weight, Baggage_Status)
-- VALUES (601, 99, 'Checked-In', -2.00, 'Checked-In');

-- Final table listing
SHOW TABLES;
