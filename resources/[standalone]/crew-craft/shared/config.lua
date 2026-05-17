CC = CC or {}

CC.Config = {
    -- ============================================
    -- CRAFTING BENCH
    -- ============================================
    Crafting = {
        InteractDistance = 2.5,

        -- Bench locations (add more or make them placeable)
        Benches = {
            { coords = vector3(1009.5, -1905.0, 30.8), heading = 0.0 },
        },

        -- XP per craft
        BaseXP = 25,
        BonusXPPerTier = 15,
    },

    -- ============================================
    -- PROGRESSION / SKILLS
    -- ============================================
    Progression = {
        -- XP required per level (cumulative)
        XPPerLevel = 100,
        MaxLevel = 50,

        -- Skills
        Skills = {
            crafting   = { label = 'Crafting',      icon = '🔨', color = '#f59e0b' },
            cooking    = { label = 'Cooking',        icon = '🧪', color = '#a855f7' },
            hacking    = { label = 'Hacking',        icon = '💻', color = '#06b6d4' },
            graverobbing = { label = 'Grave Robbing', icon = '💀', color = '#6b7280' },
            combat     = { label = 'Combat',         icon = '⚔️', color = '#ef4444' },
            stealth    = { label = 'Stealth',        icon = '👁️', color = '#22c55e' },
        },

        -- Stat bonuses per level
        BonusPerLevel = {
            crafting = { yieldBonus = 0.02 },       -- +2% yield per level
            cooking  = { speedBonus = 0.01 },        -- +1% faster processing per level
            hacking  = { windowBonus = 5 },           -- +5ms timing window per level
            graverobbing = { luckBonus = 0.01 },     -- +1% rare loot per level
            combat   = { damageBonus = 0.01 },       -- +1% damage per level
            stealth  = { detectionReduction = 0.01 }, -- -1% detection per level
        },
    },

    -- ============================================
    -- CREW / GANG SYSTEM
    -- ============================================
    Crew = {
        MaxMembers = 10,
        CreateCost = 5000,     -- cash to create a crew
        MaxNameLength = 24,
        MaxTagLength = 4,

        Ranks = {
            { id = 'boss',     label = 'Boss',      level = 4, canInvite = true,  canKick = true,  canPromote = true },
            { id = 'underboss', label = 'Underboss', level = 3, canInvite = true,  canKick = true,  canPromote = false },
            { id = 'captain',  label = 'Captain',    level = 2, canInvite = true,  canKick = false, canPromote = false },
            { id = 'soldier',  label = 'Soldier',    level = 1, canInvite = false, canKick = false, canPromote = false },
        },

        -- Crew perks
        Perks = {
            [3]  = 'Crew blip on map',
            [5]  = '+5% sell prices for all members',
            [8]  = 'Crew stash unlocked',
            [10] = '+10% XP for all members',
        },

        -- Crew levels based on total member XP
        XPPerLevel = 500,
        MaxCrewLevel = 15,
    },

    -- ============================================
    -- WEARABLES
    -- ============================================
    Wearables = {
        Slots = {
            'head',
            'body',
            'hands',
            'feet',
            'backpack',
        },
    },
}
