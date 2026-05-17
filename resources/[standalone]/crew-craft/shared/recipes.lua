CC = CC or {}

-- ============================================
-- CRAFTING RECIPES
-- Organized by category, unlocked by crafting level
-- ============================================
CC.Recipes = {
    -- ==========================================
    -- GEAR - Gloves, Bags, Armor
    -- ==========================================
    {
        id = 'latex_gloves',
        category = 'gear',
        label = 'Latex Gloves',
        output = { item = 'latex_gloves', amount = 2 },
        inputs = {
            { item = 'adhesive', amount = 1 },
        },
        time = 5,
        requiredLevel = 1,
        xp = 15,
    },
    {
        id = 'sales_gloves',
        category = 'gear',
        label = 'Hustler Gloves',
        output = { item = 'sales_gloves', amount = 1 },
        inputs = {
            { item = 'leather', amount = 3 },
            { item = 'adhesive', amount = 1 },
        },
        time = 15,
        requiredLevel = 5,
        xp = 40,
    },
    {
        id = 'hacking_gloves',
        category = 'gear',
        label = 'Hacking Gloves',
        output = { item = 'hacking_gloves', amount = 1 },
        inputs = {
            { item = 'fabric', amount = 2 },
            { item = 'electronics', amount = 3 },
        },
        time = 20,
        requiredLevel = 8,
        xp = 50,
    },
    {
        id = 'graverobbing_gloves',
        category = 'gear',
        label = 'Graverobber Gloves',
        output = { item = 'graverobbing_gloves', amount = 1 },
        inputs = {
            { item = 'leather', amount = 3 },
            { item = 'bone_fragment', amount = 5 },
            { item = 'adhesive', amount = 2 },
        },
        time = 20,
        requiredLevel = 10,
        xp = 55,
    },
    {
        id = 'black_market_gloves',
        category = 'gear',
        label = 'Black Market Gloves',
        output = { item = 'black_market_gloves', amount = 1 },
        inputs = {
            { item = 'leather', amount = 5 },
            { item = 'kevlar_plate', amount = 1 },
            { item = 'electronics', amount = 2 },
        },
        time = 30,
        requiredLevel = 20,
        xp = 80,
    },
    {
        id = 'ghost_gloves',
        category = 'gear',
        label = 'Ghost Gloves',
        output = { item = 'ghost_gloves', amount = 1 },
        inputs = {
            { item = 'fabric', amount = 5 },
            { item = 'electronics', amount = 5 },
            { item = 'cursed_amulet', amount = 1 },
        },
        time = 45,
        requiredLevel = 30,
        xp = 120,
    },
    {
        id = 'duffel_bag',
        category = 'gear',
        label = 'Duffel Bag',
        output = { item = 'duffel_bag', amount = 1 },
        inputs = {
            { item = 'fabric', amount = 5 },
            { item = 'adhesive', amount = 2 },
        },
        time = 15,
        requiredLevel = 3,
        xp = 30,
    },
    {
        id = 'military_backpack',
        category = 'gear',
        label = 'Military Backpack',
        output = { item = 'military_backpack', amount = 1 },
        inputs = {
            { item = 'fabric', amount = 10 },
            { item = 'leather', amount = 5 },
            { item = 'scrap_metal', amount = 3 },
        },
        time = 30,
        requiredLevel = 15,
        xp = 70,
    },

    -- ==========================================
    -- ARMOR / CLOTHING
    -- ==========================================
    {
        id = 'hoodie',
        category = 'clothing',
        label = 'Dark Hoodie',
        output = { item = 'hoodie', amount = 1 },
        inputs = {
            { item = 'fabric', amount = 3 },
        },
        time = 8,
        requiredLevel = 1,
        xp = 15,
    },
    {
        id = 'ski_mask',
        category = 'clothing',
        label = 'Ski Mask',
        output = { item = 'ski_mask', amount = 1 },
        inputs = {
            { item = 'fabric', amount = 2 },
        },
        time = 5,
        requiredLevel = 2,
        xp = 15,
    },
    {
        id = 'kevlar_vest',
        category = 'clothing',
        label = 'Kevlar Vest',
        output = { item = 'kevlar_vest', amount = 1 },
        inputs = {
            { item = 'kevlar_plate', amount = 3 },
            { item = 'fabric', amount = 5 },
            { item = 'adhesive', amount = 2 },
        },
        time = 25,
        requiredLevel = 12,
        xp = 65,
    },
    {
        id = 'heavy_armor',
        category = 'clothing',
        label = 'Heavy Plate Carrier',
        output = { item = 'heavy_armor', amount = 1 },
        inputs = {
            { item = 'kevlar_plate', amount = 6 },
            { item = 'scrap_metal', amount = 5 },
            { item = 'fabric', amount = 5 },
        },
        time = 45,
        requiredLevel = 25,
        xp = 100,
    },

    -- ==========================================
    -- GADGETS
    -- ==========================================
    {
        id = 'usb_hack_tool',
        category = 'gadgets',
        label = 'USB Hack Tool',
        output = { item = 'usb_hack_tool', amount = 3 },
        inputs = {
            { item = 'electronics', amount = 2 },
        },
        time = 10,
        requiredLevel = 3,
        xp = 20,
    },
    {
        id = 'advanced_hack_tool',
        category = 'gadgets',
        label = 'Advanced Hack Tool',
        output = { item = 'advanced_hack_tool', amount = 1 },
        inputs = {
            { item = 'electronics', amount = 5 },
            { item = 'scrap_metal', amount = 2 },
        },
        time = 20,
        requiredLevel = 10,
        xp = 50,
    },
    {
        id = 'signal_jammer',
        category = 'gadgets',
        label = 'Signal Jammer',
        output = { item = 'signal_jammer', amount = 1 },
        inputs = {
            { item = 'electronics', amount = 8 },
            { item = 'scrap_metal', amount = 3 },
        },
        time = 30,
        requiredLevel = 15,
        xp = 70,
    },
    {
        id = 'thermal_scanner',
        category = 'gadgets',
        label = 'Thermal Scanner',
        output = { item = 'thermal_scanner', amount = 1 },
        inputs = {
            { item = 'electronics', amount = 6 },
            { item = 'scrap_metal', amount = 2 },
            { item = 'adhesive', amount = 1 },
        },
        time = 25,
        requiredLevel = 12,
        xp = 60,
    },
    {
        id = 'gps_tracker',
        category = 'gadgets',
        label = 'GPS Tracker',
        output = { item = 'gps_tracker', amount = 2 },
        inputs = {
            { item = 'electronics', amount = 3 },
        },
        time = 10,
        requiredLevel = 5,
        xp = 25,
    },
    {
        id = 'emp_device',
        category = 'gadgets',
        label = 'EMP Device',
        output = { item = 'emp_device', amount = 1 },
        inputs = {
            { item = 'electronics', amount = 10 },
            { item = 'scrap_metal', amount = 5 },
            { item = 'adhesive', amount = 3 },
        },
        time = 60,
        requiredLevel = 30,
        xp = 120,
    },
    {
        id = 'night_vision',
        category = 'gadgets',
        label = 'Night Vision Goggles',
        output = { item = 'night_vision', amount = 1 },
        inputs = {
            { item = 'electronics', amount = 6 },
            { item = 'scrap_metal', amount = 3 },
            { item = 'fabric', amount = 2 },
        },
        time = 35,
        requiredLevel = 18,
        xp = 75,
    },

    -- ==========================================
    -- TOOLS
    -- ==========================================
    {
        id = 'lockpick',
        category = 'tools',
        label = 'Lockpick',
        output = { item = 'lockpick', amount = 3 },
        inputs = {
            { item = 'scrap_metal', amount = 2 },
        },
        time = 8,
        requiredLevel = 1,
        xp = 15,
    },
    {
        id = 'advanced_lockpick',
        category = 'tools',
        label = 'Advanced Lockpick',
        output = { item = 'advanced_lockpick', amount = 1 },
        inputs = {
            { item = 'scrap_metal', amount = 5 },
            { item = 'adhesive', amount = 1 },
        },
        time = 15,
        requiredLevel = 8,
        xp = 40,
    },
    {
        id = 'electronic_lockpick',
        category = 'tools',
        label = 'Electronic Lockpick',
        output = { item = 'electronic_lockpick', amount = 1 },
        inputs = {
            { item = 'electronics', amount = 8 },
            { item = 'scrap_metal', amount = 3 },
        },
        time = 30,
        requiredLevel = 22,
        xp = 85,
    },
    {
        id = 'repairkit',
        category = 'tools',
        label = 'Repair Kit',
        output = { item = 'repairkit', amount = 1 },
        inputs = {
            { item = 'scrap_metal', amount = 5 },
            { item = 'adhesive', amount = 2 },
        },
        time = 15,
        requiredLevel = 5,
        xp = 30,
    },
    {
        id = 'digital_scale',
        category = 'tools',
        label = 'Digital Scale',
        output = { item = 'digital_scale', amount = 1 },
        inputs = {
            { item = 'electronics', amount = 3 },
            { item = 'scrap_metal', amount = 2 },
        },
        time = 12,
        requiredLevel = 4,
        xp = 25,
    },
    {
        id = 'burner_phone',
        category = 'tools',
        label = 'Burner Phone',
        output = { item = 'burner_phone', amount = 1 },
        inputs = {
            { item = 'electronics', amount = 2 },
        },
        time = 8,
        requiredLevel = 2,
        xp = 15,
    },
}

-- Build lookup by ID
CC.RecipeMap = {}
for _, recipe in ipairs(CC.Recipes) do
    CC.RecipeMap[recipe.id] = recipe
end
