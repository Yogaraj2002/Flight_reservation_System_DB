CREATE DATABASE IF NOT EXISTS flight_booking_system;
USE flight_booking_system;

-- Drop tables in reverse order of dependencies
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS flights;
DROP TABLE IF EXISTS route_pricing;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS admins;

-- Create admins table
CREATE TABLE IF NOT EXISTS admins (
    admin_id VARCHAR(50) PRIMARY KEY,
    password VARCHAR(255) NOT NULL
);

-- Insert admin account
INSERT INTO admins (admin_id, password) 
VALUES ('FlyHigh@2025', '292002')
ON DUPLICATE KEY UPDATE password = VALUES(password);

-- Create users table
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create route_pricing table (ADDED)
CREATE TABLE IF NOT EXISTS route_pricing (
    route_id INT AUTO_INCREMENT PRIMARY KEY,
    departure_airport VARCHAR(50) NOT NULL,
    arrival_airport VARCHAR(50) NOT NULL,
    base_price DECIMAL(10, 2) NOT NULL,
    UNIQUE KEY (departure_airport, arrival_airport)
);

-- Create flights table
CREATE TABLE flights (
    flight_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_number VARCHAR(20) NOT NULL,
    airline VARCHAR(50) NOT NULL,
    departure_airport VARCHAR(50) NOT NULL,
    arrival_airport VARCHAR(50) NOT NULL,
    departure_time DATETIME NOT NULL,
    arrival_time DATETIME NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    available_seats INT NOT NULL,
    status ENUM('scheduled', 'delayed', 'cancelled', 'completed') DEFAULT 'scheduled',
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_flight_times CHECK (arrival_time > departure_time),
    CONSTRAINT chk_available_seats CHECK (available_seats >= 0)
);

-- Create bookings table
CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    flight_id INT NOT NULL,
    passenger_name VARCHAR(100) NOT NULL,
    passenger_age INT NOT NULL,
    passenger_aadhar VARCHAR(20) NOT NULL,
    passenger_address TEXT NOT NULL,
    passenger_mobile VARCHAR(20) NOT NULL,
    passenger_email VARCHAR(100) NOT NULL,
    from_location VARCHAR(50) NOT NULL,
    to_location VARCHAR(50) NOT NULL,
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_price DECIMAL(10, 2) NOT NULL,
    status ENUM('confirmed', 'cancelled', 'modified') DEFAULT 'confirmed',
    updated_by INT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id),
    CONSTRAINT chk_passenger_age CHECK (passenger_age BETWEEN 1 AND 120),
    CONSTRAINT chk_positive_price CHECK (total_price > 0)
);

-- Create indexes
CREATE INDEX idx_bookings_user ON bookings(user_id);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_flight ON bookings(flight_id);
CREATE INDEX idx_flights_departure ON flights(departure_time);
CREATE INDEX idx_flights_route ON flights(departure_airport, arrival_airport);
CREATE INDEX idx_flights_status ON flights(status);

-- Insert route pricing data (ADDED)
INSERT INTO route_pricing (departure_airport, arrival_airport, base_price) VALUES 
('DEL', 'BOM', 5000.00),
('BOM', 'BLR', 3500.00),
('DEL', 'BLR', 6000.00),
('BOM', 'DEL', 5000.00),
('BLR', 'BOM', 3500.00),
('BLR', 'DEL', 6000.00)
ON DUPLICATE KEY UPDATE base_price = VALUES(base_price);

-- Insert sample flights (UPDATED to match route_pricing)
INSERT INTO flights (
    flight_number, airline, departure_airport, arrival_airport,
    departure_time, arrival_time, price, available_seats
) VALUES 
('FL100', 'Air India', 'DEL', 'BOM', '2023-12-01 08:00:00', '2023-12-01 10:30:00', 5000.00, 150),
('FL200', 'IndiGo', 'BOM', 'BLR', '2023-12-02 10:00:00', '2023-12-02 12:00:00', 3500.00, 120),
('FL300', 'Vistara', 'DEL', 'BLR', '2023-12-03 07:00:00', '2023-12-03 09:30:00', 6000.00, 100),
('FL400', 'Air India', 'BOM', 'DEL', '2023-12-04 14:00:00', '2023-12-04 16:30:00', 5000.00, 180),
('FL500', 'IndiGo', 'BLR', 'BOM', '2023-12-05 11:00:00', '2023-12-05 13:00:00', 3500.00, 90),
('FL600', 'Vistara', 'BLR', 'DEL', '2023-12-06 09:00:00', '2023-12-06 11:30:00', 6000.00, 110);