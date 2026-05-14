local function openInventory()
    if isOpen then return end
    
    -- Force close standard ox_inventory if it's open
    exports.ox_inventory:closeInventory()
    
    local inventory = exports.ox_inventory:search('slots')
    local playerData = exports.qbx_core:GetPlayerData()
    local maxSlots = LocalPlayer.state.maxSlots or 5
    local weight = exports.ox_inventory:GetPlayerWeight()
    local maxWeight = exports.ox_inventory:GetPlayerMaxWeight()

    -- Vitals
    local vitals = {
        health = math.max(0, GetEntityHealth(cache.ped) - 100),
        armor = GetPedArmour(cache.ped),
        hunger = (playerData.metadata.hunger or 100),
        thirst = (playerData.metadata.thirst or 100),
        stamina = 100 - GetPlayerSprintStaminaRemaining(PlayerId()),
        strength = playerData.metadata.strength or 10.0,
        luck = playerData.metadata.luck or 5.0
    }

    local inventoryArray = {}
    if inventory then
        for slot, item in pairs(inventory) do
            item.slot = slot
            table.insert(inventoryArray, item)
        end
    end

    SendNUIMessage({
        action = "openInventory",
        items = inventoryArray,
        maxSlots = maxSlots,
        weight = weight,
        maxWeight = maxWeight,
        vitals = vitals,
        playerName = playerData.charinfo.firstname .. " " .. playerData.charinfo.lastname,
        playerID = GetPlayerServerId(PlayerId())
    })
    
    -- Sync Hand Props
    SyncHandProps(inventoryArray)
    
    -- Character Rendering Logic
    local playerPed = cache.ped
    
    -- Create Camera
    cam = CreateCam("DEFAULT_SCRIPTED_CAMERA", true)
    local offset = GetOffsetFromEntityInWorldCoords(playerPed, 0.0, 3.5, 0.2) -- Further back, slightly lower for centering
    SetCamCoord(cam, offset.x, offset.y, offset.z)
    PointCamAtEntity(cam, playerPed, 0.0, 0.0, 0.0, true)
    RenderScriptCams(true, true, 500, true, true)
    
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true) -- Allow walking
    isOpen = true
end

-- Clothing/Equipment Exports
exports('useBackpack', function(data, slot)
    local playerPed = cache.ped
    local hasBackpack = LocalPlayer.state.maxSlots == 15
    local drawable = (data.metadata and data.metadata.drawable) or 45
    local texture = (data.metadata and data.metadata.texture) or 0
    
    if hasBackpack then
        SetPedComponentVariation(playerPed, 5, 0, 0, 0) -- Remove backpack
        LocalPlayer.state:set('maxSlots', 5, true)
        lib.notify({ title = 'Inventory', description = 'Backpack removed. Capacity reduced.', type = 'inform' })
    else
        SetPedComponentVariation(playerPed, 5, drawable, texture, 0) -- Add tactical backpack
        LocalPlayer.state:set('maxSlots', 15, true)
        lib.notify({ title = 'Inventory', description = 'Backpack equipped. Capacity expanded.', type = 'success' })
    end
end)

exports('useClothing', function(data, slot)
    local playerPed = cache.ped
    local component = nil
    
    -- Base Drawable/Texture from metadata or default
    local drawable = (data.metadata and data.metadata.drawable) or 1
    local texture = (data.metadata and data.metadata.texture) or 0
    
    if data.name == 'clothing_hat' then component = 0
    elseif data.name == 'clothing_mask' then component = 1
    elseif data.name == 'clothing_top' then component = 11
    elseif data.name == 'clothing_pants' then component = 4
    elseif data.name == 'clothing_shoes' then component = 6
    elseif data.name == 'syndicate_chain' then component = 7; drawable = (data.metadata and data.metadata.drawable) or 1
    end

    if component then
        local current = GetPedDrawableVariation(playerPed, component)
        if current > 0 then
            SetPedComponentVariation(playerPed, component, 0, 0, 0)
            if component == 11 then SetPedComponentVariation(playerPed, 8, 15, 0, 0) end -- Default undershirt
            lib.notify({ title = 'Gear', description = 'Unequipped ' .. data.label, type = 'inform' })
        else
            SetPedComponentVariation(playerPed, component, drawable, texture, 0)
            lib.notify({ title = 'Gear', description = 'Equipped ' .. data.label, type = 'success' })
        end
    end
end)

-- Chain Snatching Mechanic
local function snatchChain(targetServerId)
    if lib.progressBar({
        duration = 3000,
        label = 'Snatching Syndicate Chain...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true },
        anim = { dict = 'mp_common_miss', clip = 'undress_player' }
    }) then
        TriggerServerEvent('zh-inventory:server:snatchChain', targetServerId)
    end
end

-- Radial/Target integration for snatching
exports('snatchChainAction', function(data)
    snatchChain(GetPlayerServerId(data.entity))
end)

-- Forced visual updates from server
RegisterNetEvent('zh-inventory:client:forceRemoveChain', function()
    SetPedComponentVariation(cache.ped, 7, 0, 0, 0)
end)

local function closeInventory()
    SendNUIMessage({ action = "close" })
    SetNuiFocus(false, false)
    
    if cam then
        RenderScriptCams(false, true, 500, true, true)
        DestroyCam(cam, false)
        cam = nil
    end
    
    isOpen = false
end

-- Hard-block for the default inventory command
RegisterCommand('inv', function() end, false)
RegisterCommand('+inv', function() end, false)
RegisterCommand('-inv', function() end, false)

-- Toggle Inventory Function
RegisterCommand('toggle_pocket_inventory', function()
    if isOpen then
        closeInventory()
    else
        openInventory()
    end
end)

RegisterKeyMapping('toggle_pocket_inventory', 'Open Oasis Pocket Inventory', 'keyboard', 'TAB')

-- Quick Pocket / Search G Key
RegisterCommand('+quick_pocket', function()
    local target, distance = lib.getClosestPlayer()
    if target and distance < 2.0 then
        -- Search Person Logic
        if lib.progressBar({
            duration = 3000,
            label = 'Checking Pockets...',
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, car = true },
            anim = { dict = 'mp_common_miss', clip = 'undress_player' }
        }) then
            exports.ox_inventory:openInventory('player', GetPlayerServerId(target))
        end
    else
        openInventory()
    end
end, false)

RegisterKeyMapping('+quick_pocket', 'Quick Pocket / Search', 'keyboard', 'G')

local handProps = { [41] = nil, [42] = nil }

function SyncHandProps(items)
    local playerPed = cache.ped
    local currentSlots = { [41] = false, [42] = false }
    
    for _, item in ipairs(items) do
        if item.slot == 41 or item.slot == 42 then
            currentSlots[item.slot] = item.name
        end
    end

    for slot, itemName in pairs(currentSlots) do
        if itemName then
            if not handProps[slot] or handProps[slot].name ~= itemName then
                -- Remove old prop
                if handProps[slot] then DeleteObject(handProps[slot].handle) end
                
                -- Spawn new prop
                local model = GetPropModelForItem(itemName)
                if model then
                    lib.requestModel(model)
                    local coords = GetEntityCoords(playerPed)
                    local prop = CreateObject(model, coords.x, coords.y, coords.z, true, true, true)
                    local bone = (slot == 41) and 18905 or 57005 -- Left / Right Hand
                    AttachEntityToEntity(prop, playerPed, GetPedBoneIndex(playerPed, bone), 0.1, 0.02, 0.05, -90.0, 0.0, 0.0, true, true, false, true, 1, true)
                    handProps[slot] = { name = itemName, handle = prop }
                end
            end
        else
            if handProps[slot] then
                DeleteObject(handProps[slot].handle)
                handProps[slot] = nil
            end
        end
    end
end

function GetPropModelForItem(name)
    if not name then return nil end
    local n = name:lower()
    if string.find(n, "bag") or string.find(n, "backpack") then return `prop_ld_case_01` end
    if string.find(n, "money") then return `prop_cash_pile_01` end
    if string.find(n, "weed") then return `prop_weed_bottle` end
    if string.find(n, "phone") then return `prop_npc_phone_02` end
    if string.find(n, "drill") then return `hei_prop_heist_drill` end
    return nil
end

-- NUI Callbacks
RegisterNUICallback('close', function(_, cb)
    closeInventory()
    cb('ok')
end)

RegisterNUICallback('useItem', function(data, cb)
    TriggerServerEvent('zh-inventory-pocket:server:useItem', data.slot)
    cb('ok')
end)

RegisterNUICallback('giveItem', function(data, cb)
    local player, distance = lib.getClosestPlayer()
    if player and distance < 2.0 then
        TriggerServerEvent('zh-inventory-pocket:server:giveItem', GetPlayerServerId(player), data.slot)
    else
        lib.notify({ title = 'No Recipient', description = 'No authorized operative nearby for secure transfer.', type = 'error' })
    end
    cb('ok')
end)

exports('showID', function(data, slot)
    local playerPed = cache.ped
    local coords = GetEntityCoords(playerPed)
    
    -- Animation: Show ID Card
    lib.requestAnimDict('paper_1_rcm_alt1-9')
    TaskPlayAnim(playerPed, 'paper_1_rcm_alt1-9', 'player_one_dual-9', 8.0, -8, 2500, 49, 0, 0, 0, 0)
    
    -- Prop Spawning (Wallet/ID)
    local prop = CreateObject(`prop_cs_wallet_01`, coords.x, coords.y, coords.z, true, true, true)
    AttachEntityToEntity(prop, playerPed, GetPedBoneIndex(playerPed, 28422), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
    
    Wait(2000)
    
    TriggerServerEvent('zh-inventory-pocket:server:showID')
    
    Wait(500)
    DeleteObject(prop)
end)

-- Disable default ox_inventory and weapon wheel key handling
CreateThread(function()
    while true do
        Wait(0)
        -- Always disable the weapon wheel (TAB) if we want TAB for inventory only
        DisableControlAction(0, 37, true) -- INPUT_SELECT_WEAPON
        
        if isOpen then
            DisableControlAction(0, 37, true) -- TAB
            DisableControlAction(0, 192, true) -- ~
            DisableControlAction(0, 24, true) -- Attack
            DisableControlAction(0, 25, true) -- Aim
            DisableControlAction(0, 140, true) -- Melee
            DisableControlAction(0, 141, true) -- Melee
            DisableControlAction(0, 142, true) -- Melee
            DisableControlAction(0, 257, true) -- Attack 2
            DisableControlAction(0, 263, true) -- Melee 1
            DisableControlAction(0, 264, true) -- Melee 2
            
            -- Allow Movement
            EnableControlAction(0, 30, true) -- Movement Left/Right
            EnableControlAction(0, 31, true) -- Movement Forward/Back
        end
    end
end)
