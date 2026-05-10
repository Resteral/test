-- ============================================================================
-- ZH-DRUGLAB: Server Processing System (Free Placement)
-- Handles drug processing and meth cooking on the server side
-- ============================================================================

local QBX = exports['qbx_core']

-- ============================================================================
-- DRUG PROCESSING (Weed, Coke → Baggies)
-- ============================================================================

RegisterNetEvent('zh-druglab:server:processComplete', function(drugType, goodQuality)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local drugConfig = Config.DrugTypes[drugType]
    if not drugConfig or not drugConfig.harvestItem or not drugConfig.processedItem then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'Invalid drug type for processing', type = 'error' })
        return
    end

    -- Verify player has required raw materials
    local rawCount = exports.ox_inventory:Search('count', drugConfig.harvestItem)
    if (rawCount or 0) < drugConfig.processRatio then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'Not enough raw material', type = 'error' })
        return
    end

    -- Verify player has empty baggies
    local baggyCount = exports.ox_inventory:Search('count', 'empty_baggy')
    if (baggyCount or 0) < 1 then
        TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'You need empty baggies', type = 'error' })
        return
    end

    -- Remove raw materials
    exports.ox_inventory:RemoveItem(src, drugConfig.harvestItem, drugConfig.processRatio)
    exports.ox_inventory:RemoveItem(src, 'empty_baggy', 1)

    -- Calculate quality of output
    local quality = goodQuality and math.random(70, 100) or math.random(20, 50)

    -- Give processed item with quality metadata
    exports.ox_inventory:AddItem(src, drugConfig.processedItem, 1, { quality = quality })

    LogAction('process', player.PlayerData.citizenid, string.format('%s -> %s (quality: %d)', drugConfig.harvestItem, drugConfig.processedItem, quality))

    TriggerClientEvent('zh-druglab:client:processSuccess', src, drugType, 1)

    print(string.format('[ZH-DrugLab] %s processed %s (quality: %d)',
        player.PlayerData.citizenid, drugConfig.processedItem, quality))
end)

-- Failed processing (lose some materials)
RegisterNetEvent('zh-druglab:server:processFailed', function(drugType)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local drugConfig = Config.DrugTypes[drugType]
    if not drugConfig or not drugConfig.harvestItem then return end

    -- Remove half the materials as penalty
    local lossAmount = math.ceil(drugConfig.processRatio / 2)
    local rawCount = exports.ox_inventory:Search('count', drugConfig.harvestItem)
    if rawCount and rawCount > 0 then
        local toRemove = math.min(lossAmount, rawCount)
        exports.ox_inventory:RemoveItem(src, drugConfig.harvestItem, toRemove)
    end

    LogAction('process_fail', player.PlayerData.citizenid, drugType)
end)

-- ============================================================================
-- METH COOKING
-- ============================================================================

RegisterNetEvent('zh-druglab:server:methCookComplete', function(goodQuality)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local methConfig = Config.DrugTypes['meth']
    if not methConfig or not methConfig.cookingIngredients then return end

    -- Remove all cooking ingredients
    for _, ingredient in pairs(methConfig.cookingIngredients) do
        local hasItem = exports.ox_inventory:Search('count', ingredient.item)
        if (hasItem or 0) < ingredient.amount then
            TriggerClientEvent('ox_lib:notify', src, { title = 'Drug Lab', description = 'Missing ingredients!', type = 'error' })
            return
        end
    end

    -- Remove ingredients
    for _, ingredient in pairs(methConfig.cookingIngredients) do
        exports.ox_inventory:RemoveItem(src, ingredient.item, ingredient.amount)
    end

    -- Calculate yield and quality
    local quality = goodQuality and math.random(75, 100) or math.random(25, 55)
    local yield = math.random(methConfig.cookYield.min, methConfig.cookYield.max)

    -- Quality bonus yield
    if quality >= 90 then
        yield = yield + 1
    end

    -- Give meth
    exports.ox_inventory:AddItem(src, methConfig.processedItem, yield, { quality = quality })

    LogAction('cook_meth', player.PlayerData.citizenid, string.format('Yield: %d, Quality: %d', yield, quality))

    TriggerClientEvent('zh-druglab:client:methCookSuccess', src, yield, quality)

    print(string.format('[ZH-DrugLab] %s cooked %dx meth (quality: %d)',
        player.PlayerData.citizenid, yield, quality))
end)

-- Failed meth cook (lose all ingredients)
RegisterNetEvent('zh-druglab:server:methCookFailed', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    local methConfig = Config.DrugTypes['meth']
    if not methConfig or not methConfig.cookingIngredients then return end

    -- Remove all ingredients (they blew up)
    for _, ingredient in pairs(methConfig.cookingIngredients) do
        local hasItem = exports.ox_inventory:Search('count', ingredient.item)
        if hasItem and hasItem > 0 then
            local toRemove = math.min(ingredient.amount, hasItem)
            exports.ox_inventory:RemoveItem(src, ingredient.item, toRemove)
        end
    end

    -- Apply damage to player (small explosion consequence)
    local ped = GetPlayerPed(src)
    if ped and ped ~= 0 then
        -- We can't directly damage from server, but we can use a client event
        TriggerClientEvent('ox_lib:notify', src, {
            title = 'Drug Lab',
            description = '💥 The batch exploded! Your ingredients are destroyed.',
            type = 'error'
        })
    end

    LogAction('cook_meth_fail', player.PlayerData.citizenid, 'Explosion - ingredients lost')

    print(string.format('[ZH-DrugLab] %s failed meth cook (explosion)',
        player.PlayerData.citizenid))
end)
