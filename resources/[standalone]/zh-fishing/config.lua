Config = {}

-- ============================================================================
-- FISHING ZONES (water areas where fishing is allowed)
-- ============================================================================
Config.FishingZones = {
    {
        id = 'del_perro_pier',
        name = 'Del Perro Pier',
        coords = vector3(-1750.0, -1125.0, 13.0),
        radius = 80.0,
    },
    {
        id = 'vespucci_beach',
        name = 'Vespucci Beach',
        coords = vector3(-1250.0, -1500.0, 4.0),
        radius = 120.0,
    },
    {
        id = 'sandy_shores',
        name = 'Sandy Shores Lake',
        coords = vector3(1550.0, 3850.0, 30.0),
        radius = 100.0,
    },
    {
        id = 'paleto_cove',
        name = 'Paleto Cove',
        coords = vector3(-340.0, 6700.0, 2.0),
        radius = 90.0,
    },
    {
        id = 'pacific_open',
        name = 'Open Pacific',
        coords = vector3(-500.0, -2500.0, 0.0),
        radius = 500.0,
    },
    {
        id = 'alamo_sea',
        name = 'Alamo Sea',
        coords = vector3(800.0, 3750.0, 33.0),
        radius = 200.0,
    },
}

-- ============================================================================
-- FISH SPECIES (what you can catch)
-- ============================================================================
Config.Fish = {
    -- Common (Tier 1)
    { id = 'sardine',      name = 'Sardine',       tier = 1, weight = 0.3, price = 15,   rarity = 0.25, minDepth = 1, maxDepth = 15, speed = 1.5, size = 0.3 },
    { id = 'anchovy',      name = 'Anchovy',       tier = 1, weight = 0.2, price = 10,   rarity = 0.25, minDepth = 1, maxDepth = 10, speed = 2.0, size = 0.25 },
    { id = 'perch',        name = 'Perch',          tier = 1, weight = 1.0, price = 25,   rarity = 0.20, minDepth = 2, maxDepth = 20, speed = 1.2, size = 0.5 },
    { id = 'catfish',      name = 'Catfish',        tier = 1, weight = 2.5, price = 35,   rarity = 0.15, minDepth = 3, maxDepth = 25, speed = 0.8, size = 0.7 },

    -- Uncommon (Tier 2)
    { id = 'bass',         name = 'Largemouth Bass', tier = 2, weight = 3.0, price = 60,   rarity = 0.12, minDepth = 3, maxDepth = 30, speed = 1.8, size = 0.8 },
    { id = 'trout',        name = 'Rainbow Trout',  tier = 2, weight = 2.0, price = 50,   rarity = 0.10, minDepth = 2, maxDepth = 25, speed = 2.5, size = 0.6 },
    { id = 'walleye',      name = 'Walleye',        tier = 2, weight = 3.5, price = 70,   rarity = 0.08, minDepth = 5, maxDepth = 35, speed = 1.5, size = 0.9 },

    -- Rare (Tier 3)
    { id = 'salmon',       name = 'King Salmon',    tier = 3, weight = 8.0, price = 150,  rarity = 0.05, minDepth = 8, maxDepth = 50, speed = 3.0, size = 1.2 },
    { id = 'tuna',         name = 'Bluefin Tuna',   tier = 3, weight = 15.0, price = 250, rarity = 0.03, minDepth = 15, maxDepth = 80, speed = 4.0, size = 1.8 },
    { id = 'swordfish',    name = 'Swordfish',       tier = 3, weight = 25.0, price = 400, rarity = 0.02, minDepth = 20, maxDepth = 100, speed = 5.0, size = 2.2 },

    -- Legendary (Tier 4)
    { id = 'marlin',       name = 'Giant Marlin',    tier = 4, weight = 40.0, price = 800,  rarity = 0.008, minDepth = 30, maxDepth = 120, speed = 6.0, size = 3.0 },
    { id = 'mako_shark',   name = 'Mako Shark',      tier = 4, weight = 60.0, price = 1200, rarity = 0.004, minDepth = 40, maxDepth = 150, speed = 7.0, size = 3.5 },
    { id = 'koi_legend',   name = 'Golden Koi',      tier = 4, weight = 1.0, price = 2000,  rarity = 0.002, minDepth = 5, maxDepth = 20, speed = 2.0, size = 0.5 },

    -- Special (found items)
    { id = 'boot',         name = 'Old Boot',        tier = 0, weight = 2.0, price = 2,    rarity = 0.05, minDepth = 1, maxDepth = 10, speed = 0.0, size = 0.4 },
    { id = 'message',      name = 'Bottle Message',  tier = 0, weight = 0.5, price = 50,   rarity = 0.01, minDepth = 2, maxDepth = 15, speed = 0.0, size = 0.3 },
}

-- ============================================================================
-- FISHING RODS (tiered equipment)
-- ============================================================================
Config.Rods = {
    {
        id = 'bamboo_rod',
        name = 'Bamboo Rod',
        item = 'fishing_rod_1',
        tier = 1,
        maxCastDistance = 20.0,
        maxFishTier = 1,       -- Can only catch tier 1 and below
        reelSpeed = 0.5,
        lineStrength = 30,     -- How much tension before line snaps
        description = 'A basic bamboo rod. Catches common fish.',
        price = 100,
    },
    {
        id = 'carbon_rod',
        name = 'Carbon Fiber Rod',
        item = 'fishing_rod_2',
        tier = 2,
        maxCastDistance = 40.0,
        maxFishTier = 2,
        reelSpeed = 0.8,
        lineStrength = 60,
        description = 'Solid carbon fiber. Handles uncommon fish.',
        price = 500,
    },
    {
        id = 'titanium_rod',
        name = 'Titanium Pro Rod',
        item = 'fishing_rod_3',
        tier = 3,
        maxCastDistance = 60.0,
        maxFishTier = 3,
        reelSpeed = 1.2,
        lineStrength = 100,
        description = 'Professional grade. Catches rare fish.',
        price = 2000,
    },
    {
        id = 'legendary_rod',
        name = 'Mythril Rod',
        item = 'fishing_rod_4',
        tier = 4,
        maxCastDistance = 80.0,
        maxFishTier = 4,
        reelSpeed = 1.8,
        lineStrength = 200,
        description = 'Legendary rod. Only catchable from the sea itself.',
        price = 0,             -- Cannot be bought, only found
        foundInWater = true,   -- Can be fished up as a rare catch
    },
}

-- ============================================================================
-- BAIT
-- ============================================================================
Config.Bait = {
    { id = 'worm_bait',    name = 'Worm Bait',       item = 'worm_bait',     tierBonus = 0,  price = 10, attractRadius = 8.0 },
    { id = 'shrimp_bait',  name = 'Shrimp Bait',     item = 'shrimp_bait',   tierBonus = 1,  price = 30, attractRadius = 12.0 },
    { id = 'squid_bait',   name = 'Squid Bait',      item = 'squid_bait',    tierBonus = 2,  price = 80, attractRadius = 18.0 },
    { id = 'golden_bait',  name = 'Golden Lure',     item = 'golden_bait',   tierBonus = 3,  price = 500, attractRadius = 25.0 },
}

-- ============================================================================
-- UNDERWATER FISH SETTINGS
-- ============================================================================
Config.UnderwaterFish = {
    spawnRadius = 60.0,          -- How far from player fish can spawn
    maxFishVisible = 20,         -- Max fish rendered at once
    swimPatterns = {
        'straight',              -- Swim in one direction
        'circle',                -- Swim in circles
        'zigzag',                -- Zigzag pattern
        'hover',                 -- Stay in one area
        'school',                -- Group of small fish moving together
    },
    modelSize = {
        [0] = 0.2,               -- Special/junk
        [1] = 0.3,               -- Common
        [2] = 0.6,               -- Uncommon
        [3] = 1.0,               -- Rare
        [4] = 1.5,               -- Legendary
    },
    colors = {
        [0] = { r = 80, g = 70, b = 60 },       -- Brown/dirty (junk)
        [1] = { r = 140, g = 160, b = 180 },     -- Silver (common)
        [2] = { r = 80, g = 160, b = 120 },      -- Green-teal (uncommon)
        [3] = { r = 255, g = 200, b = 50 },      -- Gold (rare)
        [4] = { r = 255, g = 100, b = 255 },     -- Purple-pink (legendary)
    },
    glowIntensity = {
        [0] = 0,
        [1] = 0,
        [2] = 50,
        [3] = 120,
        [4] = 200,
    },
}

-- ============================================================================
-- CASTING & REELING MECHANICS
-- ============================================================================
Config.Mechanics = {
    castAnims = {
        prepare = { dict = 'mini@tennis', clip = 'forehand_ts_md_far' },
        cast = { dict = 'anim@move_m@jumper@base', clip = 'dive_start_run' },
        idle = { dict = 'amb@world_human_stand_fishing@idle_a', clip = 'idle_c' },
        reel = { dict = 'amb@world_human_stand_fishing@idle_a', clip = 'idle_c' },
        catch = { dict = 'anim@heists@ornate_bank@grab_cash', clip = 'grab' },
    },
    rodModel = 'prop_fishing_rod_01',
    rodBone = 18905,            -- Right hand bone
    rodOffset = vec3(0.1, 0.0, 0.0),
    rodRotation = vec3(90.0, 0.0, 0.0),
    bobberModel = 'prop_beachflag_01', -- Used as bobber
    castChargeTime = 2.0,       -- Hold to charge cast
    castCooldown = 3.0,         -- Seconds between casts
    nibbleDelay = { min = 3.0, max = 15.0 },   -- Time before fish nibbles
    hookWindow = 2.0,           -- Seconds to react to bite
    reelMinigameDuration = { min = 8.0, max = 25.0 }, -- Based on fish tier
    tensionMax = 100.0,
    tensionReelGain = 15.0,     -- How fast tension rises when reeling
    tensionFishPull = 10.0,     -- How much tension fish adds
    tensionDecay = 5.0,         -- Natural tension decay
    lineSnapThreshold = 100.0,
}

-- ============================================================================
-- FISH SELLING
-- ============================================================================
Config.SellLocations = {
    {
        name = 'Pier Fish Market',
        coords = vector3(-1755.0, -1120.0, 13.0),
        heading = 120.0,
        model = 's_f_y_fishmovetown_01',
    },
    {
        name = 'Sandy Shores Dock',
        coords = vector3(1565.0, 3860.0, 30.0),
        heading = 0.0,
        model = 's_m_m_autoshop_01',
    },
    {
        name = 'Paleto Fish Co.',
        coords = vector3(-325.0, 6710.0, 2.0),
        heading = 240.0,
        model = 's_m_m_fiboffice_01',
    },
}

-- ============================================================================
-- SHOPS
-- ============================================================================
Config.ShopLocations = {
    {
        name = 'Bait & Tackle Shop',
        coords = vector3(-1748.0, -1118.0, 13.0),
        heading = 310.0,
        model = 's_m_m_ammucity',
        items = {
            { name = 'fishing_rod_1', price = 100 },
            { name = 'fishing_rod_2', price = 500 },
            { name = 'fishing_rod_3', price = 2000 },
            { name = 'worm_bait', price = 10 },
            { name = 'shrimp_bait', price = 30 },
            { name = 'squid_bait', price = 80 },
            { name = 'golden_bait', price = 500 },
        },
    },
}

-- ============================================================================
-- XP & LEVELS
-- ============================================================================
Config.Levels = {
    xpPerCatch = 10,
    xpPerRareCatch = 50,
    levelThresholds = {
        0, 100, 250, 500, 1000, 2000, 3500, 5500, 8000, 11000, 15000
    },
    titles = {
        'Novice', 'Apprentice', 'Angler', 'Skilled Angler', 'Expert',
        'Master', 'Grand Master', 'Legend', 'Sea Wolf', 'Deep Sea King',
        'Ocean Lord',
    },
    perks = {
        -- Level perks unlock better catch rates
        [1] = { castBonus = 0.0, luckBonus = 0.0 },
        [2] = { castBonus = 0.05, luckBonus = 0.02 },
        [3] = { castBonus = 0.10, luckBonus = 0.05 },
        [4] = { castBonus = 0.15, luckBonus = 0.08 },
        [5] = { castBonus = 0.20, luckBonus = 0.12 },
        [6] = { castBonus = 0.25, luckBonus = 0.15 },
        [7] = { castBonus = 0.30, luckBonus = 0.18 },
        [8] = { castBonus = 0.35, luckBonus = 0.22 },
        [9] = { castBonus = 0.40, luckBonus = 0.25 },
        [10] = { castBonus = 0.45, luckBonus = 0.30 },
    },
}
