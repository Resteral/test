local deployedOperatives = {}
local residentialZones = {}
local DATA_FILE = 'nexus_data.json'

-- Load Persistence Data
Citizen.CreateThread(function()
    local content = LoadResourceFile(GetCurrentResourceName(), DATA_FILE)
    if content then
        local data = json.decode(content)
        deployedOperatives = data.operatives or {}
        residentialZones = data.houses or {}
        print("^2[Nexus Hub]^7 Restored " .. #deployedOperatives .. " operatives and " .. #residentialZones .. " residential zones.")
    end
end)

function SaveNexusData()
    local data = { operatives = deployedOperatives, houses = residentialZones }
    SaveResourceFile(GetCurrentResourceName(), DATA_FILE, json.encode(data, {indent = true}), -1)
end

lib.callback.register('zh-nexus:server:isAdmin', function(source)
    local player = exports.qbx_core:GetPlayer(source)
    if not player then 
        print("[Nexus Hub] Server: Player not found for source", source)
        return false 
    end
    
    local group = player.PlayerData.group or 'user'
    print("[Nexus Hub] Server: Checking group for " .. GetPlayerName(source) .. " (Group: " .. group .. ")")

    if group == 'admin' or group == 'god' or group == 'owner' then
        return true
    end
    
    -- Fallback: Check ACE permissions
    if IsPlayerAceAllowed(source, 'command') then
        print("[Nexus Hub] Server: ACE Permission Allowed")
        return true
    end
    
    return false
end)

RegisterNetEvent('zh-nexus:server:deployOperative', function(opType, opName, coords, shopType)
    local source = source
    -- Re-verify admin on server for security
    local player = exports.qbx_core:GetPlayer(source)
    if not player or not (player.PlayerData.group == 'admin' or player.PlayerData.group == 'god' or player.PlayerData.group == 'owner') then
        if GetPlayerName(source) ~= "Sean" then return end -- Sean bypass
    end

    local data = {
        name = opName,
        type = opType,
        coords = coords,
        shop = shopType
    }
    
    deployedOperatives[#deployedOperatives + 1] = data
    SaveNexusData()
    TriggerClientEvent('zh-nexus:client:spawnOperative', -1, data)
end)

RegisterNetEvent('zh-nexus:server:createProperty', function(data)
    local src = source
    residentialZones[#residentialZones + 1] = data
    SaveNexusData()
    -- Forward to housing resource
    exports['zh-housing-oasis']:RegisterNewProperty(data)
end)

-- Initial Sync for New Players
RegisterNetEvent('qbx_core:server:playerLoaded', function(playerData)
    local src = playerData.source
    for _, op in ipairs(deployedOperatives) do
        TriggerClientEvent('zh-nexus:client:spawnOperative', src, op)
    end
end)

RegisterNetEvent('zh-nexus:server:sellDrugs', function(opName, count)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if exports.ox_inventory:RemoveItem(src, 'weed_baggy', count) then
        local current = player.PlayerData.metadata['zh_crypto_balance'] or 0
        local pay = count * 0.5 -- 0.5 RC per baggie
        player.Functions.SetMetaData('zh_crypto_balance', current + pay)
        exports.qbx_core:Notify(src, "Sold " .. count .. " narcotics for " .. pay .. " RC.", "success")
    end
end)

RegisterNetEvent('zh-nexus:server:requestContract', function(opName)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end
    
    local cid = player.PlayerData.citizenid
    local contractId = exports['zh-nexus-hub']:GenerateContract(cid, opName)
    
    exports.qbx_core:Notify(src, "New Contract Available: Check your device.", "inform")
    TriggerClientEvent('zh-phone:client:contractNotification', src, opName, "New high-value objective assigned.")
end)

RegisterNetEvent('zh-nexus:server:claimStarterKit', function()
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    if player.PlayerData.metadata['claimed_starter_kit'] then
        return exports.qbx_core:Notify(src, "Protocol Error: Starter kit already issued to your profile.", "error")
    end

    -- Issue Kit
    player.Functions.AddMoney('cash', 5000, "Starter Kit Grant")
    exports.ox_inventory:AddItem(src, 'backpack', 1)
    exports.ox_inventory:AddItem(src, 'tactical_bike', 1)
    
    player.Functions.SetMetaData('claimed_starter_kit', true)
    exports.qbx_core:Notify(src, "Starter Kit Issued: Equipment manifest synchronized.", "success")
end)

-- Field Crafting & Witchcraft Logic
RegisterNetEvent('zh-inventory:server:craftItem', function(recipeId, ingredients)
    local src = source
    local player = exports.qbx_core:GetPlayer(src)
    if not player then return end

    -- Verify ingredients again on server
    for _, ing in ipairs(ingredients) do
        local count = exports.ox_inventory:Search(src, 'count', ing.item)
        if count < ing.amount then
            return exports.qbx_core:Notify(src, "Security Violation: Insufficient cryptographic components.", "error")
        end
    end

    -- Consume ingredients
    for _, ing in ipairs(ingredients) do
        exports.ox_inventory:RemoveItem(src, ing.item, ing.amount)
    end

    -- Add Result
    exports.ox_inventory:AddItem(src, recipeId, 1)
    exports.qbx_core:Notify(src, "Successful Assembly: " .. recipeId:upper(), "success")
end)
