-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 29, 2026 at 01:49 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET FOREIGN_KEY_CHECKS=0;
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `aeronexus_db`
--
CREATE DATABASE IF NOT EXISTS `aeronexus_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `aeronexus_db`;

DELIMITER $$
--
-- Procedures
--
DROP PROCEDURE IF EXISTS `seed_aeronexus_flights`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `seed_aeronexus_flights` ()   BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 50 DO

        
        INSERT INTO Flight
        (Flight_ID, Route_ID, Aircraft_ID, Flight_Number,
         Scheduled_Departure, Scheduled_Arrival,
         Flight_Status)
        VALUES
        (
            100+i,
            100+i,
            100+i,
            CONCAT('AN',LPAD(i,3,'0')),
            DATE_ADD('2027-01-01 06:00:00',
                     INTERVAL (i*3) HOUR),
            DATE_ADD('2027-01-01 08:00:00',
                     INTERVAL (i*3) HOUR),
            'Scheduled'
        );

        
        INSERT INTO Flight_Crew
        (Flight_ID,Crew_ID,Duty_Role,Assignment_Status)
        VALUES
        (
            100+i,100+i,
            CASE
                WHEN MOD(i,3)=0 THEN 'Cabin Crew'
                WHEN MOD(i,2)=0 THEN 'First Officer'
                ELSE 'Captain'
            END,
            'Assigned'
        );

        
        INSERT INTO Gate_Allocation
        (Gate_ID,Flight_ID,Allocation_Start,
         Allocation_End,Allocation_Status)
        VALUES
        (
            100+i,
            100+i,
            DATE_ADD('2027-01-01 05:00:00',
                     INTERVAL (i*3) HOUR),
            DATE_ADD('2027-01-01 09:00:00',
                     INTERVAL (i*3) HOUR),
            'Scheduled'
        );

        SET i=i+1;

    END WHILE;
END$$

DROP PROCEDURE IF EXISTS `seed_aeronexus_master`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `seed_aeronexus_master` ()   BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 50 DO

        
        INSERT INTO Airline
        (Airline_ID, Airline_Name, IATA_Code, ICAO_Code,
         Country, Contact_Email, Contact_Phone, Status)
        VALUES
        (
            100 + i,
            CONCAT('Aero Airline ', LPAD(i, 2, '0')),
            CONCAT('Q', LPAD(i, 1, '0')),
            CONCAT('Q', LPAD(i, 2, '0')),
            'Bangladesh',
            CONCAT('airline', i, '@aeronexus.local'),
            CONCAT('+8801700', LPAD(i, 6, '0')),
            'Active'
        );

        
        INSERT INTO Airport
        (Airport_ID, Airport_Name, IATA_Code, ICAO_Code,
         City, Country, Timezone, Latitude, Longitude,
         Airport_Status)
        VALUES
        (
            100 + i,
            CONCAT('Aero International Airport ', LPAD(i, 2, '0')),
            CONCAT('X', LPAD(i, 2, '0')),
            CONCAT('V', 'X', LPAD(i, 2, '0')),
            CONCAT('City ', i),
            'Bangladesh',
            'Asia/Dhaka',
            20 + (i * 0.1),
            88 + (i * 0.05),
            'Active'
        );

        
        INSERT INTO Terminal
        (Terminal_ID, Airport_ID, Terminal_Code,
         Terminal_Name, Terminal_Type, Terminal_Status)
        VALUES
        (
            100 + i,
            100 + i,
            CONCAT('T', i),
            CONCAT('Main Terminal ', i),
            'Mixed',
            'Active'
        );

        
        INSERT INTO Gate
        (Gate_ID, Terminal_ID, Gate_Number,
         Gate_Type, Gate_Status)
        VALUES
        (
            100 + i,
            100 + i,
            CONCAT('G', i),
            'Both',
            'Available'
        );

        
        INSERT INTO Aircraft
        (Aircraft_ID, Airline_ID, Registration_Number,
         Aircraft_Model, Manufacturer, Manufacturing_Year,
         Total_Seats, Aircraft_Status)
        VALUES
        (
            100 + i,
            100 + i,
            CONCAT('S2-AN', LPAD(i, 3, '0')),
            CASE
                WHEN MOD(i, 3) = 0 THEN 'Boeing 737-800'
                WHEN MOD(i, 3) = 1 THEN 'Airbus A320'
                ELSE 'Dash 8 Q400'
            END,
            CASE
                WHEN MOD(i, 3) = 0 THEN 'Boeing'
                WHEN MOD(i, 3) = 1 THEN 'Airbus'
                ELSE 'De Havilland Canada'
            END,
            2015 + MOD(i, 11),
            CASE
                WHEN MOD(i, 3) = 2 THEN 74
                ELSE 180
            END,
            'Active'
        );

        
        INSERT INTO Crew
        (Crew_ID, Airline_ID, Employee_Number,
         First_Name, Last_Name, Date_of_Birth,
         Gender, Crew_Type, Position, License_Number,
         Contact_Email, Contact_Phone, Employment_Status)
        VALUES
        (
            100 + i,
            100 + i,
            CONCAT('AN-EMP-', LPAD(i, 3, '0')),
            CONCAT('Crew', i),
            CONCAT('Staff', i),
            DATE_ADD('1980-01-01', INTERVAL (i * 100) DAY),
            CASE WHEN MOD(i, 2) = 0 THEN 'Female' ELSE 'Male' END,
            CASE WHEN MOD(i, 3) = 0 THEN 'Cabin Crew' ELSE 'Pilot' END,
            CASE
                WHEN MOD(i, 3) = 0 THEN 'Cabin Crew'
                WHEN MOD(i, 2) = 0 THEN 'First Officer'
                ELSE 'Captain'
            END,
            CASE WHEN MOD(i, 3) = 0 THEN NULL
                 ELSE CONCAT('LIC-AN-', LPAD(i, 3, '0')) END,
            CONCAT('crew', i, '@aeronexus.local'),
            CONCAT('+8801800', LPAD(i, 6, '0')),
            'Active'
        );

        
        INSERT INTO Route
        (Route_ID, Origin_Airport_ID, Destination_Airport_ID,
         Distance_KM, Estimated_Duration_Minutes, Route_Status)
        VALUES
        (
            100 + i,
            100 + i,
            100 + MOD(i, 50) + 1,
            100 + (i * 15),
            40 + MOD(i * 5, 180),
            'Active'
        );

        SET i = i + 1;

    END WHILE;
END$$

DROP PROCEDURE IF EXISTS `sp_get_available_seats`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_get_available_seats` (IN `p_flight_id` INT)   BEGIN
    SELECT
        f.Flight_ID,
        f.Flight_Number,
        s.Seat_ID,
        s.Seat_Number,
        s.Cabin_Class,
        s.Seat_Type,
        s.Is_Exit_Row
    FROM Flight f
    JOIN Seat s
        ON f.Aircraft_ID = s.Aircraft_ID
    WHERE f.Flight_ID = p_flight_id
      AND s.Seat_Status = 'Active'
      AND NOT EXISTS (
          SELECT 1
          FROM Seat_Assignment sa
          WHERE sa.Flight_ID = f.Flight_ID
            AND sa.Seat_ID = s.Seat_ID
            AND sa.Assignment_Status IN ('Assigned', 'Confirmed')
      )
    ORDER BY s.Seat_Number;
END$$

DROP PROCEDURE IF EXISTS `sp_get_booking_details`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_get_booking_details` (IN `p_booking_reference` VARCHAR(20))   BEGIN
    SELECT
        b.Booking_ID,
        b.Booking_Reference,
        b.Booking_Date,
        b.Booking_Status,
        b.Total_Amount,
        b.Currency_Code,
        f.Flight_Number,
        p.Passenger_ID,
        CONCAT(p.First_Name, ' ', p.Last_Name) AS Passenger_Name,
        bp.Passenger_Type,
        bp.Passenger_Fare
    FROM Booking b
    JOIN Flight f
        ON b.Flight_ID = f.Flight_ID
    LEFT JOIN Booking_Passenger bp
        ON b.Booking_ID = bp.Booking_ID
    LEFT JOIN Passenger p
        ON bp.Passenger_ID = p.Passenger_ID
    WHERE b.Booking_Reference = p_booking_reference;
END$$

DROP PROCEDURE IF EXISTS `sp_get_maintenance_history`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_get_maintenance_history` (IN `p_registration_number` VARCHAR(30))   BEGIN
    SELECT
        mr.Maintenance_ID,
        a.Registration_Number,
        a.Aircraft_Model,
        mr.Maintenance_Type,
        mr.Maintenance_Title,
        mr.Start_Date,
        mr.Expected_End_Date,
        mr.Actual_End_Date,
        mr.Maintenance_Status,
        mr.Maintenance_Cost
    FROM Maintenance_Record mr
    JOIN Aircraft a
        ON mr.Aircraft_ID = a.Aircraft_ID
    WHERE a.Registration_Number = p_registration_number
    ORDER BY mr.Start_Date DESC;
END$$

DROP PROCEDURE IF EXISTS `sp_get_payment_history`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_get_payment_history` (IN `p_booking_reference` VARCHAR(20))   BEGIN
    SELECT
        p.Payment_ID,
        b.Booking_Reference,
        f.Flight_Number,
        p.Transaction_Reference,
        p.Payment_Amount,
        p.Currency_Code,
        p.Payment_Method,
        p.Payment_Status,
        p.Payment_Date
    FROM Payment p
    JOIN Booking b
        ON p.Booking_ID = b.Booking_ID
    JOIN Flight f
        ON b.Flight_ID = f.Flight_ID
    WHERE b.Booking_Reference = p_booking_reference
    ORDER BY p.Payment_Date DESC;
END$$

DROP PROCEDURE IF EXISTS `sp_search_flights`$$
CREATE DEFINER=`root`@`localhost` PROCEDURE `sp_search_flights` (IN `p_origin_airport_id` INT, IN `p_destination_airport_id` INT, IN `p_departure_date` DATE)   BEGIN
    SELECT
        f.Flight_ID,
        f.Flight_Number,
        ao.Airport_Name AS Origin_Airport,
        ad.Airport_Name AS Destination_Airport,
        f.Scheduled_Departure,
        f.Scheduled_Arrival,
        a.Registration_Number,
        a.Aircraft_Model,
        f.Flight_Status
    FROM Flight f
    JOIN Route r
        ON f.Route_ID = r.Route_ID
    JOIN Airport ao
        ON r.Origin_Airport_ID = ao.Airport_ID
    JOIN Airport ad
        ON r.Destination_Airport_ID = ad.Airport_ID
    JOIN Aircraft a
        ON f.Aircraft_ID = a.Aircraft_ID
    WHERE r.Origin_Airport_ID = p_origin_airport_id
      AND r.Destination_Airport_ID = p_destination_airport_id
      AND DATE(f.Scheduled_Departure) = p_departure_date
    ORDER BY f.Scheduled_Departure;
END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `aircraft`
--

DROP TABLE IF EXISTS `aircraft`;
CREATE TABLE `aircraft` (
  `Aircraft_ID` int(10) UNSIGNED NOT NULL,
  `Airline_ID` int(10) UNSIGNED NOT NULL,
  `Registration_Number` varchar(20) NOT NULL,
  `Aircraft_Model` varchar(100) NOT NULL,
  `Manufacturer` varchar(80) NOT NULL,
  `Manufacturing_Year` smallint(5) UNSIGNED DEFAULT NULL,
  `Total_Seats` smallint(5) UNSIGNED NOT NULL,
  `Aircraft_Status` enum('Active','Inactive','Maintenance','Retired') NOT NULL DEFAULT 'Active'
) ;

--
-- RELATIONSHIPS FOR TABLE `aircraft`:
--   `Airline_ID`
--       `airline` -> `Airline_ID`
--

--
-- Dumping data for table `aircraft`
--

INSERT INTO `aircraft` (`Aircraft_ID`, `Airline_ID`, `Registration_Number`, `Aircraft_Model`, `Manufacturer`, `Manufacturing_Year`, `Total_Seats`, `Aircraft_Status`) VALUES
(201, 201, 'S2-AN001', 'Airbus A320', 'Airbus', 2016, 180, 'Active'),
(202, 202, 'S2-AN002', 'Dash 8 Q400', 'De Havilland Canada', 2017, 74, 'Active'),
(203, 203, 'S2-AN003', 'Boeing 737-800', 'Boeing', 2018, 180, 'Active'),
(204, 204, 'S2-AN004', 'Airbus A320', 'Airbus', 2019, 180, 'Active'),
(205, 205, 'S2-AN005', 'Dash 8 Q400', 'De Havilland Canada', 2020, 74, 'Active'),
(206, 206, 'S2-AN006', 'Boeing 737-800', 'Boeing', 2021, 180, 'Active'),
(207, 207, 'S2-AN007', 'Airbus A320', 'Airbus', 2022, 180, 'Active'),
(208, 208, 'S2-AN008', 'Dash 8 Q400', 'De Havilland Canada', 2023, 74, 'Active'),
(209, 209, 'S2-AN009', 'Boeing 737-800', 'Boeing', 2024, 180, 'Active'),
(210, 210, 'S2-AN010', 'Airbus A320', 'Airbus', 2015, 180, 'Active'),
(211, 211, 'S2-AN011', 'Dash 8 Q400', 'De Havilland Canada', 2016, 74, 'Active'),
(212, 212, 'S2-AN012', 'Boeing 737-800', 'Boeing', 2017, 180, 'Active'),
(213, 213, 'S2-AN013', 'Airbus A320', 'Airbus', 2018, 180, 'Active'),
(214, 214, 'S2-AN014', 'Dash 8 Q400', 'De Havilland Canada', 2019, 74, 'Active'),
(215, 215, 'S2-AN015', 'Boeing 737-800', 'Boeing', 2020, 180, 'Active'),
(216, 216, 'S2-AN016', 'Airbus A320', 'Airbus', 2021, 180, 'Active'),
(217, 217, 'S2-AN017', 'Dash 8 Q400', 'De Havilland Canada', 2022, 74, 'Active'),
(218, 218, 'S2-AN018', 'Boeing 737-800', 'Boeing', 2023, 180, 'Active'),
(219, 219, 'S2-AN019', 'Airbus A320', 'Airbus', 2024, 180, 'Active'),
(220, 220, 'S2-AN020', 'Dash 8 Q400', 'De Havilland Canada', 2015, 74, 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `airline`
--

DROP TABLE IF EXISTS `airline`;
CREATE TABLE `airline` (
  `Airline_ID` int(10) UNSIGNED NOT NULL,
  `Airline_Name` varchar(120) NOT NULL,
  `IATA_Code` char(2) NOT NULL,
  `ICAO_Code` char(3) NOT NULL,
  `Country` varchar(80) NOT NULL,
  `Contact_Email` varchar(150) DEFAULT NULL,
  `Contact_Phone` varchar(25) DEFAULT NULL,
  `Status` enum('Active','Inactive','Suspended') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `airline`:
--

--
-- Dumping data for table `airline`
--

INSERT INTO `airline` (`Airline_ID`, `Airline_Name`, `IATA_Code`, `ICAO_Code`, `Country`, `Contact_Email`, `Contact_Phone`, `Status`) VALUES
(201, 'Aero Airline 01', 'A1', 'Q01', 'Bangladesh', 'a1@aeronexus.local', '+8801700000201', 'Active'),
(202, 'Aero Airline 02', 'A2', 'Q02', 'Bangladesh', 'a2@aeronexus.local', '+8801700000202', 'Active'),
(203, 'Aero Airline 03', 'A3', 'Q03', 'Bangladesh', 'a3@aeronexus.local', '+8801700000203', 'Active'),
(204, 'Aero Airline 04', 'A4', 'Q04', 'Bangladesh', 'a4@aeronexus.local', '+8801700000204', 'Active'),
(205, 'Aero Airline 05', 'A5', 'Q05', 'Bangladesh', 'a5@aeronexus.local', '+8801700000205', 'Active'),
(206, 'Aero Airline 06', 'A6', 'Q06', 'Bangladesh', 'a6@aeronexus.local', '+8801700000206', 'Active'),
(207, 'Aero Airline 07', 'A7', 'Q07', 'Bangladesh', 'a7@aeronexus.local', '+8801700000207', 'Active'),
(208, 'Aero Airline 08', 'A8', 'Q08', 'Bangladesh', 'a8@aeronexus.local', '+8801700000208', 'Active'),
(209, 'Aero Airline 09', 'A9', 'Q09', 'Bangladesh', 'a9@aeronexus.local', '+8801700000209', 'Active'),
(210, 'Aero Airline 10', 'B0', 'Q10', 'Bangladesh', 'a10@aeronexus.local', '+8801700000210', 'Active'),
(211, 'Aero Airline 11', 'B1', 'Q11', 'Bangladesh', 'a11@aeronexus.local', '+8801700000211', 'Active'),
(212, 'Aero Airline 12', 'B2', 'Q12', 'Bangladesh', 'a12@aeronexus.local', '+8801700000212', 'Active'),
(213, 'Aero Airline 13', 'B3', 'Q13', 'Bangladesh', 'a13@aeronexus.local', '+8801700000213', 'Active'),
(214, 'Aero Airline 14', 'B4', 'Q14', 'Bangladesh', 'a14@aeronexus.local', '+8801700000214', 'Active'),
(215, 'Aero Airline 15', 'B5', 'Q15', 'Bangladesh', 'a15@aeronexus.local', '+8801700000215', 'Active'),
(216, 'Aero Airline 16', 'B6', 'Q16', 'Bangladesh', 'a16@aeronexus.local', '+8801700000216', 'Active'),
(217, 'Aero Airline 17', 'B7', 'Q17', 'Bangladesh', 'a17@aeronexus.local', '+8801700000217', 'Active'),
(218, 'Aero Airline 18', 'B8', 'Q18', 'Bangladesh', 'a18@aeronexus.local', '+8801700000218', 'Active'),
(219, 'Aero Airline 19', 'B9', 'Q19', 'Bangladesh', 'a19@aeronexus.local', '+8801700000219', 'Active'),
(220, 'Aero Airline 20', 'C0', 'Q20', 'Bangladesh', 'a20@aeronexus.local', '+8801700000220', 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `airport`
--

DROP TABLE IF EXISTS `airport`;
CREATE TABLE `airport` (
  `Airport_ID` int(10) UNSIGNED NOT NULL,
  `Airport_Name` varchar(150) NOT NULL,
  `IATA_Code` char(3) NOT NULL,
  `ICAO_Code` char(4) NOT NULL,
  `City` varchar(100) NOT NULL,
  `Country` varchar(80) NOT NULL,
  `Timezone` varchar(64) NOT NULL,
  `Latitude` decimal(10,7) DEFAULT NULL,
  `Longitude` decimal(10,7) DEFAULT NULL,
  `Airport_Status` enum('Active','Inactive') NOT NULL DEFAULT 'Active'
) ;

--
-- RELATIONSHIPS FOR TABLE `airport`:
--

--
-- Dumping data for table `airport`
--

INSERT INTO `airport` (`Airport_ID`, `Airport_Name`, `IATA_Code`, `ICAO_Code`, `City`, `Country`, `Timezone`, `Latitude`, `Longitude`, `Airport_Status`) VALUES
(201, 'Airport 01', 'Z01', 'VZ01', 'Dhaka', 'Bangladesh', 'Asia/Dhaka', 23.8103000, 90.4125000, 'Active'),
(202, 'Airport 02', 'Z02', 'VZ02', 'Chattogram', 'Bangladesh', 'Asia/Dhaka', 22.3569000, 91.7832000, 'Active'),
(203, 'Airport 03', 'Z03', 'VZ03', 'Sylhet', 'Bangladesh', 'Asia/Dhaka', 24.8949000, 91.8687000, 'Active'),
(204, 'Airport 04', 'Z04', 'VZ04', 'Rajshahi', 'Bangladesh', 'Asia/Dhaka', 24.3745000, 88.6042000, 'Active'),
(205, 'Airport 05', 'Z05', 'VZ05', 'Khulna', 'Bangladesh', 'Asia/Dhaka', 22.8456000, 89.5403000, 'Active'),
(206, 'Airport 06', 'Z06', 'VZ06', 'Barishal', 'Bangladesh', 'Asia/Dhaka', 22.7010000, 90.3535000, 'Active'),
(207, 'Airport 07', 'Z07', 'VZ07', 'Rangpur', 'Bangladesh', 'Asia/Dhaka', 25.7439000, 89.2752000, 'Active'),
(208, 'Airport 08', 'Z08', 'VZ08', 'Cumilla', 'Bangladesh', 'Asia/Dhaka', 23.4607000, 91.1809000, 'Active'),
(209, 'Airport 09', 'Z09', 'VZ09', 'Coxs Bazar', 'Bangladesh', 'Asia/Dhaka', 21.4272000, 92.0058000, 'Active'),
(210, 'Airport 10', 'Z10', 'VZ10', 'Jessore', 'Bangladesh', 'Asia/Dhaka', 23.1667000, 89.2167000, 'Active'),
(211, 'Airport 11', 'Z11', 'VZ11', 'Bogura', 'Bangladesh', 'Asia/Dhaka', 24.8465000, 89.3770000, 'Active'),
(212, 'Airport 12', 'Z12', 'VZ12', 'Mymensingh', 'Bangladesh', 'Asia/Dhaka', 24.7471000, 90.4203000, 'Active'),
(213, 'Airport 13', 'Z13', 'VZ13', 'Narayanganj', 'Bangladesh', 'Asia/Dhaka', 23.6238000, 90.5000000, 'Active'),
(214, 'Airport 14', 'Z14', 'VZ14', 'Tangail', 'Bangladesh', 'Asia/Dhaka', 24.2513000, 89.9167000, 'Active'),
(215, 'Airport 15', 'Z15', 'VZ15', 'Pabna', 'Bangladesh', 'Asia/Dhaka', 24.0064000, 89.2372000, 'Active'),
(216, 'Airport 16', 'Z16', 'VZ16', 'Dinajpur', 'Bangladesh', 'Asia/Dhaka', 25.6279000, 88.6332000, 'Active'),
(217, 'Airport 17', 'Z17', 'VZ17', 'Kushtia', 'Bangladesh', 'Asia/Dhaka', 23.9013000, 89.1205000, 'Active'),
(218, 'Airport 18', 'Z18', 'VZ18', 'Feni', 'Bangladesh', 'Asia/Dhaka', 23.0159000, 91.3976000, 'Active'),
(219, 'Airport 19', 'Z19', 'VZ19', 'Noakhali', 'Bangladesh', 'Asia/Dhaka', 22.8696000, 91.0995000, 'Active'),
(220, 'Airport 20', 'Z20', 'VZ20', 'Brahmanbaria', 'Bangladesh', 'Asia/Dhaka', 23.9571000, 91.1119000, 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `audit_log`
--

DROP TABLE IF EXISTS `audit_log`;
CREATE TABLE `audit_log` (
  `Audit_ID` bigint(20) UNSIGNED NOT NULL,
  `User_ID` int(10) UNSIGNED DEFAULT NULL,
  `Action_Type` varchar(50) NOT NULL,
  `Table_Name` varchar(100) NOT NULL,
  `Record_ID` varchar(100) NOT NULL,
  `Old_Value` longtext DEFAULT NULL,
  `New_Value` longtext DEFAULT NULL,
  `Action_Timestamp` datetime NOT NULL DEFAULT current_timestamp(),
  `IP_Address` varchar(45) DEFAULT NULL
) ;

--
-- RELATIONSHIPS FOR TABLE `audit_log`:
--   `User_ID`
--       `system_user` -> `User_ID`
--

--
-- Dumping data for table `audit_log`
--

INSERT INTO `audit_log` (`Audit_ID`, `User_ID`, `Action_Type`, `Table_Name`, `Record_ID`, `Old_Value`, `New_Value`, `Action_Timestamp`, `IP_Address`) VALUES
(1, 1, 'INSERT', 'System_User', '1', NULL, '{\"username\": \"system_administrator\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.1'),
(2, 2, 'INSERT', 'System_User', '2', NULL, '{\"username\": \"airline_manager\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.2'),
(3, 3, 'INSERT', 'System_User', '3', NULL, '{\"username\": \"airport_operations_manager\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.3'),
(4, 4, 'INSERT', 'System_User', '4', NULL, '{\"username\": \"reservation_officer\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.4'),
(5, 5, 'INSERT', 'System_User', '5', NULL, '{\"username\": \"finance_officer\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.5'),
(6, 6, 'INSERT', 'System_User', '6', NULL, '{\"username\": \"maintenance_officer\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.6'),
(7, 7, 'INSERT', 'System_User', '7', NULL, '{\"username\": \"fleet_supervisor\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.7'),
(8, 8, 'INSERT', 'System_User', '8', NULL, '{\"username\": \"flight_dispatcher\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.8'),
(9, 9, 'INSERT', 'System_User', '9', NULL, '{\"username\": \"crew_manager\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.9'),
(10, 10, 'INSERT', 'System_User', '10', NULL, '{\"username\": \"gate_coordinator\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.10'),
(11, 11, 'INSERT', 'System_User', '11', NULL, '{\"username\": \"baggage_officer\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.11'),
(12, 12, 'INSERT', 'System_User', '12', NULL, '{\"username\": \"customer_support\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.12'),
(13, 13, 'INSERT', 'System_User', '13', NULL, '{\"username\": \"security_auditor\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.13'),
(14, 14, 'INSERT', 'System_User', '14', NULL, '{\"username\": \"data_analyst\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.14'),
(15, 15, 'INSERT', 'System_User', '15', NULL, '{\"username\": \"compliance_officer\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.15'),
(16, 16, 'INSERT', 'System_User', '16', NULL, '{\"username\": \"operations_supervisor\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.16'),
(17, 17, 'INSERT', 'System_User', '17', NULL, '{\"username\": \"maintenance_planner\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.17'),
(18, 18, 'INSERT', 'System_User', '18', NULL, '{\"username\": \"booking_supervisor\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.18'),
(19, 19, 'INSERT', 'System_User', '19', NULL, '{\"username\": \"payment_auditor\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.19'),
(20, 20, 'INSERT', 'System_User', '20', NULL, '{\"username\": \"read_only_analyst\", \"account_status\": \"Active\"}', '2026-11-23 12:50:06', '10.10.0.20');

-- --------------------------------------------------------

--
-- Table structure for table `baggage`
--

DROP TABLE IF EXISTS `baggage`;
CREATE TABLE `baggage` (
  `Baggage_ID` int(10) UNSIGNED NOT NULL,
  `Booking_Passenger_ID` int(10) UNSIGNED NOT NULL,
  `Baggage_Tag` varchar(50) NOT NULL,
  `Weight_KG` decimal(7,2) NOT NULL,
  `Baggage_Type` enum('Checked','Special') NOT NULL DEFAULT 'Checked',
  `Baggage_Status` enum('Checked-in','Loaded','In-Transit','Delivered','Lost') NOT NULL DEFAULT 'Checked-in',
  `Checked_In_At` datetime NOT NULL DEFAULT current_timestamp(),
  `Delivered_At` datetime DEFAULT NULL
) ;

--
-- RELATIONSHIPS FOR TABLE `baggage`:
--   `Booking_Passenger_ID`
--       `booking_passenger` -> `Booking_Passenger_ID`
--

--
-- Dumping data for table `baggage`
--

INSERT INTO `baggage` (`Baggage_ID`, `Booking_Passenger_ID`, `Baggage_Tag`, `Weight_KG`, `Baggage_Type`, `Baggage_Status`, `Checked_In_At`, `Delivered_At`) VALUES
(1, 1, 'ANX-BAG-001', 13.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(2, 2, 'ANX-BAG-002', 14.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(3, 3, 'ANX-BAG-003', 15.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(4, 4, 'ANX-BAG-004', 16.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(5, 5, 'ANX-BAG-005', 17.50, 'Special', 'Checked-in', '2026-11-23 12:50:06', NULL),
(6, 6, 'ANX-BAG-006', 18.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(7, 7, 'ANX-BAG-007', 19.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(8, 8, 'ANX-BAG-008', 20.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(9, 9, 'ANX-BAG-009', 21.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(10, 10, 'ANX-BAG-010', 12.50, 'Special', 'Checked-in', '2026-11-23 12:50:06', NULL),
(11, 11, 'ANX-BAG-011', 13.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(12, 12, 'ANX-BAG-012', 14.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(13, 13, 'ANX-BAG-013', 15.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(14, 14, 'ANX-BAG-014', 16.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(15, 15, 'ANX-BAG-015', 17.50, 'Special', 'Checked-in', '2026-11-23 12:50:06', NULL),
(16, 16, 'ANX-BAG-016', 18.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(17, 17, 'ANX-BAG-017', 19.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(18, 18, 'ANX-BAG-018', 20.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(19, 19, 'ANX-BAG-019', 21.50, 'Checked', 'Checked-in', '2026-11-23 12:50:06', NULL),
(20, 20, 'ANX-BAG-020', 12.50, 'Special', 'Checked-in', '2026-11-23 12:50:06', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `booking`
--

DROP TABLE IF EXISTS `booking`;
CREATE TABLE `booking` (
  `Booking_ID` int(10) UNSIGNED NOT NULL,
  `Booking_Reference` varchar(20) NOT NULL,
  `Flight_ID` int(10) UNSIGNED NOT NULL,
  `Booking_Date` datetime NOT NULL DEFAULT current_timestamp(),
  `Booking_Status` enum('Pending','Confirmed','Cancelled') NOT NULL DEFAULT 'Pending',
  `Total_Amount` decimal(12,2) NOT NULL DEFAULT 0.00,
  `Currency_Code` char(3) NOT NULL DEFAULT 'USD',
  `Created_By` int(10) UNSIGNED DEFAULT NULL
) ;

--
-- RELATIONSHIPS FOR TABLE `booking`:
--   `Created_By`
--       `system_user` -> `User_ID`
--   `Flight_ID`
--       `flight` -> `Flight_ID`
--

--
-- Dumping data for table `booking`
--

INSERT INTO `booking` (`Booking_ID`, `Booking_Reference`, `Flight_ID`, `Booking_Date`, `Booking_Status`, `Total_Amount`, `Currency_Code`, `Created_By`) VALUES
(1, 'ANX-BKG-001', 201, '2026-11-23 12:39:26', 'Confirmed', 250.00, 'USD', NULL),
(2, 'ANX-BKG-002', 202, '2026-11-23 12:39:26', 'Confirmed', 275.00, 'USD', NULL),
(3, 'ANX-BKG-003', 203, '2026-11-23 12:39:26', 'Confirmed', 300.00, 'USD', NULL),
(4, 'ANX-BKG-004', 204, '2026-11-23 12:39:26', 'Confirmed', 325.00, 'USD', NULL),
(5, 'ANX-BKG-005', 205, '2026-11-23 12:39:26', 'Confirmed', 350.00, 'USD', NULL),
(6, 'ANX-BKG-006', 206, '2026-11-23 12:39:26', 'Confirmed', 375.00, 'USD', NULL),
(7, 'ANX-BKG-007', 207, '2026-11-23 12:39:26', 'Confirmed', 400.00, 'USD', NULL),
(8, 'ANX-BKG-008', 208, '2026-11-23 12:39:26', 'Confirmed', 425.00, 'USD', NULL),
(9, 'ANX-BKG-009', 209, '2026-11-23 12:39:26', 'Confirmed', 450.00, 'USD', NULL),
(10, 'ANX-BKG-010', 210, '2026-11-23 12:39:26', 'Confirmed', 475.00, 'USD', NULL),
(11, 'ANX-BKG-011', 211, '2026-11-23 12:39:26', 'Confirmed', 500.00, 'USD', NULL),
(12, 'ANX-BKG-012', 212, '2026-11-23 12:39:26', 'Confirmed', 525.00, 'USD', NULL),
(13, 'ANX-BKG-013', 213, '2026-11-23 12:39:26', 'Confirmed', 550.00, 'USD', NULL),
(14, 'ANX-BKG-014', 214, '2026-11-23 12:39:26', 'Confirmed', 575.00, 'USD', NULL),
(15, 'ANX-BKG-015', 215, '2026-11-23 12:39:26', 'Confirmed', 600.00, 'USD', NULL),
(16, 'ANX-BKG-016', 216, '2026-11-23 12:39:26', 'Confirmed', 625.00, 'USD', NULL),
(17, 'ANX-BKG-017', 217, '2026-11-23 12:39:26', 'Confirmed', 650.00, 'USD', NULL),
(18, 'ANX-BKG-018', 218, '2026-11-23 12:39:26', 'Confirmed', 675.00, 'USD', NULL),
(19, 'ANX-BKG-019', 219, '2026-11-23 12:39:26', 'Confirmed', 700.00, 'USD', NULL),
(20, 'ANX-BKG-020', 220, '2026-11-23 12:39:26', 'Confirmed', 725.00, 'USD', NULL);

--
-- Triggers `booking`
--
DROP TRIGGER IF EXISTS `trg_booking_after_insert`;
DELIMITER $$
CREATE TRIGGER `trg_booking_after_insert` AFTER INSERT ON `booking` FOR EACH ROW BEGIN
    INSERT INTO Audit_Log (
        User_ID,
        Action_Type,
        Table_Name,
        Record_ID,
        Old_Value,
        New_Value,
        IP_Address
    )
    VALUES (
        NEW.Created_By,
        'INSERT',
        'Booking',
        CAST(NEW.Booking_ID AS CHAR),
        NULL,
        JSON_OBJECT(
            'Booking_Reference', NEW.Booking_Reference,
            'Flight_ID', NEW.Flight_ID,
            'Booking_Status', NEW.Booking_Status,
            'Total_Amount', NEW.Total_Amount
        ),
        NULL
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `booking_passenger`
--

DROP TABLE IF EXISTS `booking_passenger`;
CREATE TABLE `booking_passenger` (
  `Booking_Passenger_ID` int(10) UNSIGNED NOT NULL,
  `Booking_ID` int(10) UNSIGNED NOT NULL,
  `Passenger_ID` int(10) UNSIGNED NOT NULL,
  `Passenger_Type` enum('Adult','Child','Infant') NOT NULL DEFAULT 'Adult',
  `Passenger_Fare` decimal(12,2) NOT NULL,
  `Added_At` datetime NOT NULL DEFAULT current_timestamp()
) ;

--
-- RELATIONSHIPS FOR TABLE `booking_passenger`:
--   `Booking_ID`
--       `booking` -> `Booking_ID`
--   `Passenger_ID`
--       `passenger` -> `Passenger_ID`
--

--
-- Dumping data for table `booking_passenger`
--

INSERT INTO `booking_passenger` (`Booking_Passenger_ID`, `Booking_ID`, `Passenger_ID`, `Passenger_Type`, `Passenger_Fare`, `Added_At`) VALUES
(1, 1, 201, 'Adult', 250.00, '2026-11-23 12:40:42'),
(2, 2, 202, 'Adult', 275.00, '2026-11-23 12:40:42'),
(3, 3, 203, 'Adult', 300.00, '2026-11-23 12:40:42'),
(4, 4, 204, 'Adult', 325.00, '2026-11-23 12:40:42'),
(5, 5, 205, 'Adult', 350.00, '2026-11-23 12:40:42'),
(6, 6, 206, 'Adult', 375.00, '2026-11-23 12:40:42'),
(7, 7, 207, 'Adult', 400.00, '2026-11-23 12:40:42'),
(8, 8, 208, 'Adult', 425.00, '2026-11-23 12:40:42'),
(9, 9, 209, 'Adult', 450.00, '2026-11-23 12:40:42'),
(10, 10, 210, 'Adult', 475.00, '2026-11-23 12:40:42'),
(11, 11, 211, 'Adult', 500.00, '2026-11-23 12:40:42'),
(12, 12, 212, 'Adult', 525.00, '2026-11-23 12:40:42'),
(13, 13, 213, 'Adult', 550.00, '2026-11-23 12:40:42'),
(14, 14, 214, 'Adult', 575.00, '2026-11-23 12:40:42'),
(15, 15, 215, 'Adult', 600.00, '2026-11-23 12:40:42'),
(16, 16, 216, 'Adult', 625.00, '2026-11-23 12:40:42'),
(17, 17, 217, 'Adult', 650.00, '2026-11-23 12:40:42'),
(18, 18, 218, 'Adult', 675.00, '2026-11-23 12:40:42'),
(19, 19, 219, 'Adult', 700.00, '2026-11-23 12:40:42'),
(20, 20, 220, 'Adult', 725.00, '2026-11-23 12:40:42');

-- --------------------------------------------------------

--
-- Table structure for table `crew`
--

DROP TABLE IF EXISTS `crew`;
CREATE TABLE `crew` (
  `Crew_ID` int(10) UNSIGNED NOT NULL,
  `Airline_ID` int(10) UNSIGNED NOT NULL,
  `Employee_Number` varchar(30) NOT NULL,
  `First_Name` varchar(60) NOT NULL,
  `Last_Name` varchar(60) NOT NULL,
  `Date_of_Birth` date NOT NULL,
  `Gender` enum('Male','Female','Other') DEFAULT NULL,
  `Crew_Type` enum('Pilot','Cabin Crew') NOT NULL,
  `Position` varchar(60) NOT NULL,
  `License_Number` varchar(50) DEFAULT NULL,
  `Contact_Email` varchar(150) DEFAULT NULL,
  `Contact_Phone` varchar(25) DEFAULT NULL,
  `Employment_Status` enum('Active','Inactive','On Leave','Suspended') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `crew`:
--   `Airline_ID`
--       `airline` -> `Airline_ID`
--

--
-- Dumping data for table `crew`
--

INSERT INTO `crew` (`Crew_ID`, `Airline_ID`, `Employee_Number`, `First_Name`, `Last_Name`, `Date_of_Birth`, `Gender`, `Crew_Type`, `Position`, `License_Number`, `Contact_Email`, `Contact_Phone`, `Employment_Status`) VALUES
(201, 201, 'AN-EMP-001', 'Crew1', 'Staff1', '1980-04-10', 'Male', 'Pilot', 'Captain', 'LIC-AN-001', 'crew1@aeronexus.local', '+8801800000001', 'Active'),
(202, 202, 'AN-EMP-002', 'Crew2', 'Staff2', '1980-07-19', 'Female', 'Pilot', 'First Officer', 'LIC-AN-002', 'crew2@aeronexus.local', '+8801800000002', 'Active'),
(203, 203, 'AN-EMP-003', 'Crew3', 'Staff3', '1980-10-27', 'Male', 'Cabin Crew', 'Cabin Crew', NULL, 'crew3@aeronexus.local', '+8801800000003', 'Active'),
(204, 204, 'AN-EMP-004', 'Crew4', 'Staff4', '1981-02-04', 'Female', 'Pilot', 'First Officer', 'LIC-AN-004', 'crew4@aeronexus.local', '+8801800000004', 'Active'),
(205, 205, 'AN-EMP-005', 'Crew5', 'Staff5', '1981-05-15', 'Male', 'Pilot', 'Captain', 'LIC-AN-005', 'crew5@aeronexus.local', '+8801800000005', 'Active'),
(206, 206, 'AN-EMP-006', 'Crew6', 'Staff6', '1981-08-23', 'Female', 'Cabin Crew', 'Cabin Crew', NULL, 'crew6@aeronexus.local', '+8801800000006', 'Active'),
(207, 207, 'AN-EMP-007', 'Crew7', 'Staff7', '1981-12-01', 'Male', 'Pilot', 'Captain', 'LIC-AN-007', 'crew7@aeronexus.local', '+8801800000007', 'Active'),
(208, 208, 'AN-EMP-008', 'Crew8', 'Staff8', '1982-03-11', 'Female', 'Pilot', 'First Officer', 'LIC-AN-008', 'crew8@aeronexus.local', '+8801800000008', 'Active'),
(209, 209, 'AN-EMP-009', 'Crew9', 'Staff9', '1982-06-19', 'Male', 'Cabin Crew', 'Cabin Crew', NULL, 'crew9@aeronexus.local', '+8801800000009', 'Active'),
(210, 210, 'AN-EMP-010', 'Crew10', 'Staff10', '1982-09-27', 'Female', 'Pilot', 'First Officer', 'LIC-AN-010', 'crew10@aeronexus.local', '+8801800000010', 'Active'),
(211, 211, 'AN-EMP-011', 'Crew11', 'Staff11', '1983-01-05', 'Male', 'Pilot', 'Captain', 'LIC-AN-011', 'crew11@aeronexus.local', '+8801800000011', 'Active'),
(212, 212, 'AN-EMP-012', 'Crew12', 'Staff12', '1983-04-15', 'Female', 'Cabin Crew', 'Cabin Crew', NULL, 'crew12@aeronexus.local', '+8801800000012', 'Active'),
(213, 213, 'AN-EMP-013', 'Crew13', 'Staff13', '1983-07-24', 'Male', 'Pilot', 'Captain', 'LIC-AN-013', 'crew13@aeronexus.local', '+8801800000013', 'Active'),
(214, 214, 'AN-EMP-014', 'Crew14', 'Staff14', '1983-11-01', 'Female', 'Pilot', 'First Officer', 'LIC-AN-014', 'crew14@aeronexus.local', '+8801800000014', 'Active'),
(215, 215, 'AN-EMP-015', 'Crew15', 'Staff15', '1984-02-09', 'Male', 'Cabin Crew', 'Cabin Crew', NULL, 'crew15@aeronexus.local', '+8801800000015', 'Active'),
(216, 216, 'AN-EMP-016', 'Crew16', 'Staff16', '1984-05-19', 'Female', 'Pilot', 'First Officer', 'LIC-AN-016', 'crew16@aeronexus.local', '+8801800000016', 'Active'),
(217, 217, 'AN-EMP-017', 'Crew17', 'Staff17', '1984-08-27', 'Male', 'Pilot', 'Captain', 'LIC-AN-017', 'crew17@aeronexus.local', '+8801800000017', 'Active'),
(218, 218, 'AN-EMP-018', 'Crew18', 'Staff18', '1984-12-05', 'Female', 'Cabin Crew', 'Cabin Crew', NULL, 'crew18@aeronexus.local', '+8801800000018', 'Active'),
(219, 219, 'AN-EMP-019', 'Crew19', 'Staff19', '1985-03-15', 'Male', 'Pilot', 'Captain', 'LIC-AN-019', 'crew19@aeronexus.local', '+8801800000019', 'Active'),
(220, 220, 'AN-EMP-020', 'Crew20', 'Staff20', '1985-06-23', 'Female', 'Pilot', 'First Officer', 'LIC-AN-020', 'crew20@aeronexus.local', '+8801800000020', 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `flight`
--

DROP TABLE IF EXISTS `flight`;
CREATE TABLE `flight` (
  `Flight_ID` int(10) UNSIGNED NOT NULL,
  `Route_ID` int(10) UNSIGNED NOT NULL,
  `Aircraft_ID` int(10) UNSIGNED NOT NULL,
  `Flight_Number` varchar(15) NOT NULL,
  `Scheduled_Departure` datetime NOT NULL,
  `Scheduled_Arrival` datetime NOT NULL,
  `Actual_Departure` datetime DEFAULT NULL,
  `Actual_Arrival` datetime DEFAULT NULL,
  `Flight_Status` enum('Scheduled','Boarding','Departed','Arrived','Cancelled','Delayed') NOT NULL DEFAULT 'Scheduled'
) ;

--
-- RELATIONSHIPS FOR TABLE `flight`:
--   `Aircraft_ID`
--       `aircraft` -> `Aircraft_ID`
--   `Route_ID`
--       `route` -> `Route_ID`
--

--
-- Dumping data for table `flight`
--

INSERT INTO `flight` (`Flight_ID`, `Route_ID`, `Aircraft_ID`, `Flight_Number`, `Scheduled_Departure`, `Scheduled_Arrival`, `Actual_Departure`, `Actual_Arrival`, `Flight_Status`) VALUES
(201, 201, 201, 'AN001', '2027-01-01 06:00:00', '2027-01-01 08:00:00', NULL, NULL, 'Scheduled'),
(202, 202, 202, 'AN002', '2027-01-01 09:00:00', '2027-01-01 11:00:00', NULL, NULL, 'Scheduled'),
(203, 203, 203, 'AN003', '2027-01-01 12:00:00', '2027-01-01 14:00:00', NULL, NULL, 'Scheduled'),
(204, 204, 204, 'AN004', '2027-01-01 15:00:00', '2027-01-01 17:00:00', NULL, NULL, 'Scheduled'),
(205, 205, 205, 'AN005', '2027-01-01 18:00:00', '2027-01-01 20:00:00', NULL, NULL, 'Scheduled'),
(206, 206, 206, 'AN006', '2027-01-01 21:00:00', '2027-01-01 23:00:00', NULL, NULL, 'Scheduled'),
(207, 207, 207, 'AN007', '2027-01-02 00:00:00', '2027-01-02 02:00:00', NULL, NULL, 'Scheduled'),
(208, 208, 208, 'AN008', '2027-01-02 03:00:00', '2027-01-02 05:00:00', NULL, NULL, 'Scheduled'),
(209, 209, 209, 'AN009', '2027-01-02 06:00:00', '2027-01-02 08:00:00', NULL, NULL, 'Scheduled'),
(210, 210, 210, 'AN010', '2027-01-02 09:00:00', '2027-01-02 11:00:00', NULL, NULL, 'Scheduled'),
(211, 211, 211, 'AN011', '2027-01-02 12:00:00', '2027-01-02 14:00:00', NULL, NULL, 'Scheduled'),
(212, 212, 212, 'AN012', '2027-01-02 15:00:00', '2027-01-02 17:00:00', NULL, NULL, 'Scheduled'),
(213, 213, 213, 'AN013', '2027-01-02 18:00:00', '2027-01-02 20:00:00', NULL, NULL, 'Scheduled'),
(214, 214, 214, 'AN014', '2027-01-02 21:00:00', '2027-01-02 23:00:00', NULL, NULL, 'Scheduled'),
(215, 215, 215, 'AN015', '2027-01-03 00:00:00', '2027-01-03 02:00:00', NULL, NULL, 'Scheduled'),
(216, 216, 216, 'AN016', '2027-01-03 03:00:00', '2027-01-03 05:00:00', NULL, NULL, 'Scheduled'),
(217, 217, 217, 'AN017', '2027-01-03 06:00:00', '2027-01-03 08:00:00', NULL, NULL, 'Scheduled'),
(218, 218, 218, 'AN018', '2027-01-03 09:00:00', '2027-01-03 11:00:00', NULL, NULL, 'Scheduled'),
(219, 219, 219, 'AN019', '2027-01-03 12:00:00', '2027-01-03 14:00:00', NULL, NULL, 'Scheduled'),
(220, 220, 220, 'AN020', '2027-01-03 15:00:00', '2027-01-03 17:00:00', NULL, NULL, 'Scheduled');

--
-- Triggers `flight`
--
DROP TRIGGER IF EXISTS `trg_flight_after_update`;
DELIMITER $$
CREATE TRIGGER `trg_flight_after_update` AFTER UPDATE ON `flight` FOR EACH ROW BEGIN
    INSERT INTO Audit_Log (
        Action_Type,
        Table_Name,
        Record_ID,
        Old_Value,
        New_Value
    )
    VALUES (
        'UPDATE',
        'Flight',
        CAST(NEW.Flight_ID AS CHAR),
        JSON_OBJECT(
            'Flight_Status', OLD.Flight_Status,
            'Scheduled_Departure', OLD.Scheduled_Departure,
            'Scheduled_Arrival', OLD.Scheduled_Arrival
        ),
        JSON_OBJECT(
            'Flight_Status', NEW.Flight_Status,
            'Scheduled_Departure', NEW.Scheduled_Departure,
            'Scheduled_Arrival', NEW.Scheduled_Arrival
        )
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `flight_crew`
--

DROP TABLE IF EXISTS `flight_crew`;
CREATE TABLE `flight_crew` (
  `Flight_Crew_ID` int(10) UNSIGNED NOT NULL,
  `Flight_ID` int(10) UNSIGNED NOT NULL,
  `Crew_ID` int(10) UNSIGNED NOT NULL,
  `Duty_Role` enum('Captain','First Officer','Cabin Crew') NOT NULL,
  `Assigned_At` datetime NOT NULL DEFAULT current_timestamp(),
  `Assignment_Status` enum('Assigned','Confirmed','Cancelled') NOT NULL DEFAULT 'Assigned'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `flight_crew`:
--   `Flight_ID`
--       `flight` -> `Flight_ID`
--   `Crew_ID`
--       `crew` -> `Crew_ID`
--

--
-- Dumping data for table `flight_crew`
--

INSERT INTO `flight_crew` (`Flight_Crew_ID`, `Flight_ID`, `Crew_ID`, `Duty_Role`, `Assigned_At`, `Assignment_Status`) VALUES
(1, 201, 201, 'Captain', '2026-11-23 12:31:44', 'Assigned'),
(2, 202, 202, 'First Officer', '2026-11-23 12:31:44', 'Assigned'),
(3, 203, 203, 'Cabin Crew', '2026-11-23 12:31:44', 'Assigned'),
(4, 204, 204, 'First Officer', '2026-11-23 12:31:44', 'Assigned'),
(5, 205, 205, 'Captain', '2026-11-23 12:31:44', 'Assigned'),
(6, 206, 206, 'Cabin Crew', '2026-11-23 12:31:44', 'Assigned'),
(7, 207, 207, 'Captain', '2026-11-23 12:31:44', 'Assigned'),
(8, 208, 208, 'First Officer', '2026-11-23 12:31:44', 'Assigned'),
(9, 209, 209, 'Cabin Crew', '2026-11-23 12:31:44', 'Assigned'),
(10, 210, 210, 'First Officer', '2026-11-23 12:31:44', 'Assigned'),
(11, 211, 211, 'Captain', '2026-11-23 12:31:44', 'Assigned'),
(12, 212, 212, 'Cabin Crew', '2026-11-23 12:31:44', 'Assigned'),
(13, 213, 213, 'Captain', '2026-11-23 12:31:44', 'Assigned'),
(14, 214, 214, 'First Officer', '2026-11-23 12:31:44', 'Assigned'),
(15, 215, 215, 'Cabin Crew', '2026-11-23 12:31:44', 'Assigned'),
(16, 216, 216, 'First Officer', '2026-11-23 12:31:44', 'Assigned'),
(17, 217, 217, 'Captain', '2026-11-23 12:31:44', 'Assigned'),
(18, 218, 218, 'Cabin Crew', '2026-11-23 12:31:44', 'Assigned'),
(19, 219, 219, 'Captain', '2026-11-23 12:31:44', 'Assigned'),
(20, 220, 220, 'First Officer', '2026-11-23 12:31:44', 'Assigned');

-- --------------------------------------------------------

--
-- Table structure for table `gate`
--

DROP TABLE IF EXISTS `gate`;
CREATE TABLE `gate` (
  `Gate_ID` int(10) UNSIGNED NOT NULL,
  `Terminal_ID` int(10) UNSIGNED NOT NULL,
  `Gate_Number` varchar(15) NOT NULL,
  `Gate_Type` enum('Domestic','International','Both') NOT NULL DEFAULT 'Both',
  `Gate_Status` enum('Active','Inactive','Maintenance') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `gate`:
--   `Terminal_ID`
--       `terminal` -> `Terminal_ID`
--

--
-- Dumping data for table `gate`
--

INSERT INTO `gate` (`Gate_ID`, `Terminal_ID`, `Gate_Number`, `Gate_Type`, `Gate_Status`) VALUES
(201, 201, 'G01', 'Both', 'Active'),
(202, 202, 'G02', 'Both', 'Active'),
(203, 203, 'G03', 'Both', 'Active'),
(204, 204, 'G04', 'Both', 'Active'),
(205, 205, 'G05', 'Both', 'Active'),
(206, 206, 'G06', 'Both', 'Active'),
(207, 207, 'G07', 'Both', 'Active'),
(208, 208, 'G08', 'Both', 'Active'),
(209, 209, 'G09', 'Both', 'Active'),
(210, 210, 'G10', 'Both', 'Active'),
(211, 211, 'G11', 'Both', 'Active'),
(212, 212, 'G12', 'Both', 'Active'),
(213, 213, 'G13', 'Both', 'Active'),
(214, 214, 'G14', 'Both', 'Active'),
(215, 215, 'G15', 'Both', 'Active'),
(216, 216, 'G16', 'Both', 'Active'),
(217, 217, 'G17', 'Both', 'Active'),
(218, 218, 'G18', 'Both', 'Active'),
(219, 219, 'G19', 'Both', 'Active'),
(220, 220, 'G20', 'Both', 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `gate_allocation`
--

DROP TABLE IF EXISTS `gate_allocation`;
CREATE TABLE `gate_allocation` (
  `Allocation_ID` int(10) UNSIGNED NOT NULL,
  `Gate_ID` int(10) UNSIGNED NOT NULL,
  `Flight_ID` int(10) UNSIGNED NOT NULL,
  `Allocation_Start` datetime NOT NULL,
  `Allocation_End` datetime NOT NULL,
  `Allocation_Status` enum('Scheduled','Active','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled'
) ;

--
-- RELATIONSHIPS FOR TABLE `gate_allocation`:
--   `Flight_ID`
--       `flight` -> `Flight_ID`
--   `Gate_ID`
--       `gate` -> `Gate_ID`
--

--
-- Dumping data for table `gate_allocation`
--

INSERT INTO `gate_allocation` (`Allocation_ID`, `Gate_ID`, `Flight_ID`, `Allocation_Start`, `Allocation_End`, `Allocation_Status`) VALUES
(201, 201, 201, '2027-01-01 05:00:00', '2027-01-01 07:00:00', 'Scheduled'),
(202, 202, 202, '2027-01-01 08:00:00', '2027-01-01 10:00:00', 'Scheduled'),
(203, 203, 203, '2027-01-01 11:00:00', '2027-01-01 13:00:00', 'Scheduled'),
(204, 204, 204, '2027-01-01 14:00:00', '2027-01-01 16:00:00', 'Scheduled'),
(205, 205, 205, '2027-01-01 17:00:00', '2027-01-01 19:00:00', 'Scheduled'),
(206, 206, 206, '2027-01-01 20:00:00', '2027-01-01 22:00:00', 'Scheduled'),
(207, 207, 207, '2027-01-01 23:00:00', '2027-01-02 01:00:00', 'Scheduled'),
(208, 208, 208, '2027-01-02 02:00:00', '2027-01-02 04:00:00', 'Scheduled'),
(209, 209, 209, '2027-01-02 05:00:00', '2027-01-02 07:00:00', 'Scheduled'),
(210, 210, 210, '2027-01-02 08:00:00', '2027-01-02 10:00:00', 'Scheduled'),
(211, 211, 211, '2027-01-02 11:00:00', '2027-01-02 13:00:00', 'Scheduled'),
(212, 212, 212, '2027-01-02 14:00:00', '2027-01-02 16:00:00', 'Scheduled'),
(213, 213, 213, '2027-01-02 17:00:00', '2027-01-02 19:00:00', 'Scheduled'),
(214, 214, 214, '2027-01-02 20:00:00', '2027-01-02 22:00:00', 'Scheduled'),
(215, 215, 215, '2027-01-02 23:00:00', '2027-01-03 01:00:00', 'Scheduled'),
(216, 216, 216, '2027-01-03 02:00:00', '2027-01-03 04:00:00', 'Scheduled'),
(217, 217, 217, '2027-01-03 05:00:00', '2027-01-03 07:00:00', 'Scheduled'),
(218, 218, 218, '2027-01-03 08:00:00', '2027-01-03 10:00:00', 'Scheduled'),
(219, 219, 219, '2027-01-03 11:00:00', '2027-01-03 13:00:00', 'Scheduled'),
(220, 220, 220, '2027-01-03 14:00:00', '2027-01-03 16:00:00', 'Scheduled');

-- --------------------------------------------------------

--
-- Table structure for table `maintenance_assignment`
--

DROP TABLE IF EXISTS `maintenance_assignment`;
CREATE TABLE `maintenance_assignment` (
  `Assignment_ID` int(10) UNSIGNED NOT NULL,
  `Maintenance_ID` int(10) UNSIGNED NOT NULL,
  `Staff_ID` int(10) UNSIGNED NOT NULL,
  `Assigned_Date` datetime NOT NULL DEFAULT current_timestamp(),
  `Responsibility` varchar(150) NOT NULL,
  `Assignment_Status` enum('Assigned','In Progress','Completed','Cancelled') NOT NULL DEFAULT 'Assigned'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `maintenance_assignment`:
--   `Maintenance_ID`
--       `maintenance_record` -> `Maintenance_ID`
--   `Staff_ID`
--       `maintenance_staff` -> `Staff_ID`
--

--
-- Dumping data for table `maintenance_assignment`
--

INSERT INTO `maintenance_assignment` (`Assignment_ID`, `Maintenance_ID`, `Staff_ID`, `Assigned_Date`, `Responsibility`, `Assignment_Status`) VALUES
(1, 1, 1, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-001', 'Assigned'),
(2, 2, 2, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-002', 'Assigned'),
(3, 3, 3, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-003', 'Assigned'),
(4, 4, 4, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-004', 'Assigned'),
(5, 5, 5, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-005', 'Assigned'),
(6, 6, 6, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-006', 'Assigned'),
(7, 7, 7, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-007', 'Assigned'),
(8, 8, 8, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-008', 'Assigned'),
(9, 9, 9, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-009', 'Assigned'),
(10, 10, 10, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-010', 'Assigned'),
(11, 11, 11, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-011', 'Assigned'),
(12, 12, 12, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-012', 'Assigned'),
(13, 13, 13, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-013', 'Assigned'),
(14, 14, 14, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-014', 'Assigned'),
(15, 15, 15, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-015', 'Assigned'),
(16, 16, 16, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-016', 'Assigned'),
(17, 17, 17, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-017', 'Assigned'),
(18, 18, 18, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-018', 'Assigned'),
(19, 19, 19, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-019', 'Assigned'),
(20, 20, 20, '2026-11-23 12:50:06', 'Technical inspection responsibility for ANX-MNT-020', 'Assigned');

-- --------------------------------------------------------

--
-- Table structure for table `maintenance_record`
--

DROP TABLE IF EXISTS `maintenance_record`;
CREATE TABLE `maintenance_record` (
  `Maintenance_ID` int(10) UNSIGNED NOT NULL,
  `Aircraft_ID` int(10) UNSIGNED NOT NULL,
  `Maintenance_Type` varchar(80) NOT NULL,
  `Maintenance_Title` varchar(150) NOT NULL,
  `Description` text DEFAULT NULL,
  `Start_Date` datetime NOT NULL,
  `Expected_End_Date` datetime NOT NULL,
  `Actual_End_Date` datetime DEFAULT NULL,
  `Maintenance_Status` enum('Scheduled','In Progress','Completed','Cancelled') NOT NULL DEFAULT 'Scheduled',
  `Maintenance_Cost` decimal(12,2) NOT NULL DEFAULT 0.00,
  `Created_By` int(10) UNSIGNED DEFAULT NULL
) ;

--
-- RELATIONSHIPS FOR TABLE `maintenance_record`:
--   `Aircraft_ID`
--       `aircraft` -> `Aircraft_ID`
--   `Created_By`
--       `system_user` -> `User_ID`
--

--
-- Dumping data for table `maintenance_record`
--

INSERT INTO `maintenance_record` (`Maintenance_ID`, `Aircraft_ID`, `Maintenance_Type`, `Maintenance_Title`, `Description`, `Start_Date`, `Expected_End_Date`, `Actual_End_Date`, `Maintenance_Status`, `Maintenance_Cost`, `Created_By`) VALUES
(1, 201, 'Inspection', 'ANX-MNT-001', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 1500.00, 6),
(2, 202, 'Corrective', 'ANX-MNT-002', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 1625.00, 6),
(3, 203, 'Component Check', 'ANX-MNT-003', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 1750.00, 6),
(4, 204, 'Preventive', 'ANX-MNT-004', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 1875.00, 6),
(5, 205, 'Inspection', 'ANX-MNT-005', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 2000.00, 6),
(6, 206, 'Corrective', 'ANX-MNT-006', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 2125.00, 6),
(7, 207, 'Component Check', 'ANX-MNT-007', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 2250.00, 6),
(8, 208, 'Preventive', 'ANX-MNT-008', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 2375.00, 6),
(9, 209, 'Inspection', 'ANX-MNT-009', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 2500.00, 6),
(10, 210, 'Corrective', 'ANX-MNT-010', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 2625.00, 6),
(11, 211, 'Component Check', 'ANX-MNT-011', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 2750.00, 6),
(12, 212, 'Preventive', 'ANX-MNT-012', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 2875.00, 6),
(13, 213, 'Inspection', 'ANX-MNT-013', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 3000.00, 6),
(14, 214, 'Corrective', 'ANX-MNT-014', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 3125.00, 6),
(15, 215, 'Component Check', 'ANX-MNT-015', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 3250.00, 6),
(16, 216, 'Preventive', 'ANX-MNT-016', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 3375.00, 6),
(17, 217, 'Inspection', 'ANX-MNT-017', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 3500.00, 6),
(18, 218, 'Corrective', 'ANX-MNT-018', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 3625.00, 6),
(19, 219, 'Component Check', 'ANX-MNT-019', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 3750.00, 6),
(20, 220, 'Preventive', 'ANX-MNT-020', 'Routine aircraft maintenance and technical inspection.', '2027-02-01 08:00:00', '2027-02-03 18:00:00', NULL, 'Scheduled', 3875.00, 6);

-- --------------------------------------------------------

--
-- Table structure for table `maintenance_staff`
--

DROP TABLE IF EXISTS `maintenance_staff`;
CREATE TABLE `maintenance_staff` (
  `Staff_ID` int(10) UNSIGNED NOT NULL,
  `Employee_Number` varchar(30) NOT NULL,
  `First_Name` varchar(60) NOT NULL,
  `Last_Name` varchar(60) NOT NULL,
  `Specialization` varchar(100) NOT NULL,
  `Contact_Email` varchar(150) DEFAULT NULL,
  `Contact_Phone` varchar(25) DEFAULT NULL,
  `Employment_Status` enum('Active','Inactive','On Leave','Suspended') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `maintenance_staff`:
--

--
-- Dumping data for table `maintenance_staff`
--

INSERT INTO `maintenance_staff` (`Staff_ID`, `Employee_Number`, `First_Name`, `Last_Name`, `Specialization`, `Contact_Email`, `Contact_Phone`, `Employment_Status`) VALUES
(1, 'MST-001', 'Arif', 'Rahman', 'Aircraft Engines', 'staff01@aeronexus.test', '+8801700001001', 'Active'),
(2, 'MST-002', 'Nadia', 'Islam', 'Avionics', 'staff02@aeronexus.test', '+8801700001002', 'Active'),
(3, 'MST-003', 'Fahim', 'Ahmed', 'Airframe', 'staff03@aeronexus.test', '+8801700001003', 'Active'),
(4, 'MST-004', 'Sadia', 'Akter', 'Hydraulic Systems', 'staff04@aeronexus.test', '+8801700001004', 'Active'),
(5, 'MST-005', 'Tanvir', 'Hasan', 'Electrical Systems', 'staff05@aeronexus.test', '+8801700001005', 'Active'),
(6, 'MST-006', 'Mim', 'Sultana', 'Aircraft Engines', 'staff06@aeronexus.test', '+8801700001006', 'Active'),
(7, 'MST-007', 'Rafi', 'Hossain', 'Landing Gear', 'staff07@aeronexus.test', '+8801700001007', 'Active'),
(8, 'MST-008', 'Tania', 'Khan', 'Avionics', 'staff08@aeronexus.test', '+8801700001008', 'Active'),
(9, 'MST-009', 'Sakib', 'Alam', 'Airframe', 'staff09@aeronexus.test', '+8801700001009', 'Active'),
(10, 'MST-010', 'Jannat', 'Chowdhury', 'Electrical Systems', 'staff10@aeronexus.test', '+8801700001010', 'Active'),
(11, 'MST-011', 'Imran', 'Kabir', 'Aircraft Engines', 'staff11@aeronexus.test', '+8801700001011', 'Active'),
(12, 'MST-012', 'Nusrat', 'Jahan', 'Hydraulic Systems', 'staff12@aeronexus.test', '+8801700001012', 'Active'),
(13, 'MST-013', 'Mahin', 'Uddin', 'Avionics', 'staff13@aeronexus.test', '+8801700001013', 'Active'),
(14, 'MST-014', 'Ayesha', 'Noor', 'Landing Gear', 'staff14@aeronexus.test', '+8801700001014', 'Active'),
(15, 'MST-015', 'Riad', 'Haque', 'Airframe', 'staff15@aeronexus.test', '+8801700001015', 'Active'),
(16, 'MST-016', 'Farzana', 'Mitu', 'Electrical Systems', 'staff16@aeronexus.test', '+8801700001016', 'Active'),
(17, 'MST-017', 'Shuvo', 'Das', 'Aircraft Engines', 'staff17@aeronexus.test', '+8801700001017', 'Active'),
(18, 'MST-018', 'Maliha', 'Sami', 'Avionics', 'staff18@aeronexus.test', '+8801700001018', 'Active'),
(19, 'MST-019', 'Nayeem', 'Roy', 'Hydraulic Systems', 'staff19@aeronexus.test', '+8801700001019', 'Active'),
(20, 'MST-020', 'Anika', 'Tasnim', 'Airframe', 'staff20@aeronexus.test', '+8801700001020', 'Active'),
(21, 'TEST-COMMIT-001', 'Commit', 'Tester', 'Transaction Testing', 'commit.test@aeronexus.local', '01700000001', 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `passenger`
--

DROP TABLE IF EXISTS `passenger`;
CREATE TABLE `passenger` (
  `Passenger_ID` int(10) UNSIGNED NOT NULL,
  `First_Name` varchar(60) NOT NULL,
  `Last_Name` varchar(60) NOT NULL,
  `Date_of_Birth` date NOT NULL,
  `Gender` enum('Male','Female','Other') DEFAULT NULL,
  `Nationality` varchar(60) DEFAULT NULL,
  `Passport_Number` varchar(30) DEFAULT NULL,
  `Passport_Expiry_Date` date DEFAULT NULL,
  `Email` varchar(150) DEFAULT NULL,
  `Phone` varchar(25) DEFAULT NULL,
  `Created_At` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `passenger`:
--

--
-- Dumping data for table `passenger`
--

INSERT INTO `passenger` (`Passenger_ID`, `First_Name`, `Last_Name`, `Date_of_Birth`, `Gender`, `Nationality`, `Passport_Number`, `Passport_Expiry_Date`, `Email`, `Phone`, `Created_At`) VALUES
(201, 'Passenger1', 'User1', '1985-10-28', 'Male', 'Indian', 'ANP20270001', '2030-01-31', 'passenger1@example.com', '+8801700000001', '2026-11-23 12:35:19'),
(202, 'Passenger2', 'User2', '1986-08-24', 'Female', 'Bangladeshi', 'ANP20270002', '2030-03-02', 'passenger2@example.com', '+8801700000002', '2026-11-23 12:35:19'),
(203, 'Passenger3', 'User3', '1987-06-20', 'Other', 'Indian', 'ANP20270003', '2030-04-01', 'passenger3@example.com', '+8801700000003', '2026-11-23 12:35:19'),
(204, 'Passenger4', 'User4', '1988-04-15', 'Female', 'Bangladeshi', 'ANP20270004', '2030-05-01', 'passenger4@example.com', '+8801700000004', '2026-11-23 12:35:19'),
(205, 'Passenger5', 'User5', '1989-02-09', 'Male', 'Indian', 'ANP20270005', '2030-05-31', 'passenger5@example.com', '+8801700000005', '2026-11-23 12:35:19'),
(206, 'Passenger6', 'User6', '1989-12-06', 'Other', 'Bangladeshi', 'ANP20270006', '2030-06-30', 'passenger6@example.com', '+8801700000006', '2026-11-23 12:35:19'),
(207, 'Passenger7', 'User7', '1990-10-02', 'Male', 'Indian', 'ANP20270007', '2030-07-30', 'passenger7@example.com', '+8801700000007', '2026-11-23 12:35:19'),
(208, 'Passenger8', 'User8', '1991-07-29', 'Female', 'Bangladeshi', 'ANP20270008', '2030-08-29', 'passenger8@example.com', '+8801700000008', '2026-11-23 12:35:19'),
(209, 'Passenger9', 'User9', '1992-05-24', 'Other', 'Indian', 'ANP20270009', '2030-09-28', 'passenger9@example.com', '+8801700000009', '2026-11-23 12:35:19'),
(210, 'Passenger10', 'User10', '1993-03-20', 'Female', 'Bangladeshi', 'ANP20270010', '2030-10-28', 'passenger10@example.com', '+8801700000010', '2026-11-23 12:35:19'),
(211, 'Passenger11', 'User11', '1994-01-14', 'Male', 'Indian', 'ANP20270011', '2030-11-27', 'passenger11@example.com', '+8801700000011', '2026-11-23 12:35:19'),
(212, 'Passenger12', 'User12', '1994-11-10', 'Other', 'Bangladeshi', 'ANP20270012', '2030-12-27', 'passenger12@example.com', '+8801700000012', '2026-11-23 12:35:19'),
(213, 'Passenger13', 'User13', '1995-09-06', 'Male', 'Indian', 'ANP20270013', '2031-01-26', 'passenger13@example.com', '+8801700000013', '2026-11-23 12:35:19'),
(214, 'Passenger14', 'User14', '1996-07-02', 'Female', 'Bangladeshi', 'ANP20270014', '2031-02-25', 'passenger14@example.com', '+8801700000014', '2026-11-23 12:35:19'),
(215, 'Passenger15', 'User15', '1997-04-28', 'Other', 'Indian', 'ANP20270015', '2031-03-27', 'passenger15@example.com', '+8801700000015', '2026-11-23 12:35:19'),
(216, 'Passenger16', 'User16', '1998-02-22', 'Female', 'Bangladeshi', 'ANP20270016', '2031-04-26', 'passenger16@example.com', '+8801700000016', '2026-11-23 12:35:19'),
(217, 'Passenger17', 'User17', '1998-12-19', 'Male', 'Indian', 'ANP20270017', '2031-05-26', 'passenger17@example.com', '+8801700000017', '2026-11-23 12:35:19'),
(218, 'Passenger18', 'User18', '1999-10-15', 'Other', 'Bangladeshi', 'ANP20270018', '2031-06-25', 'passenger18@example.com', '+8801700000018', '2026-11-23 12:35:19'),
(219, 'Passenger19', 'User19', '2000-08-10', 'Male', 'Indian', 'ANP20270019', '2031-07-25', 'passenger19@example.com', '+8801700000019', '2026-11-23 12:35:19'),
(220, 'Passenger20', 'User20', '2001-06-06', 'Female', 'Bangladeshi', 'ANP20270020', '2031-08-24', 'passenger20@example.com', '+8801700000020', '2026-11-23 12:35:19');

-- --------------------------------------------------------

--
-- Table structure for table `payment`
--

DROP TABLE IF EXISTS `payment`;
CREATE TABLE `payment` (
  `Payment_ID` int(10) UNSIGNED NOT NULL,
  `Booking_ID` int(10) UNSIGNED NOT NULL,
  `Transaction_Reference` varchar(100) NOT NULL,
  `Payment_Amount` decimal(12,2) NOT NULL,
  `Currency_Code` char(3) NOT NULL DEFAULT 'USD',
  `Payment_Method` enum('Cash','Card','Bank Transfer') NOT NULL,
  `Payment_Status` enum('Pending','Successful','Failed','Refunded') NOT NULL DEFAULT 'Pending',
  `Payment_Date` datetime DEFAULT NULL,
  `Processed_By` int(10) UNSIGNED DEFAULT NULL
) ;

--
-- RELATIONSHIPS FOR TABLE `payment`:
--   `Booking_ID`
--       `booking` -> `Booking_ID`
--   `Processed_By`
--       `system_user` -> `User_ID`
--

--
-- Dumping data for table `payment`
--

INSERT INTO `payment` (`Payment_ID`, `Booking_ID`, `Transaction_Reference`, `Payment_Amount`, `Currency_Code`, `Payment_Method`, `Payment_Status`, `Payment_Date`, `Processed_By`) VALUES
(1, 1, 'ANX-PAY-001', 250.00, 'USD', 'Card', 'Successful', '2026-11-23 12:46:03', NULL),
(2, 2, 'ANX-PAY-002', 275.00, 'USD', 'Bank Transfer', 'Successful', '2026-11-23 12:46:03', NULL),
(3, 3, 'ANX-PAY-003', 300.00, 'USD', 'Cash', 'Successful', '2026-11-23 12:46:03', NULL),
(4, 4, 'ANX-PAY-004', 325.00, 'USD', 'Card', 'Successful', '2026-11-23 12:46:03', NULL),
(5, 5, 'ANX-PAY-005', 350.00, 'USD', 'Bank Transfer', 'Successful', '2026-11-23 12:46:03', NULL),
(6, 6, 'ANX-PAY-006', 375.00, 'USD', 'Cash', 'Successful', '2026-11-23 12:46:03', NULL),
(7, 7, 'ANX-PAY-007', 400.00, 'USD', 'Card', 'Successful', '2026-11-23 12:46:03', NULL),
(8, 8, 'ANX-PAY-008', 425.00, 'USD', 'Bank Transfer', 'Successful', '2026-11-23 12:46:03', NULL),
(9, 9, 'ANX-PAY-009', 450.00, 'USD', 'Cash', 'Successful', '2026-11-23 12:46:03', NULL),
(10, 10, 'ANX-PAY-010', 475.00, 'USD', 'Card', 'Successful', '2026-11-23 12:46:03', NULL),
(11, 11, 'ANX-PAY-011', 500.00, 'USD', 'Bank Transfer', 'Successful', '2026-11-23 12:46:03', NULL),
(12, 12, 'ANX-PAY-012', 525.00, 'USD', 'Cash', 'Successful', '2026-11-23 12:46:03', NULL),
(13, 13, 'ANX-PAY-013', 550.00, 'USD', 'Card', 'Successful', '2026-11-23 12:46:03', NULL),
(14, 14, 'ANX-PAY-014', 575.00, 'USD', 'Bank Transfer', 'Successful', '2026-11-23 12:46:03', NULL),
(15, 15, 'ANX-PAY-015', 600.00, 'USD', 'Cash', 'Successful', '2026-11-23 12:46:03', NULL),
(16, 16, 'ANX-PAY-016', 625.00, 'USD', 'Card', 'Successful', '2026-11-23 12:46:03', NULL),
(17, 17, 'ANX-PAY-017', 650.00, 'USD', 'Bank Transfer', 'Successful', '2026-11-23 12:46:03', NULL),
(18, 18, 'ANX-PAY-018', 675.00, 'USD', 'Cash', 'Successful', '2026-11-23 12:46:03', NULL),
(19, 19, 'ANX-PAY-019', 700.00, 'USD', 'Card', 'Successful', '2026-11-23 12:46:03', NULL),
(20, 20, 'ANX-PAY-020', 725.00, 'USD', 'Bank Transfer', 'Successful', '2026-11-23 12:46:03', NULL);

--
-- Triggers `payment`
--
DROP TRIGGER IF EXISTS `trg_payment_after_update`;
DELIMITER $$
CREATE TRIGGER `trg_payment_after_update` AFTER UPDATE ON `payment` FOR EACH ROW BEGIN
    INSERT INTO Audit_Log (
        User_ID,
        Action_Type,
        Table_Name,
        Record_ID,
        Old_Value,
        New_Value,
        IP_Address
    )
    VALUES (
        NEW.Processed_By,
        'UPDATE',
        'Payment',
        CAST(NEW.Payment_ID AS CHAR),
        JSON_OBJECT(
            'Payment_Status', OLD.Payment_Status,
            'Payment_Amount', OLD.Payment_Amount
        ),
        JSON_OBJECT(
            'Payment_Status', NEW.Payment_Status,
            'Payment_Amount', NEW.Payment_Amount
        ),
        NULL
    );
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `permission`
--

DROP TABLE IF EXISTS `permission`;
CREATE TABLE `permission` (
  `Permission_ID` int(10) UNSIGNED NOT NULL,
  `Permission_Code` varchar(100) NOT NULL,
  `Permission_Name` varchar(120) NOT NULL,
  `Module_Name` varchar(80) NOT NULL,
  `Description` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `permission`:
--

--
-- Dumping data for table `permission`
--

INSERT INTO `permission` (`Permission_ID`, `Permission_Code`, `Permission_Name`, `Module_Name`, `Description`) VALUES
(1, 'SYSTEM_ADMIN_ACCESS', 'System Administration Access', 'System', 'Manage system settings and users'),
(2, 'AIRLINE_MANAGE_ACCESS', 'Manage Airlines', 'Airline', 'Create and manage airline records'),
(3, 'AIRPORT_MANAGE_ACCESS', 'Manage Airports', 'Airport', 'Manage airport information'),
(4, 'RESERVATION_MANAGE_ACCESS', 'Manage Reservations', 'Reservation', 'Create and manage bookings'),
(5, 'FINANCE_MANAGE_ACCESS', 'Manage Finance', 'Finance', 'Manage financial operations'),
(6, 'MAINTENANCE_MANAGE_ACCESS', 'Manage Maintenance', 'Maintenance', 'Manage maintenance records'),
(7, 'FLEET_VIEW_ACCESS', 'View Fleet', 'Fleet', 'View aircraft fleet information'),
(8, 'FLIGHT_MANAGE_ACCESS', 'Manage Flights', 'Flight', 'Manage flight schedules'),
(9, 'CREW_MANAGE_ACCESS', 'Manage Crew', 'Crew', 'Manage crew assignments'),
(10, 'GATE_MANAGE_ACCESS', 'Manage Gates', 'Gate', 'Manage gate allocations'),
(11, 'BAGGAGE_MANAGE_ACCESS', 'Manage Baggage', 'Baggage', 'Manage baggage records'),
(12, 'SUPPORT_VIEW_ACCESS', 'View Customer Support', 'Support', 'Access passenger support information'),
(13, 'AUDIT_VIEW_ACCESS', 'View Audit Logs', 'Audit', 'Review audit activities'),
(14, 'ANALYTICS_VIEW_ACCESS', 'View Analytics', 'Analytics', 'Access operational analytics'),
(15, 'COMPLIANCE_VIEW_ACCESS', 'View Compliance', 'Compliance', 'Review compliance information'),
(16, 'OPERATIONS_VIEW_ACCESS', 'View Operations', 'Operations', 'Access operations information'),
(17, 'MAINTENANCE_PLAN_ACCESS', 'Plan Maintenance', 'Maintenance', 'Plan aircraft maintenance activities'),
(18, 'BOOKING_SUPERVISE_ACCESS', 'Supervise Bookings', 'Reservation', 'Supervise booking operations'),
(19, 'PAYMENT_AUDIT_ACCESS', 'Audit Payments', 'Finance', 'Review payment transactions'),
(20, 'REPORT_VIEW_ACCESS', 'View Reports', 'Reports', 'Access read-only reports');

-- --------------------------------------------------------

--
-- Table structure for table `role`
--

DROP TABLE IF EXISTS `role`;
CREATE TABLE `role` (
  `Role_ID` int(10) UNSIGNED NOT NULL,
  `Role_Name` varchar(80) NOT NULL,
  `Description` varchar(255) DEFAULT NULL,
  `Role_Status` enum('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `role`:
--

--
-- Dumping data for table `role`
--

INSERT INTO `role` (`Role_ID`, `Role_Name`, `Description`, `Role_Status`) VALUES
(1, 'System Administrator', 'Manages system configuration and user access', 'Active'),
(2, 'Airline Manager', 'Manages airline operations', 'Active'),
(3, 'Airport Operations Manager', 'Oversees airport operations', 'Active'),
(4, 'Reservation Officer', 'Handles passenger reservations', 'Active'),
(5, 'Finance Officer', 'Manages payment and financial records', 'Active'),
(6, 'Maintenance Officer', 'Manages aircraft maintenance operations', 'Active'),
(7, 'Fleet Supervisor', 'Monitors aircraft fleet records', 'Active'),
(8, 'Flight Dispatcher', 'Coordinates flight schedules', 'Active'),
(9, 'Crew Manager', 'Manages flight crew assignments', 'Active'),
(10, 'Gate Coordinator', 'Coordinates airport gate allocation', 'Active'),
(11, 'Baggage Officer', 'Manages baggage handling records', 'Active'),
(12, 'Customer Support', 'Handles passenger support operations', 'Active'),
(13, 'Security Auditor', 'Reviews system security activities', 'Active'),
(14, 'Data Analyst', 'Reviews operational data and reports', 'Active'),
(15, 'Compliance Officer', 'Monitors operational compliance', 'Active'),
(16, 'Operations Supervisor', 'Supervises daily operations', 'Active'),
(17, 'Maintenance Planner', 'Plans aircraft maintenance activities', 'Active'),
(18, 'Booking Supervisor', 'Supervises booking operations', 'Active'),
(19, 'Payment Auditor', 'Reviews payment transactions', 'Active'),
(20, 'Read Only Analyst', 'Views authorized operational reports', 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `role_permission`
--

DROP TABLE IF EXISTS `role_permission`;
CREATE TABLE `role_permission` (
  `Role_ID` int(10) UNSIGNED NOT NULL,
  `Permission_ID` int(10) UNSIGNED NOT NULL,
  `Granted_At` datetime NOT NULL DEFAULT current_timestamp(),
  `Granted_By` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `role_permission`:
--   `Granted_By`
--       `system_user` -> `User_ID`
--   `Permission_ID`
--       `permission` -> `Permission_ID`
--   `Role_ID`
--       `role` -> `Role_ID`
--

--
-- Dumping data for table `role_permission`
--

INSERT INTO `role_permission` (`Role_ID`, `Permission_ID`, `Granted_At`, `Granted_By`) VALUES
(1, 1, '2026-11-23 12:51:45', NULL),
(2, 2, '2026-11-23 12:51:45', NULL),
(3, 3, '2026-11-23 12:51:45', NULL),
(4, 4, '2026-11-23 12:51:45', NULL),
(5, 5, '2026-11-23 12:51:45', NULL),
(6, 6, '2026-11-23 12:51:45', NULL),
(7, 7, '2026-11-23 12:51:45', NULL),
(8, 8, '2026-11-23 12:51:45', NULL),
(9, 9, '2026-11-23 12:51:45', NULL),
(10, 10, '2026-11-23 12:51:45', NULL),
(11, 11, '2026-11-23 12:51:45', NULL),
(12, 12, '2026-11-23 12:51:45', NULL),
(13, 13, '2026-11-23 12:51:45', NULL),
(14, 14, '2026-11-23 12:51:45', NULL),
(15, 15, '2026-11-23 12:51:45', NULL),
(16, 16, '2026-11-23 12:51:45', NULL),
(17, 17, '2026-11-23 12:51:45', NULL),
(18, 18, '2026-11-23 12:51:45', NULL),
(19, 19, '2026-11-23 12:51:45', NULL),
(20, 20, '2026-11-23 12:51:45', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `route`
--

DROP TABLE IF EXISTS `route`;
CREATE TABLE `route` (
  `Route_ID` int(10) UNSIGNED NOT NULL,
  `Origin_Airport_ID` int(10) UNSIGNED NOT NULL,
  `Destination_Airport_ID` int(10) UNSIGNED NOT NULL,
  `Distance_KM` decimal(10,2) NOT NULL,
  `Estimated_Duration_Minutes` smallint(5) UNSIGNED NOT NULL,
  `Route_Status` enum('Active','Inactive') NOT NULL DEFAULT 'Active'
) ;

--
-- RELATIONSHIPS FOR TABLE `route`:
--   `Destination_Airport_ID`
--       `airport` -> `Airport_ID`
--   `Origin_Airport_ID`
--       `airport` -> `Airport_ID`
--

--
-- Dumping data for table `route`
--

INSERT INTO `route` (`Route_ID`, `Origin_Airport_ID`, `Destination_Airport_ID`, `Distance_KM`, `Estimated_Duration_Minutes`, `Route_Status`) VALUES
(201, 201, 202, 115.00, 45, 'Active'),
(202, 202, 203, 130.00, 50, 'Active'),
(203, 203, 204, 145.00, 55, 'Active'),
(204, 204, 205, 160.00, 60, 'Active'),
(205, 205, 206, 175.00, 65, 'Active'),
(206, 206, 207, 190.00, 70, 'Active'),
(207, 207, 208, 205.00, 75, 'Active'),
(208, 208, 209, 220.00, 80, 'Active'),
(209, 209, 210, 235.00, 85, 'Active'),
(210, 210, 211, 250.00, 90, 'Active'),
(211, 211, 212, 265.00, 95, 'Active'),
(212, 212, 213, 280.00, 100, 'Active'),
(213, 213, 214, 295.00, 105, 'Active'),
(214, 214, 215, 310.00, 110, 'Active'),
(215, 215, 216, 325.00, 115, 'Active'),
(216, 216, 217, 340.00, 120, 'Active'),
(217, 217, 218, 355.00, 125, 'Active'),
(218, 218, 219, 370.00, 130, 'Active'),
(219, 219, 220, 385.00, 135, 'Active'),
(220, 220, 201, 400.00, 140, 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `seat`
--

DROP TABLE IF EXISTS `seat`;
CREATE TABLE `seat` (
  `Seat_ID` int(10) UNSIGNED NOT NULL,
  `Aircraft_ID` int(10) UNSIGNED NOT NULL,
  `Seat_Number` varchar(10) NOT NULL,
  `Cabin_Class` enum('Economy','Business','First') NOT NULL DEFAULT 'Economy',
  `Seat_Type` enum('Window','Middle','Aisle') NOT NULL,
  `Is_Exit_Row` tinyint(1) NOT NULL DEFAULT 0,
  `Seat_Status` enum('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `seat`:
--   `Aircraft_ID`
--       `aircraft` -> `Aircraft_ID`
--

--
-- Dumping data for table `seat`
--

INSERT INTO `seat` (`Seat_ID`, `Aircraft_ID`, `Seat_Number`, `Cabin_Class`, `Seat_Type`, `Is_Exit_Row`, `Seat_Status`) VALUES
(1, 201, '01A', 'Economy', 'Window', 0, 'Active'),
(2, 202, '01A', 'Economy', 'Window', 0, 'Active'),
(3, 203, '01A', 'Economy', 'Window', 0, 'Active'),
(4, 204, '01A', 'Economy', 'Window', 0, 'Active'),
(5, 205, '01A', 'Economy', 'Window', 0, 'Active'),
(6, 206, '01A', 'Economy', 'Window', 0, 'Active'),
(7, 207, '01A', 'Economy', 'Window', 0, 'Active'),
(8, 208, '01A', 'Economy', 'Window', 0, 'Active'),
(9, 209, '01A', 'Economy', 'Window', 0, 'Active'),
(10, 210, '01A', 'Economy', 'Window', 0, 'Active'),
(11, 211, '01A', 'Economy', 'Window', 0, 'Active'),
(12, 212, '01A', 'Economy', 'Window', 0, 'Active'),
(13, 213, '01A', 'Economy', 'Window', 0, 'Active'),
(14, 214, '01A', 'Economy', 'Window', 0, 'Active'),
(15, 215, '01A', 'Economy', 'Window', 0, 'Active'),
(16, 216, '01A', 'Economy', 'Window', 0, 'Active'),
(17, 217, '01A', 'Economy', 'Window', 0, 'Active'),
(18, 218, '01A', 'Economy', 'Window', 0, 'Active'),
(19, 219, '01A', 'Economy', 'Window', 0, 'Active'),
(20, 220, '01A', 'Economy', 'Window', 0, 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `seat_assignment`
--

DROP TABLE IF EXISTS `seat_assignment`;
CREATE TABLE `seat_assignment` (
  `Seat_Assignment_ID` int(10) UNSIGNED NOT NULL,
  `Booking_Passenger_ID` int(10) UNSIGNED NOT NULL,
  `Booking_ID` int(10) UNSIGNED NOT NULL,
  `Flight_ID` int(10) UNSIGNED NOT NULL,
  `Seat_ID` int(10) UNSIGNED NOT NULL,
  `Aircraft_ID` int(10) UNSIGNED NOT NULL,
  `Assigned_At` datetime NOT NULL DEFAULT current_timestamp(),
  `Assignment_Status` enum('Assigned','Confirmed','Cancelled') NOT NULL DEFAULT 'Assigned',
  `Active_Seat_ID` int(10) UNSIGNED GENERATED ALWAYS AS (case when `Assignment_Status` in ('Assigned','Confirmed') then `Seat_ID` else NULL end) STORED,
  `Active_Booking_Passenger_ID` int(10) UNSIGNED GENERATED ALWAYS AS (case when `Assignment_Status` in ('Assigned','Confirmed') then `Booking_Passenger_ID` else NULL end) STORED
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `seat_assignment`:
--   `Booking_ID`
--       `booking` -> `Booking_ID`
--   `Flight_ID`
--       `booking` -> `Flight_ID`
--   `Booking_Passenger_ID`
--       `booking_passenger` -> `Booking_Passenger_ID`
--   `Booking_ID`
--       `booking_passenger` -> `Booking_ID`
--   `Flight_ID`
--       `flight` -> `Flight_ID`
--   `Aircraft_ID`
--       `flight` -> `Aircraft_ID`
--   `Seat_ID`
--       `seat` -> `Seat_ID`
--   `Aircraft_ID`
--       `seat` -> `Aircraft_ID`
--

--
-- Dumping data for table `seat_assignment`
--

INSERT INTO `seat_assignment` (`Seat_Assignment_ID`, `Booking_Passenger_ID`, `Booking_ID`, `Flight_ID`, `Seat_ID`, `Aircraft_ID`, `Assigned_At`, `Assignment_Status`) VALUES
(1, 1, 1, 201, 1, 201, '2026-11-23 12:43:53', 'Confirmed'),
(2, 2, 2, 202, 2, 202, '2026-11-23 12:43:53', 'Confirmed'),
(3, 3, 3, 203, 3, 203, '2026-11-23 12:43:53', 'Confirmed'),
(4, 4, 4, 204, 4, 204, '2026-11-23 12:43:53', 'Confirmed'),
(5, 5, 5, 205, 5, 205, '2026-11-23 12:43:53', 'Confirmed'),
(6, 6, 6, 206, 6, 206, '2026-11-23 12:43:53', 'Confirmed'),
(7, 7, 7, 207, 7, 207, '2026-11-23 12:43:53', 'Confirmed'),
(8, 8, 8, 208, 8, 208, '2026-11-23 12:43:53', 'Confirmed'),
(9, 9, 9, 209, 9, 209, '2026-11-23 12:43:53', 'Confirmed'),
(10, 10, 10, 210, 10, 210, '2026-11-23 12:43:53', 'Confirmed'),
(11, 11, 11, 211, 11, 211, '2026-11-23 12:43:53', 'Confirmed'),
(12, 12, 12, 212, 12, 212, '2026-11-23 12:43:53', 'Confirmed'),
(13, 13, 13, 213, 13, 213, '2026-11-23 12:43:53', 'Confirmed'),
(14, 14, 14, 214, 14, 214, '2026-11-23 12:43:53', 'Confirmed'),
(15, 15, 15, 215, 15, 215, '2026-11-23 12:43:53', 'Confirmed'),
(16, 16, 16, 216, 16, 216, '2026-11-23 12:43:53', 'Confirmed'),
(17, 17, 17, 217, 17, 217, '2026-11-23 12:43:53', 'Confirmed'),
(18, 18, 18, 218, 18, 218, '2026-11-23 12:43:53', 'Confirmed'),
(19, 19, 19, 219, 19, 219, '2026-11-23 12:43:53', 'Confirmed'),
(20, 20, 20, 220, 20, 220, '2026-11-23 12:43:53', 'Confirmed');

-- --------------------------------------------------------

--
-- Table structure for table `system_user`
--

DROP TABLE IF EXISTS `system_user`;
CREATE TABLE `system_user` (
  `User_ID` int(10) UNSIGNED NOT NULL,
  `Username` varchar(60) NOT NULL,
  `Email` varchar(150) NOT NULL,
  `Password_Hash` varchar(255) NOT NULL,
  `Account_Status` enum('Active','Inactive','Locked') NOT NULL DEFAULT 'Active',
  `Created_At` datetime NOT NULL DEFAULT current_timestamp(),
  `Last_Login` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `system_user`:
--

--
-- Dumping data for table `system_user`
--

INSERT INTO `system_user` (`User_ID`, `Username`, `Email`, `Password_Hash`, `Account_Status`, `Created_At`, `Last_Login`) VALUES
(1, 'system_administrator', 'admin01@aeronexus.test', '$2y$10$vl16eXEcnw4LZ9XkUVgZS.DF1I1PUH8.gcMWrEhqxwanDTgzUtlt6', 'Active', '2026-11-23 12:50:06', '2026-11-23 21:37:11'),
(2, 'airline_manager', 'airline02@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(3, 'airport_operations_manager', 'airport03@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(4, 'reservation_officer', 'reservation04@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(5, 'finance_officer', 'finance05@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(6, 'maintenance_officer', 'maintenance06@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(7, 'fleet_supervisor', 'fleet07@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(8, 'flight_dispatcher', 'dispatch08@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(9, 'crew_manager', 'crew09@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(10, 'gate_coordinator', 'gate10@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(11, 'baggage_officer', 'baggage11@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(12, 'customer_support', 'support12@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(13, 'security_auditor', 'security13@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(14, 'data_analyst', 'analyst14@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(15, 'compliance_officer', 'compliance15@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(16, 'operations_supervisor', 'operations16@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(17, 'maintenance_planner', 'planner17@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(18, 'booking_supervisor', 'booking18@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(19, 'payment_auditor', 'payment19@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL),
(20, 'read_only_analyst', 'readonly20@aeronexus.test', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi', 'Active', '2026-11-23 12:50:06', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `terminal`
--

DROP TABLE IF EXISTS `terminal`;
CREATE TABLE `terminal` (
  `Terminal_ID` int(10) UNSIGNED NOT NULL,
  `Airport_ID` int(10) UNSIGNED NOT NULL,
  `Terminal_Code` varchar(15) NOT NULL,
  `Terminal_Name` varchar(100) DEFAULT NULL,
  `Terminal_Type` enum('Domestic','International','Mixed') NOT NULL,
  `Terminal_Status` enum('Active','Inactive') NOT NULL DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `terminal`:
--   `Airport_ID`
--       `airport` -> `Airport_ID`
--

--
-- Dumping data for table `terminal`
--

INSERT INTO `terminal` (`Terminal_ID`, `Airport_ID`, `Terminal_Code`, `Terminal_Name`, `Terminal_Type`, `Terminal_Status`) VALUES
(201, 201, 'T01', 'Terminal 1', 'Mixed', 'Active'),
(202, 202, 'T02', 'Terminal 2', 'Mixed', 'Active'),
(203, 203, 'T03', 'Terminal 3', 'Mixed', 'Active'),
(204, 204, 'T04', 'Terminal 4', 'Mixed', 'Active'),
(205, 205, 'T05', 'Terminal 5', 'Mixed', 'Active'),
(206, 206, 'T06', 'Terminal 6', 'Mixed', 'Active'),
(207, 207, 'T07', 'Terminal 7', 'Mixed', 'Active'),
(208, 208, 'T08', 'Terminal 8', 'Mixed', 'Active'),
(209, 209, 'T09', 'Terminal 9', 'Mixed', 'Active'),
(210, 210, 'T10', 'Terminal 10', 'Mixed', 'Active'),
(211, 211, 'T11', 'Terminal 11', 'Mixed', 'Active'),
(212, 212, 'T12', 'Terminal 12', 'Mixed', 'Active'),
(213, 213, 'T13', 'Terminal 13', 'Mixed', 'Active'),
(214, 214, 'T14', 'Terminal 14', 'Mixed', 'Active'),
(215, 215, 'T15', 'Terminal 15', 'Mixed', 'Active'),
(216, 216, 'T16', 'Terminal 16', 'Mixed', 'Active'),
(217, 217, 'T17', 'Terminal 17', 'Mixed', 'Active'),
(218, 218, 'T18', 'Terminal 18', 'Mixed', 'Active'),
(219, 219, 'T19', 'Terminal 19', 'Mixed', 'Active'),
(220, 220, 'T20', 'Terminal 20', 'Mixed', 'Active');

-- --------------------------------------------------------

--
-- Table structure for table `user_role`
--

DROP TABLE IF EXISTS `user_role`;
CREATE TABLE `user_role` (
  `User_ID` int(10) UNSIGNED NOT NULL,
  `Role_ID` int(10) UNSIGNED NOT NULL,
  `Assigned_At` datetime NOT NULL DEFAULT current_timestamp(),
  `Assigned_By` int(10) UNSIGNED DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- RELATIONSHIPS FOR TABLE `user_role`:
--   `Assigned_By`
--       `system_user` -> `User_ID`
--   `Role_ID`
--       `role` -> `Role_ID`
--   `User_ID`
--       `system_user` -> `User_ID`
--

--
-- Dumping data for table `user_role`
--

INSERT INTO `user_role` (`User_ID`, `Role_ID`, `Assigned_At`, `Assigned_By`) VALUES
(1, 1, '2026-11-23 12:50:06', NULL),
(2, 2, '2026-11-23 12:50:06', NULL),
(3, 3, '2026-11-23 12:50:06', NULL),
(4, 4, '2026-11-23 12:50:06', NULL),
(5, 5, '2026-11-23 12:50:06', NULL),
(6, 6, '2026-11-23 12:50:06', NULL),
(7, 7, '2026-11-23 12:50:06', NULL),
(8, 8, '2026-11-23 12:50:06', NULL),
(9, 9, '2026-11-23 12:50:06', NULL),
(10, 10, '2026-11-23 12:50:06', NULL),
(11, 11, '2026-11-23 12:50:06', NULL),
(12, 12, '2026-11-23 12:50:06', NULL),
(13, 13, '2026-11-23 12:50:06', NULL),
(14, 14, '2026-11-23 12:50:06', NULL),
(15, 15, '2026-11-23 12:50:06', NULL),
(16, 16, '2026-11-23 12:50:06', NULL),
(17, 17, '2026-11-23 12:50:06', NULL),
(18, 18, '2026-11-23 12:50:06', NULL),
(19, 19, '2026-11-23 12:50:06', NULL),
(20, 20, '2026-11-23 12:50:06', NULL);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_aircraft_maintenance_overview`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_aircraft_maintenance_overview`;
CREATE TABLE `vw_aircraft_maintenance_overview` (
`Maintenance_ID` int(10) unsigned
,`Registration_Number` varchar(20)
,`Aircraft_Model` varchar(100)
,`Maintenance_Type` varchar(80)
,`Maintenance_Title` varchar(150)
,`Start_Date` datetime
,`Expected_End_Date` datetime
,`Actual_End_Date` datetime
,`Maintenance_Status` enum('Scheduled','In Progress','Completed','Cancelled')
,`Maintenance_Cost` decimal(12,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_booking_passenger_overview`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_booking_passenger_overview`;
CREATE TABLE `vw_booking_passenger_overview` (
`Booking_ID` int(10) unsigned
,`Booking_Reference` varchar(20)
,`Booking_Date` datetime
,`Booking_Status` enum('Pending','Confirmed','Cancelled')
,`Total_Amount` decimal(12,2)
,`Currency_Code` char(3)
,`Flight_Number` varchar(15)
,`Passenger_ID` int(10) unsigned
,`Passenger_Name` varchar(121)
,`Passenger_Type` enum('Adult','Child','Infant')
,`Passenger_Fare` decimal(12,2)
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_flight_crew_overview`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_flight_crew_overview`;
CREATE TABLE `vw_flight_crew_overview` (
`Flight_Number` varchar(15)
,`Crew_Name` varchar(121)
,`Employee_Number` varchar(30)
,`Crew_Type` enum('Pilot','Cabin Crew')
,`Duty_Role` enum('Captain','First Officer','Cabin Crew')
,`Assignment_Status` enum('Assigned','Confirmed','Cancelled')
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_flight_overview`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_flight_overview`;
CREATE TABLE `vw_flight_overview` (
`Flight_ID` int(10) unsigned
,`Flight_Number` varchar(15)
,`Origin_Airport` varchar(150)
,`Destination_Airport` varchar(150)
,`Scheduled_Departure` datetime
,`Scheduled_Arrival` datetime
,`Registration_Number` varchar(20)
,`Aircraft_Model` varchar(100)
,`Flight_Status` enum('Scheduled','Boarding','Departed','Arrived','Cancelled','Delayed')
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_gate_allocation_overview`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_gate_allocation_overview`;
CREATE TABLE `vw_gate_allocation_overview` (
`Allocation_ID` int(10) unsigned
,`Flight_Number` varchar(15)
,`Airport_Name` varchar(150)
,`Terminal_Code` varchar(15)
,`Gate_Number` varchar(15)
,`Allocation_Start` datetime
,`Allocation_End` datetime
,`Allocation_Status` enum('Scheduled','Active','Completed','Cancelled')
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_maintenance_staff_overview`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_maintenance_staff_overview`;
CREATE TABLE `vw_maintenance_staff_overview` (
`Maintenance_ID` int(10) unsigned
,`Maintenance_Title` varchar(150)
,`Registration_Number` varchar(20)
,`Employee_Number` varchar(30)
,`Staff_Name` varchar(121)
,`Specialization` varchar(100)
,`Responsibility` varchar(150)
,`Assignment_Status` enum('Assigned','In Progress','Completed','Cancelled')
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_passenger_baggage_overview`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_passenger_baggage_overview`;
CREATE TABLE `vw_passenger_baggage_overview` (
`Baggage_ID` int(10) unsigned
,`Baggage_Tag` varchar(50)
,`Passenger_Name` varchar(121)
,`Weight_KG` decimal(7,2)
,`Baggage_Type` enum('Checked','Special')
,`Baggage_Status` enum('Checked-in','Loaded','In-Transit','Delivered','Lost')
,`Checked_In_At` datetime
,`Delivered_At` datetime
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_payment_overview`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_payment_overview`;
CREATE TABLE `vw_payment_overview` (
`Payment_ID` int(10) unsigned
,`Booking_Reference` varchar(20)
,`Flight_Number` varchar(15)
,`Transaction_Reference` varchar(100)
,`Payment_Amount` decimal(12,2)
,`Currency_Code` char(3)
,`Payment_Method` enum('Cash','Card','Bank Transfer')
,`Payment_Status` enum('Pending','Successful','Failed','Refunded')
,`Payment_Date` datetime
);

-- --------------------------------------------------------

--
-- Stand-in structure for view `vw_user_role_overview`
-- (See below for the actual view)
--
DROP VIEW IF EXISTS `vw_user_role_overview`;
CREATE TABLE `vw_user_role_overview` (
`User_ID` int(10) unsigned
,`Username` varchar(60)
,`Email` varchar(150)
,`Account_Status` enum('Active','Inactive','Locked')
,`Role_Name` varchar(80)
,`Role_Status` enum('Active','Inactive')
);

-- --------------------------------------------------------

--
-- Structure for view `vw_aircraft_maintenance_overview`
--
DROP TABLE IF EXISTS `vw_aircraft_maintenance_overview`;

DROP VIEW IF EXISTS `vw_aircraft_maintenance_overview`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_aircraft_maintenance_overview`  AS SELECT `mr`.`Maintenance_ID` AS `Maintenance_ID`, `a`.`Registration_Number` AS `Registration_Number`, `a`.`Aircraft_Model` AS `Aircraft_Model`, `mr`.`Maintenance_Type` AS `Maintenance_Type`, `mr`.`Maintenance_Title` AS `Maintenance_Title`, `mr`.`Start_Date` AS `Start_Date`, `mr`.`Expected_End_Date` AS `Expected_End_Date`, `mr`.`Actual_End_Date` AS `Actual_End_Date`, `mr`.`Maintenance_Status` AS `Maintenance_Status`, `mr`.`Maintenance_Cost` AS `Maintenance_Cost` FROM (`maintenance_record` `mr` join `aircraft` `a` on(`mr`.`Aircraft_ID` = `a`.`Aircraft_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_booking_passenger_overview`
--
DROP TABLE IF EXISTS `vw_booking_passenger_overview`;

DROP VIEW IF EXISTS `vw_booking_passenger_overview`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_booking_passenger_overview`  AS SELECT `b`.`Booking_ID` AS `Booking_ID`, `b`.`Booking_Reference` AS `Booking_Reference`, `b`.`Booking_Date` AS `Booking_Date`, `b`.`Booking_Status` AS `Booking_Status`, `b`.`Total_Amount` AS `Total_Amount`, `b`.`Currency_Code` AS `Currency_Code`, `f`.`Flight_Number` AS `Flight_Number`, `p`.`Passenger_ID` AS `Passenger_ID`, concat(`p`.`First_Name`,' ',`p`.`Last_Name`) AS `Passenger_Name`, `bp`.`Passenger_Type` AS `Passenger_Type`, `bp`.`Passenger_Fare` AS `Passenger_Fare` FROM (((`booking` `b` join `flight` `f` on(`b`.`Flight_ID` = `f`.`Flight_ID`)) join `booking_passenger` `bp` on(`b`.`Booking_ID` = `bp`.`Booking_ID`)) join `passenger` `p` on(`bp`.`Passenger_ID` = `p`.`Passenger_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_flight_crew_overview`
--
DROP TABLE IF EXISTS `vw_flight_crew_overview`;

DROP VIEW IF EXISTS `vw_flight_crew_overview`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_flight_crew_overview`  AS SELECT `f`.`Flight_Number` AS `Flight_Number`, concat(`c`.`First_Name`,' ',`c`.`Last_Name`) AS `Crew_Name`, `c`.`Employee_Number` AS `Employee_Number`, `c`.`Crew_Type` AS `Crew_Type`, `fc`.`Duty_Role` AS `Duty_Role`, `fc`.`Assignment_Status` AS `Assignment_Status` FROM ((`flight_crew` `fc` join `flight` `f` on(`fc`.`Flight_ID` = `f`.`Flight_ID`)) join `crew` `c` on(`fc`.`Crew_ID` = `c`.`Crew_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_flight_overview`
--
DROP TABLE IF EXISTS `vw_flight_overview`;

DROP VIEW IF EXISTS `vw_flight_overview`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_flight_overview`  AS SELECT `f`.`Flight_ID` AS `Flight_ID`, `f`.`Flight_Number` AS `Flight_Number`, `ao`.`Airport_Name` AS `Origin_Airport`, `ad`.`Airport_Name` AS `Destination_Airport`, `f`.`Scheduled_Departure` AS `Scheduled_Departure`, `f`.`Scheduled_Arrival` AS `Scheduled_Arrival`, `a`.`Registration_Number` AS `Registration_Number`, `a`.`Aircraft_Model` AS `Aircraft_Model`, `f`.`Flight_Status` AS `Flight_Status` FROM ((((`flight` `f` join `route` `r` on(`f`.`Route_ID` = `r`.`Route_ID`)) join `airport` `ao` on(`r`.`Origin_Airport_ID` = `ao`.`Airport_ID`)) join `airport` `ad` on(`r`.`Destination_Airport_ID` = `ad`.`Airport_ID`)) join `aircraft` `a` on(`f`.`Aircraft_ID` = `a`.`Aircraft_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_gate_allocation_overview`
--
DROP TABLE IF EXISTS `vw_gate_allocation_overview`;

DROP VIEW IF EXISTS `vw_gate_allocation_overview`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_gate_allocation_overview`  AS SELECT `ga`.`Allocation_ID` AS `Allocation_ID`, `f`.`Flight_Number` AS `Flight_Number`, `ao`.`Airport_Name` AS `Airport_Name`, `t`.`Terminal_Code` AS `Terminal_Code`, `g`.`Gate_Number` AS `Gate_Number`, `ga`.`Allocation_Start` AS `Allocation_Start`, `ga`.`Allocation_End` AS `Allocation_End`, `ga`.`Allocation_Status` AS `Allocation_Status` FROM ((((`gate_allocation` `ga` join `flight` `f` on(`ga`.`Flight_ID` = `f`.`Flight_ID`)) join `gate` `g` on(`ga`.`Gate_ID` = `g`.`Gate_ID`)) join `terminal` `t` on(`g`.`Terminal_ID` = `t`.`Terminal_ID`)) join `airport` `ao` on(`t`.`Airport_ID` = `ao`.`Airport_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_maintenance_staff_overview`
--
DROP TABLE IF EXISTS `vw_maintenance_staff_overview`;

DROP VIEW IF EXISTS `vw_maintenance_staff_overview`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_maintenance_staff_overview`  AS SELECT `mr`.`Maintenance_ID` AS `Maintenance_ID`, `mr`.`Maintenance_Title` AS `Maintenance_Title`, `a`.`Registration_Number` AS `Registration_Number`, `ms`.`Employee_Number` AS `Employee_Number`, concat(`ms`.`First_Name`,' ',`ms`.`Last_Name`) AS `Staff_Name`, `ms`.`Specialization` AS `Specialization`, `ma`.`Responsibility` AS `Responsibility`, `ma`.`Assignment_Status` AS `Assignment_Status` FROM (((`maintenance_assignment` `ma` join `maintenance_record` `mr` on(`ma`.`Maintenance_ID` = `mr`.`Maintenance_ID`)) join `maintenance_staff` `ms` on(`ma`.`Staff_ID` = `ms`.`Staff_ID`)) join `aircraft` `a` on(`mr`.`Aircraft_ID` = `a`.`Aircraft_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_passenger_baggage_overview`
--
DROP TABLE IF EXISTS `vw_passenger_baggage_overview`;

DROP VIEW IF EXISTS `vw_passenger_baggage_overview`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_passenger_baggage_overview`  AS SELECT `b`.`Baggage_ID` AS `Baggage_ID`, `b`.`Baggage_Tag` AS `Baggage_Tag`, concat(`p`.`First_Name`,' ',`p`.`Last_Name`) AS `Passenger_Name`, `b`.`Weight_KG` AS `Weight_KG`, `b`.`Baggage_Type` AS `Baggage_Type`, `b`.`Baggage_Status` AS `Baggage_Status`, `b`.`Checked_In_At` AS `Checked_In_At`, `b`.`Delivered_At` AS `Delivered_At` FROM ((`baggage` `b` join `booking_passenger` `bp` on(`b`.`Booking_Passenger_ID` = `bp`.`Booking_Passenger_ID`)) join `passenger` `p` on(`bp`.`Passenger_ID` = `p`.`Passenger_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_payment_overview`
--
DROP TABLE IF EXISTS `vw_payment_overview`;

DROP VIEW IF EXISTS `vw_payment_overview`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_payment_overview`  AS SELECT `p`.`Payment_ID` AS `Payment_ID`, `b`.`Booking_Reference` AS `Booking_Reference`, `f`.`Flight_Number` AS `Flight_Number`, `p`.`Transaction_Reference` AS `Transaction_Reference`, `p`.`Payment_Amount` AS `Payment_Amount`, `p`.`Currency_Code` AS `Currency_Code`, `p`.`Payment_Method` AS `Payment_Method`, `p`.`Payment_Status` AS `Payment_Status`, `p`.`Payment_Date` AS `Payment_Date` FROM ((`payment` `p` join `booking` `b` on(`p`.`Booking_ID` = `b`.`Booking_ID`)) join `flight` `f` on(`b`.`Flight_ID` = `f`.`Flight_ID`)) ;

-- --------------------------------------------------------

--
-- Structure for view `vw_user_role_overview`
--
DROP TABLE IF EXISTS `vw_user_role_overview`;

DROP VIEW IF EXISTS `vw_user_role_overview`;
CREATE ALGORITHM=UNDEFINED SQL SECURITY DEFINER VIEW `vw_user_role_overview`  AS SELECT `su`.`User_ID` AS `User_ID`, `su`.`Username` AS `Username`, `su`.`Email` AS `Email`, `su`.`Account_Status` AS `Account_Status`, `r`.`Role_Name` AS `Role_Name`, `r`.`Role_Status` AS `Role_Status` FROM ((`user_role` `ur` join `system_user` `su` on(`ur`.`User_ID` = `su`.`User_ID`)) join `role` `r` on(`ur`.`Role_ID` = `r`.`Role_ID`)) ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `aircraft`
--
ALTER TABLE `aircraft`
  ADD PRIMARY KEY (`Aircraft_ID`),
  ADD UNIQUE KEY `Registration_Number` (`Registration_Number`),
  ADD KEY `fk_aircraft_airline` (`Airline_ID`);

--
-- Indexes for table `airline`
--
ALTER TABLE `airline`
  ADD PRIMARY KEY (`Airline_ID`),
  ADD UNIQUE KEY `IATA_Code` (`IATA_Code`),
  ADD UNIQUE KEY `ICAO_Code` (`ICAO_Code`);

--
-- Indexes for table `airport`
--
ALTER TABLE `airport`
  ADD PRIMARY KEY (`Airport_ID`),
  ADD UNIQUE KEY `IATA_Code` (`IATA_Code`),
  ADD UNIQUE KEY `ICAO_Code` (`ICAO_Code`);

--
-- Indexes for table `audit_log`
--
ALTER TABLE `audit_log`
  ADD PRIMARY KEY (`Audit_ID`),
  ADD KEY `idx_audit_user` (`User_ID`),
  ADD KEY `idx_audit_timestamp` (`Action_Timestamp`),
  ADD KEY `idx_audit_table_record` (`Table_Name`,`Record_ID`);

--
-- Indexes for table `baggage`
--
ALTER TABLE `baggage`
  ADD PRIMARY KEY (`Baggage_ID`),
  ADD UNIQUE KEY `Baggage_Tag` (`Baggage_Tag`),
  ADD KEY `idx_baggage_passenger` (`Booking_Passenger_ID`),
  ADD KEY `idx_baggage_status` (`Baggage_Status`);

--
-- Indexes for table `booking`
--
ALTER TABLE `booking`
  ADD PRIMARY KEY (`Booking_ID`),
  ADD UNIQUE KEY `Booking_Reference` (`Booking_Reference`),
  ADD UNIQUE KEY `uq_booking_id_flight` (`Booking_ID`,`Flight_ID`),
  ADD KEY `idx_booking_flight` (`Flight_ID`),
  ADD KEY `idx_booking_date` (`Booking_Date`),
  ADD KEY `fk_booking_creator` (`Created_By`);

--
-- Indexes for table `booking_passenger`
--
ALTER TABLE `booking_passenger`
  ADD PRIMARY KEY (`Booking_Passenger_ID`),
  ADD UNIQUE KEY `uq_booking_passenger` (`Booking_ID`,`Passenger_ID`),
  ADD UNIQUE KEY `uq_bp_id_booking` (`Booking_Passenger_ID`,`Booking_ID`),
  ADD KEY `idx_booking_passenger_person` (`Passenger_ID`);

--
-- Indexes for table `crew`
--
ALTER TABLE `crew`
  ADD PRIMARY KEY (`Crew_ID`),
  ADD UNIQUE KEY `Employee_Number` (`Employee_Number`),
  ADD UNIQUE KEY `License_Number` (`License_Number`),
  ADD UNIQUE KEY `Contact_Email` (`Contact_Email`),
  ADD KEY `fk_crew_airline` (`Airline_ID`);

--
-- Indexes for table `flight`
--
ALTER TABLE `flight`
  ADD PRIMARY KEY (`Flight_ID`),
  ADD UNIQUE KEY `uq_flight_id_aircraft` (`Flight_ID`,`Aircraft_ID`),
  ADD KEY `fk_flight_route` (`Route_ID`),
  ADD KEY `idx_flight_departure` (`Scheduled_Departure`),
  ADD KEY `idx_flight_aircraft` (`Aircraft_ID`,`Scheduled_Departure`);

--
-- Indexes for table `flight_crew`
--
ALTER TABLE `flight_crew`
  ADD PRIMARY KEY (`Flight_Crew_ID`),
  ADD UNIQUE KEY `uq_flight_crew` (`Flight_ID`,`Crew_ID`),
  ADD KEY `idx_crew_flight` (`Crew_ID`,`Flight_ID`);

--
-- Indexes for table `gate`
--
ALTER TABLE `gate`
  ADD PRIMARY KEY (`Gate_ID`),
  ADD UNIQUE KEY `uq_gate_terminal_number` (`Terminal_ID`,`Gate_Number`);

--
-- Indexes for table `gate_allocation`
--
ALTER TABLE `gate_allocation`
  ADD PRIMARY KEY (`Allocation_ID`),
  ADD KEY `idx_gate_schedule` (`Gate_ID`,`Allocation_Start`,`Allocation_End`),
  ADD KEY `idx_flight_allocation` (`Flight_ID`);

--
-- Indexes for table `maintenance_assignment`
--
ALTER TABLE `maintenance_assignment`
  ADD PRIMARY KEY (`Assignment_ID`),
  ADD UNIQUE KEY `uq_maintenance_staff` (`Maintenance_ID`,`Staff_ID`),
  ADD KEY `idx_maintenance_staff` (`Staff_ID`);

--
-- Indexes for table `maintenance_record`
--
ALTER TABLE `maintenance_record`
  ADD PRIMARY KEY (`Maintenance_ID`),
  ADD KEY `fk_maintenance_creator` (`Created_By`),
  ADD KEY `idx_maintenance_aircraft` (`Aircraft_ID`),
  ADD KEY `idx_maintenance_status` (`Maintenance_Status`),
  ADD KEY `idx_maintenance_aircraft_date` (`Aircraft_ID`,`Start_Date`);

--
-- Indexes for table `maintenance_staff`
--
ALTER TABLE `maintenance_staff`
  ADD PRIMARY KEY (`Staff_ID`),
  ADD UNIQUE KEY `Employee_Number` (`Employee_Number`),
  ADD UNIQUE KEY `Contact_Email` (`Contact_Email`);

--
-- Indexes for table `passenger`
--
ALTER TABLE `passenger`
  ADD PRIMARY KEY (`Passenger_ID`),
  ADD KEY `idx_passenger_name` (`Last_Name`,`First_Name`),
  ADD KEY `idx_passenger_passport` (`Passport_Number`);

--
-- Indexes for table `payment`
--
ALTER TABLE `payment`
  ADD PRIMARY KEY (`Payment_ID`),
  ADD UNIQUE KEY `Transaction_Reference` (`Transaction_Reference`),
  ADD KEY `fk_payment_user` (`Processed_By`),
  ADD KEY `idx_payment_booking` (`Booking_ID`),
  ADD KEY `idx_payment_status` (`Payment_Status`),
  ADD KEY `idx_payment_booking_date` (`Booking_ID`,`Payment_Date`);

--
-- Indexes for table `permission`
--
ALTER TABLE `permission`
  ADD PRIMARY KEY (`Permission_ID`),
  ADD UNIQUE KEY `Permission_Code` (`Permission_Code`);

--
-- Indexes for table `role`
--
ALTER TABLE `role`
  ADD PRIMARY KEY (`Role_ID`),
  ADD UNIQUE KEY `Role_Name` (`Role_Name`);

--
-- Indexes for table `role_permission`
--
ALTER TABLE `role_permission`
  ADD PRIMARY KEY (`Role_ID`,`Permission_ID`),
  ADD KEY `fk_role_permission_permission` (`Permission_ID`),
  ADD KEY `fk_role_permission_granter` (`Granted_By`);

--
-- Indexes for table `route`
--
ALTER TABLE `route`
  ADD PRIMARY KEY (`Route_ID`),
  ADD KEY `fk_route_origin` (`Origin_Airport_ID`),
  ADD KEY `fk_route_destination` (`Destination_Airport_ID`);

--
-- Indexes for table `seat`
--
ALTER TABLE `seat`
  ADD PRIMARY KEY (`Seat_ID`),
  ADD UNIQUE KEY `uq_aircraft_seat` (`Aircraft_ID`,`Seat_Number`),
  ADD UNIQUE KEY `uq_seat_aircraft` (`Seat_ID`,`Aircraft_ID`);

--
-- Indexes for table `seat_assignment`
--
ALTER TABLE `seat_assignment`
  ADD PRIMARY KEY (`Seat_Assignment_ID`),
  ADD UNIQUE KEY `uq_active_flight_seat` (`Flight_ID`,`Active_Seat_ID`),
  ADD UNIQUE KEY `uq_active_flight_passenger` (`Flight_ID`,`Active_Booking_Passenger_ID`),
  ADD KEY `fk_assignment_booking_passenger` (`Booking_Passenger_ID`,`Booking_ID`),
  ADD KEY `fk_assignment_booking_flight` (`Booking_ID`,`Flight_ID`),
  ADD KEY `fk_assignment_flight_aircraft` (`Flight_ID`,`Aircraft_ID`),
  ADD KEY `fk_assignment_seat_aircraft` (`Seat_ID`,`Aircraft_ID`),
  ADD KEY `idx_assignment_booking` (`Booking_ID`),
  ADD KEY `idx_assignment_seat` (`Seat_ID`);

--
-- Indexes for table `system_user`
--
ALTER TABLE `system_user`
  ADD PRIMARY KEY (`User_ID`),
  ADD UNIQUE KEY `Username` (`Username`),
  ADD UNIQUE KEY `Email` (`Email`);

--
-- Indexes for table `terminal`
--
ALTER TABLE `terminal`
  ADD PRIMARY KEY (`Terminal_ID`),
  ADD UNIQUE KEY `uq_terminal_airport_code` (`Airport_ID`,`Terminal_Code`);

--
-- Indexes for table `user_role`
--
ALTER TABLE `user_role`
  ADD PRIMARY KEY (`User_ID`,`Role_ID`),
  ADD KEY `fk_user_role_role` (`Role_ID`),
  ADD KEY `fk_user_role_assigner` (`Assigned_By`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `aircraft`
--
ALTER TABLE `aircraft`
  MODIFY `Aircraft_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `airline`
--
ALTER TABLE `airline`
  MODIFY `Airline_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=221;

--
-- AUTO_INCREMENT for table `airport`
--
ALTER TABLE `airport`
  MODIFY `Airport_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `audit_log`
--
ALTER TABLE `audit_log`
  MODIFY `Audit_ID` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `baggage`
--
ALTER TABLE `baggage`
  MODIFY `Baggage_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `booking`
--
ALTER TABLE `booking`
  MODIFY `Booking_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `booking_passenger`
--
ALTER TABLE `booking_passenger`
  MODIFY `Booking_Passenger_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `crew`
--
ALTER TABLE `crew`
  MODIFY `Crew_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=221;

--
-- AUTO_INCREMENT for table `flight`
--
ALTER TABLE `flight`
  MODIFY `Flight_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `flight_crew`
--
ALTER TABLE `flight_crew`
  MODIFY `Flight_Crew_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `gate`
--
ALTER TABLE `gate`
  MODIFY `Gate_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=221;

--
-- AUTO_INCREMENT for table `gate_allocation`
--
ALTER TABLE `gate_allocation`
  MODIFY `Allocation_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `maintenance_assignment`
--
ALTER TABLE `maintenance_assignment`
  MODIFY `Assignment_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `maintenance_record`
--
ALTER TABLE `maintenance_record`
  MODIFY `Maintenance_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `maintenance_staff`
--
ALTER TABLE `maintenance_staff`
  MODIFY `Staff_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- AUTO_INCREMENT for table `passenger`
--
ALTER TABLE `passenger`
  MODIFY `Passenger_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=221;

--
-- AUTO_INCREMENT for table `payment`
--
ALTER TABLE `payment`
  MODIFY `Payment_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `permission`
--
ALTER TABLE `permission`
  MODIFY `Permission_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `role`
--
ALTER TABLE `role`
  MODIFY `Role_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `route`
--
ALTER TABLE `route`
  MODIFY `Route_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `seat`
--
ALTER TABLE `seat`
  MODIFY `Seat_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `seat_assignment`
--
ALTER TABLE `seat_assignment`
  MODIFY `Seat_Assignment_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- AUTO_INCREMENT for table `system_user`
--
ALTER TABLE `system_user`
  MODIFY `User_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=21;

--
-- AUTO_INCREMENT for table `terminal`
--
ALTER TABLE `terminal`
  MODIFY `Terminal_ID` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=221;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `aircraft`
--
ALTER TABLE `aircraft`
  ADD CONSTRAINT `fk_aircraft_airline` FOREIGN KEY (`Airline_ID`) REFERENCES `airline` (`Airline_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `audit_log`
--
ALTER TABLE `audit_log`
  ADD CONSTRAINT `fk_audit_user` FOREIGN KEY (`User_ID`) REFERENCES `system_user` (`User_ID`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `baggage`
--
ALTER TABLE `baggage`
  ADD CONSTRAINT `fk_baggage_passenger` FOREIGN KEY (`Booking_Passenger_ID`) REFERENCES `booking_passenger` (`Booking_Passenger_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `booking`
--
ALTER TABLE `booking`
  ADD CONSTRAINT `fk_booking_creator` FOREIGN KEY (`Created_By`) REFERENCES `system_user` (`User_ID`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_booking_flight` FOREIGN KEY (`Flight_ID`) REFERENCES `flight` (`Flight_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `booking_passenger`
--
ALTER TABLE `booking_passenger`
  ADD CONSTRAINT `fk_booking_passenger_booking` FOREIGN KEY (`Booking_ID`) REFERENCES `booking` (`Booking_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_booking_passenger_person` FOREIGN KEY (`Passenger_ID`) REFERENCES `passenger` (`Passenger_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `crew`
--
ALTER TABLE `crew`
  ADD CONSTRAINT `fk_crew_airline` FOREIGN KEY (`Airline_ID`) REFERENCES `airline` (`Airline_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `flight`
--
ALTER TABLE `flight`
  ADD CONSTRAINT `fk_flight_aircraft` FOREIGN KEY (`Aircraft_ID`) REFERENCES `aircraft` (`Aircraft_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_flight_route` FOREIGN KEY (`Route_ID`) REFERENCES `route` (`Route_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `flight_crew`
--
ALTER TABLE `flight_crew`
  ADD CONSTRAINT `fk_flight_crew_flight` FOREIGN KEY (`Flight_ID`) REFERENCES `flight` (`Flight_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_flight_crew_member` FOREIGN KEY (`Crew_ID`) REFERENCES `crew` (`Crew_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `gate`
--
ALTER TABLE `gate`
  ADD CONSTRAINT `fk_gate_terminal` FOREIGN KEY (`Terminal_ID`) REFERENCES `terminal` (`Terminal_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `gate_allocation`
--
ALTER TABLE `gate_allocation`
  ADD CONSTRAINT `fk_allocation_flight` FOREIGN KEY (`Flight_ID`) REFERENCES `flight` (`Flight_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_allocation_gate` FOREIGN KEY (`Gate_ID`) REFERENCES `gate` (`Gate_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `maintenance_assignment`
--
ALTER TABLE `maintenance_assignment`
  ADD CONSTRAINT `fk_assignment_maintenance` FOREIGN KEY (`Maintenance_ID`) REFERENCES `maintenance_record` (`Maintenance_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_assignment_staff` FOREIGN KEY (`Staff_ID`) REFERENCES `maintenance_staff` (`Staff_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `maintenance_record`
--
ALTER TABLE `maintenance_record`
  ADD CONSTRAINT `fk_maintenance_aircraft` FOREIGN KEY (`Aircraft_ID`) REFERENCES `aircraft` (`Aircraft_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_maintenance_creator` FOREIGN KEY (`Created_By`) REFERENCES `system_user` (`User_ID`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `payment`
--
ALTER TABLE `payment`
  ADD CONSTRAINT `fk_payment_booking` FOREIGN KEY (`Booking_ID`) REFERENCES `booking` (`Booking_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_payment_user` FOREIGN KEY (`Processed_By`) REFERENCES `system_user` (`User_ID`) ON DELETE SET NULL ON UPDATE CASCADE;

--
-- Constraints for table `role_permission`
--
ALTER TABLE `role_permission`
  ADD CONSTRAINT `fk_role_permission_granter` FOREIGN KEY (`Granted_By`) REFERENCES `system_user` (`User_ID`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_role_permission_permission` FOREIGN KEY (`Permission_ID`) REFERENCES `permission` (`Permission_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_role_permission_role` FOREIGN KEY (`Role_ID`) REFERENCES `role` (`Role_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `route`
--
ALTER TABLE `route`
  ADD CONSTRAINT `fk_route_destination` FOREIGN KEY (`Destination_Airport_ID`) REFERENCES `airport` (`Airport_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_route_origin` FOREIGN KEY (`Origin_Airport_ID`) REFERENCES `airport` (`Airport_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `seat`
--
ALTER TABLE `seat`
  ADD CONSTRAINT `fk_seat_aircraft` FOREIGN KEY (`Aircraft_ID`) REFERENCES `aircraft` (`Aircraft_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `seat_assignment`
--
ALTER TABLE `seat_assignment`
  ADD CONSTRAINT `fk_assignment_booking_flight` FOREIGN KEY (`Booking_ID`,`Flight_ID`) REFERENCES `booking` (`Booking_ID`, `Flight_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_assignment_booking_passenger` FOREIGN KEY (`Booking_Passenger_ID`,`Booking_ID`) REFERENCES `booking_passenger` (`Booking_Passenger_ID`, `Booking_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_assignment_flight_aircraft` FOREIGN KEY (`Flight_ID`,`Aircraft_ID`) REFERENCES `flight` (`Flight_ID`, `Aircraft_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_assignment_seat_aircraft` FOREIGN KEY (`Seat_ID`,`Aircraft_ID`) REFERENCES `seat` (`Seat_ID`, `Aircraft_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `terminal`
--
ALTER TABLE `terminal`
  ADD CONSTRAINT `fk_terminal_airport` FOREIGN KEY (`Airport_ID`) REFERENCES `airport` (`Airport_ID`) ON UPDATE CASCADE;

--
-- Constraints for table `user_role`
--
ALTER TABLE `user_role`
  ADD CONSTRAINT `fk_user_role_assigner` FOREIGN KEY (`Assigned_By`) REFERENCES `system_user` (`User_ID`) ON DELETE SET NULL ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_user_role_role` FOREIGN KEY (`Role_ID`) REFERENCES `role` (`Role_ID`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_user_role_user` FOREIGN KEY (`User_ID`) REFERENCES `system_user` (`User_ID`) ON UPDATE CASCADE;


--
-- Metadata
--
USE `phpmyadmin`;

--
-- Metadata for table aircraft
--

--
-- Metadata for table airline
--

--
-- Metadata for table airport
--

--
-- Metadata for table audit_log
--

--
-- Metadata for table baggage
--

--
-- Metadata for table booking
--

--
-- Metadata for table booking_passenger
--

--
-- Metadata for table crew
--

--
-- Metadata for table flight
--

--
-- Metadata for table flight_crew
--

--
-- Metadata for table gate
--

--
-- Metadata for table gate_allocation
--

--
-- Metadata for table maintenance_assignment
--

--
-- Metadata for table maintenance_record
--

--
-- Metadata for table maintenance_staff
--

--
-- Metadata for table passenger
--

--
-- Metadata for table payment
--

--
-- Metadata for table permission
--

--
-- Metadata for table role
--

--
-- Metadata for table role_permission
--

--
-- Metadata for table route
--

--
-- Metadata for table seat
--

--
-- Metadata for table seat_assignment
--

--
-- Metadata for table system_user
--

--
-- Metadata for table terminal
--

--
-- Metadata for table user_role
--

--
-- Metadata for table vw_aircraft_maintenance_overview
--

--
-- Metadata for table vw_booking_passenger_overview
--

--
-- Metadata for table vw_flight_crew_overview
--

--
-- Metadata for table vw_flight_overview
--

--
-- Metadata for table vw_gate_allocation_overview
--

--
-- Metadata for table vw_maintenance_staff_overview
--

--
-- Metadata for table vw_passenger_baggage_overview
--

--
-- Metadata for table vw_payment_overview
--

--
-- Metadata for table vw_user_role_overview
--

--
-- Metadata for database aeronexus_db
--
SET FOREIGN_KEY_CHECKS=1;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
