-- ============================================
-- CRAFTING SYSTEM - Client
-- Bench interaction, NUI open/close, craft progress
-- ============================================
local isOpen = false
local isCrafting = false
local nearBench = false
local benchBlips = {}

-- ============================================
-- DRAW 3D TEXT HELPER
-- ============================================
local function Draw3DText(coords, text)
    local onScreen, x, y = World3dToScreen2d(coords.x, coords.y, coords.z + 1.0)
    if onScreen then
        SetTextScale(0.35, 0.35)
        SetTextFont(4)
        SetTextColour(255, 255, 255, 215)
        SetTextOutline()
        SetTextCentre(true)
        SetTextEntry("STRING")
        AddTextComponentSubstringPlayerName(text)
        DrawText(x, y)
    end
end

-- ============================================
-- BENCH INTERACTION LOOP
-- ============================================
CreateThread(function()
    -- Create blips for benches
    for _, bench in ipairs(CC.Config.Crafting.Benches) do
        local blip = AddBlipForCoord(bench.coords.x, bench.coords.y, bench.coords.z)
        SetBlipSprite(blip, 566)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, 0.7)
        SetBlipColour(blip, 47)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentSubstringPlayerName("Crafting Bench")
        EndTextCommandSetBlipName(blip)
        table.insert(benchBlips, blip)
    end

    while true do
        local sleep = 1000
        local ped = PlayerPedId()
        local pos = GetEntityCoords(ped)

        for _, bench in ipairs(CC.Config.Crafting.Benches) do
            local dist = #(pos - bench.coords)
            if dist < CC.Config.Crafting.InteractDistance then
                sleep = 0
                nearBench = true
                Draw3DText(bench.coords, "~INPUT_CONTEXT~ Crafting Bench")

                if IsControlJustPressed(0, 38) then -- E key
                    OpenCraftingBench()
                end
            else
                nearBench = false
            end
        end

        Wait(sleep)
    end
end)

-- ============================================
-- OPEN / CLOSE
-- ============================================
function OpenCraftingBench()
    if isOpen or isCrafting then return end
    isOpen = true

    TriggerServerEvent('cc:server:requestRecipes')
    TriggerServerEvent('cc:server:requestStats')
    TriggerServerEvent('cc:server:requestCrew')

    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'open' })
end

function CloseCraftingBench()
    if not isOpen then return end
    isOpen = false
    isCrafting = false

    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'close' })
end

-- ============================================
-- NUI CALLBACKS
-- ============================================
RegisterNUICallback('close', function(data, cb)
    CloseCraftingBench()
    cb('ok')
end)

RegisterNUICallback('craft', function(data, cb)
    if isCrafting then
        cb('busy')
        return
    end
    TriggerServerEvent('cc:server:craft', data.recipeId)
    cb('ok')
end)

RegisterNUICallback('requestRecipes', function(data, cb)
    TriggerServerEvent('cc:server:requestRecipes')
    cb('ok')
end)

-- ============================================
-- RECEIVE DATA FROM SERVER
-- ============================================
RegisterNetEvent('cc:client:receiveRecipes', function(recipes, playerLevel)
    SendNUIMessage({
        action = 'loadRecipes',
        recipes = recipes,
        playerLevel = playerLevel,
    })
end)

RegisterNetEvent('cc:client:craftStarted', function(recipeId, craftTime)
    isCrafting = true
    SendNUIMessage({
        action = 'craftStarted',
        recipeId = recipeId,
        craftTime = craftTime,
    })

    -- Wait for craft time, then notify server
    SetTimeout(craftTime * 1000, function()
        if isCrafting then
            isCrafting = false
            TriggerServerEvent('cc:server:craftComplete', recipeId)
        end
    end)
end)

RegisterNetEvent('cc:client:craftResult', function(success, amountOrMsg, itemName)
    isCrafting = false
    if success then
        SendNUIMessage({
            action = 'craftComplete',
            success = true,
            amount = amountOrMsg,
            item = itemName,
        })
        -- Refresh recipes to update canCraft
        TriggerServerEvent('cc:server:requestRecipes')
    else
        SendNUIMessage({
            action = 'craftComplete',
            success = false,
            message = amountOrMsg,
        })
    end
end)

-- ============================================
-- DISABLE CONTROLS WHILE OPEN
-- ============================================
CreateThread(function()
    while true do
        if isOpen then
            DisableControlAction(0, 1, true)
            DisableControlAction(0, 2, true)
            DisableControlAction(0, 24, true)
            DisableControlAction(0, 25, true)
            DisableControlAction(0, 142, true)
            DisableControlAction(0, 106, true)
        end
        Wait(0)
    end
end)
