-- ============================================================================
-- ZH-DRUGLAB: Client Processing System (Free Placement)
-- Process drugs anywhere using lab_equipment item
-- ============================================================================

-- ============================================================================
-- PROCESSING MENU (triggered from ox_target on processing table)
-- ============================================================================

RegisterNetEvent('zh-druglab:client:openProcessMenu', function(labId)
    local options = {}

    -- Add weed/coke processing options
    for drugType, drugConfig in pairs(Config.DrugTypes) do
        if drugConfig.harvestItem and drugConfig.processedItem then
            local rawCount = exports.ox_inventory:Search('count', drugConfig.harvestItem)
            local baggyCount = exports.ox_inventory:Search('count', 'empty_baggy')

            options[#options + 1] = {
                title = '⚗️ Process ' .. drugConfig.label,
                description = string.format(
                    '%dx %s → 1x %s | You have: %d raw, %d baggies',
                    drugConfig.processRatio, drugConfig.harvestItem,
                    drugConfig.processedItem, rawCount or 0, baggyCount or 0
                ),
                icon = 'mortar-pestle',
                disabled = (rawCount or 0) < drugConfig.processRatio or (baggyCount or 0) < 1,
                onSelect = function()
                    TriggerEvent('zh-druglab:client:startProcessing', labId, drugType)
                end,
            }
        end
    end

    if #options == 0 then
        Notify('Nothing available to process', 'error')
        return
    end

    lib.registerContext({
        id = 'zh_process_menu',
        title = '⚗️ Processing Table',
        options = options,
    })
    lib.showContext('zh_process_menu')
end)

-- ============================================================================
-- PROCESSING EXECUTION
-- ============================================================================

RegisterNetEvent('zh-druglab:client:startProcessing', function(labId, drugType)
    local drugConfig = Config.DrugTypes[drugType]
    if not drugConfig then return end

    -- First minigame: Skillcheck (measuring/cutting)
    Notify('Measure the correct amount...', 'inform')
    Wait(500)

    local success = lib.skillCheck({'easy', 'easy', 'medium'}, {'w', 'a', 's', 'd'})
    if not success then
        Notify('You ruined the batch! Wasted materials.', 'error')
        PlayConfigSound(Config.Sounds.minigameFail)
        TriggerServerEvent('zh-druglab:server:processFailed', drugType)
        return
    end

    PlayConfigSound(Config.Sounds.minigameSuccess)
    Notify('Good measurement! Now processing...', 'success')

    -- Processing animation + progress bar
    local completed = DoProgressBar(
        'Processing ' .. drugConfig.label .. '...',
        drugConfig.processTime * 1000,
        Config.Anims.processing
    )

    if not completed then
        Notify('Processing interrupted!', 'error')
        return
    end

    -- Second minigame: packaging
    Notify('Package the product carefully...', 'inform')
    Wait(500)

    local packageSuccess = lib.skillCheck({'medium', 'medium'}, {'w', 'a', 's', 'd'})
    if not packageSuccess then
        Notify('Sloppy packaging - reduced quality!', 'error')
        PlayConfigSound(Config.Sounds.minigameFail)
        TriggerServerEvent('zh-druglab:server:processComplete', drugType, false)
        return
    end

    PlayConfigSound(Config.Sounds.processComplete)
    TriggerServerEvent('zh-druglab:server:processComplete', drugType, true)
end)

-- ============================================================================
-- METH COOKING
-- ============================================================================

RegisterNetEvent('zh-druglab:client:cookMeth', function(labId)
    local methConfig = Config.DrugTypes['meth']
    if not methConfig or not methConfig.cookingIngredients then
        Notify('Meth cooking is not configured', 'error')
        return
    end

    -- Check ingredients
    local hasAll = true
    local missingItems = {}
    for _, ingredient in pairs(methConfig.cookingIngredients) do
        local count = exports.ox_inventory:Search('count', ingredient.item)
        if (count or 0) < ingredient.amount then
            hasAll = false
            missingItems[#missingItems + 1] = ingredient.item .. ' x' .. ingredient.amount
        end
    end

    if not hasAll then
        Notify('Missing ingredients: ' .. table.concat(missingItems, ', '), 'error')
        return
    end

    -- Confirm cook
    local alert = lib.alertDialog({
        header = '🔥 Cook Methamphetamine',
        content = 'This process requires concentration and is dangerous. Failing the minigames will destroy your ingredients. Proceed?',
        centered = true,
        cancel = true,
    })

    if alert ~= 'confirm' then return end

    -- Phase 1: Mixing chemicals
    Notify('Mix the chemicals in the correct order...', 'inform')
    Wait(1000)

    local mix1 = lib.skillCheck({'medium', 'hard', 'medium'}, {'w', 'a', 's', 'd'})
    if not mix1 then
        Notify('💥 Chemical reaction failed! Ingredients destroyed!', 'error')
        PlayConfigSound(Config.Sounds.minigameFail)
        local coords = GetEntityCoords(cache.ped)
        AddExplosion(coords.x, coords.y, coords.z, 2, 0.2, true, false, 0.5)
        TriggerServerEvent('zh-druglab:server:methCookFailed')
        return
    end

    PlayConfigSound(Config.Sounds.minigameSuccess)
    Notify('Chemicals mixed successfully!', 'success')

    -- Phase 2: Heating
    local cooking = DoProgressBar(
        'Heating the mixture... (DO NOT MOVE)',
        methConfig.processTime * 1000,
        Config.Anims.cooking
    )

    if not cooking then
        Notify('Cooking interrupted - batch ruined!', 'error')
        TriggerServerEvent('zh-druglab:server:methCookFailed')
        return
    end

    -- Phase 3: Crystallization
    Notify('Control the crystallization temperature...', 'inform')
    Wait(500)

    local crystal = lib.skillCheck({'hard', 'hard', 'hard'}, {'w', 'a', 's', 'd'})
    if not crystal then
        Notify('Crystals formed incorrectly - low quality batch', 'error')
        PlayConfigSound(Config.Sounds.minigameFail)
        TriggerServerEvent('zh-druglab:server:methCookComplete', false)
        return
    end

    PlayConfigSound(Config.Sounds.processComplete)

    -- Phase 4: Final packaging
    local packaging = DoProgressBar('Packaging crystal meth...', 8000, Config.Anims.processing)
    if not packaging then
        Notify('Packaging failed!', 'error')
        return
    end

    TriggerServerEvent('zh-druglab:server:methCookComplete', true)
end)

-- ============================================================================
-- SERVER FEEDBACK
-- ============================================================================

RegisterNetEvent('zh-druglab:client:processSuccess', function(drugType, amount)
    local drugConfig = Config.DrugTypes[drugType]
    Notify(string.format('✅ Processed %dx %s!', amount, drugConfig.processedItem), 'success')
    SendNUIMessage({ action = 'processEffect', drugType = drugType, amount = amount })
end)

RegisterNetEvent('zh-druglab:client:methCookSuccess', function(amount, quality)
    local qualityLabel = 'Unknown'
    for _, q in pairs(Config.Quality.qualityMultipliers) do
        if quality >= q.min and quality <= q.max then
            qualityLabel = q.label
            break
        end
    end
    Notify(string.format('🔬 Cooked %dx Crystal Meth (%s purity)!', amount, qualityLabel), 'success')
    SendNUIMessage({ action = 'cookEffect', drugType = 'meth', amount = amount, quality = quality })
end)
