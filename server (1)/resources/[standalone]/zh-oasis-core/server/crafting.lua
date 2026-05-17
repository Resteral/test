local qbx = exports.qbx_core

local CraftingRecipes = {
    -- TACTICAL HARDWARE
    ['armor_plate'] = { ingredients = {{name = 'scrap_metal', count = 10}, {name = 'steel_refined', count = 5}}, product = 'armor_plate', count = 1, xp = 150, category = 'Tactical' },
    ['industrial_drill'] = { ingredients = {{name = 'scrap_metal', count = 20}, {name = 'electronic_parts', count = 10}, {name = 'industrial_motor', count = 1}}, product = 'industrial_drill', count = 1, xp = 500, category = 'Tactical' },
    ['thermite'] = { ingredients = {{name = 'aluminum_powder', count = 5}, {name = 'iron_oxide', count = 5}}, product = 'thermite', count = 1, xp = 300, category = 'Tactical' },
    ['advanced_lockpick'] = { ingredients = {{name = 'steel_refined', count = 5}, {name = 'electronic_parts', count = 2}}, product = 'advanced_lockpick', count = 1, xp = 200, category = 'Tactical' },
    ['blowtorch'] = { ingredients = {{name = 'steel_refined', count = 10}, {name = 'butane_canister', count = 1}}, product = 'blowtorch', count = 1, xp = 250, category = 'Tactical' },
    ['handcuffs'] = { ingredients = {{name = 'steel_refined', count = 8}}, product = 'handcuffs', count = 1, xp = 100, category = 'Tactical' },
    ['gps_tracker'] = { ingredients = {{name = 'electronic_parts', count = 2}, {name = 'battery', count = 1}}, product = 'gps_tracker', count = 1, xp = 180, category = 'Tactical' },

    -- WEAPONRY
    ['combat_knife'] = { ingredients = {{name = 'steel_refined', count = 10}}, product = 'WEAPON_KNIFE', count = 1, xp = 200, category = 'Weapons' },
    ['weapon_suppressor'] = { ingredients = {{name = 'steel_refined', count = 15}, {name = 'electronic_parts', count = 5}}, product = 'at_suppressor_light', count = 1, xp = 400, category = 'Weapons' },
    ['titanium_barrel'] = { ingredients = {{name = 'titanium_ore', count = 5}, {name = 'steel_refined', count = 10}}, product = 'titanium_barrel', count = 1, xp = 800, category = 'Weapons' },
    ['obsidian_blade'] = { ingredients = {{name = 'obsidian_fragment', count = 3}, {name = 'steel_refined', count = 5}}, product = 'obsidian_blade', count = 1, xp = 1200, category = 'Weapons' },
    ['neural_compensator'] = { ingredients = {{name = 'neural_crystal', count = 1}, {name = 'electronic_parts', count = 15}, {name = 'titanium_ore', count = 2}}, product = 'neural_compensator', count = 1, xp = 2000, category = 'Weapons' },
    ['titanium_crowbar'] = { ingredients = {{name = 'titanium_ore', count = 5}, {name = 'steel_refined', count = 5}}, product = 'titanium_crowbar', count = 1, xp = 500, category = 'Weapons' },
    ['chameleon_suit'] = { ingredients = {{name = 'obsidian_fragment', count = 10}, {name = 'neural_crystal', count = 5}}, product = 'chameleon_suit', count = 1, xp = 5000, category = 'Tactical' },
    ['midas_glove'] = { ingredients = {{name = 'gold_ore', count = 10}, {name = 'titanium_ore', count = 5}}, product = 'midas_glove', count = 1, xp = 3000, category = 'Tactical' },

    -- ELECTRONICS & HACKING
    ['tactical_radio'] = { ingredients = {{name = 'electronic_parts', count = 5}, {name = 'industrial_wire', count = 2}, {name = 'battery', count = 1}}, product = 'tactical_radio', count = 1, xp = 250, category = 'Electronics' },
    ['drone_controller'] = { ingredients = {{name = 'phone', count = 1}, {name = 'electronic_parts', count = 8}, {name = 'radio_bug', count = 1}}, product = 'drone_controller', count = 1, xp = 600, category = 'Electronics' },
    ['hacking_usb'] = { ingredients = {{name = 'encrypted_data_drive', count = 1}, {name = 'hacking_software', count = 5}}, product = 'hacking_usb', count = 1, xp = 400, category = 'Electronics' },
    ['neural_link'] = { ingredients = {{name = 'electronic_parts', count = 15}, {name = 'radio_bug', count = 2}}, product = 'neural_link', count = 1, xp = 1000, category = 'Electronics' },
    ['tactical_manual'] = { ingredients = {{name = 'encrypted_data_drive', count = 10}, {name = 'radio_bug', count = 5}}, product = 'tactical_manual', count = 1, xp = 2000, category = 'Electronics' },
    ['signal_scrambler'] = { ingredients = {{name = 'electronic_parts', count = 10}, {name = 'radio_bug', count = 1}, {name = 'battery', count = 2}}, product = 'signal_scrambler', count = 1, xp = 500, category = 'Electronics' },
    ['nvg_goggles'] = { ingredients = {{name = 'electronic_parts', count = 12}, {name = 'laboratory_glassware', count = 1}}, product = 'nvg_goggles', count = 1, xp = 700, category = 'Electronics' },
    ['chemical_mask'] = { ingredients = {{name = 'rubber', count = 5}, {name = 'plastic', count = 5}, {name = 'chemical_base', count = 2}}, product = 'chemical_mask', count = 1, xp = 300, category = 'Tactical' },
    ['scavenger_pack'] = { ingredients = {{name = 'rubber', count = 10}, {name = 'steel_refined', count = 5}}, product = 'scavenger_pack', count = 1, xp = 400, category = 'Tactical' },
    ['tactical_watch'] = { ingredients = {{name = 'radio_bug', count = 1}, {name = 'battery', count = 1}, {name = 'electronic_parts', count = 2}}, product = 'tactical_watch', count = 1, xp = 300, category = 'Electronics' },
    ['encrypted_laptop'] = { ingredients = {{name = 'electronic_parts', count = 20}, {name = 'phone', count = 1}, {name = 'encrypted_data_drive', count = 5}}, product = 'encrypted_laptop', count = 1, xp = 1500, category = 'Electronics' },
    ['grapple_gun'] = { ingredients = {{name = 'heavy_rope', count = 1}, {name = 'steel_refined', count = 10}, {name = 'industrial_motor', count = 1}}, product = 'grapple_gun', count = 1, xp = 800, category = 'Tactical' },
    ['emp_grenade'] = { ingredients = {{name = 'electronic_parts', count = 10}, {name = 'battery', count = 5}}, product = 'emp_grenade', count = 1, xp = 600, category = 'Electronics' },
    ['trauma_kit'] = { ingredients = {{name = 'adderall', count = 5}, {name = 'clean_water', count = 2}, {name = 'surgical_supplies', count = 5}}, product = 'trauma_kit', count = 1, xp = 1000, category = 'Utility' },
    ['advanced_drone'] = { ingredients = {{name = 'drone_controller', count = 1}, {name = 'electronic_parts', count = 20}, {name = 'nvg_goggles', count = 1}}, product = 'advanced_drone', count = 1, xp = 2000, category = 'Electronics' },
    ['armor_repair_kit'] = { ingredients = {{name = 'ceramic_powder', count = 5}, {name = 'rubber', count = 2}}, product = 'armor_repair_kit', count = 1, xp = 200, category = 'Tactical' },
    ['zipties'] = { ingredients = {{name = 'plastic', count = 5}}, product = 'zipties', count = 10, xp = 50, category = 'Tactical' },
    ['body_bag'] = { ingredients = {{name = 'plastic', count = 10}}, product = 'body_bag', count = 1, xp = 80, category = 'Tactical' },

    -- AGRICULTURE & UTILITY
    ['plant_pot'] = { ingredients = {{name = 'clay', count = 5}, {name = 'water_bottle', count = 2}}, product = 'plant_box', count = 1, xp = 50, category = 'Utility' },
    ['enriched_soil'] = { ingredients = {{name = 'fertilizer', count = 5}, {name = 'organic_compost', count = 2}}, product = 'fertilizer', count = 2, xp = 80, category = 'Utility' },
    ['siphon_hose'] = { ingredients = {{name = 'rubber', count = 5}, {name = 'empty_canister', count = 1}}, product = 'siphon_hose', count = 1, xp = 120, category = 'Utility' },
    ['shovel'] = { ingredients = {{name = 'scrap_metal', count = 10}, {name = 'wood_plank', count = 5}}, product = 'shovel', count = 1, xp = 80, category = 'Utility' },
    ['reinforced_gloves'] = { ingredients = {{name = 'rubber', count = 5}, {name = 'scrap_metal', count = 2}}, product = 'reinforced_gloves', count = 1, xp = 100, category = 'Utility' },
    ['heavy_rope'] = { ingredients = {{name = 'industrial_wire', count = 10}, {name = 'rubber', count = 5}}, product = 'heavy_rope', count = 1, xp = 150, category = 'Tactical' },
    ['thermal_boots'] = { ingredients = {{name = 'rubber', count = 10}, {name = 'electronic_parts', count = 5}}, product = 'thermal_boots', count = 1, xp = 300, category = 'Tactical' },
    ['tactical_hatchet'] = { ingredients = {{name = 'steel_refined', count = 15}}, product = 'tactical_hatchet', count = 1, xp = 150, category = 'Weapons' },

    -- HIGH SECURITY HEIST SPECIFIC RECIPES
    ['decryptor_card'] = { ingredients = {{name = 'electronic_parts', count = 10}, {name = 'encrypted_laptop', count = 1}, {name = 'radio_bug', count = 2}}, product = 'decryptor_card', count = 1, xp = 1500, category = 'Electronics' },
    ['glass_cutter'] = { ingredients = {{name = 'diamond', count = 1}, {name = 'steel_refined', count = 5}, {name = 'scrap_metal', count = 2}}, product = 'glass_cutter', count = 1, xp = 1200, category = 'Tactical' },
    ['heavy_drill'] = { ingredients = {{name = 'industrial_motor', count = 1}, {name = 'scrap_metal', count = 15}, {name = 'steel_refined', count = 5}}, product = 'heavy_drill', count = 1, xp = 2000, category = 'Tactical' },
}

RegisterServerEvent('zh-oasis:server:craftItem', function(recipeKey, catalystType)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local recipe = CraftingRecipes[recipeKey]
    if not recipe then return end

    -- Handle Metallurgical Catalyst parameters
    catalystType = catalystType or 'standard'
    local isGunPart = (recipeKey == 'combat_knife' or recipeKey == 'tactical_hatchet' or recipeKey == 'weapon_suppressor' or recipeKey == 'titanium_barrel' or recipeKey == 'obsidian_blade' or recipeKey == 'neural_compensator')
    local extraMaterialName = nil
    local extraMaterialCount = 0

    if isGunPart then
        if catalystType == 'titanium' then
            extraMaterialName = 'titanium_ore'
            extraMaterialCount = 3
        elseif catalystType == 'obsidian' then
            extraMaterialName = 'obsidian_fragment'
            extraMaterialCount = 3
        elseif catalystType == 'crystal' then
            extraMaterialName = 'neural_crystal'
            extraMaterialCount = 1
        end
    end

    -- Verify standard ingredients
    local hasItems = true
    for _, item in ipairs(recipe.ingredients) do
        if exports.ox_inventory:Search(src, 'count', item.name) < item.count then
            hasItems = false
            break
        end
    end

    -- Verify booster catalyst ingredients if chosen
    if extraMaterialName and extraMaterialCount > 0 then
        if exports.ox_inventory:Search(src, 'count', extraMaterialName) < extraMaterialCount then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Catalyst Insufficient',
                description = 'You need ' .. extraMaterialCount .. 'x ' .. extraMaterialName .. ' to fuel this boost.',
                type = 'error'
            })
            return
        end
    end

    if hasItems then
        -- Consume standard ingredients
        for _, item in ipairs(recipe.ingredients) do
            exports.ox_inventory:RemoveItem(src, item.name, item.count)
        end

        -- Consume booster catalyst ingredients
        if extraMaterialName and extraMaterialCount > 0 then
            exports.ox_inventory:RemoveItem(src, extraMaterialName, extraMaterialCount)
        end
        
        -- Compute RPG metallurgical quality and tiered attributes
        local tier = 1
        local quality = 'Standard'
        local durability = 100
        local bonus = 0
        local roll = math.random(1, 100)

        if catalystType == 'titanium' then
            if roll <= 30 then
                tier = 2
                quality = 'Specialist'
                durability = 150
                bonus = 10
            end
        elseif catalystType == 'obsidian' then
            if roll <= 15 then
                tier = 3
                quality = 'Elite'
                durability = 200
                bonus = 20
            elseif roll <= 65 then -- (15 + 50)
                tier = 2
                quality = 'Specialist'
                durability = 150
                bonus = 10
            end
        elseif catalystType == 'crystal' then
            if roll <= 15 then
                tier = 4
                quality = 'Legendary'
                durability = 300
                bonus = 35
            elseif roll <= 95 then -- (15 + 80)
                tier = 3
                quality = 'Elite'
                durability = 200
                bonus = 20
            end
        else -- Standard Catalyst
            if roll <= 5 then
                tier = 2
                quality = 'Specialist'
                durability = 150
                bonus = 10
            end
        end

        -- Construct metadata profile
        local meta = {
            tier = tier,
            quality = quality,
            durability = durability,
            damageBonus = bonus,
            description = string.format("Refinement: %s | Durability: %d%% | Synergy Bonus: +%d%%", quality, durability, bonus)
        }

        -- Manifest the asset into the player's inventory
        exports.ox_inventory:AddItem(src, recipe.product, recipe.count, meta)
        exports['zh-oasis-hub']:AddXP(src, recipe.xp, 'Metallurgical Assembly (' .. recipe.category .. ')')
        
        if tier > 1 then
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'CRITICAL SUCCESS!',
                description = string.format('Forged a %s quality %s tier asset!', quality:upper(), recipeKey:gsub("_", " "):upper()),
                type = 'success',
                icon = 'star'
            })
        else
            TriggerClientEvent('ox_lib:notify', src, {
                title = 'Assembly Complete',
                description = 'Asset manifested with standard metallurgy settings.',
                type = 'success'
            })
        end
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Materials Missing',
            description = 'Insufficient raw materials for ' .. recipe.category .. ' assembly.',
            type = 'error'
        })
    end
end)
