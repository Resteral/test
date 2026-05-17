local qbx = exports.qbx_core

-- Drug Production Recipes
local Recipes = {
    ['meth'] = {
        ingredients = {
            { name = 'chemical_base', count = 1 },
            { name = 'phenylacetic_acid', count = 1 }
        },
        product = 'meth_pouch',
        count = 5,
        xp = 250
    },
    ['coke'] = {
        ingredients = {
            { name = 'coca_leaves', count = 5 },
            { name = 'ammonia', count = 1 }
        },
        product = 'coke_small',
        count = 5,
        xp = 200
    },
    ['stim_pill'] = {
        ingredients = {
            { name = 'chemical_base', count = 2 },
            { name = 'stimulant_extract', count = 1 },
            { name = 'empty_capsule', count = 5 }
        },
        product = 'stim_pill',
        count = 5,
        xp = 350
    }
}

RegisterServerEvent('zh-oasis:server:finishDrugCook', function(drugType)
    local src = source
    local player = qbx:GetPlayer(src)
    if not player then return end

    local recipe = Recipes[drugType]
    if not recipe then return end

    -- Verify and Remove Ingredients
    local hasAll = true
    for _, ing in ipairs(recipe.ingredients) do
        if exports.ox_inventory:Search(src, 'count', ing.name) < ing.count then
            hasAll = false
            break
        end
    end

    if hasAll then
        for _, ing in ipairs(recipe.ingredients) do
            exports.ox_inventory:RemoveItem(src, ing.name, ing.count)
        end
        
        -- Add Product
        exports.ox_inventory:AddItem(src, recipe.product, recipe.count)
        
        -- Award XP
        exports['zh-oasis-hub']:AddXP(src, recipe.xp, 'Drug Synthesis')
        
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Synthesis Successful',
            description = 'You produced ' .. recipe.count .. ' units of high-purity product.',
            type = 'success'
        })
    else
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Manifest Incomplete',
            description = 'Missing required precursors for this reaction.',
            type = 'error'
        })
    end
end)
