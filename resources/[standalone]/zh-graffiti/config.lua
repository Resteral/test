Config = {}

-- ============================================================================
-- GENERAL
-- ============================================================================
Config.Debug = false
Config.SprayCanItem = 'spray_can'           -- Item needed to tag
Config.SprayCanColors = {                    -- Available spray colors
    { name = 'Red', hex = '#FF0000', item = 'spray_can_red' },
    { name = 'Blue', hex = '#0066FF', item = 'spray_can_blue' },
    { name = 'Green', hex = '#00FF00', item = 'spray_can_green' },
    { name = 'Yellow', hex = '#FFD700', item = 'spray_can_yellow' },
    { name = 'Purple', hex = '#9B30FF', item = 'spray_can_purple' },
    { name = 'White', hex = '#FFFFFF', item = 'spray_can_white' },
    { name = 'Black', hex = '#111111', item = 'spray_can_black' },
    { name = 'Orange', hex = '#FF6600', item = 'spray_can_orange' },
    { name = 'Pink', hex = '#FF69B4', item = 'spray_can_pink' },
    { name = 'Cyan', hex = '#00FFFF', item = 'spray_can_cyan' },
}

-- ============================================================================
-- TAGGING
-- ============================================================================
Config.Tagging = {
    maxDistance = 2.0,                       -- Must be within 2m of wall
    sprayDuration = 8000,                    -- 8 seconds to spray
    fadeTime = 72,                           -- Hours before tag fades (3 days)
    maxTagsPerPlayer = 15,                   -- Max active tags per player
    maxTagsPerArea = 30,                     -- Max tags in one territory zone
    xpPerTag = 10,                           -- XP earned per tag
    cleanupCost = 500,                       -- Cost for city to clean graffiti
}

-- ============================================================================
-- TERRITORY ZONES
-- ============================================================================
Config.Territories = {
    {
        id = 'grove',
        name = 'Grove Street',
        center = vector3(-15.0, -1440.0, 31.0),
        radius = 200.0,
        blip = { sprite = 310, color = 2, scale = 0.8 },
    },
    {
        id = 'ballas',
        name = 'Ballas Territory',
        center = vector3(89.0, -1960.0, 21.0),
        radius = 250.0,
        blip = { sprite = 310, color = 27, scale = 0.8 },
    },
    {
        id = 'vagos',
        name = 'Vagos Territory',
        center = vector3(335.0, -2050.0, 21.0),
        radius = 200.0,
        blip = { sprite = 310, color = 46, scale = 0.8 },
    },
    {
        id = 'downtown',
        name = 'Downtown',
        center = vector3(215.0, -810.0, 30.0),
        radius = 300.0,
        blip = { sprite = 310, color = 0, scale = 0.8 },
    },
    {
        id = 'sandy',
        name = 'Sandy Shores',
        center = vector3(1392.0, 3614.0, 38.0),
        radius = 300.0,
        blip = { sprite = 310, color = 17, scale = 0.8 },
    },
    {
        id = 'paleto',
        name = 'Paleto Bay',
        center = vector3(-166.0, 6424.0, 31.0),
        radius = 250.0,
        blip = { sprite = 310, color = 3, scale = 0.8 },
    },
}

-- ============================================================================
-- GRAFFITI DESIGNS (preset stencils players can choose)
-- ============================================================================
Config.Designs = {
    { id = 'skull', name = 'Skull', icon = '💀', unlockLevel = 0 },
    { id = 'crown', name = 'Crown', icon = '👑', unlockLevel = 0 },
    { id = 'flame', name = 'Flames', icon = '🔥', unlockLevel = 2 },
    { id = 'diamond', name = 'Diamond', icon = '💎', unlockLevel = 3 },
    { id = 'snake', name = 'Snake', icon = '🐍', unlockLevel = 5 },
    { id = 'dragon', name = 'Dragon', icon = '🐉', unlockLevel = 8 },
    { id = 'reaper', name = 'Reaper', icon = '☠️', unlockLevel = 10 },
    { id = 'wings', name = 'Wings', icon = '🦅', unlockLevel = 12 },
    { id = 'custom', name = 'Custom Text', icon = '✍️', unlockLevel = 15 },
}

-- ============================================================================
-- REPUTATION & LEVELING
-- ============================================================================
Config.Reputation = {
    xpPerTag = 10,
    xpPerTerritoryClaim = 50,
    xpPerCleanup = -5,                      -- Lose XP when your tag is cleaned
    levelThresholds = {
        0, 50, 150, 300, 500, 800, 1200, 1800, 2500, 3500,
        5000, 7000, 9500, 12500, 16000, 20000,
    },
    titles = {
        'Toy',              -- Level 0
        'Tagger',           -- Level 1
        'Writer',           -- Level 2
        'Bomber',           -- Level 3
        'Burner',           -- Level 4
        'All City',         -- Level 5
        'King',             -- Level 6
        'Legend',           -- Level 7
        'Vandal Lord',      -- Level 8
        'Ghost',            -- Level 9
        'Street Prophet',   -- Level 10
        'Wall Phantom',     -- Level 11
        'Ink Demon',        -- Level 12
        'Art God',          -- Level 13
        'Untouchable',      -- Level 14
        'Immortal',         -- Level 15
    },
}

-- ============================================================================
-- SPRAY ANIMATION
-- ============================================================================
Config.Anims = {
    spray = {
        dict = 'switch@franklin@lamar_tagging_wall',
        anim = 'youre_not_a_g_f',
        duration = 8000,
    },
    clean = {
        dict = 'misscarsteal4@actress',
        anim = 'intoscene_actress',
        duration = 5000,
    },
}

-- ============================================================================
-- GANG WAR (triggered by mass tagging enemy territory)
-- ============================================================================
Config.GangWar = {
    enabled = true,
    tagsToTrigger = 5,                      -- 5 enemy tags in zone = gang war event
    warDuration = 600,                      -- 10 minute gang war
    cooldown = 3600,                        -- 1 hour cooldown between wars
    rewards = {
        winner = { money = 5000, xp = 200 },
        loser = { money = 0, xp = 25 },
    },
}
