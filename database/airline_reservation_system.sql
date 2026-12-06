-- =====================================================
-- Airline Reservation System
-- Database Project - BS IT, University of Sargodha
-- =====================================================

DROP DATABASE IF EXISTS airline_reservation;
CREATE DATABASE airline_reservation;
USE airline_reservation;

-- ---------------- TABLES ----------------
CREATE TABLE airline (
    airline_id    INT AUTO_INCREMENT PRIMARY KEY,
    airline_name  VARCHAR(100) NOT NULL,
    airline_code  CHAR(3) NOT NULL UNIQUE,
    country       VARCHAR(50) NOT NULL
);

CREATE TABLE airport (
    airport_id    INT AUTO_INCREMENT PRIMARY KEY,
    airport_code  CHAR(3) NOT NULL UNIQUE,
    airport_name  VARCHAR(100) NOT NULL,
    city          VARCHAR(50) NOT NULL,
    country       VARCHAR(50) NOT NULL
);

CREATE TABLE aircraft (
    aircraft_id   INT AUTO_INCREMENT PRIMARY KEY,
    airline_id    INT NOT NULL,
    model         VARCHAR(50) NOT NULL,
    total_seats   INT NOT NULL CHECK (total_seats > 0),
    FOREIGN KEY (airline_id) REFERENCES airline(airline_id)
);

CREATE TABLE flight (
    flight_id        INT AUTO_INCREMENT PRIMARY KEY,
    flight_no        VARCHAR(10) NOT NULL,
    aircraft_id      INT NOT NULL,
    origin_id        INT NOT NULL,
    destination_id   INT NOT NULL,
    departure_time   DATETIME NOT NULL,
    arrival_time     DATETIME NOT NULL,
    base_price       DECIMAL(10,2) NOT NULL,
    status           ENUM('Scheduled','Delayed','Cancelled','Departed') DEFAULT 'Scheduled',
    FOREIGN KEY (aircraft_id)    REFERENCES aircraft(aircraft_id),
    FOREIGN KEY (origin_id)      REFERENCES airport(airport_id),
    FOREIGN KEY (destination_id) REFERENCES airport(airport_id),
    CHECK (origin_id <> destination_id),
    CHECK (arrival_time > departure_time)
);

CREATE TABLE passenger (
    passenger_id  INT AUTO_INCREMENT PRIMARY KEY,
    first_name    VARCHAR(50) NOT NULL,
    last_name     VARCHAR(50) NOT NULL,
    cnic_passport VARCHAR(20) NOT NULL UNIQUE,
    email         VARCHAR(100) UNIQUE,
    phone         VARCHAR(20),
    date_of_birth DATE,
    gender        ENUM('Male','Female','Other')
);

CREATE TABLE reservation (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    passenger_id   INT NOT NULL,
    flight_id      INT NOT NULL,
    seat_no        VARCHAR(5) NOT NULL,
    travel_class   ENUM('Economy','Business','First') DEFAULT 'Economy',
    booking_date   DATETIME DEFAULT CURRENT_TIMESTAMP,
    status         ENUM('Confirmed','Cancelled','Pending') DEFAULT 'Pending',
    FOREIGN KEY (passenger_id) REFERENCES passenger(passenger_id),
    FOREIGN KEY (flight_id)    REFERENCES flight(flight_id),
    UNIQUE (flight_id, seat_no)  -- no two people on the same seat
);

CREATE TABLE payment (
    payment_id      INT AUTO_INCREMENT PRIMARY KEY,
    reservation_id  INT NOT NULL,
    amount          DECIMAL(10,2) NOT NULL,
    payment_method  ENUM('Cash','Card','JazzCash','Easypaisa','Bank Transfer') NOT NULL,
    payment_date    DATETIME DEFAULT CURRENT_TIMESTAMP,
    payment_status  ENUM('Paid','Refunded','Failed') DEFAULT 'Paid',
    FOREIGN KEY (reservation_id) REFERENCES reservation(reservation_id)
);

-- ---------------- SAMPLE DATA ----------------

INSERT INTO airline (airline_name, airline_code, country) VALUES
('Pakistan International Airlines','PIA','Pakistan'),
('AirBlue','ABQ','Pakistan'),
('Emirates','UAE','UAE'),
('Qatar Airways','QTR','Qatar');

INSERT INTO airport (airport_code, airport_name, city, country) VALUES
('LHE','Allama Iqbal International Airport','Lahore','Pakistan'),
('ISB','Islamabad International Airport','Islamabad','Pakistan'),
('KHI','Jinnah International Airport','Karachi','Pakistan'),
('DXB','Dubai International Airport','Dubai','UAE'),
('DOH','Hamad International Airport','Doha','Qatar');

INSERT INTO aircraft (airline_id, model, total_seats) VALUES
(1,'Boeing 777',350),
(2,'Airbus A320',180),
(3,'Boeing 777',380),
(4,'Airbus A350',300);

INSERT INTO flight (flight_no, aircraft_id, origin_id, destination_id, departure_time, arrival_time, base_price, status) VALUES
('PK301',1,1,3,'2026-12-01 08:00:00','2026-12-01 09:45:00',25000.00,'Scheduled'),
('PA202',2,2,3,'2026-12-01 14:00:00','2026-12-01 15:50:00',22000.00,'Scheduled'),
('EK623',3,1,4,'2026-12-02 03:30:00','2026-12-02 05:50:00',85000.00,'Scheduled'),
('QR633',4,2,5,'2026-12-03 06:15:00','2026-12-03 08:40:00',90000.00,'Delayed');

INSERT INTO passenger (first_name, last_name, cnic_passport, email, phone, date_of_birth, gender) VALUES
('Ali','Khan','35201-1234567-1','ali@example.com','03001234567','2000-05-14','Male'),
('Ayesha','Malik','35202-7654321-2','ayesha@example.com','03111234567','1999-09-02','Female'),
('Usman','Raza','38403-1112223-3','usman@example.com','03211234567','2001-01-20','Male'),
('Fatima','Noor','35201-9998887-4','fatima@example.com','03331234567','2002-03-11','Female');

INSERT INTO reservation (passenger_id, flight_id, seat_no, travel_class, status) VALUES
(1,1,'12A','Economy','Confirmed'),
(2,1,'12B','Economy','Confirmed'),
(3,3,'4C','Business','Confirmed'),
(4,4,'20F','Economy','Pending'),
(1,2,'15D','Economy','Cancelled');

INSERT INTO payment (reservation_id, amount, payment_method, payment_status) VALUES
(1,25000.00,'Card','Paid'),
(2,25000.00,'JazzCash','Paid'),
(3,85000.00,'Bank Transfer','Paid'),
(5,22000.00,'Cash','Refunded');

-- ---------------- QUERIES (for demo/viva) ----------------

-- 1. All flights with origin and destination city
SELECT f.flight_no, o.city AS origin, d.city AS destination,
       f.departure_time, f.base_price, f.status
FROM flight f
JOIN airport o ON f.origin_id = o.airport_id
JOIN airport d ON f.destination_id = d.airport_id;

-- 2. Passenger bookings with flight details
SELECT CONCAT(p.first_name,' ',p.last_name) AS passenger,
       f.flight_no, r.seat_no, r.travel_class, r.status
FROM reservation r
JOIN passenger p ON r.passenger_id = p.passenger_id
JOIN flight f ON r.flight_id = f.flight_id;

-- 3. Total revenue per flight (paid only)
SELECT f.flight_no, SUM(pay.amount) AS total_revenue
FROM payment pay
JOIN reservation r ON pay.reservation_id = r.reservation_id
JOIN flight f ON r.flight_id = f.flight_id
WHERE pay.payment_status = 'Paid'
GROUP BY f.flight_no;

-- 4. Available seats per flight
SELECT f.flight_no, a.total_seats,
       COUNT(r.reservation_id) AS booked,
       a.total_seats - COUNT(r.reservation_id) AS available
FROM flight f
JOIN aircraft a ON f.aircraft_id = a.aircraft_id
LEFT JOIN reservation r ON r.flight_id = f.flight_id AND r.status <> 'Cancelled'
GROUP BY f.flight_id, f.flight_no, a.total_seats;

-- 5. Passengers who booked more than one flight
SELECT p.first_name, p.last_name, COUNT(*) AS total_bookings
FROM passenger p
JOIN reservation r ON p.passenger_id = r.passenger_id
GROUP BY p.passenger_id, p.first_name, p.last_name
HAVING COUNT(*) > 1;

-- 6. Search flights Islamabad -> Karachi on a date
SELECT f.flight_no, f.departure_time, f.base_price
FROM flight f
JOIN airport o ON f.origin_id = o.airport_id
JOIN airport d ON f.destination_id = d.airport_id
WHERE o.city = 'Islamabad' AND d.city = 'Karachi'
  AND DATE(f.departure_time) = '2026-12-01';

-- 7. View: booking summary
CREATE VIEW booking_summary AS
SELECT r.reservation_id, CONCAT(p.first_name,' ',p.last_name) AS passenger,
       f.flight_no, r.seat_no, r.status, pay.amount, pay.payment_status
FROM reservation r
JOIN passenger p ON r.passenger_id = p.passenger_id
JOIN flight f ON r.flight_id = f.flight_id
LEFT JOIN payment pay ON pay.reservation_id = r.reservation_id;

SELECT * FROM booking_summary;
