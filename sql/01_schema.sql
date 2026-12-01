SET NAMES utf8mb4;
SET time_zone = '+08:00';

CREATE TABLE account (
  account_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  login_name VARCHAR(40) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  nickname VARCHAR(40) NOT NULL,
  role_code VARCHAR(10) NOT NULL,
  CONSTRAINT ck_role CHECK (role_code IN ('MEMBER','ADMIN'))
) ENGINE=InnoDB;
CREATE TABLE car_model (
  model_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  brand VARCHAR(60) NOT NULL,
  model_name VARCHAR(60) NOT NULL,
  UNIQUE (brand, model_name)
) ENGINE=InnoDB;
CREATE TABLE vehicle (
  vehicle_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  vin CHAR(17) CHARACTER SET ascii COLLATE ascii_bin NOT NULL UNIQUE,
  model_id INT UNSIGNED NOT NULL,
  first_reg_date DATE NOT NULL,
  FOREIGN KEY (model_id) REFERENCES car_model(model_id),
  CONSTRAINT ck_vin CHECK (REGEXP_LIKE(vin,'^[A-HJ-NPR-Z0-9]{17}$','c'))
) ENGINE=InnoDB;
CREATE TABLE listing (
  listing_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  vehicle_id INT UNSIGNED NOT NULL UNIQUE,
  seller_id INT UNSIGNED NOT NULL,
  mileage_km INT NOT NULL,
  condition_note VARCHAR(500) NOT NULL,
  asking_price DECIMAL(12,2) NOT NULL,
  publish_flag VARCHAR(3) NOT NULL DEFAULT 'ON',
  listed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (vehicle_id) REFERENCES vehicle(vehicle_id),
  FOREIGN KEY (seller_id) REFERENCES account(account_id),
  CONSTRAINT ck_mileage CHECK (mileage_km >= 0),
  CONSTRAINT ck_asking CHECK (asking_price > 0),
  CONSTRAINT ck_publish CHECK (publish_flag IN ('ON','OFF')),
  INDEX ix_listing_flag_price_id (publish_flag,asking_price,listing_id)
) ENGINE=InnoDB;
CREATE TABLE purchase_intent (
  listing_id INT UNSIGNED NOT NULL,
  buyer_id INT UNSIGNED NOT NULL,
  intent_state VARCHAR(10) NOT NULL,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (listing_id,buyer_id),
  FOREIGN KEY (listing_id) REFERENCES listing(listing_id),
  FOREIGN KEY (buyer_id) REFERENCES account(account_id),
  CONSTRAINT ck_intent CHECK (intent_state IN ('ACTIVE','WITHDRAWN','CLOSED'))
) ENGINE=InnoDB;
CREATE TABLE deal (
  listing_id INT UNSIGNED PRIMARY KEY,
  buyer_id INT UNSIGNED NOT NULL,
  deal_price DECIMAL(12,2) NOT NULL,
  dealt_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (listing_id) REFERENCES listing(listing_id),
  FOREIGN KEY (listing_id,buyer_id) REFERENCES purchase_intent(listing_id,buyer_id),
  CONSTRAINT ck_deal_price CHECK (deal_price > 0)
) ENGINE=InnoDB;
CREATE TABLE price_change (
  change_id INT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  listing_id INT UNSIGNED NOT NULL,
  old_price DECIMAL(12,2) NOT NULL,
  new_price DECIMAL(12,2) NOT NULL,
  changed_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (listing_id) REFERENCES listing(listing_id),
  CONSTRAINT ck_change CHECK (old_price > 0 AND new_price > 0 AND old_price <> new_price)
) ENGINE=InnoDB;