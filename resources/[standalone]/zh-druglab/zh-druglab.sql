-- ============================================================================
-- ZH-DRUGLAB DATABASE SCHEMA
-- Run this SQL in your database before starting the resource
-- ============================================================================

CREATE TABLE IF NOT EXISTS `zh_druglabs` (
    `lab_id` VARCHAR(50) NOT NULL,
    `owner` VARCHAR(50) DEFAULT NULL,
    `plants` LONGTEXT DEFAULT '[]',
    `last_robbery` BIGINT DEFAULT 0,
    `total_harvests` INT DEFAULT 0,
    `total_robberies` INT DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (`lab_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `zh_druglab_logs` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `lab_id` VARCHAR(50) NOT NULL,
    `action` VARCHAR(50) NOT NULL,
    `citizen_id` VARCHAR(50) DEFAULT NULL,
    `details` LONGTEXT DEFAULT NULL,
    `timestamp` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`),
    INDEX `idx_lab_action` (`lab_id`, `action`),
    INDEX `idx_citizen` (`citizen_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- REQUIRED ITEMS FOR ox_inventory
-- Add these to your ox_inventory items table or items.lua
-- ============================================================================
-- INSERT IGNORE INTO `items` (`name`, `label`, `weight`, `close`, `stack`, `description`) VALUES
--     ('weed_seed', 'Marijuana Seed', 10, 1, 1, 'A marijuana seed ready to be planted'),
--     ('weed_raw', 'Raw Marijuana', 50, 1, 1, 'Freshly harvested marijuana buds'),
--     ('weed_baggy', 'Marijuana Baggy', 30, 1, 1, 'A processed baggy of marijuana'),
--     ('coca_seed', 'Coca Seed', 10, 1, 1, 'A coca plant seed'),
--     ('coca_leaf', 'Coca Leaf', 40, 1, 1, 'Fresh coca leaves'),
--     ('coke_baggy', 'Cocaine Baggy', 20, 1, 1, 'A baggy of processed cocaine'),
--     ('meth_baggy', 'Crystal Meth Baggy', 20, 1, 1, 'A baggy of crystal methamphetamine'),
--     ('pseudoephedrine', 'Pseudoephedrine', 30, 0, 1, 'A chemical compound used in manufacturing'),
--     ('acetone', 'Acetone', 100, 0, 1, 'Industrial grade acetone solvent'),
--     ('lithium', 'Lithium Strip', 20, 0, 1, 'A reactive lithium strip'),
--     ('empty_baggy', 'Empty Baggy', 5, 1, 1, 'An empty zip-lock baggy'),
--     ('fertilizer', 'Plant Fertilizer', 80, 1, 1, 'Nutrient-rich plant fertilizer'),
--     ('lab_equipment', 'Lab Equipment', 500, 0, 0, 'Portable chemistry lab equipment');
