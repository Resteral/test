Config = {}

-- ============================================================
-- PROPS & VISUALS
-- Ensure these match standard GTA 5 plant props or custom ones
-- ============================================================
Config.Props = {
    pot_empty = 'bkr_prop_weed_empty_01a',   -- Empty pot (default)
    pot_soil = 'bkr_prop_weed_dirt_01a',     -- Pot with dirt (default)
    seedling = 'weed_stage1',                -- Custom Model Stage 1
    growing = 'weed_stage2',                 -- Custom Model Stage 2
    mature = 'weed_stage3',                  -- Custom Model Stage 3
    seeding = 'weed_stage3',                 -- Custom Model Stage 3 (reuse for seeds)
    dead = 'bkr_prop_weed_01_small_01b'      -- Dead/wilted plant (default)
}

-- Interaction distance
Config.InteractRadius = 1.5

-- ============================================================
-- ITEMS (MUST exist in ox_inventory data/items.lua)
-- ============================================================
Config.PotItem = 'empty_pot'
Config.SoilItem = 'potting_soil'
Config.SeedItem = 'weed_seed'
Config.WaterItem = 'water_bottle'
Config.FertilizerItem = 'fertilizer'

-- Rewards
Config.BudItem = 'weed_bud'
Config.SeedReward = 'weed_seed'

-- ============================================================
-- GROWTH TIMERS (in milliseconds)
-- Set very low for testing! (10 seconds, 20 seconds, 30 seconds)
-- ============================================================
Config.GrowTime = 10 * 1000 
Config.SeedTime = 20 * 1000 
Config.DeathTime = 30 * 1000 

-- ============================================================
-- HARVEST CONFIG
-- ============================================================
Config.FullBudMin = 5
Config.FullBudMax = 12

Config.SeedHarvestMin = 2
Config.SeedHarvestMax = 4

Config.FertilizerBonus = 1.5 -- 50% more yield
Config.EarlyPenaltyFactor = 0.5 -- 50% less if harvested early
Config.DroughtPenalty = 0.5 -- 50% less if not watered