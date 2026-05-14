-- ZH Master Migration Script
-- Import this into your Qbox database (e.g. Qbox_FA530C)

-- 1. Group Accounts (Oasis Hub)
CREATE TABLE IF NOT EXISTS `zh_group_accounts` (
    `group_id` VARCHAR(50) PRIMARY KEY,
    `balance` INT DEFAULT 0,
    `leader_cid` VARCHAR(50) DEFAULT NULL,
    `managers` LONGTEXT DEFAULT '[]'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Persistent NPCs (Ped Builder)
CREATE TABLE IF NOT EXISTS `zh_persistent_peds` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `model` VARCHAR(50) NOT NULL,
    `coords` TEXT NOT NULL,
    `scenario` VARCHAR(100) DEFAULT NULL,
    `label` VARCHAR(100) DEFAULT 'Interact',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Heist Nodes (Heist Architect)
CREATE TABLE IF NOT EXISTS `zh_heist_nodes` (
    `id` INT NOT NULL AUTO_INCREMENT,
    `heist_type` VARCHAR(50) NOT NULL,
    `node_type` VARCHAR(50) NOT NULL,
    `coords` TEXT NOT NULL,
    `metadata` TEXT DEFAULT NULL,
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Businesses & Turfs (Turf Pro)
CREATE TABLE IF NOT EXISTS `zh_businesses` (
    `id` VARCHAR(50) PRIMARY KEY,
    `owner_cid` VARCHAR(50) DEFAULT NULL,
    `wealth` INT DEFAULT 0,
    `threat_count` INT DEFAULT 0,
    `last_threat_time` BIGINT DEFAULT 0,
    `threatened_by` VARCHAR(50) DEFAULT NULL,
    `last_played` BIGINT DEFAULT 0,
    `is_auctioned` BOOLEAN DEFAULT FALSE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Inventory Stashes (Ox Inventory)
-- Note: ox_inventory usually auto-creates this, but here it is for safety
CREATE TABLE IF NOT EXISTS `ox_inventory` (
    `owner` varchar(60) DEFAULT NULL,
    `name` varchar(100) NOT NULL,
    `data` longtext DEFAULT NULL,
    `lastupdated` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
    UNIQUE KEY `owner` (`owner`,`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
