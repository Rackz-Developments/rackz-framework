-- ============================================================
--  RACKZ DEVELOPMENTS - ADVANCED FRAMEWORK DATABASE
--  Watermarked by Rackz Developments | All Rights Reserved
--  Engine: HeidiSQL / MySQL 8.0+ / MariaDB 10.4+
--  Required: oxmysql
--  Includes: Core + Clothing + Banking + Garage
--  DO NOT REMOVE WATERMARK - LICENSED TO RACKZ FRAMEWORK
-- ============================================================

CREATE DATABASE IF NOT EXISTS `rackz_framework` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `rackz_framework`;

-- ---------------------------------------------------------
-- Table: rackz_users - Master account per license
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `rackz_users`;
CREATE TABLE `rackz_users` (
  `license` varchar(50) NOT NULL,
  `discord` varchar(50) DEFAULT NULL,
  `steam` varchar(50) DEFAULT NULL,
  `fivem` varchar(50) DEFAULT NULL,
  `name` varchar(100) DEFAULT NULL,
  `group` varchar(50) NOT NULL DEFAULT 'user',
  `whitelisted` tinyint(1) NOT NULL DEFAULT 1,
  `banned` tinyint(1) NOT NULL DEFAULT 0,
  `ban_reason` varchar(255) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_seen` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`license`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------
-- Table: rackz_characters - Multi-characters per license
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `rackz_characters`;
CREATE TABLE `rackz_characters` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `license` varchar(50) NOT NULL,
  `citizenid` varchar(50) NOT NULL,
  `slot` int(1) NOT NULL DEFAULT 1,
  `firstname` varchar(50) NOT NULL,
  `lastname` varchar(50) NOT NULL,
  `dateofbirth` varchar(20) NOT NULL,
  `sex` varchar(10) NOT NULL DEFAULT 'm',
  `height` int(3) NOT NULL DEFAULT 180,
  `phone` varchar(20) DEFAULT NULL,
  `job` varchar(50) NOT NULL DEFAULT 'unemployed',
  `job_grade` int(11) NOT NULL DEFAULT 0,
  `gang` varchar(50) NOT NULL DEFAULT 'none',
  `gang_grade` int(11) NOT NULL DEFAULT 0,
  `money` longtext DEFAULT NULL,
  `bank` int(11) NOT NULL DEFAULT 5000,
  `black_money` int(11) NOT NULL DEFAULT 0,
  `crypto` int(11) NOT NULL DEFAULT 0,
  `position` longtext DEFAULT NULL,
  `health` int(11) NOT NULL DEFAULT 200,
  `armor` int(11) NOT NULL DEFAULT 0,
  `hunger` float NOT NULL DEFAULT 100,
  `thirst` float NOT NULL DEFAULT 100,
  `stress` float NOT NULL DEFAULT 0,
  `metadata` longtext DEFAULT NULL,
  `skin` longtext DEFAULT NULL,
  `is_dead` tinyint(1) NOT NULL DEFAULT 0,
  `jail_time` int(11) NOT NULL DEFAULT 0,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `citizenid` (`citizenid`),
  UNIQUE KEY `unique_slot_license` (`license`,`slot`),
  KEY `license` (`license`),
  CONSTRAINT `fk_license` FOREIGN KEY (`license`) REFERENCES `rackz_users` (`license`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------
-- Table: rackz_jobs - Jobs configuration (DB driven)
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `rackz_jobs`;
CREATE TABLE `rackz_jobs` (
  `name` varchar(50) NOT NULL,
  `label` varchar(50) NOT NULL,
  `whitelisted` tinyint(1) NOT NULL DEFAULT 0,
  `default_grade` int(11) NOT NULL DEFAULT 0,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

DROP TABLE IF EXISTS `rackz_job_grades`;
CREATE TABLE `rackz_job_grades` (
  `job_name` varchar(50) NOT NULL,
  `grade` int(11) NOT NULL,
  `label` varchar(50) NOT NULL,
  `salary` int(11) NOT NULL DEFAULT 0,
  `is_boss` tinyint(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (`job_name`,`grade`),
  CONSTRAINT `fk_job_grade` FOREIGN KEY (`job_name`) REFERENCES `rackz_jobs` (`name`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Insert default jobs
INSERT INTO `rackz_jobs` (`name`, `label`, `whitelisted`) VALUES
('unemployed', 'Unemployed', 0),
('police', 'Los Santos Police', 1),
('ambulance', 'EMS', 1),
('mechanic', 'LS Customs', 0),
('taxi', 'Taxi', 0),
('realestate', 'Real Estate', 0);

INSERT INTO `rackz_job_grades` (`job_name`, `grade`, `label`, `salary`, `is_boss`) VALUES
('unemployed', 0, 'Unemployed', 25, 0),
('police', 0, 'Recruit', 400, 0),
('police', 1, 'Officer', 550, 0),
('police', 2, 'Sergeant', 700, 0),
('police', 3, 'Lieutenant', 850, 0),
('police', 4, 'Chief', 1100, 1),
('ambulance', 0, 'Trainee', 400, 0),
('ambulance', 3, 'Chief', 1100, 1),
('mechanic', 0, 'Apprentice', 350, 0),
('mechanic', 3, 'Boss', 950, 1);

-- ---------------------------------------------------------
-- Table: rackz_gangs
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `rackz_gangs`;
CREATE TABLE `rackz_gangs` (
  `name` varchar(50) NOT NULL,
  `label` varchar(50) NOT NULL,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT INTO `rackz_gangs` (`name`, `label`) VALUES ('none', 'None'),('ballas', 'Ballas'),('vagos', 'Vagos'),('grove', 'Grove Street');

-- ---------------------------------------------------------
-- Table: rackz_vehicles - Player owned vehicles (GARAGE)
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `rackz_vehicles`;
CREATE TABLE `rackz_vehicles` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `citizenid` varchar(50) NOT NULL,
  `license` varchar(50) NOT NULL,
  `hash` varchar(50) NOT NULL,
  `model` varchar(50) NOT NULL,
  `plate` varchar(10) NOT NULL,
  `garage` varchar(50) NOT NULL DEFAULT 'pillbox',
  `fuel` int(11) NOT NULL DEFAULT 100,
  `engine` float NOT NULL DEFAULT 1000,
  `body` float NOT NULL DEFAULT 1000,
  `props` longtext DEFAULT NULL,
  `state` int(1) NOT NULL DEFAULT 1 COMMENT '1=in garage, 0=out, 2=impounded',
  `parking` longtext DEFAULT NULL COMMENT 'json garage coords when parked',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `plate` (`plate`),
  KEY `citizenid` (`citizenid`),
  KEY `garage` (`garage`),
  KEY `state` (`state`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Seed test vehicle (example)
-- INSERT INTO `rackz_vehicles` (citizenid, license, hash, model, plate, garage) VALUES ('RACKZ000001JD', 'license:xxx', 'a45f2c2d', 'adder', 'RACK001','pillbox');

-- ---------------------------------------------------------
-- Table: rackz_outfits - CLOTHING SAVED OUTFITS (illenium-appearance)
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `rackz_outfits`;
CREATE TABLE `rackz_outfits` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `citizenid` varchar(50) NOT NULL,
  `name` varchar(50) NOT NULL,
  `appearance` longtext NOT NULL COMMENT 'illenium appearance JSON',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `citizenid` (`citizenid`),
  CONSTRAINT `fk_outfit_citizen` FOREIGN KEY (`citizenid`) REFERENCES `rackz_characters` (`citizenid`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------
-- Table: rackz_banking_transactions - BANKING HISTORY
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `rackz_banking_transactions`;
CREATE TABLE `rackz_banking_transactions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `sender_citizenid` varchar(50) DEFAULT NULL COMMENT 'NULL = system/bank',
  `receiver_citizenid` varchar(50) DEFAULT NULL,
  `sender_name` varchar(100) DEFAULT NULL,
  `receiver_name` varchar(100) DEFAULT NULL,
  `type` varchar(20) NOT NULL COMMENT 'deposit,withdraw,transfer,paycheck,impound',
  `amount` int(11) NOT NULL,
  `message` varchar(255) DEFAULT NULL,
  `date` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `sender` (`sender_citizenid`),
  KEY `receiver` (`receiver_citizenid`),
  KEY `type` (`type`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------
-- Table: rackz_houses (example extension)
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `rackz_houses`;
CREATE TABLE `rackz_houses` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `citizenid` varchar(50) DEFAULT NULL,
  `house` varchar(50) NOT NULL,
  `price` int(11) NOT NULL,
  `locked` tinyint(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------------------------------------------------------
-- Table: rackz_garages - Config garages (so you can add via DB/HeidiSQL)
-- ---------------------------------------------------------
DROP TABLE IF EXISTS `rackz_garages`;
CREATE TABLE `rackz_garages` (
  `name` varchar(50) NOT NULL,
  `label` varchar(100) NOT NULL,
  `coords` varchar(100) NOT NULL COMMENT 'vector3 json',
  `spawn_coords` varchar(500) NOT NULL COMMENT 'json array of vector4',
  `type` varchar(20) NOT NULL DEFAULT 'public' COMMENT 'public, job, gang, house, impound',
  `job` varchar(50) DEFAULT NULL,
  `blip` int(11) DEFAULT 357,
  PRIMARY KEY (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO `rackz_garages` (`name`, `label`, `coords`, `spawn_coords`, `type`, `blip`) VALUES
('pillbox', 'Pillbox Garage', '{"x":215.9,"y":-810.1,"z":30.7}', '[{"x":229.7,"y":-800.1,"z":30.7,"w":340.0},{"x":233.9,"y":-800.2,"z":30.6,"w":340.0}]', 'public', 357),
('legion', 'Legion Garage', '{"x":215.0,"y":-791.0,"z":30.8}', '[{"x":215.9,"y":-810.1,"z":30.7,"w":0.0}]', 'public', 357),
('police', 'Police Garage', '{"x":454.0,"y":-1017.0,"z":28.4}', '[{"x":438.0,"y":-1018.0,"z":28.6,"w":90.0}]', 'job', 357),
('impound', 'Impound Lot', '{"x":409.3,"y":-1623.5,"z":29.3}', '[{"x":401.0,"y":-1648.0,"z":29.0,"w":320.0}]', 'impound', 357);

-- ---------------------------------------------------------
-- NOTE: ox_inventory creates its own tables (ox_inventory)
-- Do NOT create inventory tables manually. ox_inventory handles it.
-- This framework is 100% ox_inventory & ox_target native.
-- ============================================================
-- END OF RACKZ DEVELOPMENTS DATABASE - v1.1.0 (Core+Clothing+Banking+Garage)
-- ============================================================
