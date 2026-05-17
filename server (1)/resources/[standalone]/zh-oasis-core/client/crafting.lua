local qbx = exports.qbx_core

-- Workbench Interaction
local Workbenches = {
    `prop_tool_bench_02`, `prop_ind_bench_01`, `v_res_tre_bench`, `prop_workbench_01`, `crafting_bench`
}

CreateThread(function()
    exports.ox_target:addModel(Workbenches, {
        {
            name = 'open_crafting_bench',
            icon = 'fas fa-hammer',
            label = 'Access Assembly Workbench',
            onSelect = function()
                OpenCategoryMenu()
            end
        }
    })

    -- Culinary Stations (Restaurants)
    local Stoves = { `prop_cooker_03`, `prop_bbq_5`, `v_ret_fh_stove` }
    exports.ox_target:addModel(Stoves, {
        {
            name = 'open_culinary_station',
            icon = 'fas fa-utensils',
            label = 'Cook Meals',
            onSelect = function()
                OpenCulinaryMenu()
            end
        }
    })

    -- Business Menus (Cash Registers)
    local Registers = { `prop_till_01`, `prop_till_02` }
    exports.ox_target:addModel(Registers, {
        {
            name = 'open_business_menu',
            icon = 'fas fa-cash-register',
            label = 'Access Business Terminal',
            onSelect = function()
                OpenBusinessMenu()
            end
        }
    })
end)

function OpenCategoryMenu()
    lib.registerContext({
        id = 'oasis_crafting_categories',
        title = 'OASIS // ASSEMBLY_WORKBENCH',
        options = {
            { title = 'Tactical Hardware', icon = 'fas fa-shield-halved', menu = 'crafting_tactical' },
            { title = 'Weaponry & Optics', icon = 'fas fa-gun', menu = 'crafting_weapons' },
            { title = 'Electronics & Comms', icon = 'fas fa-microchip', menu = 'crafting_electronics' },
            { title = 'Utility & Tools', icon = 'fas fa-wrench', menu = 'crafting_utility' },
        }
    })

    lib.registerContext({
        id = 'crafting_tactical',
        title = 'TACTICAL_HARDWARE',
        menu = 'oasis_crafting_categories',
        options = {
            { title = 'Ceramic Armor Plate', description = '10x Scrap, 5x Steel', onSelect = function() StartAssembly('armor_plate') end },
            { title = 'Industrial Drill', description = '20x Scrap, 10x Electronics, 1x Motor', onSelect = function() StartAssembly('industrial_drill') end },
            { title = 'Thermite Charge', description = '5x Aluminum, 5x Iron Oxide', onSelect = function() StartAssembly('thermite') end },
            { title = 'Advanced Lockpick', description = '5x Steel, 2x Electronics', onSelect = function() StartAssembly('advanced_lockpick') end },
            { title = 'Industrial Blowtorch', description = '10x Steel, 1x Butane', onSelect = function() StartAssembly('blowtorch') end },
            { title = 'Tactical Handcuffs', description = '8x Steel', onSelect = function() StartAssembly('handcuffs') end },
            { title = 'Magnetic GPS Tracker', description = '2x Electronics, 1x Battery', onSelect = function() StartAssembly('gps_tracker') end },
            { title = 'Industrial Tow Rope', description = '10x Wire, 5x Rubber', onSelect = function() StartAssembly('heavy_rope') end },
            { title = 'Thermal Compression Boots', description = '10x Rubber, 5x Electronics', onSelect = function() StartAssembly('thermal_boots') end },
            { title = 'Industrial Chemical Mask', description = '5x Rubber, 5x Plastic, 2x Chemical Base', onSelect = function() StartAssembly('chemical_mask') end },
            { title = 'Scavenger Rucksack', description = '10x Rubber, 5x Steel', onSelect = function() StartAssembly('scavenger_pack') end },
            { title = 'Armor Repair Kit', description = '5x Ceramic Powder, 2x Rubber', onSelect = function() StartAssembly('armor_repair_kit') end },
            { title = 'Tactical Zipties (x10)', description = '5x Plastic', onSelect = function() StartAssembly('zipties') end },
            { title = 'Bio-Hazard Body Bag', description = '10x Plastic', onSelect = function() StartAssembly('body_bag') end },
            { title = 'Pneumatic Grapple Gun', description = '1x Heavy Rope, 10x Steel, 1x Motor', onSelect = function() StartAssembly('grapple_gun') end },
            { title = 'Chameleon Stealth Rig', description = '10x Obsidian, 5x Neural Crystals', onSelect = function() StartAssembly('chameleon_suit') end },
            { title = 'Midas Extraction Glove', description = '10x Gold, 5x Titanium', onSelect = function() StartAssembly('midas_glove') end },
            { title = 'Gold Glass Cutter', description = '1x Diamond, 5x Refined Steel, 2x Scrap', onSelect = function() StartAssembly('glass_cutter') end },
            { title = 'Heavy Duty Vault Drill', description = '1x Motor, 15x Scrap, 5x Refined Steel', onSelect = function() StartAssembly('heavy_drill') end },
        }
    })

    lib.registerContext({
        id = 'crafting_weapons',
        title = 'WEAPONRY_&_OPTICS',
        menu = 'oasis_crafting_categories',
        options = {
            { title = 'Combat Knife', description = '10x Refined Steel', onSelect = function() StartAssembly('combat_knife') end },
            { title = 'Tactical Hatchet', description = '15x Refined Steel', onSelect = function() StartAssembly('tactical_hatchet') end },
            { title = 'Tactical Suppressor', description = '15x Steel, 5x Electronics', onSelect = function() StartAssembly('weapon_suppressor') end },
            { title = 'Titanium Rifled Barrel', description = '5x Titanium, 10x Steel', onSelect = function() StartAssembly('titanium_barrel') end },
            { title = 'Obsidian Tactical Blade', description = '3x Obsidian, 5x Steel', onSelect = function() StartAssembly('obsidian_blade') end },
            { title = 'Neural Recoil Compensator', description = '1x Neural Crystal, 15x Electronics, 2x Titanium', onSelect = function() StartAssembly('neural_compensator') end },
        }
    })

    lib.registerContext({
        id = 'crafting_electronics',
        title = 'ELECTRONICS_&_COMMS',
        menu = 'oasis_crafting_categories',
        options = {
            { title = 'Encrypted Radio', description = '5x Electronics, 2x Wire, 1x Battery', onSelect = function() StartAssembly('tactical_radio') end },
            { title = 'Tactical Drone Controller', description = '1x Phone, 8x Electronics, 1x Radio Bug', onSelect = function() StartAssembly('drone_controller') end },
            { title = 'Neural Interface Link', description = '15x Electronics, 2x Radio Bugs', onSelect = function() StartAssembly('neural_link') end },
            { title = 'Night Vision Optics', description = '12x Electronics, 1x Glassware', onSelect = function() StartAssembly('nvg_goggles') end },
            { title = 'Signal Scrambler', description = '10x Electronics, 1x Radio Bug, 2x Battery', onSelect = function() StartAssembly('signal_scrambler') end },
            { title = 'OASIS Tactical Watch', description = '1x Radio Bug, 1x Battery, 2x Electronics', onSelect = function() StartAssembly('tactical_watch') end },
            { title = 'Encrypted Tactical Laptop', description = '20x Electronics, 1x Phone, 5x Data Drives', onSelect = function() StartAssembly('encrypted_laptop') end },
            { title = 'EMP Disruptor Grenade', description = '10x Electronics, 5x Battery', onSelect = function() StartAssembly('emp_grenade') end },
            { title = 'Wraith Recon Drone', description = '1x Controller, 20x Electronics, 1x NVG', onSelect = function() StartAssembly('advanced_drone') end },
            { title = 'Neural Grimoire', description = '10x Data Drives, 5x Radio Bugs', onSelect = function() StartAssembly('tactical_manual') end },
            { title = 'Decryption Bypass Card', description = '10x Electronics, 1x Encrypted Laptop, 2x Radio Bugs', onSelect = function() StartAssembly('decryptor_card') end },
        }
    })

    lib.registerContext({
        id = 'crafting_utility',
        title = 'UTILITY_&_TOOLS',
        menu = 'oasis_crafting_categories',
        options = {
            { title = 'Plant Pot', description = '5x Clay, 2x Water', onSelect = function() StartAssembly('plant_pot') end },
            { title = 'Enriched Soil (x2)', description = '5x Fertilizer, 2x Compost', onSelect = function() StartAssembly('enriched_soil') end },
            { title = 'Siphon Hose', description = '5x Rubber, 1x Fuel Canister', onSelect = function() StartAssembly('siphon_hose') end },
            { title = 'Industrial Shovel', description = '10x Scrap, 5x Wood', onSelect = function() StartAssembly('shovel') end },
            { title = 'Reinforced Work Gloves', description = '5x Rubber, 2x Scrap', onSelect = function() StartAssembly('reinforced_gloves') end },
            { title = 'Advanced Trauma Manifest', description = '5x Adderall, 2x Clean Water, 5x Surgical Supplies', onSelect = function() StartAssembly('trauma_kit') end },
        }
    })

    lib.showContext('oasis_crafting_categories')
end

function StartAssembly(item)
    local catalyst = 'standard'
    local isGunPart = (item == 'combat_knife' or item == 'tactical_hatchet' or item == 'weapon_suppressor' or item == 'titanium_barrel' or item == 'obsidian_blade' or item == 'neural_compensator')

    if isGunPart then
        local input = lib.inputDialog('METALLURGICAL CATALYST', {
            {
                type = 'select',
                label = 'Inject Quality Catalyst',
                description = 'Consuming premium raw ores acts as a refinery catalyst, giving you a chance to forge higher-tier weapons with superior attributes.',
                options = {
                    { value = 'standard', label = 'Standard Steel Alloy (Standard Quality)' },
                    { value = 'titanium', label = 'Titanium Booster (Consumes 3x Titanium Ore - +30% Specialist Tier chance)' },
                    { value = 'obsidian', label = 'Obsidian Infusion (Consumes 3x Obsidian - +50% Elite Tier chance)' },
                    { value = 'crystal', label = 'Neural Alignment Crystal (Consumes 1x Neural Crystal - +80% Legendary Tier chance)' }
                },
                default = 'standard'
            }
        })

        if not input then return end
        catalyst = input[1]
    end

    if lib.progressBar({
        duration = 8000,
        label = 'Assembling hardware...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = { dict = 'anim@amb@business@meth@meth_smash_weight_check@', clip = 'smash_01' }
    }) then
        TriggerServerEvent('zh-oasis:server:craftItem', item, catalyst)
    end
end

-- Culinary System
function OpenCulinaryMenu()
    lib.registerContext({
        id = 'culinary_station',
        title = 'RESTAURANT KITCHEN',
        options = {
            { title = 'Gourmet Burger', description = 'Requires: 1x Raw Beef, 1x Bread, 1x Tomato', onSelect = function() StartCooking('gourmet_burger') end },
            { title = 'Fried Chicken Meal', description = 'Requires: 1x Raw Chicken, 2x Corn', onSelect = function() StartCooking('fried_chicken') end },
            { title = 'Tomato Soup', description = 'Requires: 3x Tomato, 1x Milk', onSelect = function() StartCooking('tomato_soup') end },
            { title = 'Cornbread', description = 'Requires: 2x Corn, 1x Egg, 1x Milk', onSelect = function() StartCooking('cornbread') end },
            { title = 'Steak Dinner', description = 'Requires: 2x Raw Beef, 1x Enriched Soil (Spice)', onSelect = function() StartCooking('steak_dinner') end },
        }
    })
    lib.showContext('culinary_station')
end

function StartCooking(item)
    if lib.progressBar({
        duration = 10000,
        label = 'Cooking meal...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, combat = true },
        anim = { dict = 'amb@prop_human_bbq@male@base', clip = 'base' }
    }) then
        TriggerServerEvent('zh-oasis:server:craftItem', item)
    end
end

-- Business Menu System
function OpenBusinessMenu()
    lib.registerContext({
        id = 'business_terminal',
        title = 'BUSINESS MANAGEMENT',
        options = {
            { title = 'Charge Customer', icon = 'fas fa-file-invoice-dollar', description = 'Bill a nearby customer', onSelect = function() 
                local input = lib.inputDialog('Charge Customer', {'Player ID', 'Amount'})
                if input then TriggerServerEvent('zh-businesses:server:chargeCustomer', input[1], input[2]) end
            end},
            { title = 'Open Business Stash', icon = 'fas fa-box-open', description = 'Store ingredients and earnings', onSelect = function() 
                exports.ox_inventory:openInventory('stash', 'business_stash') 
            end},
        }
    })
    lib.showContext('business_terminal')
end
