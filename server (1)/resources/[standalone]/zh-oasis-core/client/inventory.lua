-- Oasis Core - Unified Operative System Inventory Bridge
isInventoryOpen = false

function ToggleRansomInventory()
    isInventoryOpen = not isInventoryOpen
    
    if isInventoryOpen then
        local ped = PlayerPedId()
        local playerData = exports.qbx_core:GetPlayerData()
        if not playerData then 
            isInventoryOpen = false
            return 
        end
        
        local rawItems = exports.ox_inventory:GetPlayerItems() or {}
        local items = {}
        for _, item in pairs(rawItems) do
            if item and item.name then
                table.insert(items, {
                    name = item.name,
                    label = item.label,
                    count = item.count,
                    slot = item.slot,
                    metadata = item.metadata
                })
            end
        end
        
        local weight = (exports.ox_inventory:GetPlayerWeight() or 0.0) / 1000
        local maxWeight = (exports.ox_inventory:GetPlayerMaxWeight() or 15000) / 1000
        
        local payload = {
            items = items,
            weight = weight,
            maxWeight = maxWeight,
            rc = playerData.metadata['zh_crypto_balance'] or 0,
            name = playerData.charinfo.firstname .. " " .. playerData.charinfo.lastname,
            group = playerData.metadata['zh_group_name'] or "UNALIGNED_CELL",
            job = playerData.job and playerData.job.label or "UNEMPLOYED",
            jobGrade = (playerData.job and playerData.job.grade) and playerData.job.grade.name or "",
            gang = playerData.gang and playerData.gang.label or "NO_GANG",
            gangGrade = (playerData.gang and playerData.gang.grade) and playerData.gang.grade.name or "",
            health = math.max(0, GetEntityHealth(ped) - 100),
            armor = GetPedArmour(ped)
        }
        
        SetNuiFocus(true, true)
        SendNUIMessage({
            action = 'openInventory',
            payload = payload
        })
    else
        SetNuiFocus(false, false)
        SendNUIMessage({
            action = 'closeUI',
            ui = 'inventory'
        })
    end
end

function OpenInventory()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local isNearBench = false
    
    local Workbenches = {
        `prop_tool_bench_02`,
        `prop_ind_bench_01`,
        `v_res_tre_bench`,
        `prop_workbench_01`
    }
    
    for _, model in pairs(Workbenches) do
        local obj = GetClosestObjectOfType(coords.x, coords.y, coords.z, 2.0, model, false, false, false)
        if obj ~= 0 then
            isNearBench = true
            break
        end
    end

    if isNearBench then
        -- Open native ox_inventory crafting station safely
        local success = pcall(function()
            exports.ox_inventory:openInventory('crafting', { id = 'HomeWorkbench' })
        end)
        if not success then
            TriggerEvent('ox_inventory:openInventory', 'crafting', { id = 'HomeWorkbench' })
        end
    else
        ToggleRansomInventory()
    end
end

RegisterCommand('open_ransom_inv', function()
    OpenInventory()
end)

RegisterKeyMapping('open_ransom_inv', 'Open Ransom Inventory', 'keyboard', 'TAB')

-- NOTE: closeUI NUI callback handled centrally in phone.lua to avoid duplicate registration
exports('useWallet', function(data, slot)
    local player = exports.qbx_core:GetPlayerData()
    SendNUIMessage({
        action = 'openWallet',
        payload = {
            name = player.charinfo.firstname .. " " .. player.charinfo.lastname,
            cid = player.citizenid,
            rank = player.metadata['zh_syndicate_rank'] or "INITIATE"
        }
    })
    SetNuiFocus(true, true)
end)

exports('useSIM', function(data, slot)
    TriggerServerEvent('zh-oasis:server:requestSIMDirectory')
end)

RegisterNetEvent('zh-oasis:client:showSIMDirectory', function(contacts)
    SendNUIMessage({
        action = 'openSIM',
        payload = { contacts = contacts }
    })
    SetNuiFocus(true, true)
end)

-- Bridge from custom inv UI → ox_inventory full drag/drop
RegisterNUICallback('openOxInventory', function(data, cb)
    isInventoryOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeUI', ui = 'inventory' })
    SetTimeout(80, function()
        TriggerEvent('ox_inventory:openInventory')
    end)
    cb('ok')
end)

-- NUI Callback to open Wallet from custom inventory
RegisterNUICallback('openWalletFromInv', function(data, cb)
    isInventoryOpen = false
    SendNUIMessage({ action = 'closeUI', ui = 'inventory' })
    
    local player = exports.qbx_core:GetPlayerData()
    SendNUIMessage({
        action = 'openWallet',
        payload = {
            name = player.charinfo.firstname .. " " .. player.charinfo.lastname,
            cid = player.citizenid,
            rank = player.metadata['zh_syndicate_rank'] or "INITIATE"
        }
    })
    SetNuiFocus(true, true)
    cb('ok')
end)

-- NUI Callback to open native inventory (for backpack access) from custom inventory
RegisterNUICallback('openBagFromInv', function(data, cb)
    isInventoryOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'closeUI', ui = 'inventory' })
    SetTimeout(80, function()
        TriggerEvent('ox_inventory:openInventory')
    end)
    cb('ok')
end)

-- NUI Callback to combine hardware from custom inventory
RegisterNUICallback('combineHardware', function(data, cb)
    TriggerServerEvent('zh-oasis:server:combineHardware')
    cb('ok')
end)

-- ── Cash Wallet Deposits & Withdrawals ──────────────────────────────
RegisterNUICallback('depositCashWallet', function(data, cb)
    local amount = tonumber(data.amount)
    if amount and amount > 0 then
        TriggerServerEvent('zh-oasis:server:depositCashWallet', amount)
    end
    cb('ok')
end)

RegisterNUICallback('withdrawCashWallet', function(data, cb)
    local amount = tonumber(data.amount)
    if amount and amount > 0 then
        TriggerServerEvent('zh-oasis:server:withdrawCashWallet', amount)
    end
    cb('ok')
end)

RegisterNetEvent('zh-oasis:client:updateWalletBalance', function(cash, crypto)
    SendNUIMessage({
        action = 'updateWalletBalance',
        cash = cash,
        rc = crypto
    })
end)

-- ============================================================================
-- DEV TOOL: GET COORDINATES
-- ============================================================================
RegisterCommand('coords', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    
    local vec3Str = string.format("vector3(%.2f, %.2f, %.2f)", coords.x, coords.y, coords.z)
    
    lib.setClipboard(vec3Str)
    
    lib.notify({
        title = 'Coordinates Copied!',
        description = 'vector3 copied to clipboard. Printed in F8 console.',
        type = 'success',
        position = 'top'
    })
    
    print("\n^2--- CURRENT COORDINATES ---^0")
    print(string.format("vector3(%.4f, %.4f, %.4f)", coords.x, coords.y, coords.z))
    print(string.format("vector4(%.4f, %.4f, %.4f, %.4f)", coords.x, coords.y, coords.z, heading))
    print("^2---------------------------^0\n")
end, false)

RegisterCommand('coords4', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local heading = GetEntityHeading(ped)
    
    local vec4Str = string.format("vector4(%.2f, %.2f, %.2f, %.2f)", coords.x, coords.y, coords.z, heading)
    
    lib.setClipboard(vec4Str)
    
    lib.notify({
        title = 'Coordinates Copied!',
        description = 'vector4 (with heading) copied to clipboard. Printed in F8 console.',
        type = 'success',
        position = 'top'
    })
    
    print("\n^2--- CURRENT COORDINATES ---^0")
    print(string.format("vector4(%.4f, %.4f, %.4f, %.4f)", coords.x, coords.y, coords.z, heading))
    print("^2---------------------------^0\n")
end, false)
