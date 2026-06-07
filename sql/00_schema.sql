CREATE DATABASE IF NOT EXISTS mysql_exercise
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE mysql_exercise;

DROP TABLE IF EXISTS login_events;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(64) NOT NULL,
  email VARCHAR(128) NOT NULL,
  phone VARCHAR(32) NOT NULL,
  city VARCHAR(32) NOT NULL,
  level ENUM('bronze', 'silver', 'gold', 'platinum') NOT NULL,
  status TINYINT NOT NULL COMMENT '1 active, 0 disabled',
  birth_date DATE NOT NULL,
  credit_score INT NOT NULL,
  created_at DATETIME NOT NULL,
  last_login_at DATETIME NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE products (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  sku VARCHAR(64) NOT NULL,
  name VARCHAR(128) NOT NULL,
  category VARCHAR(32) NOT NULL,
  brand VARCHAR(64) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  status TINYINT NOT NULL COMMENT '1 on sale, 0 off sale',
  stock INT NOT NULL,
  created_at DATETIME NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE orders (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_no VARCHAR(64) NOT NULL,
  customer_id BIGINT UNSIGNED NOT NULL,
  status ENUM('created', 'paid', 'shipped', 'finished', 'cancelled', 'refunded') NOT NULL,
  channel ENUM('app', 'web', 'mini_program', 'offline') NOT NULL,
  total_amount DECIMAL(12,2) NOT NULL,
  shipping_city VARCHAR(32) NOT NULL,
  pay_time DATETIME NULL,
  created_at DATETIME NOT NULL,
  updated_at DATETIME NOT NULL,
  remark VARCHAR(255) NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE order_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id BIGINT UNSIGNED NOT NULL,
  product_id BIGINT UNSIGNED NOT NULL,
  quantity INT NOT NULL,
  unit_price DECIMAL(10,2) NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  created_at DATETIME NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE payments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  pay_no VARCHAR(64) NOT NULL,
  order_id BIGINT UNSIGNED NOT NULL,
  customer_id BIGINT UNSIGNED NOT NULL,
  method ENUM('wechat', 'alipay', 'card', 'balance') NOT NULL,
  status ENUM('pending', 'success', 'failed', 'refunded') NOT NULL,
  paid_amount DECIMAL(12,2) NOT NULL,
  paid_at DATETIME NULL,
  created_at DATETIME NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE login_events (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id BIGINT UNSIGNED NOT NULL,
  event_type ENUM('login', 'logout', 'password_fail', 'token_refresh') NOT NULL,
  ip VARCHAR(45) NOT NULL,
  device ENUM('ios', 'android', 'web', 'h5') NOT NULL,
  province VARCHAR(32) NOT NULL,
  success TINYINT NOT NULL,
  login_at DATETIME NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;
