Config = {}

-- ============================================================================
-- GENERAL SETTINGS
-- ============================================================================
Config.Debug = false
Config.UseOxTarget = true -- Uses ox_target for interactions
Config.NotificationSystem = 'ox' -- 'ox' or 'qbx'

-- ============================================================================
-- PLANTER BOX
-- ============================================================================
Config.PlanterBox = {
    model = 'prop_pot_plant_01a',        -- The world model for the planter box
    placeDistance = 2.0,                 -- How far in front to place
    maxBoxesPerPlayer = 10,              -- Max planter boxes one player can have
    requirePlanter = true,               -- Seeds can only be planted in planter boxes
}

-- Which GTA models count as a planter (for ox_target detection)
Config.PlanterModels = {
    [`prop_pot_plant_01a`] = true,
    [`prop_pot_plant_01b`] = true,
    [`prop_pot_plant_01c`] = true,
    [`prop_pot_plant_02`] = true,
    [`prop_pot_plant_03`] = true,
}

-- ============================================================================
-- DRUG TYPES & GROWING CONFIGURATION
-- ============================================================================
Config.DrugTypes = {
    ['weed'] = {
        label = 'Marijuana',
        seedItem = 'weed_seed',
        harvestItem = 'weed_raw',
        processedItem = 'weed_baggy',
        -- Realistic growth stage models (soil pot → seedling → bushy plant → tall plant → budding → full bud)
        stageModels = {
            'prop_pot_plant_01a',         -- Stage 0: Empty soil pot
            'prop_weed_01',              -- Stage 1: Small seedling sprouting
            'prop_weed_01',              -- Stage 2: Getting bushy (scaled up)
            'prop_weed_02',              -- Stage 3: Tall with leaves
            'prop_weed_02',              -- Stage 4: Budding (scaled up)
            'prop_weed_01',              -- Stage 5: Full bud ready for harvest
        },
        stageScales = {
            0.4,    -- Stage 0: tiny pot
            0.5,    -- Stage 1: small seedling
            0.7,    -- Stage 2: medium bush
            0.85,   -- Stage 3: tall plant
            1.0,    -- Stage 4: full size budding
            1.1,    -- Stage 5: heavy with buds
        },
        -- Legacy fallback
        propModel = 'prop_weed_01',
        grownPropModel = 'prop_weed_01',
        seedlingPropModel = 'prop_pot_plant_01a',
        growthStages = 5,
        growthTimePerStage = 120,                  -- Seconds per growth stage (2 min each = 10 min total)
        waterNeeded = true,
        waterInterval = 180,                       -- Must water every 3 min or quality drops
        fertilizerBoost = 1.25,                    -- 25% quality boost with fertilizer
        baseQuality = 50,                          -- Base quality (0-100)
        maxPlantsPerLab = 6,
        harvestAmount = { min = 2, max = 5 },
        processRatio = 3,                          -- 3 raw = 1 processed
        processTime = 15,                          -- Seconds to process
        sellPrice = { min = 150, max = 350 },
        color = { r = 76, g = 175, b = 80 },      -- Green
    },
    ['coke'] = {
        label = 'Cocaine',
        seedItem = 'coca_seed',
        harvestItem = 'coca_leaf',
        processedItem = 'coke_baggy',
        stageModels = {
            'prop_pot_plant_01a',         -- Stage 0: Empty pot
            'prop_plant_01a',            -- Stage 1: Tiny coca sprout
            'prop_plant_01b',            -- Stage 2: Small bush
            'prop_plant_fern_01a',       -- Stage 3: Leafy bush
            'prop_plant_fern_01b',       -- Stage 4: Full coca bush
            'prop_plant_fern_01a',       -- Stage 5: Dense with leaves
            'prop_plant_fern_01b',       -- Stage 6: Ready to harvest
        },
        stageScales = {
            0.4,    -- Stage 0
            0.5,    -- Stage 1
            0.65,   -- Stage 2
            0.8,    -- Stage 3
            0.9,    -- Stage 4
            1.0,    -- Stage 5
            1.1,    -- Stage 6
        },
        propModel = 'prop_plant_fern_01b',
        grownPropModel = 'prop_plant_fern_01b',
        seedlingPropModel = 'prop_pot_plant_01a',
        growthStages = 6,
        growthTimePerStage = 180,                  -- 3 min each = 18 min total
        waterNeeded = true,
        waterInterval = 240,
        fertilizerBoost = 1.2,
        baseQuality = 40,
        maxPlantsPerLab = 4,
        harvestAmount = { min = 1, max = 3 },
        processRatio = 4,                          -- 4 leaves = 1 baggy
        processTime = 25,
        sellPrice = { min = 350, max = 750 },
        color = { r = 255, g = 255, b = 255 },    -- White
    },
    ['meth'] = {
        label = 'Methamphetamine',
        seedItem = nil,                            -- Meth doesn't grow from seeds
        harvestItem = nil,
        processedItem = 'meth_baggy',
        propModel = nil,
        grownPropModel = nil,
        seedlingPropModel = nil,
        growthStages = 0,
        growthTimePerStage = 0,
        waterNeeded = false,
        waterInterval = 0,
        fertilizerBoost = 0,
        baseQuality = 30,
        maxPlantsPerLab = 0,
        harvestAmount = { min = 0, max = 0 },
        processRatio = 0,
        processTime = 35,
        sellPrice = { min = 500, max = 1200 },
        color = { r = 33, g = 150, b = 243 },     -- Blue
        cookingIngredients = {
            { item = 'pseudoephedrine', amount = 2 },
            { item = 'acetone', amount = 1 },
            { item = 'lithium', amount = 1 },
        },
        cookYield = { min = 2, max = 4 },
    },
}

-- ============================================================================
-- GROWING MINIGAME: Water Timing
-- A moving bar goes back and forth — press SPACE when it's in the green zone
-- Simple, fast, satisfying
-- ============================================================================
Config.GrowMinigame = {
    enabled = true,                     -- Set false to skip minigames entirely
    barSpeed = 2.0,                     -- Speed of the moving indicator (higher = harder)
    greenZoneSize = 0.18,               -- Size of the green target zone (0.1-0.5, lower = harder)
    -- Watering minigame: easier
    watering = {
        barSpeed = 1.5,
        greenZoneSize = 0.25,
        rounds = 2,                     -- How many rounds to pass
    },
    -- Planting minigame: medium
    planting = {
        barSpeed = 2.0,
        greenZoneSize = 0.20,
        rounds = 2,
    },
    -- Harvesting minigame: harder (quality depends on it)
    harvesting = {
        barSpeed = 2.5,
        greenZoneSize = 0.15,
        rounds = 3,
    },
}

-- ============================================================================
-- SUPPLY ITEMS (purchasable from dealers or found)
-- ============================================================================
Config.SupplyItems = {
    ['water_bottle'] = { label = 'Water Bottle', usable = true },
    ['fertilizer'] = { label = 'Fertilizer', usable = true },
    ['pseudoephedrine'] = { label = 'Pseudoephedrine', usable = false },
    ['acetone'] = { label = 'Acetone', usable = false },
    ['lithium'] = { label = 'Lithium Strip', usable = false },
    ['empty_baggy'] = { label = 'Empty Baggy', usable = false },
    ['lab_equipment'] = { label = 'Lab Equipment', usable = false },
}

-- ============================================================================
-- DRUG LAB LOCATIONS (Inside properties / houses)
-- ============================================================================
-- These define where players can set up drug labs in the world.
-- Each one ties to a property ID from qbx_properties or is a standalone location.
Config.LabLocations = {
    {
        id = 'grove_lab',
        label = 'Grove Street Lab',
        coords = vector3(-15.52, -1443.87, 31.10),    -- Entrance/interaction point
        interiorCoords = vector3(-15.52, -1443.87, 31.10),
        radius = 15.0,
        plantZone = vector3(-12.0, -1441.0, 31.10),   -- Where plants go
        processZone = vector3(-18.0, -1445.0, 31.10),  -- Where processing table is
        storageZone = vector3(-14.0, -1446.0, 31.10),  -- Storage stash
        maxPlants = 6,
        propertyId = nil,                               -- Link to qbx_properties ID (nil = standalone)
        blip = false,
        owner = nil,                                    -- Set dynamically
    },
    {
        id = 'sandy_lab',
        label = 'Sandy Shores Lab',
        coords = vector3(1391.77, 3614.80, 38.94),
        interiorCoords = vector3(1391.77, 3614.80, 38.94),
        radius = 15.0,
        plantZone = vector3(1394.0, 3617.0, 38.94),
        processZone = vector3(1389.0, 3612.0, 38.94),
        storageZone = vector3(1392.0, 3610.0, 38.94),
        maxPlants = 8,
        propertyId = nil,
        blip = false,
        owner = nil,
    },
    {
        id = 'paleto_lab',
        label = 'Paleto Bay Lab',
        coords = vector3(-166.66, 6424.73, 31.48),
        interiorCoords = vector3(-166.66, 6424.73, 31.48),
        radius = 15.0,
        plantZone = vector3(-163.0, 6427.0, 31.48),
        processZone = vector3(-169.0, 6422.0, 31.48),
        storageZone = vector3(-167.0, 6420.0, 31.48),
        maxPlants = 10,
        propertyId = nil,
        blip = false,
        owner = nil,
    },
}

-- ============================================================================
-- PROCESSING TABLE PROPS
-- ============================================================================
Config.ProcessingProps = {
    table = 'prop_table_01',
    methLab = 'prop_meth_setup',
    dryingRack = 'prop_rail_clothing01',
    scale = 'prop_cs_kitchen_scale',
}

-- ============================================================================
-- ROBBERY CONFIGURATION
-- ============================================================================
Config.Robbery = {
    enabled = true,
    cooldown = 1800,                     -- 30 min cooldown between robberies of same lab
    minPlayersOnline = 0,                -- Minimum players online to allow robbery
    requiredItem = 'lockpick',           -- Item needed to initiate robbery
    alertPolice = true,                  -- Alert police when robbery starts
    policeAlertChance = 75,              -- % chance police get notified
    robberAnimTime = 8,                  -- Seconds for each "grab" animation
    maxStealableItems = 10,              -- Max items that can be stolen per robbery
    discoveryRadius = 50.0,              -- Radius to discover nearby labs

    -- Minigame difficulty for lockpicking
    lockpickDifficulty = {
        circles = 3,                     -- Number of skillcheck circles
        speed = 15,                      -- Speed of the circle (lower = harder)
    },

    -- Safecracker minigame for supply safe
    safeDifficulty = {
        solutionLength = 4,
        duration = 30,
    },

    -- Alert messages
    policeAlertMessage = 'Suspicious activity reported at a residential property',
    policeAlertCode = '10-31',
}

-- ============================================================================
-- ANIMATION DICTIONARY REFERENCES
-- ============================================================================
Config.Anims = {
    planting = {
        dict = 'amb@world_human_gardener_plant@male@base',
        anim = 'base',
        duration = 5000,
    },
    watering = {
        dict = 'amb@world_human_gardener_plant@male@base',
        anim = 'base',
        duration = 4000,
    },
    harvesting = {
        dict = 'amb@prop_human_movie_bulb@base',
        anim = 'base',
        duration = 6000,
    },
    processing = {
        dict = 'anim@gangops@facility@servers@bodysearch@',
        anim = 'player_search',
        duration = 8000,
    },
    cooking = {
        dict = 'anim@heists@narcotics@funding@ch05',
        anim = 'yourfault_loop',
        duration = 10000,
    },
    robbing = {
        dict = 'anim@heists@ornate_bank@grab_cash_heels',
        anim = 'grab',
        duration = 8000,
    },
    lockpicking = {
        dict = 'anim@amb@clubhouse@tutorial@bkr_tut_ig3@',
        anim = 'machinic_loop_mechandplayer',
        duration = 10000,
    },
    searching = {
        dict = 'anim@gangops@facility@servers@bodysearch@',
        anim = 'player_search',
        duration = 5000,
    },
}

-- ============================================================================
-- QUALITY SYSTEM
-- ============================================================================
Config.Quality = {
    -- Quality degrades if not watered
    droughtPenalty = 10,         -- Quality lost per missed water interval
    -- Quality bonus for fertilizer
    fertilizerBonus = 15,        -- One-time quality boost per fertilizer use
    -- Max quality
    maxQuality = 100,
    -- Quality affects sell price multiplier
    qualityMultipliers = {
        { min = 0, max = 25, multiplier = 0.5, label = 'Trash' },
        { min = 26, max = 50, multiplier = 0.75, label = 'Low Grade' },
        { min = 51, max = 75, multiplier = 1.0, label = 'Mid Grade' },
        { min = 76, max = 90, multiplier = 1.25, label = 'High Grade' },
        { min = 91, max = 100, multiplier = 1.5, label = 'Premium' },
    },
}

-- ============================================================================
-- NUI / HUD SETTINGS
-- ============================================================================
Config.HUD = {
    showGrowthProgress = true,
    showQualityIndicator = true,
    showWaterLevel = true,
    showMinigameHints = true,
}

-- ============================================================================
-- SOUNDS
-- ============================================================================
Config.Sounds = {
    plantSeed = { name = 'PICK_UP', set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    waterPlant = { name = 'PICK_UP', set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    harvest = { name = 'PICK_UP', set = 'HUD_FRONTEND_DEFAULT_SOUNDSET' },
    processComplete = { name = 'CHECKPOINT_PERFECT', set = 'HUD_MINI_GAME_SOUNDSET' },
    robberyStart = { name = 'Beep_Red', set = 'DLC_HEIST_HACKING_SNAKE_SOUNDS' },
    robberySuccess = { name = 'CHECKPOINT_PERFECT', set = 'HUD_MINI_GAME_SOUNDSET' },
    robberyFail = { name = 'Beep_Red', set = 'DLC_HEIST_HACKING_SNAKE_SOUNDS' },
    minigameSuccess = { name = 'CHECKPOINT_PERFECT', set = 'HUD_MINI_GAME_SOUNDSET' },
    minigameFail = { name = 'CHECKPOINT_MISSED', set = 'HUD_MINI_GAME_SOUNDSET' },
}
