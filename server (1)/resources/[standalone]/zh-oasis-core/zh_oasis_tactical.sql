-- OASIS_UNIFIED_TACTICAL_SQL // ARCHITECTURAL_MANIFEST
-- Designed by Antigravity for Ransom City Ecosystem

-- 1. HEIST & CRIMINAL LOGISTICS
CREATE TABLE IF NOT EXISTS `zh_heist_logs` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `group_name` VARCHAR(50) NOT NULL,
    `heist_type` VARCHAR(50) NOT NULL,
    `revenue` INT DEFAULT 0,
    `completion_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `operatives` JSON DEFAULT NULL -- Array of CitizenIDs
);

-- 2. HACKING & CRYPTOGRAPHIC LEADERBOARD
CREATE TABLE IF NOT EXISTS `zh_hacking_leaderboard` (
    `citizenid` VARCHAR(50) PRIMARY KEY,
    `breach_count` INT DEFAULT 0,
    `total_rc_exfiltrated` INT DEFAULT 0,
    `last_breach` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 3. SYNDICATE GROUPS (CLANDESTINE CELLS)
CREATE TABLE IF NOT EXISTS `zh_syndicate_groups` (
    `group_name` VARCHAR(50) PRIMARY KEY,
    `leader_cid` VARCHAR(50) NOT NULL,
    `revenue_vault` INT DEFAULT 0,
    `active_members` INT DEFAULT 1,
    `heist_phase` INT DEFAULT 1,
    `metadata` JSON DEFAULT NULL
);

-- 4. BUSINESS & MECHANIC OWNERSHIP
CREATE TABLE IF NOT EXISTS `zh_business_manifest` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL,
    `type` ENUM('mechanic', 'pos', 'market', 'digital_den') DEFAULT 'market',
    `owner_cid` VARCHAR(50) DEFAULT NULL,
    `vault_balance` INT DEFAULT 0,
    `employee_roster` JSON DEFAULT NULL, -- Array of CitizenIDs/Ranks
    `pos_settings` JSON DEFAULT NULL -- Pricing/Invoice configurations
);

-- 5. TACTICAL GEAR & SIGNAL INTERCEPTION
CREATE TABLE IF NOT EXISTS `zh_tactical_gear` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `item_name` VARCHAR(50) DEFAULT 'spectre_mic',
    `connected_phone` VARCHAR(50) DEFAULT NULL, -- Linked Phone Serial
    `encryption_key` VARCHAR(50) DEFAULT NULL,
    `last_used` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 5. REAL ESTATE & HOUSING MARKET
CREATE TABLE IF NOT EXISTS `zh_realestate_properties` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `address` VARCHAR(255) NOT NULL,
    `price` INT NOT NULL,
    `owner_cid` VARCHAR(50) DEFAULT NULL,
    `keys_issued` JSON DEFAULT NULL, -- Array of CitizenIDs
    `is_safehouse` TINYINT(1) DEFAULT 0,
    `interior_data` JSON DEFAULT NULL
);

-- 6. BANKING POS & INVOICE SYSTEM
CREATE TABLE IF NOT EXISTS `zh_invoices` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `sender_cid` VARCHAR(50) NOT NULL, -- The Business or Operative sending the bill
    `receiver_cid` VARCHAR(50) NOT NULL,
    `amount` INT NOT NULL,
    `description` VARCHAR(255) DEFAULT 'SERVICE_RENDERED',
    `status` ENUM('pending', 'paid', 'cancelled') DEFAULT 'pending',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 7. CRIMINAL ACTIVITY TELEMETRY
CREATE TABLE IF NOT EXISTS `zh_criminal_activity` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `citizenid` VARCHAR(50) NOT NULL,
    `activity_type` VARCHAR(100) NOT NULL, -- 'USB_BREACH', 'HEIST_INITIALIZED', etc.
    `timestamp` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `details` TEXT DEFAULT NULL
);

-- 8. OPERATIVE PERFORMANCE & STATS (LEVELING)
CREATE TABLE IF NOT EXISTS `zh_operative_stats` (
    `citizenid` VARCHAR(50) PRIMARY KEY,
    `total_revenue` BIGINT DEFAULT 0,
    `heists_completed` INT DEFAULT 0,
    `missions_completed` INT DEFAULT 0,
    `tactical_level` INT DEFAULT 1,
    `xp_standing` INT DEFAULT 0,
    `reputation_score` INT DEFAULT 100, -- Neutral standing
    `achievements` JSON DEFAULT NULL -- Array of unlocked milestones
);

-- 9. TIERED VEHICLE REGISTRY & PERFORMANCE
CREATE TABLE IF NOT EXISTS `zh_vehicle_performance` (
    `plate` VARCHAR(20) PRIMARY KEY,
    `owner_cid` VARCHAR(50) NOT NULL,
    `model_name` VARCHAR(50) NOT NULL,
    `vehicle_tier` ENUM('standard', 'professional', 'elite', 'exotic', 'nexus') DEFAULT 'standard',
    `modifications` JSON DEFAULT NULL, -- Performance manifest (Engine, Turbo, etc)
    `insurance_status` TINYINT(1) DEFAULT 1,
    `garage_location` VARCHAR(100) DEFAULT 'PILLBOX_MAIN',
    `vin_number` VARCHAR(50) UNIQUE NOT NULL
);

-- 10. GLOBAL SYNDICATE LEADERBOARD
CREATE TABLE IF NOT EXISTS `zh_syndicate_leaderboard` (
    `group_name` VARCHAR(50) PRIMARY KEY,
    `total_cell_revenue` BIGINT DEFAULT 0,
    `successful_operations` INT DEFAULT 0,
    `global_rank` INT DEFAULT 0,
    `reputation_tier` ENUM('ghost', 'shadow', 'syndicate', 'nexus_core') DEFAULT 'ghost',
    `last_activity` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 11. AERIAL LOGISTICS (DRONE LOGS)
CREATE TABLE IF NOT EXISTS `zh_drone_delivery_logs` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `recipient_cid` VARCHAR(50) NOT NULL,
    `drone_type` VARCHAR(50) DEFAULT 'elite',
    `assets_delivered` JSON DEFAULT NULL,
    `rc_cost` INT DEFAULT 1500,
    `timestamp` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 12. BUSINESS SHOP MANIFEST (Customizable Stock)
CREATE TABLE IF NOT EXISTS `zh_business_shops` (
    `shop_id` VARCHAR(50) PRIMARY KEY, -- e.g., 'ammu_downtown'
    `owner_cid` VARCHAR(50) DEFAULT NULL,
    `stock_manifest` JSON DEFAULT NULL, -- [{name: 'WEAPON_PISTOL', price: 2500, enabled: true}]
    `vault_balance` INT DEFAULT 0,
    `last_restock` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 13. DRUG MARKET STANDING (Relationship System)
CREATE TABLE IF NOT EXISTS `zh_drug_market_standing` (
    `citizenid` VARCHAR(50) PRIMARY KEY,
    `rep_score` INT DEFAULT 0, -- 0-1000
    `total_sales` INT DEFAULT 0,
    `total_revenue_earned` INT DEFAULT 0,
    `favorite_sector` VARCHAR(50) DEFAULT 'DOWNTOWN',
    `last_sale` TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 14. AUCTION HOUSE LISTINGS (Global Exchange)
CREATE TABLE IF NOT EXISTS `zh_auction_listings` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `seller_cid` VARCHAR(50) NOT NULL,
    `item_name` VARCHAR(50) NOT NULL,
    `item_label` VARCHAR(100) NOT NULL,
    `count` INT DEFAULT 1,
    `start_price` INT NOT NULL,
    `current_bid` INT DEFAULT 0,
    `highest_bidder_cid` VARCHAR(50) DEFAULT NULL,
    `expiry_time` DATETIME NOT NULL,
    `rarity` ENUM('common', 'rare', 'epic', 'nexus') DEFAULT 'common',
    `metadata` JSON DEFAULT NULL,
    `status` ENUM('active', 'sold', 'expired') DEFAULT 'active'
);
