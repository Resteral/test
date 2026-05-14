local recipes = {
    tactical = {
        { id = 'lockpick', label = 'Lockpick', icon = 'unlock', ingredients = { { item = 'metal_scrap', amount = 5 } }, time = 5000 },
        { id = 'ziptie', label = 'Zip Ties', icon = 'link', ingredients = { { item = 'plastic_scrap', amount = 10 } }, time = 3000 },
        { id = 'flashbang', label = 'Tactical Flashbang', icon = 'burst', ingredients = { { item = 'electronic_scrap', amount = 5 }, { item = 'metal_scrap', amount = 2 } }, time = 10000 },
        { id = 'armor_repair', label = 'Armor Repair Kit', icon = 'shield', ingredients = { { item = 'metal_scrap', amount = 10 }, { item = 'kevlar_scrap', amount = 5 } }, time = 12000 },
        { id = 'vehicle_patch', label = 'Vehicle Patch', icon = 'wrench', ingredients = { { item = 'metal_scrap', amount = 5 }, { item = 'electronic_scrap', amount = 2 } }, time = 8000 }
    },
    medical = {
        { id = 'adrenaline_shot', label = 'Adrenaline Shot', icon = 'syringe', ingredients = { { item = 'chemical_mix', amount = 2 }, { item = 'empty_syringe', amount = 1 } }, time = 5000 },
        { id = 'coagulant_bandage', label = 'Coagulant Bandage', icon = 'bandage', ingredients = { { item = 'cloth', amount = 5 }, { item = 'chemical_mix', amount = 1 } }, time = 4000 }
    },
    witchcraft = {
        { id = 'ritual_candle', label = 'Ritual Candle', icon = 'fire', ingredients = { { item = 'wax', amount = 2 }, { item = 'string', amount = 1 } }, time = 4000 },
        { id = 'cursed_totem', label = 'Cursed Totem', icon = 'skull', ingredients = { { item = 'bone_fragment', amount = 5 }, { item = 'ritual_candle', amount = 1 } }, time = 15000 },
        { id = 'bone_charm', label = 'Bone Charm', icon = 'clover', ingredients = { { item = 'bone_fragment', amount = 2 } }, time = 6000 }
    }
}

-- F1 Radial Menu Integration
lib.addRadialItem({
    id = 'field_crafting',
    icon = 'hammer',
    label = 'Field Crafting',
    menu = 'crafting_main_menu'
})

lib.registerRadial({
    id = 'crafting_main_menu',
    items = {
        { label = 'Tactical Gear', icon = 'shield-halved', menu = 'crafting_tactical' },
        { label = 'Combat Medical', icon = 'kit-medical', menu = 'crafting_medical' },
        { label = 'Witchcraft', icon = 'wand-sparkles', menu = 'crafting_witchcraft' }
    }
})

local tacticalOptions = {}
for _, r in ipairs(recipes.tactical) do
    table.insert(tacticalOptions, {
        label = r.label,
        icon = r.icon,
        onSelect = function() AttemptCraft(r) end
    })
end

local medicalOptions = {}
for _, r in ipairs(recipes.medical) do
    table.insert(medicalOptions, {
        label = r.label,
        icon = r.icon,
        onSelect = function() AttemptCraft(r) end
    })
end

local witchOptions = {}
for _, r in ipairs(recipes.witchcraft) do
    table.insert(witchOptions, {
        label = r.label,
        icon = r.icon,
        onSelect = function() AttemptCraft(r) end
    })
end

lib.registerRadial({ id = 'crafting_tactical', items = tacticalOptions })
lib.registerRadial({ id = 'crafting_medical', items = medicalOptions })
lib.registerRadial({ id = 'crafting_witchcraft', items = witchOptions })

function AttemptCraft(recipe)
    -- Check ingredients first (Client side check for immediate feedback)
    local hasIngredients = true
    for _, ing in ipairs(recipe.ingredients) do
        local count = exports.ox_inventory:Search('count', ing.item)
        if count < ing.amount then
            hasIngredients = false
            lib.notify({title = 'Missing Components', description = 'Required: ' .. ing.amount .. 'x ' .. ing.item, type = 'error'})
            break
        end
    end

    if not hasIngredients then return end

    if lib.progressBar({
        duration = recipe.time,
        label = 'Assembling ' .. recipe.label .. '...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true },
        anim = { dict = 'amb@prop_human_parking_meter@male@idle_a', clip = 'idle_a' }
    }) then
        TriggerServerEvent('zh-inventory:server:craftItem', recipe.id, recipe.ingredients)
    end
end
