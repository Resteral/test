-- ============================================
-- ITEM REGISTRY
-- All items in the game are defined here
-- ============================================
INV = INV or {}

INV.Items = {
    -- ==========================================
    -- WEAPONS
    -- ==========================================
    ['pistol'] = {
        label = 'Pistol',
        weight = 1.5,
        maxStack = 1,
        category = 'weapon',
        usable = true,
        description = 'A standard 9mm handgun',
        image = 'pistol',
    },
    ['knife'] = {
        label = 'Knife',
        weight = 0.5,
        maxStack = 1,
        category = 'weapon',
        usable = true,
        description = 'A sharp blade',
        image = 'knife',
    },

    -- ==========================================
    -- FOOD & DRINK
    -- ==========================================
    ['bread'] = {
        label = 'Bread',
        weight = 0.3,
        maxStack = 20,
        category = 'food',
        usable = true,
        description = 'A loaf of bread',
        image = 'bread',
    },
    ['water'] = {
        label = 'Water Bottle',
        weight = 0.5,
        maxStack = 10,
        category = 'food',
        usable = true,
        description = 'Refreshing water',
        image = 'water',
    },
    ['canfood'] = {
        label = 'Canned Food',
        weight = 0.4,
        maxStack = 15,
        category = 'food',
        usable = true,
        description = 'Canned food, good for survival',
        image = 'canfood',
    },
    ['burger'] = {
        label = 'Burger',
        weight = 0.3,
        maxStack = 10,
        category = 'food',
        usable = true,
        description = 'A greasy burger',
        image = 'burger',
    },

    -- ==========================================
    -- MEDICAL
    -- ==========================================
    ['bandage'] = {
        label = 'Bandage',
        weight = 0.1,
        maxStack = 20,
        category = 'medical',
        usable = true,
        description = 'Stops bleeding',
        image = 'bandage',
    },
    ['medkit'] = {
        label = 'First Aid Kit',
        weight = 1.0,
        maxStack = 5,
        category = 'medical',
        usable = true,
        description = 'Full medical kit, heals a lot',
        image = 'medkit',
    },
    ['painkillers'] = {
        label = 'Painkillers',
        weight = 0.1,
        maxStack = 30,
        category = 'medical',
        usable = true,
        description = 'Dulls the pain',
        image = 'painkillers',
    },

    -- ==========================================
    -- TOOLS & MISC
    -- ==========================================
    ['phone'] = {
        label = 'Phone',
        weight = 0.2,
        maxStack = 1,
        category = 'misc',
        usable = true,
        description = 'Your mobile phone',
        image = 'phone',
    },
    ['radio'] = {
        label = 'Radio',
        weight = 0.5,
        maxStack = 1,
        category = 'misc',
        usable = true,
        description = 'Two-way radio',
        image = 'radio',
    },
    ['lockpick'] = {
        label = 'Lockpick',
        weight = 0.2,
        maxStack = 10,
        category = 'tool',
        usable = true,
        description = 'For opening locks...',
        image = 'lockpick',
    },
    ['repairkit'] = {
        label = 'Repair Kit',
        weight = 3.0,
        maxStack = 3,
        category = 'tool',
        usable = true,
        description = 'Fixes vehicle damage',
        image = 'repairkit',
    },

    -- ==========================================
    -- DRUG SYSTEM ITEMS
    -- ==========================================
    -- Seeds & Growing
    ['weed_seed'] = {
        label = 'Weed Seed',
        weight = 0.1,
        maxStack = 50,
        category = 'drugs',
        usable = true,
        description = 'A cannabis seed, ready to plant',
        image = 'weed_seed',
    },
    ['watering_can'] = {
        label = 'Watering Can',
        weight = 1.0,
        maxStack = 1,
        category = 'tool',
        usable = true,
        description = 'For watering plants',
        image = 'watering_can',
    },
    ['space_heater'] = {
        label = 'Space Heater',
        weight = 5.0,
        maxStack = 1,
        category = 'tool',
        usable = false,
        description = 'Portable heater for temperature control',
        image = 'space_heater',
    },
    ['fan'] = {
        label = 'Fan',
        weight = 3.0,
        maxStack = 1,
        category = 'tool',
        usable = false,
        description = 'Portable fan for cooling',
        image = 'fan',
    },

    -- Raw Drugs
    ['weed_bud'] = {
        label = 'Weed Bud',
        weight = 0.2,
        maxStack = 50,
        category = 'drugs',
        usable = false,
        description = 'Raw cannabis bud',
        image = 'weed_bud',
    },
    ['coca_leaf'] = {
        label = 'Coca Leaf',
        weight = 0.1,
        maxStack = 50,
        category = 'drugs',
        usable = false,
        description = 'Raw coca leaves',
        image = 'coca_leaf',
    },
    ['pseudoephedrine'] = {
        label = 'Pseudoephedrine',
        weight = 0.3,
        maxStack = 30,
        category = 'drugs',
        usable = false,
        description = 'Cold medicine... or is it?',
        image = 'pseudoephedrine',
    },

    -- Processed Drugs
    ['weed_bag'] = {
        label = 'Bag of Weed',
        weight = 0.5,
        maxStack = 20,
        category = 'drugs',
        usable = false,
        description = 'A sealed bag of cannabis',
        image = 'weed_bag',
    },
    ['joint'] = {
        label = 'Joint',
        weight = 0.1,
        maxStack = 30,
        category = 'drugs',
        usable = true,
        description = 'A rolled joint',
        image = 'joint',
    },
    ['cocaine'] = {
        label = 'Cocaine',
        weight = 0.5,
        maxStack = 20,
        category = 'drugs',
        usable = true,
        description = 'White powder in a bag',
        image = 'cocaine',
    },
    ['meth'] = {
        label = 'Meth',
        weight = 0.5,
        maxStack = 20,
        category = 'drugs',
        usable = true,
        description = 'Crystal methamphetamine',
        image = 'meth',
    },

    -- Processing Supplies
    ['rolling_paper'] = {
        label = 'Rolling Paper',
        weight = 0.05,
        maxStack = 50,
        category = 'misc',
        usable = false,
        description = 'Thin papers for rolling',
        image = 'rolling_paper',
    },
    ['chemical_soda'] = {
        label = 'Baking Soda',
        weight = 0.5,
        maxStack = 10,
        category = 'misc',
        usable = false,
        description = 'Common household chemical',
        image = 'chemical_soda',
    },
    ['red_phosphorus'] = {
        label = 'Red Phosphorus',
        weight = 0.3,
        maxStack = 10,
        category = 'misc',
        usable = false,
        description = 'Hazardous chemical compound',
        image = 'red_phosphorus',
    },
    ['lye'] = {
        label = 'Lye',
        weight = 0.5,
        maxStack = 10,
        category = 'misc',
        usable = false,
        description = 'Caustic drain cleaner',
        image = 'lye',
    },

    -- ==========================================
    -- VALUABLES
    -- ==========================================
    ['cash'] = {
        label = 'Cash',
        weight = 0.0,
        maxStack = 999999,
        category = 'money',
        usable = false,
        description = 'Cold hard cash',
        image = 'cash',
    },
    ['gold_bar'] = {
        label = 'Gold Bar',
        weight = 5.0,
        maxStack = 5,
        category = 'valuable',
        usable = false,
        description = 'A solid gold bar',
        image = 'gold_bar',
    },
    ['diamond'] = {
        label = 'Diamond',
        weight = 0.1,
        maxStack = 10,
        category = 'valuable',
        usable = false,
        description = 'A sparkling diamond',
        image = 'diamond',
    },
}

-- Helper: get item definition
function INV.GetItemDef(itemName)
    return INV.Items[itemName]
end
