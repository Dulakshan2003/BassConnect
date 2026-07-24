-- Database Schema for Baas Connect
-- Creates database and tables for user accounts, task postings, bidding, and worker reviews.

CREATE DATABASE IF NOT EXISTS baas_connect_db;
USE baas_connect_db;

DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS bids;
DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS workers;
DROP TABLE IF EXISTS admins;
DROP TABLE IF EXISTS users;

-- 1. Customers Table
CREATE TABLE IF NOT EXISTS customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    address VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Workers Table
CREATE TABLE IF NOT EXISTS workers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    certification_status VARCHAR(20) DEFAULT 'UNVERIFIED', -- 'UNVERIFIED', 'VERIFIED'
    skills VARCHAR(255), -- Comma-separated list (e.g., 'Plumber,Electrician')
    experience INT DEFAULT 0, -- Years of experience
    rating DOUBLE DEFAULT 0.0, -- Average calculated rating
    availability VARCHAR(20) DEFAULT 'AVAILABLE', -- 'AVAILABLE', 'BUSY'
    address VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Admins Table
CREATE TABLE IF NOT EXISTS admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Tasks Table
CREATE TABLE IF NOT EXISTS tasks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    homeowner_id INT NOT NULL,
    title VARCHAR(150) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(50) NOT NULL, -- 'Plumber', 'Electrician', 'Carpenter', etc.
    budget DOUBLE NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING', -- 'PENDING', 'BIDDING_OPEN', 'ACCEPTED', 'COMPLETED', 'CANCELLED'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    selected_bid_id INT,
    FOREIGN KEY (homeowner_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Bids Table
CREATE TABLE IF NOT EXISTS bids (
    id INT AUTO_INCREMENT PRIMARY KEY,
    task_id INT NOT NULL,
    provider_id INT NOT NULL,
    price DOUBLE NOT NULL,
    availability_date DATE NOT NULL,
    duration_hours INT NOT NULL,
    proposal_text TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING', -- 'PENDING', 'ACCEPTED', 'REJECTED'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
    FOREIGN KEY (provider_id) REFERENCES workers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Reviews Table
CREATE TABLE IF NOT EXISTS reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    task_id INT NOT NULL UNIQUE, -- One review per task
    homeowner_id INT NOT NULL,
    provider_id INT NOT NULL,
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (task_id) REFERENCES tasks(id) ON DELETE CASCADE,
    FOREIGN KEY (homeowner_id) REFERENCES customers(id) ON DELETE CASCADE,
    FOREIGN KEY (provider_id) REFERENCES workers(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert default Administrator accounts
INSERT IGNORE INTO admins (name, email, password, phone) 
VALUES ('System Admin', 'admin@gmail.com', 'admin123', '0771234567');

INSERT IGNORE INTO admins (name, email, password, phone) 
VALUES ('System Admin Alt', 'admin@baasconnect.com', 'admin123', '0771234567');

