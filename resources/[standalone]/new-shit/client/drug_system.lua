-- ============================================
-- DRUG SYSTEM - Processing, Selling, Effects
-- ============================================
local isProcessing = false
local currentDealer = nil

-- ============================================
-- PROCESSING
-- ============================================
RegisterCommand('process', function()
    if isProcessing then
        ShowNotification("~r~Already processing!")
        return
    end

    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local foundRecipe = nil

    -- Check which recipes player can make
    for i, recipe in ipairs(Config.Processing) do
        -- Check if recipe has a fixed location
        if recipe.location then
            local loc = vector3(recipe.location[1], recipe.location[2], recipe.location[3])
            if #(coords - loc) > 5.0 then
                goto continue
            end
        end

        -- Ask server to check if player has ingredients
        foundRecipe = i
        break

        ::continue::
    end

    if foundRecipe then
        TriggerServerEvent('drugs:server:processDrug', foundRecipe)
    else
        ShowNotification("~r~You don't have what you need to process anything here.")
    end
end, false)

-- Processing animation
RegisterNetEvent('drugs:client:startProcessing', function(recipeIndex)
    isProcessing = true
    local recipe = Config.Processing[recipeIndex]

    ShowNotification("~y~Processing " .. Config.Items[recipe.output.item].label .. "...")

    local ped = PlayerPedId()
    TaskStartScenarioInPlace(ped, "PROP_HUMAN_PARKING_METER", 0, true)

    -- Progress bar (simple version - use your framework's progress bar if available)
    local duration = recipe.time * 1000
    local startTime = GetGameTimer()

    CreateThread(function()
        while GetGameTimer() - startTime < duration do
            local progress = (GetGameTimer() - startTime) / duration
            -- Simple draw text progress
            SetTextComponentFormat("STRING")
            AddTextComponentSubstringPlayerName(
                "~y~Processing... " .. math.floor(progress * 100) .. "%"
            )
            DisplayHelpTextFromStringLabel(0, false, false, -1)
            Wait(0)
        end

        ClearPedTasks(ped)
        isProcessing = false
        TriggerServerEvent('drugs:server:completeProcess', recipeIndex)
    end)
end)

RegisterNetEvent('drugs:client:processComplete', function(itemName, amount)
    ShowNotification("~g~Processed " .. amount .. "x " .. Config.Items[itemName].label)
end)

RegisterNetEvent('drugs:client:processFailed', function(reason)
    ShowNotification("~r~" .. (reason or "Processing failed"))
    isProcessing = false
end)

-- ============================================
-- SELLING
-- ============================================

-- Create dealer NPCs
CreateThread(function()
    for _, dealer in ipairs(Config.Selling.Dealers) do
        local modelHash = GetHashKey(dealer.model)
        RequestModel(modelHash)
        while not HasModelLoaded(modelHash) do
            Wait(100)
        end

        local npc = CreatePed(4, modelHash, dealer.coords.x, dealer.coords.y, dealer.coords.z - 1.0, dealer.coords.w, false, true)
        SetEntityInvincible(npc, true)
        FreezeEntityPosition(npc, true)
        SetBlockingOfNonTemporaryEvents(npc, true)
        TaskStartScenarioInPlace(npc, "WORLD_HUMAN_STAND_IMPATIENT", 0, true)

        -- Blip
        local blip = AddBlipForCoord(dealer.coords.x, dealer.coords.y, dealer.coords.z)
        SetBlipSprite(blip, 51)
        SetBlipScale(blip, 0.8)
        SetBlipColour(blip, 2)
        SetBlipDisplay(blip, 4)  -- Only show when nearby
        SetBlipAlpha(blip, 128)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentSubstringPlayerName(dealer.name)
        EndTextCommandSetBlipName(blip)

        SetModelAsNoLongerNeeded(modelHash)
    end
end)

-- Dealer interaction
CreateThread(function()
    while true do
        local sleep = 500
        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)

        for _, dealer in ipairs(Config.Selling.Dealers) do
            local dist = #(pCoords - vector3(dealer.coords.x, dealer.coords.y, dealer.coords.z))
            if dist < 3.0 then
                sleep = 0

                -- Show prompt
                SetTextComponentFormat("STRING")
                AddTextComponentSubstringPlayerName("~INPUT_CONTEXT~ Sell to " .. dealer.name)
                DisplayHelpTextFromStringLabel(0, false, false, -1)

                if IsControlJustPressed(0, 51) then -- E
                    TriggerServerEvent('drugs:server:sellDrugs', dealer.name)
                    Wait(Config.Selling.Cooldown * 1000)
                end
            end
        end

        Wait(sleep)
    end
end)

-- ============================================
-- DRUG EFFECTS
-- ============================================
RegisterNetEvent('drugs:client:useDrug', function(drugType)
    local ped = PlayerPedId()

    if drugType == 'joint' then
        -- Weed effect - relaxed, slightly enhanced
        TaskStartScenarioInPlace(ped, "WORLD_HUMAN_SMOKING_POT", 0, true)
        Wait(5000)
        ClearPedTasks(ped)

        -- Visual effect - slight color shift
        AnimpostfxPlay("DrugsMichaelAliensFightIn", 3.0, true)
        SetTimecycleModifier("drug_funky_drive")
        SetPedMotionBlur(ped, true)

        -- Slow movement, armor boost
        SetRunSprintMultiplierForPlayer(PlayerId(), 0.9)

        CreateThread(function()
            Wait(60000) -- 1 minute
            AnimpostfxStop("DrugsMichaelAliensFightIn")
            ClearTimecycleModifier()
            SetPedMotionBlur(ped, false)
            SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
        end)

    elseif drugType == 'cocaine' then
        -- Coke effect - speed boost, stamina
        AnimpostfxPlay("DrugsTrevorClownsFight", 3.0, true)
        SetTimecycleModifier("drug_deadman_combo")
        SetRunSprintMultiplierForPlayer(PlayerId(), 1.3)
        RestorePlayerStamina(PlayerId(), 100.0)

        -- Camera shake
        ShakeGameplayCam("DRUNK_SHAKE", 0.3)

        CreateThread(function()
            Wait(90000) -- 1.5 minutes
            AnimpostfxStop("DrugsTrevorClownsFight")
            ClearTimecycleModifier()
            SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
            StopGameplayCamShaking(true)
        end)

    elseif drugType == 'meth' then
        -- Meth effect - damage boost, health regen, erratic
        AnimpostfxPlay("DrugsTrevorClownsFight", 6.0, true)
        SetTimecycleModifier("drug_wobbly_pops")
        SetRunSprintMultiplierForPlayer(PlayerId(), 1.5)

        -- Health boost
        local health = GetEntityHealth(ped)
        SetEntityHealth(ped, math.min(health + 50, GetEntityMaxHealth(ped)))

        -- Camera effects
        ShakeGameplayCam("SMALL_EXPLOSION_SHAKE", 0.2)

        CreateThread(function()
            Wait(120000) -- 2 minutes

            -- Come down - lose some health
            local healthAfter = GetEntityHealth(ped)
            SetEntityHealth(ped, math.max(healthAfter - 30, 100))

            AnimpostfxStop("DrugsTrevorClownsFight")
            ClearTimecycleModifier()
            SetRunSprintMultiplierForPlayer(PlayerId(), 1.0)
            StopGameplayCamShaking(true)

            ShowNotification("~r~The crash hits you hard...")
        end)
    end
end)

-- ============================================
-- USE COMMANDS
-- ============================================
RegisterCommand('usejoint', function()
    TriggerServerEvent('drugs:server:useDrug', 'joint')
end, false)

RegisterCommand('usecoke', function()
    TriggerServerEvent('drugs:server:useDrug', 'cocaine')
end, false)

RegisterCommand('usemeth', function()
    TriggerServerEvent('drugs:server:useDrug', 'meth')
end, false)
