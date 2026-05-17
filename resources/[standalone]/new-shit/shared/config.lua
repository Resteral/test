Config = {}

-- ============================================
-- WEED GROWING
-- ============================================
Config.Weed = {
    -- Growth time in seconds per stage (adjust for your server)
    -- Stage 1 -> 2, Stage 2 -> 3
    GrowthTime = {
        [1] = 300,   -- 5 min seedling -> vegetative
        [2] = 600,   -- 10 min vegetative -> flowering
    },

    -- Water system
    Water = {
        max = 100,
        drainPerMinute = 2,        -- loses 2 water per minute
        wateringCanItem = 'watering_can',
        waterAmountPerUse = 30,    -- how much water per pour
        deathThreshold = 0,        -- dies at 0 water
    },

    -- Temperature system (in Fahrenheit, GTA-style)
    Temperature = {
        idealMin = 68,
        idealMax = 78,
        damageBelow = 55,
        damageAbove = 90,
        -- Temperature changes based on nearby props
        -- Heater item: +temp, Fan item: -temp
        heaterItem = 'space_heater',
        fanItem = 'fan',
        heaterBoost = 5,      -- degrees per minute
        fanReduction = 5,
        tempDriftPerMinute = 0.5, -- natural drift toward outside temp
        healthDamagePerMinute = 2, -- health lost when outside ideal range
    },

    -- Plant health
    Health = {
        max = 100,
        -- Plant dies below this
        deathThreshold = 0,
        -- Yield quality based on health at harvest
        -- 100 health = max yield, 50 health = half yield
    },

    -- Harvest
    Harvest = {
        item = 'weed_bud',
        minYield = 2,
        maxYield = 8,
        seedReturnChance = 0.5,  -- 50% chance to get a seed back
        seedItem = 'weed_seed',
    },

    -- Plant prop models per stage
    Models = {
        [1] = 'weed_stage1',
        [2] = 'weed_stage2',
        [3] = 'weed_stage3',
    },

    -- Seed item
    SeedItem = 'weed_seed',

    -- Planting distance
    PlantDistance = 2.0,

    -- Max plants per player
    MaxPlants = 10,
}

-- ============================================
-- PICKING MINIGAME
-- ============================================
Config.Minigame = {
    -- How many rounds to complete
    Rounds = 3,

    -- Timing window (ms) - smaller = harder
    PerfectWindow = 150,    -- +/- ms for "perfect"
    GoodWindow = 300,       -- +/- ms for "good"
    OKWindow = 500,         -- +/- ms for "ok"

    -- Speed of the moving bar
    BarSpeed = 2.0,         -- multiplier

    -- Yield bonus for skill
    PerfectBonus = 1.5,
    GoodBonus = 1.2,
    OKBonus = 1.0,
    MissPenalty = 0.5,

    -- Fail after this many misses
    MaxMisses = 3,
}

-- ============================================
-- DRUG PROCESSING
-- ============================================
Config.Processing = {
    -- Weed -> Joint / Bag
    {
        input = { item = 'weed_bud', amount = 5 },
        output = { item = 'weed_bag', amount = 1 },
        time = 10,            -- seconds
        location = nil,       -- anywhere, or {x, y, z} for fixed location
        requires = {},        -- extra items needed (e.g. scales, baggies)
    },
    {
        input = { item = 'weed_bud', amount = 3 },
        output = { item = 'joint', amount = 3 },
        time = 5,
        requires = { { item = 'rolling_paper', amount = 1 } },
    },

    -- Coke processing
    {
        input = { item = 'coca_leaf', amount = 10 },
        output = { item = 'cocaine', amount = 1 },
        time = 20,
        requires = {
            { item = 'chemical_soda', amount = 1 },
        },
    },

    -- Meth processing
    {
        input = { item = 'pseudoephedrine', amount = 5 },
        output = { item = 'meth', amount = 2 },
        time = 30,
        requires = {
            { item = 'red_phosphorus', amount = 1 },
            { item = 'lye', amount = 1 },
        },
    },
}

-- ============================================
-- DRUG SELLING
-- ============================================
Config.Selling = {
    -- NPC dealers
    Dealers = {
        {
            name = 'Corner Boy',
            coords = vector4(-62.5, -1590.0, 29.0, 320.0),
            model = 'g_m_y_mexboss_01',
            buys = { 'joint', 'weed_bag' },
            prices = {
                joint = 50,
                weed_bag = 250,
            },
        },
        {
            name = 'The Plug',
            coords = vector4(337.0, -1602.0, 29.0, 160.0),
            model = 'g_m_y_mexboss_02',
            buys = { 'cocaine', 'meth' },
            prices = {
                cocaine = 800,
                meth = 600,
            },
        },
    },

    -- Sell cooldown (seconds)
    Cooldown = 30,

    -- Police alert chance (0.0 - 1.0)
    PoliceAlertChance = 0.15,

    -- Required police online to sell hard drugs
    MinPoliceForHard = 2,
}

-- ============================================
-- ITEMS (for your inventory framework)
-- Adjust these to match your inventory system
-- ============================================
Config.Items = {
    -- Seeds & Growing
    ['weed_seed']          = { label = 'Weed Seed',         weight = 0.1, stack = true },
    ['watering_can']       = { label = 'Watering Can',      weight = 1.0, stack = false },
    ['space_heater']       = { label = 'Space Heater',      weight = 5.0, stack = false },
    ['fan']                = { label = 'Fan',                weight = 3.0, stack = false },

    -- Raw Drugs
    ['weed_bud']           = { label = 'Weed Bud',          weight = 0.5, stack = true },
    ['coca_leaf']          = { label = 'Coca Leaf',         weight = 0.2, stack = true },
    ['pseudoephedrine']    = { label = 'Pseudoephedrine',   weight = 0.3, stack = true },

    -- Processed
    ['weed_bag']           = { label = 'Bag of Weed',       weight = 0.5, stack = true },
    ['joint']              = { label = 'Joint',             weight = 0.1, stack = true },
    ['cocaine']            = { label = 'Cocaine',           weight = 0.5, stack = true },
    ['meth']               = { label = 'Meth',              weight = 0.5, stack = true },

    -- Processing Supplies
    ['rolling_paper']      = { label = 'Rolling Paper',     weight = 0.05, stack = true },
    ['chemical_soda']      = { label = 'Baking Soda',       weight = 0.5, stack = true },
    ['red_phosphorus']     = { label = 'Red Phosphorus',    weight = 0.3, stack = true },
    ['lye']                = { label = 'Lye',               weight = 0.5, stack = true },
}
