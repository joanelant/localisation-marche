-- Schéma MySQL — Localisation de marché (Cotonou)
-- Usage : mysql -u root -p < database/schema.sql

CREATE DATABASE IF NOT EXISTS localisation_marche
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE localisation_marche;

DROP TABLE IF EXISTS search_logs;
DROP TABLE IF EXISTS stocks;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS shops;
DROP TABLE IF EXISTS users;

-- Commerçants (et administrateur) qui gèrent les stocks.
CREATE TABLE users (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NOT NULL,
  email         VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(100) NOT NULL,
  role          ENUM('merchant', 'admin') NOT NULL DEFAULT 'merchant',
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Marchés et supermarchés, géolocalisés.
CREATE TABLE shops (
  id            INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(120) NOT NULL,
  type          ENUM('marche', 'supermarche') NOT NULL,
  address       VARCHAR(200) NOT NULL,
  district      VARCHAR(80)  NOT NULL,
  latitude      DECIMAL(9, 6) NOT NULL,
  longitude     DECIMAL(9, 6) NOT NULL,
  phone         VARCHAR(30)  NULL,
  opening_hours VARCHAR(80)  NULL,
  owner_id      INT UNSIGNED NULL,
  CONSTRAINT fk_shops_owner FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE SET NULL,
  INDEX idx_shops_position (latitude, longitude)
) ENGINE=InnoDB;

CREATE TABLE categories (
  id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE products (
  id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name        VARCHAR(120) NOT NULL UNIQUE,
  unit        VARCHAR(30)  NOT NULL,
  category_id INT UNSIGNED NOT NULL,
  CONSTRAINT fk_products_category FOREIGN KEY (category_id) REFERENCES categories(id)
) ENGINE=InnoDB;

-- Stock d'un produit dans un commerce (association N-N avec attributs).
CREATE TABLE stocks (
  shop_id    INT UNSIGNED NOT NULL,
  product_id INT UNSIGNED NOT NULL,
  quantity   INT UNSIGNED NOT NULL DEFAULT 0,
  price      INT UNSIGNED NOT NULL COMMENT 'Prix unitaire en FCFA',
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (shop_id, product_id),
  CONSTRAINT fk_stocks_shop FOREIGN KEY (shop_id) REFERENCES shops(id) ON DELETE CASCADE,
  CONSTRAINT fk_stocks_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Historique des recherches (statistiques).
CREATE TABLE search_logs (
  id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id          INT UNSIGNED NOT NULL,
  quantity            INT UNSIGNED NOT NULL,
  latitude            DECIMAL(9, 6) NOT NULL,
  longitude           DECIMAL(9, 6) NOT NULL,
  recommended_shop_id INT UNSIGNED NULL,
  created_at          TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_logs_product FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  CONSTRAINT fk_logs_shop FOREIGN KEY (recommended_shop_id) REFERENCES shops(id) ON DELETE SET NULL
) ENGINE=InnoDB;
