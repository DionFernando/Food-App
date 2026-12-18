-- PantryPal database schema (MySQL / MariaDB)
-- The backend creates these automatically on start-up.
-- You can also run this file in Navicat or phpMyAdmin.

CREATE DATABASE IF NOT EXISTS food_app CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE food_app;

CREATE TABLE IF NOT EXISTS users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,          -- bcrypt hash, never plain text
  created_at DATETIME(3) NOT NULL,
  updated_at DATETIME(3) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS pantry_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  client_id VARCHAR(64) NOT NULL,           -- UUID created by the app (works offline)
  user_id INT NOT NULL,
  name VARCHAR(60) NOT NULL,
  category VARCHAR(30) NOT NULL DEFAULT 'Other',
  quantity DECIMAL(10,2) NOT NULL,
  unit VARCHAR(10) NOT NULL DEFAULT 'pcs',
  location VARCHAR(10) NOT NULL DEFAULT 'Pantry',
  expiry_date DATE NOT NULL,
  notes VARCHAR(200) NOT NULL DEFAULT '',
  created_at DATETIME(3) NOT NULL,
  updated_at DATETIME(3) NOT NULL,          -- used to detect sync conflicts
  UNIQUE KEY uq_user_client (user_id, client_id),
  CONSTRAINT fk_items_user FOREIGN KEY (user_id)
    REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
